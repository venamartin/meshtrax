import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/timeout_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:path_graph/path_graph.dart' show PathGraph, StartState;

// Any proof ends a wait, at once: there is no floor of 30 seconds after a
// silent try or a flood nobody echoed (dm-rules.md, section 2, Waiting and
// A flood nobody echoed). Field, 2026-12-01: A277 answered a Discover 7 s
// into the wait, and the DM went only 61 s later.
//
// A277 and AA77 are the home mesh's, and A277,AA77 a link Pathfinder heard
// carry (2026-12-02).

const _timeoutMs = 20000;
const _airtimeMs = 564;
final _home = PathSelection(
  pathBytes: const [0xA2, 0x77, 0xAA, 0x77],
  hopCount: 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: 0.6,
);
final _passOnWait = Duration(
  milliseconds: TimeoutHelper.passOnWaitMs(_airtimeMs) + 1,
);
const _unanswered = Duration(milliseconds: _timeoutMs + 1);

final _bob = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xAA + i)),
  name: 'Bob',
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 16),
);

class _Rig {
  _Rig(FakeAsync async, {required this.routes})
    : svc = MessageRetryService(
        clock: () => DateTime(2026, 12, 16, 9).add(async.elapsed),
      ) {
    svc.initialize(
      RetryServiceConfig(
        sendMessage: (_, text, attempt, ts) =>
            sends.add((text: text, attempt: attempt, ts: ts)),
        addMessage: (_, _) {},
        updateMessage: (m) => waiting.add(m.waitingForRepeater),
        clearContactPath: (_) {},
        setContactPath: (_, _, _, _) {},
        calculateTimeout: (_, _, {contact}) => _timeoutMs,
        getSelfPublicKey: () => selfKey,
        pathHashByteWidth: () => 2,
        estimateAirtime: (_) => _airtimeMs,
        graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
        startState: () => state,
        tryStart: (first) =>
            PathGraph.tryStartOf(state, first, (_) => false),
        hearsPassOnBy: (_, _) => true,
        askWhoHearsMe: () {},
        onAttemptResult: (_, _, _, _, _, {code, wire}) => afterReport?.call(),
      ),
    );
    svc.setMaxRetries(3);
  }

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
  final MessageRetryService svc;
  final List<PathSelection> routes;
  StartState state = (inUse: 'A277', inDoubt: false, silent: false);
  void Function()? afterReport;
  final sends = <({String text, int attempt, int ts})>[];
  final waiting = <bool>[];

  void sentLast({bool flood = false}) => svc.updateMessageFromSent(
    MessageRetryService.computeExpectedAckHash(
      sends.last.ts,
      sends.last.attempt,
      sends.last.text,
      selfKey,
    ),
    0,
    isFlood: flood,
  );
}

void main() {
  test('a silent try whose start is in doubt waits; a proof 7 s later sends '
      'it at once', () {
    fakeAsync((async) {
      final r = _Rig(async, routes: [_home]);
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast();
      r.afterReport = () =>
          r.state = (inUse: 'A277', inDoubt: true, silent: false);
      async.elapse(_passOnWait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      async.flushMicrotasks();
      expect(r.sends, hasLength(2), reason: 'the try and its one copy');

      async.elapse(const Duration(seconds: 7));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2), reason: 'nobody answered: it waits');
      expect(r.waiting.last, isTrue);
      r.svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(r.sends, hasLength(3), reason: 'at once, no 30 s floor');
      expect(r.waiting.last, isFalse);
    });
  });

  test('a flood nobody echoed waits after its ACK wait; a proof 1 s later '
      'sends it at once', () {
    fakeAsync((async) {
      // A277 in doubt: no repeater is proved to hear this radio now, so a
      // flood nobody echoed waits (owner's decision, 2026-12-18).
      final r = _Rig(async, routes: const [])
        ..state = (inUse: 'A277', inDoubt: true, silent: false);
      // A repeater was heard two minutes ago: lately enough to wait for
      // one, not so lately that the flood just goes out again.
      r.svc.noteRepeaterHeard();
      r.svc.noteHeardByRepeater();
      async.elapse(const Duration(minutes: 2));
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast(flood: true);
      async.elapse(_unanswered);
      async.flushMicrotasks();
      expect(r.sends, hasLength(1));
      expect(r.waiting.last, isTrue, reason: 'nobody echoed it: it waits');

      async.elapse(const Duration(seconds: 1));
      r.svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(r.sends, hasLength(2), reason: 'at once, no 30 s floor');
    });
  });

  // dm-rules.md:166-167: a waiting message goes again whenever a repeater
  // is heard hearing this radio, and only the wait limit fails it; the page
  // has no other number (round 4 review).
  // Field, 2026-12-18: the same flood went ten times, each woken by A277's
  // answer, and each dropped as seen: a message waits once.
  test('a proof wakes a waiting message once, as a new try; unheard again, '
      'its tries count, and it fails when they are spent', () {
    fakeAsync((async) {
      // A277 in doubt: no repeater is proved to hear this radio now.
      final r = _Rig(async, routes: const [])
        ..state = (inUse: 'A277', inDoubt: true, silent: false);
      r.svc.noteRepeaterHeard();
      r.svc.noteHeardByRepeater();
      async.elapse(const Duration(minutes: 2));
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast(flood: true);
      async.elapse(_unanswered);
      async.flushMicrotasks();
      expect(r.waiting.last, isTrue, reason: 'nobody echoed it: it waits');
      r.svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(r.sends.map((s) => s.attempt), [0, 1],
          reason: 'the next try, a new packet, not the same one again');
      for (var i = 0; i < 12 && r.svc.hasMessagesInFlight; i++) {
        r.sentLast(flood: true);
        async.elapse(_unanswered);
        async.elapse(const Duration(seconds: 30));
        async.flushMicrotasks();
        r.svc.noteHeardByRepeater();
        async.flushMicrotasks();
      }
      expect(r.svc.hasMessagesInFlight, isFalse, reason: 'it failed');
      expect(r.svc.hasMessagesWaiting, isFalse);
      expect(r.sends.map((s) => s.attempt % 4).toSet(), hasLength(r.sends.length),
          reason: 'every try a packet of its own');
    });
  });
}
