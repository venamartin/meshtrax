import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

Uint8List zipOf(Map<String, String> files) {
  final archive = Archive();
  for (final e in files.entries) {
    archive.add(ArchiveFile.bytes(e.key, utf8.encode(e.value)));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

const gpx = '<gpx><trk><trkseg><trkpt lat="1" lon="1"/></trkseg></trk></gpx>';

void main() {
  test('finds GPX files in folders, skipping macOS copies and the rest', () {
    final found = gpxInZip(
      zipOf({
        'ALL-Routes/06-Cleghorn-Bar.gpx': gpx,
        'ALL-Routes/Notes.txt': 'not gpx',
        '__MACOSX/ALL-Routes/._06-Cleghorn-Bar.gpx': 'resource fork',
        'ALL-Routes/.hidden.gpx': gpx,
        'Top.GPX': gpx,
      }),
    );
    expect(found.map((f) => f.name), ['06-Cleghorn-Bar.gpx', 'Top.GPX']);
    expect(utf8.decode(found.first.bytes), gpx);
  });

  test('several Trex export as one GPX each, waypoints kept apart', () {
    // Two Trex on the same road: in one GPX file the waypoints would go
    // back to whichever line came first.
    final road = [(lat: 36.40, lon: -116.80), (lat: 36.41, lon: -116.80)];
    TrexGpx trex(String name, String wpt) => TrexGpx(
      name: name,
      line: TrexLine([road]),
      waypoints: [TrexGpxWaypoint((lat: 36.405, lon: -116.80), name: wpt)],
    );
    final zip = writeGpxZip([
      trex('Up / down', 'one'),
      trex('Up / down', 'two'),
      trex('...', 'three'),
    ], time: DateTime.utc(2026));
    final files = gpxInZip(zip);
    expect(files.map((f) => f.name), [
      'Up _ down.gpx',
      'Up _ down 2.gpx',
      'TREX.gpx',
    ]);
    final back = [
      for (final f in files)
        draftsFrom(readGpxBytes(f.bytes), fileName: f.name).single,
    ];
    expect(back.map((t) => t.waypoints.single.name), ['one', 'two', 'three']);
  });

  test('not a zip', () {
    expect(
      () => gpxInZip(Uint8List.fromList(utf8.encode(gpx))),
      throwsA(
        isA<GpxReadException>().having(
          (e) => e.problem,
          'problem',
          GpxProblem.badZip,
        ),
      ),
    );
  });

  test('over its caps', () {
    final zip = zipOf({'a.gpx': gpx, 'b.gpx': gpx});
    expect(
      () => gpxInZip(zip, maxFileBytes: gpx.length - 1),
      throwsA(isA<GpxReadException>()),
    );
    expect(
      () => gpxInZip(zip, maxTotalBytes: gpx.length + 1),
      throwsA(isA<GpxReadException>()),
    );
    expect(gpxInZip(zip, maxTotalBytes: 2 * gpx.length), hasLength(2));
  });
}
