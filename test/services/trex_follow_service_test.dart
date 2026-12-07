import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/trex_follow_service.dart';
import 'package:meshtrax/services/trex_store.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxtrex/traxtrex.dart';

const _perM = 1 / 111195.0;
const _o = (lat: 36.40, lon: -116.80);

TrailPoint east(double m, [double n = 0]) =>
    (lat: _o.lat + n * _perM, lon: _o.lon + m * _perM / cos(_o.lat * pi / 180));

class _Radio extends MeshCoreConnector {
  TrailPoint? at;
  var viewers = 0;

  /// The connector sends its change notices in batches, on a timer.
  Future<void> moveTo(TrailPoint p) async {
    at = p;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  double? get selfLatitude => at?.lat;
  @override
  double? get selfLongitude => at?.lon;
  var stale = false;

  @override
  bool get isConnected => true;
  @override
  bool get gpsOn => true;
  @override
  bool get selfPositionMayBeOld => stale;
  @override
  void addSelfPositionViewer() => viewers++;
  @override
  void removeSelfPositionViewer() => viewers--;
}

void main() {
  // The warning vibrates through the platform channel.
  TestWidgetsFlutterBinding.ensureInitialized();
  late TrexStore store;
  late _Radio radio;
  late AppSettingsService settings;
  late DateTime now;
  late List<String> alerts;
  late TrexFollowService follow;
  late String id;

  setUp(() async {
    AppDatabase.useInMemoryForTesting();
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    store = TrexStore();
    await store.load();
    final line = TrexLine([
      [east(0), east(2000)],
    ]);
    id = (await store.addDrafts([
      TrexDraft(
        name: 'Ridge road',
        line: line,
        sourceText: '',
        waypoints: [
          for (final (m, name) in [(500.0, 'Gate'), (1500.0, 'Camp')])
            TrexDraftWaypoint(
              position: east(m),
              alongM: m,
              offM: 0,
              name: name,
            ),
        ],
      ),
    ], source: TrexSource.gpx)).added.single.id;
    radio = _Radio();
    settings = AppSettingsService();
    now = DateTime(2026, 12, 4, 14);
    alerts = [];
    follow = TrexFollowService(
      store: store,
      connector: radio,
      settings: settings,
      alert:
          ({
            required name,
            required distance,
            required direction,
            required back,
          }) => alerts.add(
            back ? 'back on $name' : 'off $name by $distance, $direction',
          ),
      clock: () => now,
    )..start();
  });

  tearDown(() {
    follow.dispose();
    PrefsManager.reset();
  });

  test('progress and the next waypoint while following', () async {
    await store.follow(id);
    expect(radio.viewers, 1);
    expect(follow.progress, isNull);
    await radio.moveTo(east(700, 10));
    expect(follow.progress!.alongM, closeTo(700, 1));
    expect(follow.progress!.leftM, closeTo(1300, 1));
    expect(follow.next!.waypoint.name, 'Camp');
    expect(follow.next!.inM, closeTo(800, 1));
  });

  test('reversed: from the end, the waypoints the other way', () async {
    await store.follow(id, reversed: true);
    await radio.moveTo(east(1700));
    expect(follow.progress!.alongM, closeTo(300, 1));
    expect(follow.next!.waypoint.name, 'Camp');
    expect(follow.next!.inM, closeTo(200, 1));
  });

  test('warned after 30 s off it, and when back on', () async {
    await store.follow(id);
    await radio.moveTo(east(800, 5));
    await radio.moveTo(east(800, 250));
    now = now.add(const Duration(seconds: 20));
    await radio.moveTo(east(820, 260));
    expect(alerts, isEmpty);
    now = now.add(const Duration(seconds: 15));
    await radio.moveTo(east(840, 240));
    expect(alerts, ['off Ridge road by 240 m, S']);
    expect(follow.warnedOff, isTrue);
    await radio.moveTo(east(860, 10));
    expect(alerts.last, 'back on Ridge road');
  });

  test('never on it yet, no warning: on the way to its start', () async {
    await store.follow(id);
    await radio.moveTo(east(-85000, 250));
    now = now.add(const Duration(minutes: 1));
    await radio.moveTo(east(-84000, 250));
    expect(follow.progress!.offM, greaterThan(80000));
    expect(alerts, isEmpty);
    expect(follow.warnedOff, isFalse);
  });

  test(
    'stopped off it, the warning still comes when the 30 s are up',
    () async {
      await store.follow(id);
      await radio.moveTo(east(800, 5));
      fakeAsync((async) {
        // Off it, and no new position after that.
        radio.at = east(800, 250);
        radio.notifyListeners();
        async.elapse(const Duration(seconds: 1));
        expect(alerts, isEmpty);
        now = now.add(const Duration(seconds: 31));
        async.elapse(const Duration(seconds: 30));
        expect(alerts, ['off Ridge road by 250 m, S']);
      });
    },
  );

  test('no warning with the switch off', () async {
    await settings.setTrexOffWarning(false);
    await store.follow(id);
    await radio.moveTo(east(800, 5));
    await radio.moveTo(east(800, 250));
    now = now.add(const Duration(minutes: 1));
    await radio.moveTo(east(810, 250));
    expect(alerts, isEmpty);
  });

  test('stopping following stops asking for the position', () async {
    await store.follow(id);
    await radio.moveTo(east(700));
    await store.follow(null);
    expect(radio.viewers, 0);
    expect(follow.progress, isNull);
  });

  test('a position that may be old shows progress but never warns', () async {
    await store.follow(id);
    await radio.moveTo(east(800, 5));
    radio.stale = true;
    await radio.moveTo(east(800, 250));
    now = now.add(const Duration(minutes: 1));
    await radio.moveTo(east(810, 260));
    expect(follow.live, isFalse);
    expect(follow.progress!.offM, greaterThan(200));
    expect(alerts, isEmpty);
  });
}
