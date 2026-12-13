import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:path_graph/path_graph.dart' show Candidate;
import 'package:shared_preferences/shared_preferences.dart';

// Second review, 2026-12-12: Pathfinder held one failure per route, so of
// two tries on one route told failed and both delivered after all, the
// second found nothing to take back, and its delivery was lost.

class _Connector extends MeshCoreConnector {
  @override
  String get selfPublicKeyHex => 'ab' * 32;
  @override
  int get pathHashByteWidth => 2;
  @override
  bool get isConnected => true;
  @override
  bool get hasDmSendsInFlight => true;

  @override
  Future<void> requestSelfPosition() async {}

  @override
  Future<void> sendRepeaterDiscovery({bool automatic = false}) async {}
}

final _ann = Contact(
  publicKey: Uint8List.fromList([0xA0, 0xA0, ...List.filled(30, 0x22)]),
  name: 'Ann',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 12),
);

const _route = PathSelection(
  pathBytes: [0xAA, 0x77, 0xA2, 0x77],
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

  Future<(PathGraphService, _Connector)> started() async {
    final c = _Connector();
    final service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
    await service.start(c, database: NativeDatabase.memory());
    addTearDown(service.stop);
    return (service, c);
  }

  test('two tries on one route told failed: each delivery after all takes '
      'one failure back', () async {
    final (service, c) = await started();
    c.onSendAttemptResult!(_ann, _route, false, null, 1);
    c.onSendAttemptResult!(_ann, _route, false, null, 1);
    expect(service.graphFailed, 2);
    // Her ACK of the second try lists the first; then that ACK itself,
    // late for the second try's timeout.
    c.onMeshTraxTryArrived!(_ann, _route);
    c.onSendArrivedAfterAll!(_ann, _route, 1);
    expect(service.graphFailed, 0);
    expect(service.graphDelivered, 2);
  });

  test(
    'a late ACK with no failure held against its route is a delivery',
    () async {
      final (service, c) = await started();
      c.onSendAttemptResult!(_ann, _route, false, null, 1);
      // A delivery on the route since clears what was held.
      c.onSendAttemptResult!(_ann, _route, true, 900, 2);
      c.onSendArrivedAfterAll!(_ann, _route, 1);
      expect(service.graphFailed, 1);
      expect(service.graphDelivered, 2);
    },
  );

  // Rule audit, 2026-12-12: their phone opens a packet of mine from any hop
  // it hears, my radio's own too, and a delivery so proved that the first
  // repeater, never heard passing it on, hears this radio.
  group('a first repeater listened for and never heard passing it on', () {
    test('a delivery proves nothing of it', () async {
      final (service, c) = await started();
      c.onSendAttemptResult!(_ann, _route, true, 900, 0);
      expect(service.graph!.startsRoutesNow('AA77'), isFalse);
      expect(service.graphDelivered, 0);
    });

    // Owner, 2026-12-12: a repeater that hears this radio often passes a
    // send on unheard ("It happens a lot"): a late ACK takes the silence
    // back. It proves nothing: they may have heard this radio directly.
    test('acked after all: its silence is taken back, and nothing is proved',
        () async {
      final c = _Connector();
      final service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
      var now = DateTime(2026, 12, 12, 9);
      await service.start(c,
          database: NativeDatabase.memory(), now: () => now);
      addTearDown(service.stop);
      final graph = service.graph!;
      graph.observeOwnEcho(Uint8List.fromList(const [0xAA, 0x77]), 2);
      Candidate aa77() =>
          graph.egressCandidates().firstWhere((x) => x.repeaterHash == 'AA77');
      final provenAt = aa77().provenAt;
      now = now.add(const Duration(seconds: 30));
      c.onSendAttemptResult!(_ann, _route, false, null, 0);
      expect(aa77().failedSinceProof, 1);
      now = now.add(const Duration(seconds: 5));
      c.onSendArrivedAfterAll!(_ann, _route, 0);
      expect(aa77().failedSinceProof, 0);
      expect(aa77().provenAt, provenAt, reason: 'nothing proved');
      expect(service.graphFailed, 0);
      expect(service.graphDelivered, 1);
    });

    // Review, 2026-12-12: a late ACK took a failure back with the hops its
    // caller gave, not those the failure was told with.
    test('a late ACK takes a failure back as it was told', () async {
      final (service, c) = await started();
      c.onSendAttemptResult!(_ann, _route, false, null, 0);
      c.onSendArrivedAfterAll!(_ann, _route, 1);
      expect(service.graph!.startsRoutesNow('AA77'), isFalse,
          reason: 'told with no hop heard: its silence stands');
    });

    test('an ACK of mine that reached them proves nothing of it', () async {
      final (service, c) = await started();
      c.onMeshTraxAckArrived!(_ann, _route,
          number: 7, tryNumber: 0, passedOn: false);
      expect(service.graph!.startsRoutesNow('AA77'), isFalse);
    });

  });

  test('an ACK of mine that could not be listened for proves its first '
      'repeater when it reaches them', () async {
    final (service, c) = await started();
    c.onMeshTraxAckArrived!(_ann, _route,
        number: 7, tryNumber: 0, passedOn: null);
    expect(service.graph!.startsRoutesNow('AA77'), isTrue);
  });

  // Final review, 2026-12-12: a take-back proved the first repeater anew at
  // the moment the news came, which wiped a later silence on it.
  group('a take-back proves nothing anew of a repeater heard passing it on',
      () {
    late DateTime now;
    late PathGraphService service;
    late _Connector c;
    Candidate aa77() => service.graph!
        .egressCandidates()
        .firstWhere((x) => x.repeaterHash == 'AA77');
    late int? provenAt;

    setUp(() async {
      c = _Connector();
      service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
      now = DateTime(2026, 12, 12, 9);
      await service.start(c,
          database: NativeDatabase.memory(), now: () => now);
      addTearDown(service.stop);
      service.graph!.observeOwnEcho(Uint8List.fromList(const [0xAA, 0x77]), 2);
      provenAt = aa77().provenAt;
      now = now.add(const Duration(seconds: 20));
    });

    test("a send's late ACK", () {
      c.onSendAttemptResult!(_ann, _route, false, null, 1);
      now = now.add(const Duration(seconds: 20));
      c.onSendAttemptResult!(_ann, _route, false, null, 0);
      expect(aa77().failedSinceProof, 1);
      now = now.add(const Duration(seconds: 5));
      c.onSendArrivedAfterAll!(_ann, _route, 1);
      expect(aa77().failedSinceProof, 1, reason: 'the later silence stands');
      expect(aa77().provenAt, provenAt);
    });

    test('an ACK of mine held lost', () {
      c.onMeshTraxAckLost!(_ann, _route, number: 7, tryNumber: 0);
      now = now.add(const Duration(seconds: 5));
      c.onMeshTraxAckArrived!(_ann, _route,
          number: 7, tryNumber: 0, passedOn: true);
      expect(aa77().provenAt, provenAt);
    });
  });

  // Review, 2026-12-12: the ACK of their second try went the first way
  // again, and its arrival took back the loss of the first.
  test("an ACK's arrival takes back only its own loss", () async {
    final (service, c) = await started();
    c.onMeshTraxAckLost!(_ann, _route, number: 7, tryNumber: 0);
    c.onMeshTraxAckArrived!(_ann, _route,
        number: 7, tryNumber: 1, passedOn: null);
    expect(service.failuresHeld(_ann, _route), 1,
        reason: 'the first ACK stays lost');
    c.onMeshTraxAckArrived!(_ann, _route,
        number: 7, tryNumber: 0, passedOn: null);
    expect(service.failuresHeld(_ann, _route), 0);
  });

  // Review, 2026-12-12: sends and ACKs shared one list, and either's
  // arrival took the oldest of both.
  test("a send's late ACK and an ACK's arrival each take back their own",
      () async {
    final (service, c) = await started();
    c.onSendAttemptResult!(_ann, _route, false, null, 1);
    c.onMeshTraxAckLost!(_ann, _route, number: 7, tryNumber: 0);
    c.onMeshTraxAckArrived!(_ann, _route,
        number: 9, tryNumber: 0, passedOn: null);
    expect(service.failuresHeld(_ann, _route), 2,
        reason: 'another ACK: a plain delivery');
    c.onSendArrivedAfterAll!(_ann, _route, 1);
    expect(service.failuresHeld(_ann, _route), 1);
    expect(service.graphFailed, 0);
    c.onMeshTraxAckArrived!(_ann, _route,
        number: 7, tryNumber: 0, passedOn: null);
    expect(service.failuresHeld(_ann, _route), 0);
  });
}
