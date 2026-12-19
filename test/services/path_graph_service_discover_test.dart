import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:path_graph/path_graph.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Discover calls (dm-rules.md section 2, "A Discover before a try"): every
// ask a message needs is the tries' own, on one clock. Pathfinder's own
// calls, that no message needs, go only after a ladder that ended
// undelivered with no echo, on the same clock, and only through every gate.
class _Connector extends MeshCoreConnector {
  bool discovering = false, dmInFlight = true, channelQueued = false;
  DateTime? foreignAt;
  int discovers = 0;
  bool? lastAutomatic;

  @override
  String get selfPublicKeyHex => 'ab' * 32;
  @override
  int get pathHashByteWidth => 2;
  @override
  bool get isConnected => true;
  @override
  bool get isDiscovering => discovering;
  @override
  bool get hasDmSendsInFlight => dmInFlight;
  @override
  bool get hasChannelSendsQueued => channelQueued;
  @override
  DateTime? get foreignDiscoverHeardAt => foreignAt;

  @override
  Future<void> requestSelfPosition() async {}

  @override
  Future<void> sendRepeaterDiscovery({bool automatic = false}) async {
    discovers++;
    lastAutomatic = automatic;
  }
}

final _bob = Contact(
  publicKey: Uint8List.fromList([0xB0, 0xB0, ...List.filled(30, 0x11)]),
  name: 'Bob',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 10, 25),
);

