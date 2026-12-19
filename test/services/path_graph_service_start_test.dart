import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:path_graph/path_graph.dart';
import 'package:shared_preferences/shared_preferences.dart';

// What the connector tells Pathfinder of the start and its record, and of
// their end (dm-rules.md section 1, "Where a route may start" and "Where a
// route may end"; section 2, "A try with no ACK"). The repeaters and links
// are the real mesh's: A277 hears this radio, A277→AA77, A277→F5EE and
// F5EE→AA77 carry, and BEEF and AA77 hear the contacts.

class _Connector extends MeshCoreConnector {
  int discovers = 0;

  @override
  String get selfPublicKeyHex => 'e0' * 32;
  @override
  int get pathHashByteWidth => 2;
  @override
  bool get isConnected => true;
  @override
  bool get hasDmSendsInFlight => true;
  @override
  bool get canSendMeshTraxDms => true;
  @override
  bool sendsMeshTrax(String contactKeyHex) => true;

  @override
  Future<void> requestSelfPosition() async {}

  @override
  Future<void> sendRepeaterDiscovery({bool automatic = false}) async {
    discovers++;
  }
}

/// A radio with contacts whose stored routes the keeper checks.
class _KeeperConnector extends _Connector {
  _KeeperConnector(this.list);

  final List<Contact> list;
  final writes = <String>[];
  Set<String> recent = {};

  @override
  List<Contact> get contacts => list;
  @override
  Future<Set<String>> contactsWithMessagesSince(DateTime since) async =>
      recent;
  @override
  Future<void> setContactPath(
    Contact contact,
    Uint8List customPath,
    int hopCount, {
    int? hashSize,
  }) async {
    writes.add('${contact.name}:${_hex(customPath)}');
  }

  @override
  Future<void> clearContactPath(Contact contact) async {
    writes.add('${contact.name}:flood');
  }
}

Contact _contact(int first, String name) => Contact(
  publicKey: Uint8List.fromList([first, first, ...List.filled(30, 0x22)]),
  name: name,
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 14),
);

final _ann = _contact(0xA0, 'Ann');
final _bob = _contact(0xB0, 'Bob');

PathSelection _route(List<int> bytes) => PathSelection(
  pathBytes: bytes,
  hopCount: bytes.length ~/ 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
);

final _viaAa77 = _route(const [0xA2, 0x77, 0xAA, 0x77]);
final _viaF5ee = _route(const [0xA2, 0x77, 0xF5, 0xEE, 0xAA, 0x77]);

