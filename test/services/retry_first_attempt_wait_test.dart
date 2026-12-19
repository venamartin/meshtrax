import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/timeout_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:path_graph/path_graph.dart' show PathGraph, StartState;

// Owner, 2026-11-24: somewhere with no record of who hears the radio, one
// Discover goes out before the DM, and the DM then goes by the repeater that
// answered. The tries own that ask (dm-rules.md, section 2, A Discover
// before a try): with no repeater in use, or the one in use in doubt or
// silent, one Discover goes first and the try waits 5 seconds for the
// answers. Every ask a message needs is on one clock; a call held by it
// floods at once when there is no start, and waits when the start is only
// in doubt.
//
// A277, F5EE and AA77 are the home mesh's, and A277,AA77 and F5EE,AA77
// links Pathfinder heard carry (2026-12-02).

final _home = PathSelection(
  pathBytes: const [0xA2, 0x77, 0xAA, 0x77],
  hopCount: 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: 0.6,
);

final _viaF5ee = PathSelection(
  pathBytes: const [0xF5, 0xEE, 0xAA, 0x77],
  hopCount: 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: 0.6,
);

final _direct = PathSelection(
  pathBytes: const [],
  hopCount: 0,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: 0.9,
);

const StartState _a277 = (inUse: 'A277', inDoubt: false, silent: false);
const StartState _a277InDoubt = (inUse: 'A277', inDoubt: true, silent: false);
const StartState _noneInUse = (inUse: null, inDoubt: false, silent: false);

final _bob = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xAA + i)),
  name: 'Bob',
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 11, 24),
);

const _timeoutMs = 9000;
const _airtimeMs = 300;

class _Rig {
  _Rig(FakeAsync async)
      : svc = MessageRetryService(
            clock: () => DateTime(2026, 12, 16, 9).add(async.elapsed)) {
    svc.initialize(RetryServiceConfig(
      sendMessage: (_, text, attempt, ts) {
        sends.add(onRadio);
        wire.add((text: text, attempt: attempt, ts: ts));
      },
      addMessage: (_, _) {},
      updateMessage: (m) => waiting.add(m.waitingForRepeater),
      clearContactPath: (_) => onRadio = 'flood',
      setContactPath: (_, bytes, _, _) => onRadio =
          bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
      calculateTimeout: (_, _, {contact}) => _timeoutMs,
      getSelfPublicKey: () => selfKey,
      pathHashByteWidth: () => 2,
      estimateAirtime: (_) => _airtimeMs,
      graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
      startState: () => state,
      tryStart: (first) => PathGraph.tryStartOf(state, first, (_) => false),
      floodsWhateverTheStart: (_) => floodsWhateverTheStart,
      hearsPassOnBy: (_, _) => true,
      askWhoHearsMe: () => discovers++,
      onAttemptResult: (_, _, _, _, _, {code, wire}) => afterReport?.call(),
    ));
    svc.setMaxRetries(3);
  }

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
  final MessageRetryService svc;
  StartState state = _a277;
  List<PathSelection> routes = [_home];
  // Pathfinder floods to them whatever the start (rule 2, or nothing known
  // of them).
  bool floodsWhateverTheStart = false;
  // What Pathfinder says next, once it has been told how a try went.
  void Function()? afterReport;
  int discovers = 0;
  String onRadio = '';
  final sends = <String>[];
  final wire = <({String text, int attempt, int ts})>[];
  final waiting = <bool>[];

  void sentLast() => svc.updateMessageFromSent(
      MessageRetryService.computeExpectedAckHash(
          wire.last.ts, wire.last.attempt, wire.last.text, selfKey),
      0);
}

