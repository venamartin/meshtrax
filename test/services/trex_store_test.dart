import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/services/trex_store.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxlos/traxlos.dart' show LineHeights;
import 'package:traxtrex/traxtrex.dart';

TrexDraft draft(String name, {double lat = 36.40, int waypoints = 0}) {
  final line = TrexLine([
    [(lat: lat, lon: -116.80), (lat: lat + 0.01, lon: -116.80)],
  ]);
  return TrexDraft(
    name: name,
    line: line,
    sourceText: '$name.gpx',
    notes: 'Rocky',
    waypoints: [
      for (var i = 0; i < waypoints; i++)
        TrexDraftWaypoint(
          position: (lat: lat + 0.002 * (i + 1), lon: -116.80),
          alongM: 222.4 * (i + 1),
          offM: 0,
          name: 'V070${i + 1}',
          symbol: 'Information',
        ),
    ],
  );
}

/// A store that can't keep another Trex once [full].
class _NoRoom extends TrexStore {
  var full = false;

  @override
  Future<TrexAdded> addDrafts(
    List<TrexDraft> drafts, {
    required TrexSource source,
  }) => full
      ? Future.error(StateError('No room'))
      : super.addDrafts(drafts, source: source);
}

void main() {
  setUp(() async {
    AppDatabase.useInMemoryForTesting();
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  tearDown(PrefsManager.reset);

  test('a map is asked to show a Trex, or a waypoint of it, once', () async {
    final store = TrexStore();
    await store.load();
    var asked = 0;
    store.addListener(() => asked++);
    store.show('a');
    expect(asked, 1);
    expect(store.takeShow(), (id: 'a', waypoint: null));
    expect(store.takeShow(), isNull);
    store.show('a', waypoint: (lat: 36.4, lon: -116.8));
    expect(store.takeShow()!.waypoint, (lat: 36.4, lon: -116.8));
  });

  test('keeps drafts newest first, each in the next colour', () async {
    final store = TrexStore(clock: () => DateTime(2026, 12, 4, 14));
    await store.load();
    final r = await store.addDrafts([
      draft('Poker Flat', waypoints: 2),
      draft('Snake Lake', lat: 36.5),
    ], source: TrexSource.gpx);
    expect(r.added, hasLength(2));
    expect(r.duplicates, 0);
    expect(store.all.map((t) => t.name), ['Snake Lake', 'Poker Flat']);
    expect(store.all.map((t) => t.colour), [trexColours[1], trexColours[0]]);
  });

  test('reads back from the database the same', () async {
    final store = TrexStore(clock: () => DateTime(2026, 12, 4, 14));
    await store.addDrafts([
      draft('Poker Flat', waypoints: 2),
      draft('Snake Lake', lat: 36.5),
    ], source: TrexSource.gpx);
    final again = TrexStore();
    await again.load();
    expect(again.all.map((t) => t.name), ['Snake Lake', 'Poker Flat']);
    final poker = again.all.last;
    expect(poker.notes, 'Rocky');
    expect(poker.sourceText, 'Poker Flat.gpx');
    expect(poker.source, TrexSource.gpx);
    expect(poker.lengthM, closeTo(1112, 1));
    expect(poker.waypoints.map((w) => w.name), ['V0701', 'V0702']);
    expect(poker.waypoints.first.symbol, 'Information');
    expect(poker.heights, isNull);
  });

  test('the same name and line again is skipped', () async {
    final store = TrexStore();
    await store.addDrafts([draft('Poker Flat')], source: TrexSource.gpx);
    final r = await store.addDrafts([
      draft('poker flat '),
      draft('Poker Flat', lat: 36.6),
    ], source: TrexSource.gpx);
    expect(r.added.map((t) => t.name), ['Poker Flat']);
    expect(r.duplicates, 1);
    expect(store.all, hasLength(2));
  });

  test('rename, colour and heights are kept', () async {
    final store = TrexStore();
    final id = (await store.addDrafts([
      draft('Poker Flat'),
    ], source: TrexSource.gpx)).added.single.id;
    await store.rename(id, '  Poker Flat loop ');
    await store.setColour(id, trexColours[3]);
    final line = store.byId(id)!.line;
    await store.setHeights(
      id,
      LineHeights(
        heights: List.generate(
          LineHeights.sampleCount(line.lengthM, 30),
          (i) => 900.0 + i,
        ),
        stepM: 30,
        lengthM: line.lengthM,
        climbM: 37,
        descentM: 0,
        highestM: 937,
        lowestM: 900,
        atLeast: true,
        unknownM: 0,
      ),
      'norcal-contours-20ft@3',
    );
    final again = TrexStore();
    await again.load();
    final t = again.byId(id)!;
    expect(t.name, 'Poker Flat loop');
    expect(t.colour, trexColours[3]);
    expect(t.climbM, 37);
    expect(t.heightsAtLeast, isTrue);
    expect(t.heightsFrom, 'norcal-contours-20ft@3');
    expect(t.heights!.at(0), 900);
    expect(t.heights!.at(t.lengthM), closeTo(937, 1));

    expect(store.byId(id)!.highestM, 937);
    // Worked out again with no contours under it: the highest and lowest
    // go, here as in the database.
    await store.setHeights(
      id,
      LineHeights(
        heights: List.filled(
          LineHeights.sampleCount(line.lengthM, 30),
          double.nan,
        ),
        stepM: 30,
        lengthM: line.lengthM,
        climbM: 37,
        descentM: 0,
        highestM: null,
        lowestM: null,
        atLeast: true,
        unknownM: line.lengthM,
      ),
      'norcal-contours-20ft@3',
    );
    expect(store.byId(id)!.highestM, isNull);
    expect(store.byId(id)!.lowestM, isNull);
    final cleared = TrexStore();
    await cleared.load();
    expect(cleared.byId(id)!.highestM, isNull);
  });

  test('follow is kept, and deleting the followed Trex stops it', () async {
    final store = TrexStore();
    final added = (await store.addDrafts([
      draft('A', waypoints: 1),
      draft('B', lat: 36.5),
    ], source: TrexSource.gpx)).added;
    await store.follow(added.first.id);
    final again = TrexStore();
    await again.load();
    expect(again.active?.name, 'A');

    await again.delete([added.first.id]);
    expect(again.active, isNull);
    expect(again.all.map((t) => t.name), ['B']);
    final rows = await AppDatabase.instance
        .select(AppDatabase.instance.trexWaypointRows)
        .get();
    expect(rows, isEmpty);
  });

  test(
    'an edit is kept: new line, waypoints placed again, heights gone',
    () async {
      final store = TrexStore();
      final t = (await store.addDrafts([
        draft('Ridge road', waypoints: 1),
      ], source: TrexSource.gpx)).added.single;
      await store.setHeights(
        t.id,
        LineHeights(
          heights: List.filled(LineHeights.sampleCount(t.lengthM, 30), 900.0),
          stepM: 30,
          lengthM: t.lengthM,
          climbM: 0,
          descentM: 0,
          highestM: 900,
          lowestM: 900,
          atLeast: false,
          unknownM: 0,
        ),
        'packs',
      );
      final longer = TrexLine([
        [(lat: 36.40, lon: -116.80), (lat: 36.42, lon: -116.80)],
      ]);
      await store.saveEdit(t.id, longer, [
        const TrexEditWaypoint((lat: 36.415, lon: -116.80), name: 'Camp'),
        const TrexEditWaypoint((lat: 36.405, lon: -116.80), name: 'Gate'),
      ]);
      final again = TrexStore();
      await again.load();
      final e = again.byId(t.id)!;
      expect(e.lengthM, closeTo(2224, 1));
      expect(e.waypoints.map((w) => w.name), ['Gate', 'Camp']);
      expect(e.waypoints.first.alongM, closeTo(556, 1));
      expect(e.heights, isNull);
      expect(e.heightsFrom, '');
    },
  );

  test('a line becomes a Trex of its own', () async {
    final store = TrexStore();
    final added = await store.addLine(
      'Track 4 Dec 14:02',
      TrexLine([
        [(lat: 36.40, lon: -116.80), (lat: 36.41, lon: -116.80)],
      ]),
      const [],
      source: TrexSource.trax,
    );
    expect(added!.source, TrexSource.trax);
    expect(store.all.single.name, 'Track 4 Dec 14:02');
  });

  group('a split', () {
    final first = TrexLine([
      [(lat: 36.40, lon: -116.80), (lat: 36.405, lon: -116.80)],
    ]);
    final second = TrexLine([
      [(lat: 36.405, lon: -116.80), (lat: 36.41, lon: -116.80)],
    ]);

    test('tells its listeners once, when both parts are kept', () async {
      final store = TrexStore();
      await store.load();
      final t = (await store.addDrafts([
        draft('Ridge road'),
      ], source: TrexSource.gpx)).added.single;
      // What each listener saw, and whether it was told inside the
      // transaction: there, what it does next would write to it after it
      // closed.
      final seen = <List<String>>[];
      final zones = <Zone>[];
      store.addListener(() {
        seen.add([for (final x in store.all) x.name]);
        zones.add(Zone.current);
      });
      final here = Zone.current;
      await store.split(
        t.id,
        first,
        const [],
        TrexEditState(second, const []),
        'Ridge road 2',
      );
      expect(seen, [
        ['Ridge road 2', 'Ridge road'],
      ]);
      expect(zones.single, same(here));
    });

    test('that fails part way keeps none of it, in memory either', () async {
      final store = _NoRoom();
      await store.load();
      final t = (await store.addDrafts([
        draft('Ridge road', waypoints: 2),
      ], source: TrexSource.gpx)).added.single;
      var told = 0;
      store.addListener(() => told++);
      store.full = true;
      await expectLater(
        store.split(
          t.id,
          first,
          const [],
          TrexEditState(second, const []),
          'Ridge road 2',
        ),
        throwsStateError,
      );
      // The first part's trim went into the database before the second
      // part failed, and came out again with it.
      for (final s in [store, TrexStore()]) {
        if (!s.loaded) await s.load();
        expect(s.all, hasLength(1));
        expect(s.byId(t.id)!.lengthM, closeTo(t.lengthM, 0.01));
        expect(s.byId(t.id)!.waypoints, hasLength(2));
      }
      expect(told, 1);
    });
  });

  test('straight stretches are kept, through an edit too', () async {
    final store = TrexStore();
    await store.load();
    final built = TrexLine(
      [
        [
          (lat: 36.40, lon: -116.80),
          (lat: 36.41, lon: -116.80),
          (lat: 36.42, lon: -116.79),
        ],
      ],
      straight: [
        [false, true],
      ],
    );
    final added = await store.addLine(
      'Across the wash',
      built,
      const [],
      source: TrexSource.built,
    );
    var again = TrexStore();
    await again.load();
    expect(again.byId(added!.id)!.line.straight, built.straight);

    await store.saveEdit(added.id, built.reversed(), const []);
    again = TrexStore();
    await again.load();
    expect(again.byId(added.id)!.line.straight, [
      [true, false],
    ]);
  });

  group('photos', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('trexphotos'));
    tearDown(() => dir.deleteSync(recursive: true));
    TrexStore photoStore() => TrexStore(photoFolder: () async => dir);
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 1, 2, 3]);

    test('kept as files, placed on the line, read back', () async {
      final store = photoStore();
      await store.load();
      final t = (await store.addDrafts([
        draft('Ridge road'),
      ], source: TrexSource.gpx)).added.single;
      final p = (await store.addPhoto(t.id, jpeg, (
        lat: 36.405,
        lon: -116.801,
      ), caption: ' Gate '))!;
      expect(p.caption, 'Gate');
      expect(p.alongM, closeTo(556, 1));
      expect(store.photoFile(p)!.readAsBytesSync(), jpeg);

      await store.setPhotoCaption(t.id, p.id, 'The gate');
      await store.setCover(t.id, p.id);
      await store.movePhoto(t.id, p.id, (lat: 36.408, lon: -116.80));
      final again = photoStore();
      await again.load();
      final back = again.byId(t.id)!;
      expect(back.photos.single.caption, 'The gate');
      expect(back.photos.single.alongM, closeTo(890, 1));
      expect(back.cover?.id, p.id);
    });

    test(
      'a deleted photo goes from the phone; so do a deleted Trex\'s',
      () async {
        final store = photoStore();
        await store.load();
        final t = (await store.addDrafts([
          draft('Ridge road'),
        ], source: TrexSource.gpx)).added.single;
        final a = (await store.addPhoto(t.id, jpeg, (
          lat: 36.401,
          lon: -116.80,
        )))!;
        final b = (await store.addPhoto(t.id, jpeg, (
          lat: 36.402,
          lon: -116.80,
        )))!;
        await store.setCover(t.id, a.id);
        await store.deletePhoto(t.id, a.id);
        expect(store.photoFile(a)!.existsSync(), isFalse);
        expect(store.byId(t.id)!.photos.map((p) => p.id), [b.id]);
        expect(store.byId(t.id)!.coverPhotoId, isNull);

        await store.delete([t.id]);
        expect(store.photoFile(b)!.existsSync(), isFalse);
        final again = photoStore();
        await again.load();
        expect(again.all, isEmpty);
      },
    );

    test(
      'an edited line places them again; a restore without files keeps rows',
      () async {
        final store = photoStore();
        await store.load();
        final t = (await store.addDrafts([
          draft('Ridge road'),
        ], source: TrexSource.gpx)).added.single;
        final p = (await store.addPhoto(t.id, jpeg, (
          lat: 36.405,
          lon: -116.80,
        )))!;
        await store.saveEdit(t.id, t.line.reversed(), const []);
        expect(store.byId(t.id)!.photos.single.alongM, closeTo(556, 1));

        store.photoFile(p)!.deleteSync();
        final restored = photoStore();
        await restored.load();
        final back = restored.byId(t.id)!.photos.single;
        expect(restored.photoFile(back)!.existsSync(), isFalse);
      },
    );

    test('photos that came in a zip are kept with their Trex', () async {
      final store = photoStore();
      await store.load();
      final d = draft('Ridge road');
      final withPhoto = TrexDraft(
        name: d.name,
        line: d.line,
        sourceText: d.sourceText,
        waypoints: d.waypoints,
        photos: [
          TrexDraftPhoto(
            position: (lat: 36.405, lon: -116.80),
            alongM: 556,
            offM: 0,
            jpeg: jpeg,
            caption: 'Gate',
            time: DateTime(2026, 11, 2, 9, 30),
            cover: true,
          ),
        ],
      );
      final t = (await store.addDrafts([
        withPhoto,
      ], source: TrexSource.gpx)).added.single;
      final p = t.photos.single;
      expect(p.caption, 'Gate');
      expect(p.createdAt, DateTime(2026, 11, 2, 9, 30));
      expect(t.coverPhotoId, p.id);
      expect(store.photoFile(p)!.readAsBytesSync(), jpeg);
      final reloaded = photoStore();
      await reloaded.load();
      expect(reloaded.byId(t.id)!.cover?.id, p.id);
    });

    test('a split moves each photo to its part; a join copies them', () async {
      final store = photoStore();
      await store.load();
      final t = (await store.addDrafts([
        draft('Ridge road'),
      ], source: TrexSource.gpx)).added.single;
      final near = (await store.addPhoto(t.id, jpeg, (
        lat: 36.402,
        lon: -116.80,
      )))!;
      final far = (await store.addPhoto(t.id, jpeg, (
        lat: 36.408,
        lon: -116.80,
      )))!;
      await store.setCover(t.id, far.id);
      final first = TrexLine([
        [(lat: 36.40, lon: -116.80), (lat: 36.405, lon: -116.80)],
      ]);
      final second = TrexLine([
        [(lat: 36.405, lon: -116.80), (lat: 36.41, lon: -116.80)],
      ]);
      // One step: the first part trimmed, the second kept, the photos
      // moved.
      final part = (await store.split(
        t.id,
        first,
        const [],
        TrexEditState(second, const []),
        'Ridge road 2',
      ))!;
      expect(part.notes, 'Rocky');
      expect(store.byId(t.id)!.lengthM, closeTo(first.lengthM, 1));
      expect(store.byId(t.id)!.photos.map((p) => p.id), [near.id]);
      expect(store.byId(t.id)!.coverPhotoId, isNull);
      final moved = store.byId(part.id)!.photos.single;
      expect(moved.id, far.id);
      expect(moved.alongM, closeTo(334, 1));
      expect(store.byId(part.id)!.coverPhotoId, far.id);
      final reloaded = photoStore();
      await reloaded.load();
      expect(reloaded.byId(part.id)!.photos.single.id, far.id);

      // Joined back: the part's photo is copied, and the part keeps its own.
      await store.saveEdit(
        t.id,
        TrexLine([
          [(lat: 36.40, lon: -116.80), (lat: 36.41, lon: -116.80)],
        ]),
        const [],
      );
      expect(await store.copyJoinedPhotos(part.id, t.id), 1);
      final joined = store.byId(t.id)!.photos;
      expect(joined, hasLength(2));
      expect(joined.last.alongM, closeTo(890, 1));
      expect(joined.last.file, isNot(far.file));
      expect(store.photoFile(joined.last)!.readAsBytesSync(), jpeg);
      expect(store.byId(part.id)!.photos, hasLength(1));
    });

    test('the backup zip after a restore brings the photos back', () async {
      TrexDraftPhoto photo(double lat, String caption) => TrexDraftPhoto(
        position: (lat: lat, lon: -116.80),
        alongM: 0,
        offM: 0,
        jpeg: jpeg,
        caption: caption,
      );
      final d = draft('Ridge road');
      TrexDraft backup(List<TrexDraftPhoto> photos) => TrexDraft(
        name: d.name,
        line: d.line,
        sourceText: d.sourceText,
        waypoints: d.waypoints,
        photos: photos,
      );
      final store = photoStore();
      await store.load();
      final t = (await store.addDrafts([
        backup([photo(36.405, 'Gate')]),
      ], source: TrexSource.gpx)).added.single;
      final gate = t.photos.single;
      // A restore: the rows came back, the picture didn't.
      store.photoFile(gate)!.deleteSync();

      final r = await store.addDrafts([
        backup([photo(36.405, 'Gate'), photo(36.408, 'Spring')]),
      ], source: TrexSource.gpx);
      expect(r.added, isEmpty);
      expect(r.duplicates, 1);
      expect(r.photos, 2);
      final photos = store.byId(t.id)!.photos;
      expect(photos.map((p) => p.caption), ['Gate', 'Spring']);
      expect(photos.first.id, gate.id);
      for (final p in photos) {
        expect(store.photoFile(p)!.readAsBytesSync(), jpeg);
      }

      // Imported again: nothing more to bring back.
      final again = await store.addDrafts([
        backup([photo(36.405, 'Gate'), photo(36.408, 'Spring')]),
      ], source: TrexSource.gpx);
      expect(again.photos, 0);
      expect(store.byId(t.id)!.photos, hasLength(2));

      final reloaded = photoStore();
      await reloaded.load();
      expect(
        reloaded.byId(t.id)!.photos.map((p) => p.file),
        photos.map((p) => p.file),
      );
    });

    test('two photos at one spot both come back, each its own', () async {
      final at = DateTime(2026, 12, 5, 10);
      final other = Uint8List.fromList([...jpeg, 9]);
      TrexDraftPhoto photo(String caption, Uint8List bytes, int s) =>
          TrexDraftPhoto(
            position: (lat: 36.405, lon: -116.80),
            alongM: 0,
            offM: 0,
            jpeg: bytes,
            caption: caption,
            time: at.add(Duration(seconds: s)),
          );
      final d = draft('Ridge road');
      TrexDraft backup(List<TrexDraftPhoto> photos) => TrexDraft(
        name: d.name,
        line: d.line,
        sourceText: d.sourceText,
        waypoints: d.waypoints,
        photos: photos,
      );
      final store = photoStore();
      await store.load();
      final t = (await store.addDrafts([
        backup([photo('View', jpeg, 0), photo('Friends', other, 5)]),
      ], source: TrexSource.gpx)).added.single;
      for (final p in t.photos) {
        store.photoFile(p)!.deleteSync();
      }

      final r = await store.addDrafts([
        backup([photo('Friends', other, 5), photo('View', jpeg, 0)]),
      ], source: TrexSource.gpx);
      expect(r.photos, 2);
      final photos = store.byId(t.id)!.photos;
      expect(photos, hasLength(2));
      final byCaption = {for (final p in photos) p.caption: p};
      expect(store.photoFile(byCaption['View']!)!.readAsBytesSync(), jpeg);
      expect(store.photoFile(byCaption['Friends']!)!.readAsBytesSync(), other);
    });

    test(
      'the backup of a built Trex comes back to it, not as a copy',
      () async {
        final store = photoStore();
        await store.load();
        // A point every 10 m in a straight line: an import keeps its ends.
        final built = (await store.addLine(
          'Built',
          TrexLine([
            [
              for (var m = 0; m <= 2000; m += 10)
                (lat: 36.40 + m / 111195, lon: -116.80),
            ],
          ]),
          const [],
          source: TrexSource.built,
        ))!;
        final gpx = writeGpx([
          TrexGpx(name: built.name, line: built.line),
        ], time: DateTime(2026, 12, 5));
        final r = await store.addDrafts(
          draftsFrom(readGpx(gpx), fileName: 'Built.gpx'),
          source: TrexSource.gpx,
        );
        expect(r.added, isEmpty);
        expect(r.duplicates, 1);
      },
    );
  });
}
