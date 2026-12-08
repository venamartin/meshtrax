import 'dart:math';

import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

/// A GPX track of [n] points [stepM] apart going east from [lat], [lon],
/// wiggling 1 m north and south (GPS noise a 5 m tolerance takes out).
String trk(double lat, double lon, int n, {double stepM = 10, String? name}) {
  final perM = 1 / (6371008.8 * pi / 180);
  final pts = [
    for (var i = 0; i < n; i++)
      '<trkpt lat="${lat + (i.isEven ? 1 : -1) * perM}" '
          'lon="${lon + i * stepM * perM / cos(lat * pi / 180)}"/>',
  ].join();
  return '<trk>${name == null ? '' : '<name>$name</name>'}'
      '<trkseg>$pts</trkseg></trk>';
}

void main() {
  test('one Trex per track, simplified, named from the track or file', () {
    final f = readGpx(
      '<gpx>${trk(36.40, -116.80, 200, name: 'Poker Flat')}'
      '${trk(36.50, -116.80, 50)}${trk(36.60, -116.80, 50)}</gpx>',
    );
    final drafts = draftsFrom(f, fileName: 'DVBzTrip.gpx');
    expect(drafts.map((d) => d.name), ['Poker Flat', 'DVBzTrip', 'DVBzTrip 2']);
    // A straight line with 1 m of noise keeps only its ends at 5 m.
    expect(drafts.first.line.pointCount, 2);
    expect(drafts.first.line.lengthM, closeTo(1990, 1));
    expect(drafts.first.line.straight, isNull);
  });

  test("the file's own name wins over the file name for unnamed tracks", () {
    final f = readGpx(
      '<gpx><metadata><name>Mojave Road</name></metadata>'
      '${trk(35, -115, 20)}</gpx>',
    );
    expect(draftsFrom(f, fileName: 'x.gpx').single.name, 'Mojave Road');
  });

  test('a route becomes straight stretches', () {
    final f = readGpx(
      '<gpx><rte><name>R</name><rtept lat="1" lon="1"/><rtept lat="1.01" lon="1"/>'
      '<rtept lat="1.01" lon="1.01"/></rte></gpx>',
    );
    final d = draftsFrom(f, fileName: 'r.gpx').single;
    expect(d.line.pointCount, 3);
    expect(d.line.straightM, closeTo(d.line.lengthM, 0.01));
  });

  test('each waypoint goes to the nearest Trex, in order along it', () {
    final f = readGpx(
      '<gpx>${trk(36.40, -116.80, 200, name: 'South')}'
      '${trk(36.50, -116.80, 200, name: 'North')}'
      '<wpt lat="36.5003" lon="-116.795"><name>far one</name></wpt>'
      '<wpt lat="36.5001" lon="-116.799"><name>near one</name>'
      '<cmt>gate</cmt><sym>Flag, Blue</sym></wpt>'
      '<wpt lat="36.4001" lon="-116.799"><name>south one</name></wpt>'
      '</gpx>',
    );
    final drafts = draftsFrom(f, fileName: 'w.gpx');
    expect(drafts[0].waypoints.map((w) => w.name), ['south one']);
    expect(drafts[1].waypoints.map((w) => w.name), ['near one', 'far one']);
    final near = drafts[1].waypoints.first;
    expect(near.note, 'gate');
    expect(near.symbol, 'Flag, Blue');
    expect(near.offM, closeTo(11, 2));
    expect(near.alongM, closeTo(89, 2));
  });

  test('notes and source', () {
    final f = readGpx(
      '<gpx><metadata><author><name>Sam</name></author>'
      '<copyright author="Guide Co"/></metadata>'
      '<trk><name>T</name><desc>Rocky</desc><cmt>Rocky</cmt>'
      '<trkseg><trkpt lat="1" lon="1"/><trkpt lat="1.01" lon="1"/></trkseg>'
      '</trk></gpx>',
    );
    final d = draftsFrom(f, fileName: 'T.gpx').single;
    expect(d.notes, 'Rocky');
    expect(d.sourceText, 'T.gpx\nSam\n© Guide Co');
  });

  test('no Trex from waypoints only, or from tracks of one point', () {
    final f = readGpx(
      '<gpx><wpt lat="1" lon="1"/><trk><trkseg><trkpt lat="1" lon="1"/>'
      '</trkseg></trk></gpx>',
    );
    expect(draftsFrom(f, fileName: 'w.gpx'), isEmpty);
  });

  test('a huge track is simplified harder until it fits', () {
    // A zigzag 50 m wide, a point every 10 m: 5 m keeps every corner.
    final perM = 1 / (6371008.8 * pi / 180);
    final pts = [
      for (var i = 0; i < 12000; i++)
        '<trkpt lat="${36 + (i % 10 < 5 ? i % 5 : 5 - i % 5) * 10 * perM}" '
            'lon="${-116 + i * 10 * perM / cos(36 * pi / 180)}"/>',
    ].join();
    final d = draftsFrom(
      readGpx('<gpx><trk><trkseg>$pts</trkseg></trk></gpx>'),
      fileName: 'z.gpx',
    ).single;
    expect(d.line.pointCount, lessThanOrEqualTo(maxTrexPoints));
  });

  test('a track of more segments than fit is thinned as far as it goes', () {
    final perM = 1 / (6371008.8 * pi / 180);
    final segments = [
      for (var i = 0; i < 5001; i++)
        '<trkseg><trkpt lat="36" lon="${-116 + i * 20 * perM}"/>'
            '<trkpt lat="36" lon="${-116 + (i * 20 + 10) * perM}"/></trkseg>',
    ].join();
    final d = draftsFrom(
      readGpx('<gpx><trk>$segments</trk></gpx>'),
      fileName: 's.gpx',
    ).single;
    expect(d.line.segments, hasLength(5001));
  });

  test('exported with photos, the photos come back with their Trex', () {
    final line = TrexLine([
      [(lat: 36.40, lon: -116.80), (lat: 36.42, lon: -116.80)],
    ]);
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 1, 2, 3]);
    final zip = writeGpxZip(
      [
        TrexGpx(
          name: 'Ridge road',
          line: line,
          waypoints: [
            const TrexGpxWaypoint((lat: 36.41, lon: -116.80), name: 'Gate'),
            TrexGpxWaypoint(
              (lat: 36.415, lon: -116.80),
              name: 'The wash',
              photo: 'photos/a.jpg',
              time: DateTime.utc(2026, 11, 2, 9, 30),
              cover: true,
            ),
          ],
        ),
      ],
      time: DateTime.utc(2026, 12, 4),
      files: {'photos/a.jpg': jpeg},
    );
    final photos = photosInZip(zip);
    expect(photos.found.keys, ['photos/a.jpg']);
    final g = gpxInZip(zip).single;
    final d = draftsFrom(
      readGpxBytes(g.bytes),
      fileName: g.name,
      photos: photos.found,
      photosLeftOut: photos.leftOut,
      folder: g.folder,
    ).single;
    expect(d.photosLeftOut, 0);
    expect(d.waypoints.single.name, 'Gate');
    expect(d.photos.single.caption, 'The wash');
    expect(d.photos.single.jpeg, jpeg);
    expect(d.photos.single.alongM, closeTo(1667.9, 1));
    expect(d.photos.single.time, DateTime.utc(2026, 11, 2, 9, 30));
    expect(d.photos.single.cover, isTrue);

    final lost = draftsFrom(readGpxBytes(g.bytes), fileName: g.name).single;
    expect(lost.photos, isEmpty, reason: 'a link to nothing is a waypoint');
    expect(lost.waypoints, hasLength(2));
    expect(lost.photosLeftOut, 0);

    // The zip read with no room for its photo: a waypoint too, and counted
    // for its Trex, so the import can say so.
    final small = photosInZip(zip, maxTotalBytes: jpeg.length - 1);
    final short = draftsFrom(
      readGpxBytes(g.bytes),
      fileName: g.name,
      photos: small.found,
      photosLeftOut: small.leftOut,
      folder: g.folder,
    ).single;
    expect(short.photos, isEmpty);
    expect(short.waypoints.map((w) => w.name), ['Gate', 'The wash']);
    expect(short.photosLeftOut, 1);
  });
}
