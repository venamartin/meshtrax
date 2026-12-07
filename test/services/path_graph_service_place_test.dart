import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/path_graph/place_cell.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:path_graph/path_graph.dart' show DiscoverResponse;
import 'package:shared_preferences/shared_preferences.dart';

// The graph learns where the radio is only as a cell, and only from a
// live fix of the radio's own GPS (owner, 2026-10-25: no precise location
// is stored; the phone's GPS is never asked).
class _Connector extends MeshCoreConnector {
  bool connected = true, gps = true, gpsIsOn = true, live = true;
  int? ver = 8;

  @override
  String get selfPublicKeyHex => 'ab' * 32;
  @override
  int get pathHashByteWidth => 2;
  @override
  bool get isConnected => connected;
  @override
  bool get hasGps => gps;
  @override
  bool get gpsOn => gpsIsOn;
  @override
  int? get firmwareVerCode => ver;
  @override
  bool get selfPositionIsLive => live;

  void fix(double lat, double lon, {DateTime? at}) => selfGps.value =
      (latitude: lat, longitude: lon, altitude: 0, at: at ?? DateTime.now());

  /// Two readings, a minute apart, at one position: what a move takes.
  void moveTo(double lat, double lon) {
    final now = DateTime.now();
    fix(lat, lon, at: now);
    fix(lat, lon, at: now.add(const Duration(minutes: 1)));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  const lat = 36.9712, lon = -121.7334;

  test('a live fix becomes a cell; losing it clears the cell', () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    expect(graph.currentCell, isNull);

    c.fix(lat, lon);
    final cell = PlaceCell.of(lat, lon);
    expect(graph.currentCell, cell.key);
    expect(graph.nearCells, {cell.key, ...cell.near});

    c.moveTo(lat + 0.05, lon); // a few kilometres: another cell
    expect(graph.currentCell, PlaceCell.of(lat + 0.05, lon).key);

    c.selfGps.value = null;
    expect(graph.currentCell, isNull);
    await service.stop();
  });

