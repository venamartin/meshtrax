import 'dart:math' as math;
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

import '../path_lab/adapter/frame_adapter_test.dart' show rxFrame;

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

  // Check, 2026-12-12: no test held the service to an area's margin, and
  // the tests read only its north edge. A radio on a desk 10 m inside one
  // edge of its area, its GPS then staying 40 to 115 m past that edge for
  // ten readings a minute apart, has not moved.
  group('staying just past an edge of its area is no move', () {
    const step = 0.0045, metre = 1 / 111320.0;
    final band = (lat / step).floor();
    final lonStep =
        step / math.max(math.cos((band + 0.5) * step * math.pi / 180), 0.2);
    final index = (lon / lonStep).floor();
    final north = (band + 1) * step, south = band * step;
    final east = (index + 1) * lonStep, west = index * lonStep;
    final lonMetre = metre / math.cos(lat * math.pi / 180);

    Future<void> dwell((double, double) Function(double m) at) async {
      final c = _Connector();
      final service = PathGraphService();
      await service.start(c, database: NativeDatabase.memory());
      final graph = service.graph!;
      final t = DateTime(2026, 12, 12, 9);
      final (lat0, lon0) = at(-10);
      c.fix(lat0, lon0, at: t);
      final home = graph.currentCell;
      expect(home, PlaceCell.of(lat, lon).key);
      for (var i = 1; i <= 10; i++) {
        final (la, lo) = at(40.0 + (i % 4) * 25);
        expect(PlaceCell.of(la, lo).key, isNot(home), reason: 'past the edge');
        c.fix(la, lo, at: t.add(Duration(minutes: i)));
        expect(graph.currentCell, home, reason: 'reading $i');
      }
      await service.stop();
    }

    test('north', () => dwell((m) => (north + m * metre, lon)));
    test('south', () => dwell((m) => (south - m * metre, lon)));
    test('east', () => dwell((m) => (lat, east + m * lonMetre)));
    test('west', () => dwell((m) => (lat, west - m * lonMetre)));
  });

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

  test('a reading in the cell beside is a move once the next agrees',
      () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    final home = PlaceCell.of(lat, lon).key;
    final t = DateTime(2026, 12, 12, 9);
    c.fix(lat, lon, at: t);
    c.fix(lat + 0.0045, lon, at: t.add(const Duration(minutes: 1)));
    expect(graph.currentCell, home, reason: 'one reading is no move');
    c.fix(lat + 0.0046, lon, at: t.add(const Duration(minutes: 2)));
    expect(graph.currentCell, PlaceCell.of(lat + 0.0046, lon).key);
    await service.stop();
  });

  test('standing on the line between two cells: never a move', () async {
    // Field, 2026-12-12: a radio on a desk "moved" 55 times in a morning,
    // its GPS wandering across the line between the same two cells.
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    const step = 0.0045, metre = 1 / 111320.0;
    // The line between this cell and the one north of it.
    final line = ((lat / step).floor() + 1) * step;
    final t = DateTime(2026, 12, 12, 9);
    c.fix(line - 10 * metre, lon, at: t);
    final home = graph.currentCell;
    expect(home, isNotNull);
    for (var i = 1; i <= 30; i++) {
      final wander = (i.isOdd ? 1 : -1) * (5 + i % 7 * 8) * metre;
      c.fix(line + wander, lon, at: t.add(Duration(minutes: i)));
      expect(graph.currentCell, home, reason: 'reading $i');
    }
    await service.stop();
  });

  test('driving: each move needs the next reading to agree', () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    const step = 0.0045;
    final t = DateTime(2026, 11, 29, 15);
    c.fix(lat, lon, at: t);
    final home = graph.currentCell;
    // About 500 m a minute, north: each reading in the cell beside the one
    // before it.
    String? after(int i) {
      c.fix(lat + i * step, lon, at: t.add(Duration(minutes: i)));
      return graph.currentCell;
    }

    expect(after(1), home, reason: 'one reading is no move');
    expect(after(2), PlaceCell.of(lat + 2 * step, lon).key);
    expect(after(3), PlaceCell.of(lat + 2 * step, lon).key,
        reason: 'nor is one reading after a move');
    expect(after(4), PlaceCell.of(lat + 4 * step, lon).key);
    await service.stop();
  });

  // Second review, 2026-12-12: after one move, a single reading back across
  // the line moved the radio back, and so on with every reading.
  test('a GPS swinging 200 m either side of the line moves once at most',
      () async {
    final c = _Connector();
    final service = PathGraphService();
    await service.start(c, database: NativeDatabase.memory());
    final graph = service.graph!;
    const step = 0.0045, metre = 1 / 111320.0;
    final line = ((lat / step).floor() + 1) * step;
    final north = line + 200 * metre, south = line - 200 * metre;
    final t = DateTime(2026, 12, 12, 9);
    c.fix(south, lon, at: t);
    c.fix(north, lon, at: t.add(const Duration(minutes: 1)));
    c.fix(north, lon, at: t.add(const Duration(minutes: 2)));
    final moved = graph.currentCell;
    expect(moved, PlaceCell.of(north, lon).key);
    for (var i = 3; i < 23; i++) {
      c.fix(i.isOdd ? south : north, lon, at: t.add(Duration(minutes: i)));
      expect(graph.currentCell, moved, reason: 'reading $i');
    }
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

  // Review, 2026-12-12: AA77, heard at +12 dB and proved 26 hours before,
  // was left off the list once its proof had faded, and A277, heard at
  // -6 dB, led it: the other phone's routes to this one ended there.
  test('the list told to a contact keeps a repeater heard now whose proof '
      'has faded', () async {
    final c = _Connector();
    final service = PathGraphService();
    var now = DateTime(2026, 12, 12, 9);
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    final graph = service.graph!;
    graph.observeOwnEcho(Uint8List.fromList([0xAA, 0x77]), 2);
    now = now.add(const Duration(hours: 26));
    graph.observeRepeaterHeard('AA77', rxSnr: 12);
    graph.observeRepeaterHeard('A277', rxSnr: -6);
    expect(c.meshTraxBest!(2), [
      0xAA, 0x77, 128 + 12, //
      0xA2, 0x77, 128 - 6,
    ]);
    await service.stop();
  });

  // dm-rules.md, "What each packet carries": "up to 3 heard in the last 30
  // minutes". A proof since does not make an old hearing new.
  test('the list told to a contact names only repeaters heard in the last '
      '30 minutes, however lately proved', () async {
    final c = _Connector();
    final service = PathGraphService();
    var now = DateTime(2026, 12, 17, 9);
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    final graph = service.graph!;
    graph.observeRepeaterHeard('A277', rxSnr: 12);
    expect(c.meshTraxBest!(2), [0xA2, 0x77, 128 + 12]);
    now = now.add(const Duration(minutes: 40));
    graph.reportSendResult(Uint8List.fromList([0xA2, 0x77]), true);
    expect(c.meshTraxBest!(2), isEmpty);
    await service.stop();
  });

  // Simulator, 2026-12-18 (F1, U14): after Bob stopped hearing C8E6, every
  // ACK of his still named it first, at its last +12 dB, for 11 minutes,
  // and Ann's routes kept ending where he could not hear them.
  test('the list told to a contact leaves off a repeater not heard for 2 '
      'minutes while another was', () async {
    final c = _Connector();
    final service = PathGraphService();
    var now = DateTime(2026, 12, 18, 9);
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    final graph = service.graph!;
    graph.observeRepeaterHeard('C8E6', rxSnr: 12);
    graph.observeRepeaterHeard('E8C5', rxSnr: 10);
    const both = [0xC8, 0xE6, 128 + 12, 0xE8, 0xC5, 128 + 10];
    expect(c.meshTraxBest!(2), both);
    now = now.add(const Duration(seconds: 90));
    graph.observeRepeaterHeard('E8C5', rxSnr: 10);
    expect(c.meshTraxBest!(2), both, reason: 'C8E6 heard 90 s ago');
    now = now.add(const Duration(seconds: 40));
    graph.observeRepeaterHeard('E8C5', rxSnr: 10);
    expect(c.meshTraxBest!(2), [0xE8, 0xC5, 128 + 10]);
    await service.stop();
  });

  test('with no repeater heard in the last 2 minutes, the list keeps those '
      'heard in the last 30', () async {
    final c = _Connector();
    final service = PathGraphService();
    var now = DateTime(2026, 12, 18, 9);
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    final graph = service.graph!;
    graph.observeRepeaterHeard('C8E6', rxSnr: 12);
    graph.observeRepeaterHeard('E8C5', rxSnr: 10);
    now = now.add(const Duration(minutes: 10));
    expect(c.meshTraxBest!(2), [0xC8, 0xE6, 128 + 12, 0xE8, 0xC5, 128 + 10],
        reason: 'quiet air says nothing of where this radio is');
    await service.stop();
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
        [const DiscoverResponse(repeaterHash: 'E8C5', uplinkSnr: -0.5, rxSnr: 1)]);
    expect(c.meshTraxBest!(2), [0xE8, 0xC5, 128 + 1]);
    await service.stop();
  });

  // Simulator, 2026-12-17: the radio heard its repeaters on echoes of its
  // own floods and on others' floods, as the raw feed hands them in, and
  // the list still left them off. Their codes were new to Pathfinder, which
  // takes a code it never had for junk until something vouches for it, and
  // an echo of mine did not.
  group('the list told to a contact, from what the radio heard', () {
    late _Connector c;
    late PathGraphService service;
    setUp(() async {
      c = _Connector();
      service = PathGraphService();
      final now = DateTime(2026, 12, 17, 9);
      await service.start(c, database: NativeDatabase.memory(), now: () => now);
    });
    tearDown(() => service.stop());

    /// The echo of a flooded ACK of mine, passed on first by [code] and
    /// heard at [db].
    void echo(List<int> code, int db) {
      service.adapter!.handleFrame(rxFrame(
          payloadType: 0x03,
          path: code,
          payload: [0x61, 0xB4, 0xA6, 0xB6, 0x04, code[0]],
          snrQuarterDb: db * 4));
      c.onOwnAckEcho!('ack', Uint8List.fromList(code), 2);
    }

    /// Someone else's channel post, passed on to me by [code], heard at
    /// [db].
    void flood(List<int> code, int db) => service.adapter!.handleFrame(
        rxFrame(
            payloadType: 0x05,
            path: code,
            payload: [code[0], ...List.filled(24, db & 0xFF)],
            snrQuarterDb: db * 4));

    // Ann's radio heard A277 at about +12 dB, which passed her DMs on; her
    // DMs went as standard DMs, with no repeater to name.
    test('a repeater heard on others\' floods is named', () {
      echo([0xA2, 0x77], 14);
      flood([0xA2, 0x77], 12);
      expect(c.meshTraxBest!(2), [0xA2, 0x77, 128 + 12]);
    });

    // Bob's radio heard AA77 at +12 dB and A277 at -4 dB; his MeshTrax ACKs
    // named A277 alone.
    test('the one heard loudest is named first', () {
      echo([0xA2, 0x77], -5);
      echo([0xAA, 0x77], 9);
      flood([0xA2, 0x77], -4);
      flood([0xAA, 0x77], 12);
      expect(c.meshTraxBest!(2), [
        0xAA, 0x77, 128 + 12, //
        0xA2, 0x77, 128 - 4,
      ]);
    });
  });
}
