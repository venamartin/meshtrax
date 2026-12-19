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
import 'package:path_graph/path_graph.dart'
    show Candidate, ObservationOrigin;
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

  // dm-rules.md, section 2: "A delivery takes back only the try it names,
  // by its number ... Pathfinder holds each failure by itself, so two
  // tries on one route told failed are each taken back".
  test('two tries on one route told failed: each delivery after all takes '
      'one failure back', () async {
    final (service, c) = await started();
    c.onSendAttemptResult!(_ann, _route, false, null, 1,
        number: 7, tryNumber: 0);
    c.onSendAttemptResult!(_ann, _route, false, null, 1,
        number: 7, tryNumber: 1);
    expect(service.graphFailed, 2);
    // Her ACK of the second try lists the first; then that ACK itself,
    // late for the second try's timeout.
    c.onMeshTraxTryArrived!(_ann, _route, number: 7, tryNumber: 0);
    c.onSendArrivedAfterAll!(_ann, _route, 1, number: 7, tryNumber: 1);
    expect(service.graphFailed, 0);
    expect(service.graphDelivered, 2);
  });

  // dm-rules.md, section 2: "Its ACK after that takes back what was held
  // against it: it was late, not lost." A delivery of another try on the
  // route lets go of nothing held.
  test(
    'a late ACK takes back its failure, though another try on the route '
    'was delivered since',
    () async {
      final (service, c) = await started();
      c.onSendAttemptResult!(_ann, _route, false, null, 1);
      c.onSendAttemptResult!(_ann, _route, true, 900, 2);
      c.onSendArrivedAfterAll!(_ann, _route, 1);
      expect(service.graphFailed, 0);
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

  // The rules of 2026-12-15 and 12-16 (dm-rules.md section 2, "A timed-out
  // try is told at once"), on the real mesh's A277 and AA77: A277 hears
  // this radio, and the link A277→AA77 carries.
  group('a try held as failed', () {
    late DateTime now;
    late PathGraphService service;
    late _Connector c;
    const viaA277 = PathSelection(
      pathBytes: [0xA2, 0x77, 0xAA, 0x77],
      hopCount: 2,
      hashSize: 2,
      useFlood: false,
      source: RouteSource.graph,
    );
    Candidate a277() => service.graph!
        .egressCandidates()
        .firstWhere((x) => x.repeaterHash == 'A277');
    double linkFailures() => service.graph!
        .snapshot()
        .edges[('A277', 'AA77')]!
        .failuresAt(now.millisecondsSinceEpoch,
            service.graph!.config.failureHalfLifeHours);

    // The hooks name the try by its DM's number and the try's own number
    // (owner, 2026-12-16).
    void told(int tryNumber, int? hopsHeard) =>
        c.onSendAttemptResult!(_ann, viaA277, false, null, hopsHeard,
            number: 7, tryNumber: tryNumber);
    void arrived(int tryNumber) => c.onMeshTraxTryArrived!(_ann, viaA277,
        number: 7, tryNumber: tryNumber);
    void ackedLate(int tryNumber, int? hopsHeard) =>
        c.onSendArrivedAfterAll!(_ann, viaA277, hopsHeard,
            number: 7, tryNumber: tryNumber);

    setUp(() async {
      c = _Connector();
      service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
      now = DateTime(2026, 12, 14, 7, 24);
      await service.start(c, database: NativeDatabase.memory(), now: () => now);
      addTearDown(service.stop);
      final graph = service.graph!;
      graph.updateConfig(graph.config.copyWith(newCodeConfirmMinutes: 0));
      for (var i = 0; i < 20; i++) {
        graph.observePath(Uint8List.fromList(viaA277.pathBytes), 2,
            const ObservationOrigin.anonymous(),
            messageId: 'carried-$i', lastHopHeard: false);
      }
      graph.observeOwnEcho(Uint8List.fromList(const [0xA2, 0x77]), 2);
      now = now.add(const Duration(seconds: 20));
    });

    // Plan, take-back: a try heard passed on, whose ACK did not come, is
    // held so a late ACK can pair with it, and charges nothing: whether it
    // arrived is not known.
    test('a timed-out try heard passed on is held, and charges no link',
        () {
      c.onSendAttemptResult!(_ann, viaA277, false, null, 1);
      expect(service.failuresHeld(_ann, viaA277), 1);
      expect(service.graphFailed, 1);
      expect(linkFailures(), 0, reason: 'not known: nothing is charged');
    });

    // Owner, 2026-12-16: a delivery takes back only the try it names, by
    // its number. Field, 2026-12-14: an ACK that named try 8 took back the
    // silence of try 0, which never reached them.
    test('an ACK that names try 2 as arrived, after tries 0, 1 and 2 on one '
        'route failed, takes back try 2 only: the silences of tries 0 and 1 '
        'stand', () {
      told(0, 0);
      now = now.add(const Duration(seconds: 15));
      told(1, 0);
      now = now.add(const Duration(seconds: 15));
      told(2, 1);
      expect(a277().failedSinceProof, 2);
      expect(service.failuresHeld(_ann, viaA277), 3);
      now = now.add(const Duration(seconds: 15));
      // The ACK of try 3 lists try 2 among the tries that arrived.
      arrived(2);
      expect(a277().failedSinceProof, 2,
          reason: 'try 0 never reached them: its silence is not taken back');
      expect(service.failuresHeld(_ann, viaA277), 2);
    });

    // Owner, 2026-12-16: "never takes back the oldest failure in its
    // place". News that names no try, with two held, cannot say which.
    test('news naming no try, with tries 0 and 1 held on the route, takes '
        'back nothing', () {
      told(0, 0);
      now = now.add(const Duration(seconds: 15));
      told(1, 1);
      expect(a277().failedSinceProof, 1);
      now = now.add(const Duration(seconds: 15));
      c.onMeshTraxTryArrived!(_ann, viaA277);
      c.onSendArrivedAfterAll!(_ann, viaA277, 0);
      expect(a277().failedSinceProof, 1, reason: 'the silence of try 0 stands');
      expect(service.failuresHeld(_ann, viaA277), 2);
    });

    test('their DM naming tries 1 and 2 takes back those two only: the '
        'silence of try 0 stands', () {
      told(0, 0);
      now = now.add(const Duration(seconds: 15));
      told(1, 1);
      now = now.add(const Duration(seconds: 15));
      told(2, 1);
      expect(a277().failedSinceProof, 1);
      now = now.add(const Duration(minutes: 1));
      // Their next DM names try 2, the newest, and try 1 before it.
      arrived(1);
      ackedLate(2, 1);
      expect(a277().failedSinceProof, 1,
          reason: 'try 0 is not named: its silence stands');
      expect(service.failuresHeld(_ann, viaA277), 1);
    });
  });
}