  test('every gate must hold: GPS present and on, firmware, a live reading',
      () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;

    for (final gate in [
      () => c.gps = false,
      () => c.gpsIsOn = false,
      () => c.ver = 5,
      () => c.live = false,
      () => c.connected = false,
    ]) {
      c.gps = true;
      c.gpsIsOn = true;
      c.ver = 8;
      c.live = true;
      c.connected = true;
      gate();
      c.selfGps.value = null;
      c.fix(lat, lon);
      expect(graph.currentCell, isNull);
    }
    await service.stop();
  });
  // Field, 2026-11-29: a radio on a desk, its GPS indoors, "moved to
  // another area" 20 times in an afternoon, eight of them a minute apart.
  // Each move far enough wiped the way to every contact: their DMs were
  // answered by flood for hours.
  test('one reading far away is not a move: the next must agree with it',
      () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    final home = PlaceCell.of(lat, lon).key;
    final t = DateTime(2026, 11, 29, 15);
    Duration m(int n) => Duration(minutes: n);

    c.fix(lat, lon, at: t);
    graph.reportSendResult(Uint8List.fromList([0xA2, 0x77]), true);
    expect(graph.startsRoutesNow('A277'), isTrue);

    // A GPS that wanders: far one way, back, far another way, back.
    c.fix(lat + 0.05, lon, at: t.add(m(1)));
    expect(graph.currentCell, home);
    c.fix(lat, lon, at: t.add(m(2)));
    c.fix(lat - 0.07, lon + 0.03, at: t.add(m(3)));
    c.fix(lat + 0.05, lon, at: t.add(m(4)));
    expect(graph.currentCell, home, reason: 'no two readings agreed');
    expect(graph.startsRoutesNow('A277'), isTrue,
        reason: 'what was proven here still holds');

    // A move: two readings a minute apart in one place.
    c.fix(lat + 0.05, lon, at: t.add(m(5)));
    expect(graph.currentCell, PlaceCell.of(lat + 0.05, lon).key);
    expect(graph.startsRoutesNow('A277'), isTrue,
        reason: 'a position alone stops no route (owner, 2026-11-30)');
    await service.stop();
  });

  test('the same reading told twice is one reading', () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    final home = PlaceCell.of(lat, lon).key;
    final t = DateTime(2026, 11, 29, 15);
    c.fix(lat, lon, at: t);
    c.fix(lat + 0.05, lon, at: t.add(const Duration(minutes: 1)));
    c.fix(lat + 0.05, lon,
        at: t.add(const Duration(minutes: 1, seconds: 2)));
    expect(graph.currentCell, home);
    await service.stop();
  });

  test('the cell beside the one the radio is in needs no second reading',
      () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    c.fix(lat, lon);
    c.fix(lat + 0.0045, lon); // about 500 m north
    expect(graph.currentCell, PlaceCell.of(lat + 0.0045, lon).key);
    await service.stop();
  });

  test('driving: each reading agrees with the one before it', () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    final t = DateTime(2026, 11, 29, 15);
    c.fix(lat, lon, at: t);
    // About 700 m a minute, north: a far reading, then each next one in
    // the cell beside it.
    c.fix(lat + 0.0100, lon, at: t.add(const Duration(minutes: 1)));
    c.fix(lat + 0.0163, lon, at: t.add(const Duration(minutes: 2)));
    expect(graph.currentCell, PlaceCell.of(lat + 0.0163, lon).key);
    c.fix(lat + 0.0226, lon, at: t.add(const Duration(minutes: 3)));
    expect(graph.currentCell, PlaceCell.of(lat + 0.0226, lon).key);
    await service.stop();
  });

  test('on a fast road no two readings are side by side: the third in a row '
      'far away is a move', () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    final home = PlaceCell.of(lat, lon).key;
    final t = DateTime(2026, 11, 29, 15);
    c.fix(lat, lon, at: t);
    // About 1.7 km a minute, north.
    c.fix(lat + 0.015, lon, at: t.add(const Duration(minutes: 1)));
    c.fix(lat + 0.030, lon, at: t.add(const Duration(minutes: 2)));
    expect(graph.currentCell, home);
    c.fix(lat + 0.045, lon, at: t.add(const Duration(minutes: 3)));
    expect(graph.currentCell, PlaceCell.of(lat + 0.045, lon).key);
    await service.stop();
  });

  // Owner, 2026-12-01: every MeshTrax DM and ACK carries "what repeaters
  // the sender hears best", and "We keep track of the repeaters that hear
  // us, we don't want anyone telling us that."
  test('the list told to a contact: the repeaters I hear, the best first, '
      'three at most, none Pathfinder rates useless, none only hearing me',
      () async {
    final c = _Connector();
    final service = PathGraphService();
    final now = DateTime(2026, 12, 1, 9);
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    final graph = service.graph!;
    // A277 hears me; I have not heard it.
    graph.reportSendResult(Uint8List.fromList([0xA2, 0x77]), true);
    expect(c.meshTraxBest!(2), isEmpty);

    graph.observeRepeaterHeard('F5EE', rxSnr: 2);
    graph.observeRepeaterHeard('BEEF', rxSnr: 9.4);
    graph.observeRepeaterHeard('C0DE', rxSnr: -5);
    graph.observeRepeaterHeard('D00D', rxSnr: -19);
    graph.observeRepeaterHeard('ABBA', rxSnr: -12);
    expect(c.meshTraxBest!(2), [
      0xBE, 0xEF, 128 + 9, //
      0xF5, 0xEE, 128 + 2,
      0xC0, 0xDE, 128 - 5,
    ]);
    expect(c.meshTraxBest!(1), isEmpty,
        reason: 'codes of another width than the graph name nothing');
    await service.stop();
    expect(c.meshTraxBest, isNull, reason: 'Pathfinder off: no list');
  });

  // Simulator, 2026-12-07: a phone's repeater had answered its Discover 38 s
  // before, heard at +1.0 dB, and the phone still had none to name: its
  // MeshTrax DM went as a standard DM.
  test('the list told to a contact has a repeater that answered my '
      'Discover, at the level its answer came in', () async {
    final c = _Connector();
    final service = PathGraphService();
    final now = DateTime(2026, 12, 7, 9);
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    service.graph!.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'E8C5', uplinkSnr: -0.5, rxSnr: 1)],
        failureEpisode: false);
    expect(c.meshTraxBest!(2), [0xE8, 0xC5, 128 + 1]);
    await service.stop();
  });
}