Uint8List _path(List<int> bytes) => Uint8List.fromList(bytes);

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join().toUpperCase();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;
  late PathGraphService service;
  late _Connector c;
  PathGraph graph() => service.graph!;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    now = DateTime(2026, 12, 14, 7, 24);
    c = _Connector();
    service = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
    await service.start(c, database: NativeDatabase.memory(), now: () => now);
    addTearDown(service.stop);
    final g = graph();
    g.updateConfig(g.config.copyWith(newCodeConfirmMinutes: 0));
    for (var i = 0; i < 20; i++) {
      for (final r in [_viaAa77, _viaF5ee]) {
        g.observePath(
          _path(r.pathBytes),
          2,
          const ObservationOrigin.anonymous(),
          messageId: '${_hex(r.pathBytes)}-$i',
          lastHopHeard: false,
        );
      }
    }
    // A277 proves it hears this radio, and is heard.
    g.observeOwnEcho(_path(const [0xA2, 0x77]), 2);
    g.observeRepeaterHeard('A277', rxSnr: 10);
    now = now.add(const Duration(seconds: 20));
  });

  Candidate mine(String hash) =>
      graph().egressCandidates().firstWhere((x) => x.repeaterHash == hash);

  Candidate? theirs(Contact who, String hash) => graph()
      .ingressCandidates(who.publicKeyHex)
      .where((x) => x.repeaterHash == hash)
      .firstOrNull;

  int showings(Contact who, String hash) => theirs(who, hash)?.showings ?? 0;

  double linkFailures(String from, String to) =>
      graph().snapshot().edges[(from, to)]!.failuresAt(
        now.millisecondsSinceEpoch,
        graph().config.failureHalfLifeHours,
      );

  /// Ann's floods were heard first by [hash], [packets] of them: it shows
  /// it is hers, and with none before it is her end in use.
  void annHeardBy(String hash, {int packets = 3}) {
    for (var i = 0; i < packets; i++) {
      graph().observeContactSender(
        _ann.publicKeyHex,
        _path([...PathHelper.parsePathHex(hash, stride: 2).path, 0xA2, 0x77]),
        2,
        confirmed: true,
        messageId: 'ann-$hash-$i',
      );
      now = now.add(const Duration(seconds: 30));
    }
  }

  test('SS-1: the connector reads the start in use as Pathfinder holds it: '
      'A277, though 1000 echoed three floods of mine since', () {
    now = now.add(const Duration(seconds: 1));
    for (var i = 0; i < 3; i++) {
      graph().observeOwnEcho(_path(const [0x10, 0x00]), 2);
    }
    final state = c.graphStartState!();
    expect(state, graph().startState());
    expect(state, (
      inUse: 'A277',
      inDoubt: false,
      silent: false,
    ), reason: 'an equal share at its proof does not take the start');
  });

  // dm-rules.md:96-98: a try asks a Discover first when it floods only for
  // want of a start; rule 2, or nothing known of them, floods whatever the
  // start, and asks nothing (round 4 review, 2026-12-16).
  test('SS-13: A277 silent, Pathfinder floods to Bob, of whom it knows '
      'nothing, whatever the start; to Ann, whose end it knows, only for '
      'want of one', () {
    graph().observeContactHears(_ann.publicKeyHex, 'AA77', snr: 10);
    graph().observeContactBest(_ann.publicKeyHex, ['AA77']);
    now = now.add(const Duration(minutes: 11));
    expect(c.graphStartState!()?.silent, isTrue);
    expect(c.graphFloodsWhateverTheStart!(_ann), isFalse);
    expect(c.graphFloodsWhateverTheStart!(_bob), isTrue);
  });

  // Review, 2026-12-18: a login or a room post went to the repeater's code
  // from the one in use as it was, silent or not (dm-rules.md, "Silent": a
  // silent repeater starts nothing, the one in use included).
  test('SS-14: the way to a repeater itself starts only where a route may '
      'start now: none from A277 silent, and from F5EE once it proves itself',
      () {
    final aa77 = Contact(
      publicKey: Uint8List.fromList([0xAA, 0x77, ...List.filled(30, 0x44)]),
      name: 'AA77',
      type: advTypeRepeater,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 12, 14),
    );
    List<String> ways() => [
      for (final s in service.candidatesFor(aa77)!) _hex(s.pathBytes),
    ];
    expect(ways(), ['A277']);
    now = now.add(const Duration(minutes: 11));
    expect(graph().startState().silent, isTrue);
    expect(ways(), isEmpty, reason: 'A277 silent starts nothing: a flood');
    graph().observeOwnEcho(_path(const [0xF5, 0xEE]), 2);
    expect(ways(), ['F5EE']);
  });

  group('my ACK listened for', () {
    test('SS-2: not heard passed on, it counts as not heard, and is no '
        'failed try', () {
      c.onAckNotPassedOn!(_ann, _viaAa77);
      expect(mine('A277').notHeard, 1);
      expect(mine('A277').carried, 0);
      expect(mine('A277').failedSinceProof, 0);
    });

    test('SS-3: its copy heard late turns not heard into carried', () {
      c.onAckNotPassedOn!(_ann, _viaAa77);
      now = now.add(const Duration(seconds: 4));
      // counts: true, the default.
      c.onOwnCopyPassedOn!(_ann, _viaAa77);
      expect(mine('A277').notHeard, 0);
      expect(mine('A277').carried, 1);
      expect(mine('A277').failedSinceProof, 0);
    });

    test('SS-9: not heard passed on, then their next DM says it arrived: '
        'its not heard is taken back, and nothing is carried', () {
      c.onAckNotPassedOn!(_ann, _viaAa77);
      expect(mine('A277').notHeard, 1);
      now = now.add(const Duration(minutes: 1));
      c.onMeshTraxAckArrived!(
        _ann,
        _viaAa77,
        number: 7,
        tryNumber: 0,
        passedOn: false,
      );
      expect(mine('A277').notHeard, 0);
      expect(mine('A277').carried, 0);
    });
  });

  group('a try with no ACK', () {
    setUp(() => annHeardBy('AA77'));

    test('SS-4: their next DM leaves it out: the links nobody was heard '
        'carrying are charged, as the try was told; never the start or '
        'the end', () {
      c.onSendAttemptResult!(_ann, _viaF5ee, false, null, 1);
      expect(linkFailures('A277', 'F5EE'), 0);
      now = now.add(const Duration(minutes: 2));
      c.onMeshTraxTryNotArrived!(_ann, _viaF5ee);
      expect(linkFailures('A277', 'F5EE'), greaterThan(0));
      expect(linkFailures('F5EE', 'AA77'), greaterThan(0));
      expect(mine('A277').failedSinceProof, 0);
      expect(graph().endInUse(_ann.publicKeyHex), 'AA77');
    });

    test('SS-5: timed out, heard passed on: not known, so no link is '
        'charged, no end moves, and no Discover is asked', () {
      c.onSendAttemptResult!(_ann, _viaF5ee, false, null, 1);
      expect(linkFailures('A277', 'F5EE'), 0);
      expect(linkFailures('F5EE', 'AA77'), 0);
      expect(graph().endInUse(_ann.publicKeyHex), 'AA77');
      expect(c.discovers, 0);
    });
  });

  test('SS-6: to a contact on two chances no route stops at A277 while '
      'A277,AA77 goes on through it; with one chance it does', () {
    // Bob's list: he hears AA77 best, and A277 too.
    c.onMeshTraxEnds!(
      _bob,
      _path(const [0xAA, 0x77, 12 + 128, 0xA2, 0x77, 4 + 128]),
      Uint8List(0),
      2,
    );
    final two = [
      for (final r in c.graphRouteCandidates!(_bob)!) _hex(r.pathBytes),
    ];
    expect(two.first, 'A277AA77');
    expect(
      two,
      isNot(contains('A277')),
      reason: 'A277 alone gains nothing: A277,AA77 covers A277 as well',
    );
    // The hook as the service sets it takes the flag (section D).
    final one = [
      for (final r in (c.graphRouteCandidates! as dynamic)(
        _bob,
        oneChance: true,
      ) as List<PathSelection>)
        _hex(r.pathBytes),
    ];
    expect(one.first, 'A277AA77');
    expect(
      one,
      contains('A277'),
      reason:
          'only their radio opens it: a route ending at A277 is a '
          'chance of its own',
    );
  });

  group(
    'a delivery shows an end only when it shows which copy they opened',
    () {
      test("SS-7: a standard DM's delivery (one chance) shows AA77; a "
          "MeshTrax DM try's does not", () {
        final before = showings(_ann, 'AA77');
        c.onSendAttemptResult!(_ann, _viaAa77, true, 900, 1);
        expect(showings(_ann, 'AA77'), before + 1);
        // The hook takes showsEnd once the code lands (section D).
        Function.apply(
          c.onSendAttemptResult!,
          [_ann, _viaAa77, true, 900, 1],
          {#showsEnd: false},
        );
        expect(showings(_ann, 'AA77'), before + 1);
      });

      test('SS-8: a MeshTrax try named later, by their ACK or a late ACK, '
          'shows nothing: her end in use stays BEEF', () {
        annHeardBy('BEEF');
        expect(graph().endInUse(_ann.publicKeyHex), 'BEEF');
        c.onSendAttemptResult!(_ann, _viaAa77, false, null, 1);
        c.onSendAttemptResult!(_ann, _viaAa77, false, null, 1);
        now = now.add(const Duration(seconds: 30));
        c.onMeshTraxTryArrived!(_ann, _viaAa77);
        c.onSendArrivedAfterAll!(_ann, _viaAa77, 1, showsEnd: false);
        expect(showings(_ann, 'AA77'), 0);
        expect(graph().endInUse(_ann.publicKeyHex), 'BEEF');
      });
    },
  );

  group('a silent try', () {
    test('SS-10: then its late pass-on: carried, and no doubt', () {
      c.onSendAttemptResult!(_ann, _viaAa77, false, null, 0);
      now = now.add(const Duration(seconds: 5));
      // counts: true, the default.
      c.onOwnCopyPassedOn!(_ann, _viaAa77);
      expect(mine('A277').carried, 1);
      expect(mine('A277').notHeard, 0);
      expect(mine('A277').failedSinceProof, 0);
    });

    // Review, 2026-12-17: a failure is held under its name, so a pass-on
    // that names none found nothing to take back.
    test('SS-10, named: two silent tries on one route; the late pass-on of '
        'one takes back that one\'s not heard, not the other\'s', () {
      c.onSendAttemptResult!(_ann, _viaAa77, false, null, 0,
          number: 0x1234ABCD, tryNumber: 0);
      c.onSendAttemptResult!(_ann, _viaAa77, false, null, 0,
          number: 0x5678EF01, tryNumber: 1);
      expect(mine('A277').notHeard, 2);
      now = now.add(const Duration(seconds: 5));
      c.onOwnCopyPassedOn!(_ann, _viaAa77,
          counts: true, number: 0x1234ABCD, tryNumber: 0);
      expect(mine('A277').carried, 1);
      expect(mine('A277').notHeard, 1);
      // Its late ACK now finds the other still held.
      c.onSendArrivedAfterAll!(_ann, _viaAa77, 0,
          number: 0x5678EF01, tryNumber: 1);
      expect(mine('A277').notHeard, 0);
    });

    // Review, 2026-12-17: a pass-on that names a try takes back that try's
    // "not heard" and none other.
    test('a named DM pass-on leaves an ACK\'s not heard alone', () {
      c.onAckNotPassedOn!(_ann, _viaAa77);
      expect(mine('A277').notHeard, 1);
      now = now.add(const Duration(seconds: 5));
      c.onOwnCopyPassedOn!(_ann, _viaAa77,
          counts: true, number: 0x1234ABCD, tryNumber: 0);
      expect(mine('A277').notHeard, 1, reason: 'the ACK\'s stands');
    });

    test('SS-11: then its late ACK: its not heard is taken back, nothing is '
        'carried and nothing proved', () {
      final provenAt = mine('A277').provenAt;
      c.onSendAttemptResult!(_ann, _viaAa77, false, null, 0);
      expect(mine('A277').notHeard, 1);
      now = now.add(const Duration(seconds: 5));
      c.onSendArrivedAfterAll!(_ann, _viaAa77, 0);
      expect(mine('A277').notHeard, 0);
      expect(mine('A277').carried, 0);
      expect(mine('A277').failedSinceProof, 0);
      expect(mine('A277').provenAt, provenAt);
    });
  });

  // Plan, SS-12 (dm-rules.md section 1, the stored route): any contact's
  // stored route is replaced when it starts at a repeater that may not
  // start a route: neither the one in use nor proved after it last did.
  group('the stored route of a quiet contact', () {
    Contact quiet(String name, int first, List<int> stored) => Contact(
      publicKey: Uint8List.fromList([first, first, ...List.filled(30, 0x33)]),
      name: name,
      type: advTypeChat,
      pathLength: stored.length ~/ 2,
      path: Uint8List.fromList(stored),
      pathHashSize: 2,
      lastSeen: DateTime(2026, 12, 1),
    );

    /// 1000 proved it hears this radio first; then A277 carried a DM try
    /// of mine, took the start, and is the one in use. [contact]'s floods
    /// were heard first by AA77.
    void run(
      Contact contact,
      void Function(_KeeperConnector, PathGraph) body, {
      Duration silentFor = Duration.zero,
      bool ad77Offline = false,
    }) {
      fakeAsync((async) {
        var at = DateTime(2026, 12, 14, 7, 24);
        final k = _KeeperConnector([contact]);
        final s = PathGraphService()..autoDiscoverJitterMax = Duration.zero;
        s.start(k, database: NativeDatabase.memory(), now: () => at);
        async.flushMicrotasks();
        final g = s.graph!;
        g.updateConfig(g.config.copyWith(newCodeConfirmMinutes: 0));
        for (var i = 0; i < 20; i++) {
          g.observePath(
            _path(const [0xA2, 0x77, 0xAA, 0x77]),
            2,
            const ObservationOrigin.anonymous(),
            messageId: 'a277-aa77-$i',
            lastHopHeard: false,
          );
          g.observePath(
            _path(const [0x10, 0x00, 0xAA, 0x77]),
            2,
            const ObservationOrigin.anonymous(),
            messageId: '1000-aa77-$i',
            lastHopHeard: false,
          );
        }
        for (var i = 0; i < 3; i++) {
          g.observeContactSender(
            contact.publicKeyHex,
            _path(const [0xAA, 0x77, 0xA2, 0x77]),
            2,
            confirmed: true,
            messageId: '${contact.name}-$i',
          );
        }
        g.observeOwnEcho(_path(const [0x10, 0x00]), 2);
        at = at.add(const Duration(seconds: 1));
        g.observePassedOn(_path(const [0xA2, 0x77, 0xAA, 0x77]), 2);
        g.observeRepeaterHeard('A277', rxSnr: 10);
        g.observeRepeaterHeard('1000', rxSnr: 9);
        if (ad77Offline) {
          // AD77 on a path once, then 3 days of listening without it.
          g.observePath(
            _path(const [0xA2, 0x77, 0xAD, 0x77, 0xAA, 0x77]),
            2,
            const ObservationOrigin.anonymous(),
          );
          for (var t = 0; t < 72 * 60; t += 5) {
            at = at.add(const Duration(minutes: 5));
            for (final code in const [
              [0xA2, 0x77],
              [0xAA, 0x77],
            ]) {
              g.observePath(_path(code), 2, const ObservationOrigin.anonymous());
            }
          }
        }
        at = at.add(silentFor);
        body(k, g);
        async.elapse(const Duration(seconds: 61));
        s.stop();
        async.flushMicrotasks();
      });
    }

    test('stored 1000,AA77, and 1000 proved before A277 last did: rewritten '
        "to Pathfinder's best", () {
      late _KeeperConnector radio;
      run(
        quiet('Quiet', 0x51, const [0x10, 0x00, 0xAA, 0x77]),
        (k, _) => radio = k,
      );
      expect(radio.writes, ['Quiet:A277AA77']);
    });

    test('stored A277,AA77, from the one in use, silent for 11 minutes: left '
        'alone, as a silence alone rewrites no stored route', () {
      late _KeeperConnector radio;
      run(
        quiet('Still', 0x52, const [0xA2, 0x77, 0xAA, 0x77]),
        (k, _) => radio = k,
        silentFor: const Duration(minutes: 11),
      );
      expect(radio.writes, isEmpty);
    });

    // dm-rules.md, "Offline repeaters": "It starts no route, carries none
    // and ends none". A stored route through one is no route of
    // Pathfinder's, wherever on it the offline repeater is.
    test("stored A277,AD77,AA77, and AD77 offline: rewritten to Pathfinder's "
        'best', () {
      late _KeeperConnector radio;
      run(
        quiet('Far', 0x53, const [0xA2, 0x77, 0xAD, 0x77, 0xAA, 0x77]),
        (k, _) => radio = k,
        ad77Offline: true,
      );
      expect(radio.writes, ['Far:A277AA77']);
    });

    // dm-rules.md, "Two chances": "An ACK always has two chances". What a
    // chat contact's stored route carries is mainly the radio's own ACKs.
    // A way past another end of theirs goes only when it is no longer
    // (simulator, 2026-12-17, E1): A277,AA77 stays.
    test("a chat contact's stored route is chosen with two chances, never a "
        'repeater longer for one', () {
      late _KeeperConnector radio;
      final chat = quiet('Chat', 0x54, const [0xA2, 0x77, 0xAA, 0x77]);
      run(chat, (k, g) {
        radio = k..recent = {chat.publicKeyHex};
        for (var i = 0; i < 30; i++) {
          for (final r in const [
            [0xA2, 0x77, 0xF5, 0xEE],
            [0xF5, 0xEE, 0xAA, 0x77],
          ]) {
            g.observePath(
              _path(r),
              2,
              const ObservationOrigin.anonymous(),
              messageId: '${_hex(r)}-$i',
              lastHopHeard: false,
            );
          }
        }
        g
          ..observeContactHears(chat.publicKeyHex, 'AA77', snr: 6)
          ..observeContactHears(chat.publicKeyHex, 'F5EE', snr: 6)
          ..observeContactBest(chat.publicKeyHex, ['AA77', 'F5EE']);
      });
      expect(radio.writes, isEmpty,
          reason: 'A277,AA77 is already its best; A277,F5EE,AA77 is longer');
    });
  });

  // dm-rules.md, "Offline repeaters": "This radio sees a repeater when a
  // packet it hears ... gives a path that does (a path reply, the way an
  // ACK gives ...)". Their ACK of a long flood of mine gives its two ends.
  group('the ends of a long flood, given by their ACK, are seen', () {
    bool offline(String hash) => (graph().exportGraph()['nodes'] as List)
        .any((n) => (n as Map)['id'] == hash && n['offline'] == true);

    setUp(() {
      graph().observePath(
        _path(const [0xA2, 0x77, 0xAD, 0x77]),
        2,
        const ObservationOrigin.anonymous(),
      );
      for (var t = 0; t < 72 * 60; t += 5) {
        now = now.add(const Duration(minutes: 5));
        for (final code in const [
          [0xA2, 0x77],
          [0xF5, 0xEE],
          [0xAA, 0x77],
        ]) {
          graph().observePath(
            _path(code),
            2,
            const ObservationOrigin.anonymous(),
          );
        }
      }
      expect(offline('AD77'), isTrue);
    });

    test('the first', () {
      c.onMeshTraxFloodEnds!(
        _ann,
        _path(const [0xAD, 0x77]),
        _path(const [0xAA, 0x77]),
        2,
      );
      expect(offline('AD77'), isFalse);
    });

    test('the last', () {
      c.onMeshTraxFloodEnds!(
        _ann,
        _path(const [0xA2, 0x77]),
        _path(const [0xAD, 0x77]),
        2,
      );
      expect(offline('AD77'), isFalse);
    });
  });
}
