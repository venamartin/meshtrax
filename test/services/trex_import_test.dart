import 'dart:convert';
import 'dart:io';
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

  // Owner, 2026-12-07: a zip in a Google Drive folder could not be picked.
  // Android's picker greys out a file whose type, as its storage app names
  // it, is not on the list, and Drive names a zip made on Windows
  // "application/x-zip-compressed".
  group('the files the picker offers', () {
    test('on Android, any file: what is no GPX or zip is named after the '
        'import', () {
      final types = trexImportTypes(android: true);
      expect(types, hasLength(1));
      expect(types.single.allowsAny, isTrue);
    });

    test('elsewhere, GPX and zip files', () {
      final types = trexImportTypes(android: false);
      expect(types.single.allowsAny, isFalse);
      expect(types.single.extensions, containsAll(['gpx', 'zip']));
    });
  });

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

  // A review, 2026-12-08: two files joined into one broke the reader, and
  // the import ended there with no message, the other files not read.
  test(
    'a damaged file gives what it has, and the others are still read',
    () async {
      const c =
          '<gpx><trk><name>C</name><trkseg><trkpt lat="36.60" lon="-116.80"/>'
          '<trkpt lat="36.61" lon="-116.80"/></trkseg></trk></gpx>';
      final store = TrexStore();
      await store.load();
      final r = await importTrexFiles([
        (name: 'joined.gpx', bytes: bytesOf('$twoTracks\n$c')),
        (name: 'c.gpx', bytes: bytesOf(c)),
      ], store);
      expect(r.added.map((t) => t.name), ['A', 'B', 'C']);
      expect(r.unreadable, isEmpty);
    },
  );

  // A review, 2026-12-08: a photo left out of reading a backup zip was
  // dropped without a word, and the zip is the photos' only backup.
  test('a photo the zip holds that was left out is counted', () async {
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 1, 2, 3]);
    final zip = writeGpxZip(
      [
        TrexGpx(
          name: 'Ridge road',
          line: TrexLine([
            [(lat: 36.40, lon: -116.80), (lat: 36.42, lon: -116.80)],
          ]),
          waypoints: const [
            TrexGpxWaypoint(
              (lat: 36.41, lon: -116.80),
              name: 'Gate',
              photo: 'photos/a.jpg',
            ),
            TrexGpxWaypoint(
              (lat: 36.415, lon: -116.80),
              name: 'The wash',
              photo: 'photos/b.jpg',
            ),
          ],
        ),
      ],
      time: DateTime.utc(2026, 12, 8),
      files: {'photos/a.jpg': jpeg, 'photos/b.jpg': jpeg},
    );
    // The zip says b.jpg unpacks to more than all its photos may.
    const name = 'photos/b.jpg';
    final data = ByteData.sublistView(zip);
    var claimed = 0;
    for (var i = 0; i + 46 + name.length <= zip.length; i++) {
      if (data.getUint32(i, Endian.little) != 0x02014B50) continue;
      if (latin1.decode(zip.sublist(i + 46, i + 46 + name.length)) != name) {
        continue;
      }
      data.setUint32(i + 24, maxZipPhotoBytes + 1, Endian.little);
      claimed++;
    }
    expect(claimed, 1);

    final dir = await Directory.systemTemp.createTemp('trex_import');
    addTearDown(() => dir.delete(recursive: true));
    final store = TrexStore(photoFolder: () async => dir);
    await store.load();
    final r = await importTrexFiles([(name: 'backup.zip', bytes: zip)], store);
    expect(r.photosLeftOut, 1);
    final kept = r.added.single;
    expect(kept.photos.single.caption, 'Gate');
    // Its place and caption are kept, as a waypoint.
    expect(kept.waypoints.single.name, 'The wash');

    // Read again over the kept one: still counted.
    final again = await importTrexFiles([
      (name: 'backup.zip', bytes: zip),
    ], store);
    expect(again.duplicates, 1);
    expect(again.photosLeftOut, 1);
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
