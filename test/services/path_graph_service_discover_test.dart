import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:path_graph/path_graph.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The automatic Discover: one, after a failed step, when Pathfinder has a
// doubt about my side of the air, and only through every gate.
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

  /// A radio no repeater has proved it hears: Pathfinder's doubt.
  Future<(PathGraphService, _Connector)> doubtful() async {
    final c = _Connector();
    final service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
    await service.start(c, database: NativeDatabase.memory());
    return (service, c);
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

  test('one Discover after a failed step, and not again for ten minutes',
      () async {
    final (service, c) = await doubtful();
    await failedStep(c);
    expect(c.discovers, 1);
    expect(c.lastAutomatic, isTrue);
    expect(service.lastAutoDiscoverAt, isNotNull);

    await failedStep(c);
    expect(c.discovers, 1, reason: 'the ten-minute cap');
    await service.stop();
  });

  test('a failed flood attempt asks too, while the ladder is still running',
      () async {
    final (service, c) = await doubtful();
    c.onFloodAttemptEnded!(_bob, delivered: false);
    await settle();
    expect(c.discovers, 1);
    await service.stop();
  });

  // Owner, 2026-11-24: "a discover is super valuable data on what repeaters
  // can hear you. I thought we included a discover in the plan
  // automatically." Before, it went out only after a send had failed.
  group('before the first try of a DM', () {
    test('where no repeater has proved it hears the radio: one Discover '
        'first, and the try waits for its answers', () async {
      final (service, c) = await doubtful();
      final wait = c.beforeFirstDmAttempt!(_bob);
      expect(wait, isNotNull);
      await settle();
      expect(c.discovers, 1);
      expect(c.lastAutomatic, isTrue);

      expect(c.beforeFirstDmAttempt!(_bob), isNull,
          reason: 'the ten-minute cap: the next DM goes at once');
      await service.stop();
    });

    test('where a repeater is on record, the DM goes at once', () async {
      final (service, c) = await proven();
      expect(c.beforeFirstDmAttempt!(_bob), isNull);
      expect(c.discovers, 0);
      await service.stop();
    });

    test('a gate that holds an automatic Discover: the DM goes at once',
        () async {
      final (service, c) = await doubtful();
      c.foreignAt = DateTime.now().subtract(const Duration(seconds: 30));
      expect(c.beforeFirstDmAttempt!(_bob), isNull);
      expect(c.discovers, 0);
      await service.stop();
    });

    // Rule audit, 2026-12-12: a repeater in doubt for its silence hid
    // that no other had proved it hears this radio, and the first try went
    // with no Discover and nothing said.
    test('a repeater silent twice, and none other proved: the next DM still '
        'asks first', () async {
      final (service, c) = await proven();
      c.foreignAt = DateTime.now().subtract(const Duration(seconds: 30));
      // One silence moves no start (owner, 2026-12-12: "It happens a
      // lot"); two in a row leave none that may start.
      c.onSendAttemptResult!(_bob, _viaA277, false, null, 0);
      c.onSendAttemptResult!(_bob, _viaA277, false, null, 0);
      await settle();
      expect(c.discovers, 0, reason: "another phone's Discover held it");
      c.foreignAt = DateTime.now().subtract(const Duration(minutes: 3));
      expect(c.beforeFirstDmAttempt!(_bob), isNotNull);
      await settle();
      expect(c.discovers, 1);
      await service.stop();
    });

    test('one waiting to go for another reason goes now, and the try waits '
        'for its answers', () async {
      final (service, c) = await doubtful();
      c.onFloodAttemptEnded!(_bob, delivered: false);
      expect(c.beforeFirstDmAttempt!(_bob), isNotNull);
      await settle();
      expect(c.discovers, 1);
      await service.stop();
    });

    test('a contact whose route the user picked: the DM goes at once',
        () async {
      final (service, c) = await doubtful();
      final pinned = _bob.copyWith(
          pathOverride: 1, pathOverrideBytes: Uint8List.fromList([0xA2, 0x77]));
      expect(c.beforeFirstDmAttempt!(pinned), isNull);
      expect(c.discovers, 0);
      await service.stop();
    });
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

  test('the only proven repeater was not heard passing a DM on: one Discover',
      () async {
    final (service, c) = await proven();
    c.onSendAttemptResult!(_bob, _viaA277, false, null, 0);
    await settle();
    expect(c.discovers, 1);
    await service.stop();
  });

  // Third review, 2026-12-12: a silent try goes again at once when another
  // start proved itself moments ago, and a Discover's answers would cross
  // its pass-on and ACK. A DM that waits still asks (the simulator, the
  // same day: one held so waited 30 s asking nothing).
  group('a silent repeater while another proved itself moments ago', () {
    Future<(PathGraphService, _Connector)> silentBeside() async {
      final (service, c) = await doubtful();
      service.graph!.reportSendResult(
          Uint8List.fromList(const [0xAA, 0x77, 0xBE, 0xEF]), true,
          contactPubkey: _bob.publicKeyHex);
      c.onSendAttemptResult!(_bob, _viaA277, false, null, 0);
      return (service, c);
    }

    test('the DM goes again at once from the other: no Discover', () async {
      final (service, c) = await silentBeside();
      c.onDmWentAgainAtOnce!(_bob);
      await settle();
      expect(c.discovers, 0);
      await service.stop();
    });

    // Review, 2026-12-12: going again at once cancelled whatever Discover
    // waited, though only the silence's is answered by the other's proof.
    test("another reason's Discover still goes", () async {
      final (service, c) = await doubtful();
      c.onFloodAttemptEnded!(_bob, delivered: false);
      c.onDmWentAgainAtOnce!(_bob);
      await settle();
      expect(c.discovers, 1);
      await service.stop();
    });

    test('the DM waits: one Discover', () async {
      final (service, c) = await silentBeside();
      await settle();
      expect(c.discovers, 1);
      await service.stop();
    });
  });

  test('every gate holds it', () async {
    for (final gate in <void Function(_Connector, PathGraphService)>[
      (c, _) => c.discovering = true,
      (c, _) => c.dmInFlight = false,
      (c, _) => c.channelQueued = true,
      (c, _) => c.foreignAt = DateTime.now().subtract(const Duration(seconds: 30)),
      (_, s) => s.didChangeAppLifecycleState(AppLifecycleState.paused),
    ]) {
      final (service, c) = await doubtful();
      gate(c, service);
      await failedStep(c);
      expect(c.discovers, 0);
      await service.stop();
    }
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
        [const DiscoverResponse(repeaterHash: 'F5EE', uplinkSnr: 8)],
        failureEpisode: false);
    expect(service.roomNeedsRelearnAfterMove(room), isFalse);
    // Eleven minutes after A277 was last heard, only F5EE hears me.
    now = now.add(const Duration(minutes: 6));
    graph.observeDiscoverResults(
        [const DiscoverResponse(repeaterHash: 'F5EE', uplinkSnr: 8)],
        failureEpisode: false);
    expect(service.roomNeedsRelearnAfterMove(room), isTrue);
    expect(c.graphRoomNeedsRelearn!(room), isTrue);
    await service.stop();
  });

  test('a foreign Discover older than two minutes no longer holds it',
      () async {
    final (service, c) = await doubtful();
    c.foreignAt = DateTime.now().subtract(const Duration(seconds: 130));
    await failedStep(c);
    expect(c.discovers, 1);
    await service.stop();
  });
}