const _viaA277 = PathSelection(
  pathBytes: [0xA2, 0x77, 0xBE, 0xEF],
  hopCount: 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  /// A radio no repeater has proved it hears: Pathfinder's doubt. The
  /// tries' retry service is in the connector: every ask is on its clock,
  /// Pathfinder's own too (plan D: "through connector.askWhoHearsMe()").
  /// The service, the tries and Pathfinder are all on [clock].
  Future<(PathGraphService, _Connector)> doubtfulOn(
      DateTime Function() clock) async {
    final c = _Connector()
      ..initialize(retryService: MessageRetryService(clock: clock));
    final service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
    await service.start(c, database: NativeDatabase.memory(), now: clock);
    return (service, c);
  }

  Future<(PathGraphService, _Connector)> doubtful() =>
      doubtfulOn(DateTime.now);

  /// A whole ladder to Bob ended undelivered and no repeater echoed it:
  /// the one reason left for a call of Pathfinder's own.
  Future<void> ladderUnanswered(_Connector c) async {
    c.onSendOutcome!(_bob.publicKeyHex, delivered: false, echoHeard: false);
    await settle();
  }

  /// A radio whose repeater A277 has just delivered a send: no doubt.
  Future<(PathGraphService, _Connector)> proven() async {
    final (service, c) = await doubtful();
    service.graph!.reportSendResult(
        Uint8List.fromList(_viaA277.pathBytes), true,
        contactPubkey: _bob.publicKeyHex);
    return (service, c);
  }

  Future<void> failedStep(_Connector c) async {
    c.onSendAttemptResult!(_bob, _viaA277, false, null, null);
    await settle();
  }

  // Plan, DS-1: the tries ask in the pause after a failed try, on their
  // own clock (dm-rules.md section 2, "A silent try does not count").
  test("DS-1: a failed step makes no call of Pathfinder's own", () async {
    final (service, c) = await doubtful();
    await failedStep(c);
    await failedStep(c);
    expect(c.discovers, 0);
    expect(service.lastAutoDiscoverAt, isNull);
    await service.stop();
  });

  // Plan, DS-2: a flood nobody echoed waits, and asks while it waits
  // (dm-rules.md section 2, "A flood nobody echoed").
  test("DS-2: a failed flood attempt makes no call of Pathfinder's own",
      () async {
    final (service, c) = await doubtful();
    c.onFloodAttemptEnded!(_bob, delivered: false);
    await settle();
    expect(c.discovers, 0);
    await service.stop();
  });

  test("a ladder that ended undelivered with no echo: one call of "
      "Pathfinder's own", () async {
    final (service, c) = await doubtful();
    await ladderUnanswered(c);
    expect(c.discovers, 1);
    expect(c.lastAutomatic, isTrue);
    await ladderUnanswered(c);
    expect(c.discovers, 1, reason: 'once in 10 minutes at most');
    await service.stop();
  });

  test('no doubt, no Discover', () async {
    final (service, c) = await proven();
    // A277 was heard passing the DM on: it hears the radio, and the
    // failure lies further on. Nothing to ask.
    c.onSendAttemptResult!(_bob, _viaA277, false, null, 1);
    await settle();
    expect(c.discovers, 0);
    await service.stop();
  });

  // Plan, DS-5: one failed try moves nothing (owner, 2026-12-12: "It
  // happens a lot"): the message goes again after the 5-second pause, with
  // no Discover.
  test('DS-5: one silent try of the only proven repeater asks no Discover',
      () async {
    final (service, c) = await proven();
    c.onSendAttemptResult!(_bob, _viaA277, false, null, 0);
    await settle();
    expect(c.discovers, 0);
    await service.stop();
  });

  test('every gate holds it', () async {
    for (final gate in <void Function(_Connector, PathGraphService)>[
      (c, _) => c.discovering = true,
      (c, _) => c.channelQueued = true,
      (c, _) => c.foreignAt = DateTime.now().subtract(const Duration(seconds: 30)),
      (_, s) => s.didChangeAppLifecycleState(AppLifecycleState.paused),
    ]) {
      final (service, c) = await doubtful();
      gate(c, service);
      await ladderUnanswered(c);
      expect(c.discovers, 0);
      await service.stop();
    }
    // Plan, DS-6: a message's ask 30 s before, on the one clock.
    var now = DateTime(2026, 12, 16, 9);
    final (service, c) = await doubtfulOn(() => now);
    c.askWhoHearsMe();
    expect(c.discovers, 1);
    now = now.add(const Duration(seconds: 30));
    await ladderUnanswered(c);
    expect(c.discovers, 1, reason: "held by a message's ask 30 s ago");
    await service.stop();
  });

  // Owner, 2026-12-01: no position is asked. The radio has moved when the
  // repeater a room's way back ends at has gone unheard for ten minutes
  // while others are heard.
  test('a room whose way back ends where I was needs a flooded login first',
      () async {
    final c = _Connector();
    final service = PathGraphService();
    var now = DateTime(2026, 12, 1, 9);
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    final graph = service.graph!;
    final room = Contact(
      publicKey: Uint8List.fromList([0x70, 0x70, ...List.filled(30, 0x22)]),
      name: 'Room',
      type: advTypeRoom,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 10, 25),
    );
    // Home: a post reached the room by A277, where its way back ends.
    graph.reportSendResult(Uint8List.fromList([0xA2, 0x77, 0xBE, 0xEF]), true,
        contactPubkey: room.publicKeyHex);
    expect(service.roomNeedsRelearnAfterMove(room), isFalse);
    // Five minutes on another repeater answers too: A277 was heard within
    // the ten minutes, so the radio has not moved.
    now = now.add(const Duration(minutes: 5));
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'F5EE', uplinkSnr: 8)]);
    expect(service.roomNeedsRelearnAfterMove(room), isFalse);
    // Eleven minutes after A277 was last heard, only F5EE hears me.
    now = now.add(const Duration(minutes: 6));
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'F5EE', uplinkSnr: 8)]);
    expect(service.roomNeedsRelearnAfterMove(room), isTrue);
    expect(c.graphRoomNeedsRelearn!(room), isTrue);
    await service.stop();
  });

  // dm-rules.md, section 2, "A Discover before a try": the call after a
  // ladder that ended undelivered with no echo needs no message waiting.
  test('nothing waiting to be sent does not hold it', () async {
    final (service, c) = await doubtful();
    c.dmInFlight = false;
    await ladderUnanswered(c);
    expect(c.discovers, 1);
    await service.stop();
  });

  test('a foreign Discover older than two minutes no longer holds it',
      () async {
    final (service, c) = await doubtful();
    c.foreignAt = DateTime.now().subtract(const Duration(seconds: 130));
    await ladderUnanswered(c);
    expect(c.discovers, 1);
    await service.stop();
  });

  // Plan, DS-6 (dm-rules.md section 2, "A Discover before a try"): a call
  // of Pathfinder's own is on the same clock as every ask a message needs,
  // once a minute at most.
  test("DS-6: one clock: a call of Pathfinder's own 30 s after a message's "
      'ask is held, and goes after a minute', () async {
    var now = DateTime(2026, 12, 16, 9);
    final (service, c) = await doubtfulOn(() => now);
    expect(c.askWhoHearsMe(), isTrue);
    expect(c.discovers, 1);
    now = now.add(const Duration(seconds: 30));
    await ladderUnanswered(c);
    expect(c.discovers, 1, reason: "the message's ask was 30 s ago");
    now = now.add(const Duration(seconds: 31));
    await ladderUnanswered(c);
    expect(c.discovers, 2);
    await service.stop();
  });

  // Plan, DS-7: one waiting to go for another reason goes as the message's
  // ask, never as a second call.
  test("DS-7: a call of Pathfinder's own waiting to go is dropped when a "
      "message's ask goes: one call, not two", () async {
    var now = DateTime(2026, 12, 16, 9);
    final (service, c) = await doubtfulOn(() => now);
    c.onSendOutcome!(_bob.publicKeyHex, delivered: false, echoHeard: false);
    expect(c.askWhoHearsMe(), isTrue);
    await settle();
    expect(c.discovers, 1);
    await service.stop();
  });
}
