import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/line_of_sight.dart';
import 'package:meshtrax/services/trex_heights_queue.dart';
import 'package:meshtrax/services/trex_store.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxlos/traxlos.dart';
import 'package:traxtrex/traxtrex.dart';

import '../helpers/los_fakes.dart';

/// Heights without the contours' sums: a steady climb, a moment later, as
/// the real ones come back from an isolate.
class _Worker extends LosWorker {
  @override
  Future<LineHeights> heightsAlong(
    LosPacks packs,
    List<List<Geo>> segments,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final lengthM = TrexLine([
      for (final s in segments) [for (final p in s) (lat: p.lat, lon: p.lon)],
    ]).lengthM;
    final n = LineHeights.sampleCount(lengthM, 30);
    return LineHeights(
      heights: List.generate(n, (i) => 900.0 + i),
      stepM: 30,
      lengthM: lengthM,
      climbM: n - 1,
      descentM: 0,
      highestM: 899.0 + n,
      lowestM: 900,
      atLeast: false,
      unknownM: 0,
    );
  }
}

TrexLine line(double fromLat, double toLat) => TrexLine([
  [(lat: fromLat, lon: -116.80), (lat: toLat, lon: -116.80)],
]);

void main() {
  late Directory tmp;
  late TrexStore store;
  late TrexHeightsQueue queue;

  setUp(() async {
    AppDatabase.useInMemoryForTesting();
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = await Directory.systemTemp.createTemp('trex_heights');
    store = TrexStore();
    await store.load();
    queue = TrexHeightsQueue(
      store: store,
      maps: await losMaps(tmp),
      settings: AppSettingsService(),
      worker: _Worker(),
    )..start();
  });

  tearDown(() async {
    queue.dispose();
    PrefsManager.reset();
    await tmp.delete(recursive: true);
  });

  /// Waits until every Trex has its heights, however long the sums take.
  Future<void> heightsDone() async {
    final clock = Stopwatch()..start();
    while (store.all.any((t) => t.heights == null)) {
      if (clock.elapsed > const Duration(seconds: 10)) {
        fail(
          'no heights after 10 s for '
          '${[for (final t in store.all)
            if (t.heights == null) t.name]}',
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  test('an imported Trex gets its heights from the contours', () async {
    final t = (await store.addDrafts([
      TrexDraft(
        name: 'Ridge road',
        line: line(36.40, 36.41),
        sourceText: 'Ridge road.gpx',
        waypoints: const [],
      ),
    ], source: TrexSource.gpx)).added.single;
    await heightsDone();
    expect(store.byId(t.id)!.climbM, greaterThan(0));
  });

  test('both parts of a split get their heights', () async {
    final t = (await store.addDrafts([
      TrexDraft(
        name: 'Ridge road',
        line: line(36.40, 36.41),
        sourceText: 'Ridge road.gpx',
        waypoints: const [],
      ),
    ], source: TrexSource.gpx)).added.single;
    await heightsDone();
    final part = (await store.split(
      t.id,
      line(36.40, 36.405),
      const [],
      TrexEditState(line(36.405, 36.41), const []),
      'Ridge road 2',
    ))!;
    await heightsDone();
    for (final id in [t.id, part.id]) {
      final kept = store.byId(id)!;
      expect(kept.heights, isNotNull, reason: kept.name);
      expect(kept.climbM, greaterThan(0), reason: kept.name);
    }
    // And they are kept: the database has them too.
    final reopened = TrexStore();
    await reopened.load();
    expect(reopened.byId(t.id)!.heights, isNotNull);
    expect(reopened.byId(part.id)!.heights, isNotNull);
  });
}