void main() {
  test('one in use and not in doubt: no Discover, the DM goes at once', () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(r.discovers, 0);
      expect(r.sends, ['a277aa77']);
    });
  });

  test('no repeater in use: one Discover first, nothing goes for 5 s, and '
      'then the DM goes by the route the answers gave', () {
    fakeAsync((async) {
      final r = _Rig(async)
        ..state = _noneInUse
        ..routes = const [];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(r.discovers, 1);
      async.elapse(const Duration(seconds: 4));
      expect(r.sends, isEmpty);
      expect(r.svc.isSendingTo(_bob.publicKeyHex), isTrue,
          reason: 'a later DM to them waits behind it');

      // F5EE answered the Discover: it is the one in use, with a route.
      r
        ..state = (inUse: 'F5EE', inDoubt: false, silent: false)
        ..routes = [_viaF5ee];
      async.elapse(const Duration(seconds: 2));
      expect(r.sends, ['f5eeaa77']);
      expect(r.discovers, 1);
    });
  });

  test('a second DM queued behind the first is not asked about until its '
      'turn', () {
    // The clock would hold a second ask anyway: off, so only the rule does.
    final pace = MessageRetryService.askPace;
    MessageRetryService.askPace = Duration.zero;
    addTearDown(() => MessageRetryService.askPace = pace);
    fakeAsync((async) {
      final r = _Rig(async)..state = _noneInUse;
      r.svc.sendMessageWithRetry(contact: _bob, text: 'one');
      r.svc.sendMessageWithRetry(contact: _bob, text: 'two');
      async.flushMicrotasks();
      expect(r.discovers, 1);
    });
  });

  test('the one in use silent, and a Discover held by the clock: the DM '
      'floods at once, not shown waiting', () {
    fakeAsync((async) {
      final r = _Rig(async);
      // Asked 20 s ago for a message to someone else; nobody answered.
      r.svc.askWhoHearsMe();
      async.elapse(const Duration(seconds: 20));
      r
        ..state = (inUse: 'A277', inDoubt: true, silent: true)
        ..routes = const [];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(r.sends, ['flood']);
      expect(r.discovers, 1, reason: 'held: asked under a minute ago');
      expect(r.waiting, isNot(contains(true)));
    });
  });

  test('the one in use in doubt, and a Discover held by the clock: the DM '
      'waits, shown waiting, until a proof', () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.svc.askWhoHearsMe();
      async.elapse(const Duration(seconds: 20));
      r.state = (inUse: 'A277', inDoubt: true, silent: false);
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(r.sends, isEmpty, reason: 'neither a try nor a flood');
      expect(r.waiting.last, isTrue);
      expect(r.discovers, 1);
      async.elapse(const Duration(seconds: 10));
      expect(r.sends, isEmpty);

      // A277 passed a packet of mine on: proved, its doubt is over.
      r.state = _a277;
      r.svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(r.sends, ['a277aa77']);
    });
  });

  // Only a proof wakes a waiting message, and a proof never leaves the
  // start silent (dm-rules.md, section 1): it ends the prover's silence and
  // doubt, and with the one in use in doubt the prover takes the start. So
  // the woken try has a start and asks no Discover. (The case before this,
  // a proof while the start stayed silent, cannot happen.)
  test('a waiting message whose start has gone silent, woken by F5EE '
      'proving it hears this radio: F5EE takes the start, and the woken try '
      'goes from it at once, with no Discover', () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast();
      // Its first repeater passes neither copy on, nor does an ACK come:
      // the second failed try of A277, now in doubt.
      r.afterReport =
          () => r.state = (inUse: 'A277', inDoubt: true, silent: false);
      async.elapse(
          Duration(milliseconds: TimeoutHelper.passOnWaitMs(_airtimeMs) + 1));
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      async.flushMicrotasks();
      async.elapse(const Duration(minutes: 2));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2), reason: 'it waits');

      // A277 has gone silent since. Then F5EE passes an ACK of mine on: it
      // proved it hears this radio after A277 last did, and A277 is in
      // doubt, so F5EE is the one in use.
      r
        ..state = (inUse: 'F5EE', inDoubt: false, silent: false)
        ..routes = [_viaF5ee];
      final asked = r.discovers;
      r.svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(r.sends, hasLength(3), reason: 'a proof ends the wait at once');
      expect(r.sends.last, 'f5eeaa77');
      expect(r.discovers, asked, reason: 'it has a start: no Discover');
    });
  });

  // Round 4 review, from the page: the ask before a try is for a try that
  // starts at a repeater (dm-rules.md:96-98, :172). A direct try (rule 1,
  // :27) starts at none, and a flood has no start: they go at once.
  group('a try that starts at no repeater asks nothing and never waits', () {
    test('a contact heard direct, the one in use in doubt', () {
      fakeAsync((async) {
        final r = _Rig(async)
          ..state = _a277InDoubt
          ..routes = [_direct, _home];
        r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
        async.flushMicrotasks();
        expect(r.sends, [''], reason: 'direct: no repeater on its route');
        expect(r.discovers, 0);
        expect(r.waiting, isNot(contains(true)));
      });
    });

    test('a contact heard direct, no repeater in use', () {
      fakeAsync((async) {
        final r = _Rig(async)
          ..state = _noneInUse
          ..routes = [_direct];
        r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
        async.flushMicrotasks();
        expect(r.sends, ['']);
        expect(r.discovers, 0);
      });
    });

    test('Pathfinder has no route though the one in use, in doubt, may '
        'start one: the flood goes at once', () {
      fakeAsync((async) {
        final r = _Rig(async)
          ..state = _a277InDoubt
          ..routes = const [];
        r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
        async.flushMicrotasks();
        expect(r.sends, ['flood']);
        expect(r.discovers, 0);
        expect(r.waiting, isNot(contains(true)));
      });
    });

    test('the flood the ladder closes with, the one in use in doubt: it goes '
        'after the pause, with no Discover', () {
      fakeAsync((async) {
        final r = _Rig(async)..routes = [_viaF5ee];
        r.svc.setMaxRetries(2);
        r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
        async.flushMicrotasks();
        r.sentLast();
        // F5EE was heard passing it on; no ACK came, and A277 is in doubt
        // by then.
        r.svc.noteOwnCopy(_bob.publicKeyHex, r.wire.last.ts,
            r.wire.last.attempt, 'hi'.codeUnits, const [0xAA, 0x77], 2);
        r.afterReport = () => r.state = _a277InDoubt;
        async.elapse(const Duration(milliseconds: _timeoutMs + 1));
        async.elapse(
            const Duration(milliseconds: MessageRetryService.retryBackoffMs));
        async.flushMicrotasks();
        expect(r.sends, ['f5eeaa77', 'flood']);
        expect(r.discovers, 0);
        expect(r.waiting, isNot(contains(true)));
      });
    });

    test('Pathfinder floods whatever the start (rule 2, or nothing known of '
        'them), no repeater in use: the flood goes at once', () {
      fakeAsync((async) {
        final r = _Rig(async)
          ..state = _noneInUse
          ..routes = const []
          ..floodsWhateverTheStart = true;
        r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
        async.flushMicrotasks();
        expect(r.sends, ['flood']);
        expect(r.discovers, 0);
      });
    });
  });

  test('a contact whose route the user picked: no Discover, the DM goes at '
      'once', () {
    fakeAsync((async) {
      final r = _Rig(async)..state = _noneInUse;
      final pinned = Contact(
        publicKey: _bob.publicKey,
        name: 'Bob',
        type: 1,
        pathLength: -1,
        path: Uint8List(0),
        pathHashSize: 2,
        lastSeen: DateTime(2026, 11, 24),
        pathOverride: 2,
        pathOverrideBytes: Uint8List.fromList(const [0xA2, 0x77, 0xAA, 0x77]),
        pathOverrideHashSize: 2,
      );
      r.svc.sendMessageWithRetry(contact: pinned, text: 'hi');
      async.flushMicrotasks();
      expect(r.discovers, 0);
      expect(r.sends, ['a277aa77']);
    });
  });
}
