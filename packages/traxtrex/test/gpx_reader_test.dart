import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

/// Shaped like a GPX file from a GPS maker's desktop app: a byte-order
/// mark, prefixed extensions everywhere, heights and times, and a
/// copyright on everything.
const garminLike =
    '﻿<?xml version="1.0" encoding="utf-8"?>'
    '<gpx creator="Desktop App" version="1.1" '
    'xmlns="http://www.topografix.com/GPX/1/1" '
    'xmlns:gpxx="http://www.garmin.com/xmlschemas/GpxExtensions/v3" '
    'xmlns:wptx1="http://www.garmin.com/xmlschemas/WaypointExtension/v1">'
    '<metadata><link href="https://example.com"><text>Guide Co</text></link>'
    '<time>2012-09-01T15:07:10Z</time></metadata>'
    '<wpt lat="36.4600" lon="-116.8600"><ele>900</ele><time>2012-09-02T05:15:26Z</time>'
    '<name>V0701</name><cmt>Copyright Guide Co</cmt><desc>Copyright Guide Co</desc>'
    '<sym>Information</sym><type>user</type><extensions><gpxx:WaypointExtension>'
    '<gpxx:DisplayMode>SymbolAndName</gpxx:DisplayMode></gpxx:WaypointExtension>'
    '<wptx1:WaypointExtension><wptx1:DisplayMode>SymbolAndName</wptx1:DisplayMode>'
    '</wptx1:WaypointExtension></extensions></wpt>'
    '<trk><name>Poker Flat</name><desc>Copyright Guide Co</desc>'
    '<extensions><gpxx:TrackExtension><gpxx:DisplayColor>Transparent</gpxx:DisplayColor>'
    '<gpxx:name>not the name</gpxx:name></gpxx:TrackExtension></extensions>'
    '<trkseg>'
    '<trkpt lat="36.4570" lon="-116.8660"><ele>916.75</ele><time>2012-09-01T15:07:10Z</time></trkpt>'
    '<trkpt lat="36.4580" lon="-116.8650"><ele></ele><time></time></trkpt>'
    '<trkpt lat="36.4590" lon="-116.8640"/>'
    '</trkseg></trk></gpx>';

