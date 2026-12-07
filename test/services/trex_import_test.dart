import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/trex_import.dart';
import 'package:meshtrax/services/trex_store.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxtrex/traxtrex.dart';

Uint8List bytesOf(String s) => Uint8List.fromList(utf8.encode(s));

const twoTracks =
    '<gpx><trk><name>A</name><trkseg><trkpt lat="36.40" lon="-116.80"/>'
    '<trkpt lat="36.41" lon="-116.80"/></trkseg></trk>'
    '<trk><name>B</name><trkseg><trkpt lat="36.50" lon="-116.80"/>'
    '<trkpt lat="36.51" lon="-116.80"/></trkseg></trk></gpx>';

void main() {
  setUp(() async {
    AppDatabase.useInMemoryForTesting();
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  tearDown(PrefsManager.reset);

  test('GPX files and zips; what could not be read is listed', () async {
    final zip = writeGpxZip([
      TrexGpx(
        name: 'C',
        line: TrexLine([
          [(lat: 36.6, lon: -116.8), (lat: 36.61, lon: -116.8)],
        ]),
      ),
    ], time: DateTime.utc(2026));
    final store = TrexStore();
    await store.load();
    final r = await importTrexFiles([
      (name: 'two.gpx', bytes: bytesOf(twoTracks)),
      (name: 'one.zip', bytes: zip),
      (name: 'notes.txt', bytes: bytesOf('not gpx')),
      (name: 'points.gpx', bytes: bytesOf('<gpx><wpt lat="1" lon="1"/></gpx>')),
    ], store);
    expect(r.files, 3);
    expect(r.added.map((t) => t.name), ['A', 'B', 'C']);
    expect(r.empty, ['points.gpx']);
    expect(r.unreadable, ['notes.txt']);
    expect(store.all, hasLength(3));

    final again = await importTrexFiles([
      (name: 'two.gpx', bytes: bytesOf(twoTracks)),
    ], store);
    expect(again.added, isEmpty);
    expect(again.duplicates, 2);
  });

  test("Android's picker names a GPX file .bin: it is kept as .gpx", () {
    final read = readTrexFile((name: 'ridge.bin', bytes: bytesOf(twoTracks)));
    expect(read.single.name, 'ridge.gpx');
    expect(read.single.drafts!.first.sourceText, 'ridge.gpx');

    final not = readTrexFile((name: 'notes.bin', bytes: bytesOf('not gpx')));
    expect(not.single.name, 'notes.bin');
    expect(not.single.drafts, isNull);
  });
}