void main() {
  test('reads a desktop app file: byte-order mark, extensions and all', () {
    final f = readGpx(garminLike);
    expect(f.tracks, hasLength(1));
    final t = f.tracks.single;
    expect(t.isRoute, isFalse);
    expect(t.name, 'Poker Flat');
    expect(t.description, 'Copyright Guide Co');
    expect(t.segments.single, [
      (lat: 36.4570, lon: -116.8660),
      (lat: 36.4580, lon: -116.8650),
      (lat: 36.4590, lon: -116.8640),
    ]);
    expect(f.waypoints, hasLength(1));
    final w = f.waypoints.single;
    expect(w.name, 'V0701');
    expect(w.symbol, 'Information');
    expect(w.description, 'Copyright Guide Co');
    expect(f.link, 'Guide Co https://example.com');
    expect(f.damaged, isFalse);
  });

  test('reads the same from bytes', () {
    final f = readGpxBytes(Uint8List.fromList(utf8.encode(garminLike)));
    expect(f.tracks.single.segments.single, hasLength(3));
  });

  test('GPX 1.0 with no namespace prefix and top-level name and author', () {
    final f = readGpx(
      '<?xml version="1.0"?><gpx version="1.0" '
      'xmlns="http://www.topografix.com/GPX/1/0"><name>Trip</name>'
      '<author>Pat</author><url>https://example.org</url>'
      '<trk><trkseg><trkpt lat="1" lon="2"/><trkpt lat="1.001" lon="2"/>'
      '</trkseg></trk></gpx>',
    );
    expect(f.name, 'Trip');
    expect(f.author, 'Pat');
    expect(f.link, 'https://example.org');
    expect(f.tracks.single.segments.single, hasLength(2));
  });

  test('GPX 1.1 metadata: name, desc, author and copyright', () {
    final f = readGpx(
      '<gpx version="1.1"><metadata><name>File</name><desc>About</desc>'
      '<author><name>Sam</name></author>'
      '<copyright author="Guide Co"><year>2012</year>'
      '<license>https://example.com/licence</license></copyright>'
      '</metadata></gpx>',
    );
    expect(f.name, 'File');
    expect(f.description, 'About');
    expect(f.author, 'Sam');
    expect(f.copyright, 'Guide Co, https://example.com/licence');
  });

  test('several tracks and segments, and a route', () {
    final f = readGpx(
      '<gpx><trk><name>A</name>'
      '<trkseg><trkpt lat="1" lon="1"/><trkpt lat="1.1" lon="1"/></trkseg>'
      '<trkseg><trkpt lat="2" lon="1"/><trkpt lat="2.1" lon="1"/></trkseg>'
      '</trk><trk><trkseg><trkpt lat="3" lon="1"/><trkpt lat="3.1" lon="1"/>'
      '</trkseg></trk><rte><name>R</name><rtept lat="4" lon="1"/>'
      '<rtept lat="4.1" lon="1"><name>a stop</name></rtept></rte></gpx>',
    );
    expect(f.tracks, hasLength(3));
    expect(f.tracks[0].segments, hasLength(2));
    expect(f.tracks[1].name, isNull);
    expect(f.tracks[2].isRoute, isTrue);
    expect(f.tracks[2].name, 'R');
    expect(f.tracks[2].segments.single, hasLength(2));
  });

  test('a point with a bad position is skipped and counted', () {
    final f = readGpx(
      '<gpx><trk><trkseg><trkpt lat="1" lon="1"/><trkpt lat="91" lon="1"/>'
      '<trkpt lat="x" lon="1"/><trkpt lon="1"/><trkpt lat="1.1" lon="1"/>'
      '</trkseg></trk><wpt lat="NaN" lon="0"/></gpx>',
    );
    expect(f.tracks.single.segments.single, hasLength(2));
    expect(f.pointsSkipped, 4);
    expect(f.waypoints, isEmpty);
  });

  test('CDATA and entities in names', () {
    final f = readGpx(
      '<gpx><wpt lat="1" lon="1"><name><![CDATA[Gate & cattle guard]]></name>'
      '<desc>Left at the &quot;Y&quot;</desc></wpt></gpx>',
    );
    expect(f.waypoints.single.name, 'Gate & cattle guard');
    expect(f.waypoints.single.description, 'Left at the "Y"');
  });

  test('not GPX', () {
    expect(
      () => readGpx('<kml><Document/></kml>'),
      throwsA(
        isA<GpxReadException>().having(
          (e) => e.problem,
          'problem',
          GpxProblem.notGpx,
        ),
      ),
    );
    expect(() => readGpx('just text'), throwsA(isA<GpxReadException>()));
    expect(() => readGpx(''), throwsA(isA<GpxReadException>()));
  });

  test('over the point cap', () {
    final pts = List.filled(11, '<trkpt lat="1" lon="1"/>').join();
    expect(
      () =>
          readGpx('<gpx><trk><trkseg>$pts</trkseg></trk></gpx>', maxPoints: 10),
      throwsA(
        isA<GpxReadException>().having(
          (e) => e.problem,
          'problem',
          GpxProblem.tooBig,
        ),
      ),
    );
  });

  // Review, 2026-12-22.
  test('waypoints count against the point cap', () {
    final wpts = List.filled(11, '<wpt lat="1" lon="1"/>').join();
    expect(
      () => readGpx('<gpx>$wpts</gpx>', maxPoints: 10),
      throwsA(
        isA<GpxReadException>().having(
          (e) => e.problem,
          'problem',
          GpxProblem.tooBig,
        ),
      ),
    );
  });

  group('XML that goes on after it stopped being the file', () {
    String track(String name, double lat) =>
        '<trk><name>$name</name><trkseg><trkpt lat="$lat" lon="1"/>'
        '<trkpt lat="${lat + 0.1}" lon="1"/></trkseg></trk>';

    test('two files joined into one: the first is read', () {
      final f = readGpx(
        '<?xml version="1.0"?><gpx>${track('A', 1)}</gpx>\n'
        '<?xml version="1.0"?><gpx>${track('B', 2)}</gpx>',
      );
      expect(f.tracks.map((t) => t.name), ['A']);
      expect(f.tracks.single.segments.single, hasLength(2));
      expect(f.damaged, isTrue);
    });

    test('an end tag too many: what came before it is read', () {
      final f = readGpx('<gpx>${track('A', 1)}</trk>${track('B', 2)}</gpx>');
      expect(f.tracks.map((t) => t.name), ['A']);
      expect(f.damaged, isTrue);
    });

    test('an end tag that is not the open element\'s', () {
      final f = readGpx(
        '<gpx>${track('A', 1)}<trk><name>B</name><trkseg>'
        '<trkpt lat="2" lon="1"/></trk>${track('C', 3)}</gpx>',
      );
      expect(f.tracks.map((t) => t.name), ['A', 'B']);
      expect(f.tracks.last.segments.single, hasLength(1));
      expect(f.damaged, isTrue);
    });

    test('an end tag after the file\'s own', () {
      final f = readGpx('<gpx>${track('A', 1)}</gpx></gpx>');
      expect(f.tracks.map((t) => t.name), ['A']);
      expect(f.damaged, isTrue);
    });

    test('a whole file is not damaged', () {
      expect(readGpx('<gpx>${track('A', 1)}</gpx>\n').damaged, isFalse);
      expect(readGpx(garminLike).damaged, isFalse);
    });
  });

  test('a file cut off part way keeps what came before', () {
    final f = readGpx(
      '<gpx><trk><trkseg><trkpt lat="1" lon="1"/><trkpt lat="1.1" lon="1"/>'
      '<trkpt lat="1.2" lo',
    );
    expect(f.tracks.single.segments.single, hasLength(2));
    expect(f.damaged, isTrue);
  });
}
