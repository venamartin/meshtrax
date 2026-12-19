import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/timeout_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:path_graph/path_graph.dart' show PathGraph, StartState;

// dm-rules.md:172, "A Discover before a try": every ask a message needs is
// on one clock, "never two at once". A call already listening, the user's
// own included, counts as asked, and that nobody answered is known only
// when its 5 seconds for answers are up: a try that needs an ask waits out
// the rest of them (round 4 review, 2026-12-16).
//
// A277, F5EE and AA77 are the home mesh's, and F5EE,AA77 and A277,AA77
// links Pathfinder heard carry (2026-12-02).

PathSelection _route(List<int> bytes) => PathSelection(
  pathBytes: bytes,
  hopCount: bytes.length ~/ 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: 0.6,
);

final _home = _route([0xA2, 0x77, 0xAA, 0x77]);
final _viaF5ee = _route([0xF5, 0xEE, 0xAA, 0x77]);

const StartState _noneInUse = (inUse: null, inDoubt: false, silent: false);
const StartState _a277Silent = (inUse: 'A277', inDoubt: true, silent: true);

const _timeoutMs = 9000;
const _airtimeMs = 300;

Contact _contact(String name, int first) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => first + i)),
  name: name,
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 16),
);

final _bob = _contact('Bob', 0xAA);
final _carol = _contact('Carol', 0x11);

class _Rig {
  _Rig(FakeAsync async)
    : svc = MessageRetryService(
        clock: () => DateTime(2026, 12, 16, 9).add(async.elapsed),
      ) {
    svc.initialize(
      RetryServiceConfig(
        sendMessage: (_, text, attempt, ts) {
          sends.add(onRadio);
          wire.add((text: text, attempt: attempt, ts: ts));
        },
        addMessage: (_, _) {},
        updateMessage: (m) => waiting.add(m.waitingForRepeater),
        clearContactPath: (_) => onRadio = 'flood',
        setContactPath: (_, bytes, _, _) => onRadio = bytes
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join(),
        calculateTimeout: (_, _, {contact}) => _timeoutMs,
        getSelfPublicKey: () => selfKey,
        pathHashByteWidth: () => 2,
        estimateAirtime: (_) => _airtimeMs,
        graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
        startState: () => state,
        tryStart: (first) =>
            PathGraph.tryStartOf(state, first, (_) => false),
        hearsPassOnBy: (_, _) => true,
        askWhoHearsMe: () => discovers++,
        onAttemptResult: (_, _, _, _, _, {code, wire}) => afterReport?.call(),
        debugLogService: log,
      ),
    );
    svc.setMaxRetries(3);
  }

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
  final MessageRetryService svc;
  final log = AppDebugLogService()..setEnabled(true);
  StartState state = _noneInUse;
  List<PathSelection> routes = const [];
  void Function()? afterReport;
  int discovers = 0;
  String onRadio = '';
  final sends = <String>[];
  final wire = <({String text, int attempt, int ts})>[];
  final waiting = <bool>[];

  void sentLast() => svc.updateMessageFromSent(
    MessageRetryService.computeExpectedAckHash(
      wire.last.ts,
      wire.last.attempt,
      wire.last.text,
      selfKey,
    ),
    0,
  );
}

void main() {
  test("a DM to Carol 2 s after Bob's asked waits out the rest of that "
      'call, and floods at 5 s, not at 2 s', () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(r.discovers, 1);

      async.elapse(const Duration(seconds: 2));
      r.svc.sendMessageWithRetry(contact: _carol, text: 'yo');
      async.flushMicrotasks();
      expect(r.sends, isEmpty, reason: "Bob's call is still listening");
      expect(r.discovers, 1, reason: 'never two at once');

      async.elapse(const Duration(milliseconds: 2900));
      expect(r.sends, isEmpty);
      async.elapse(const Duration(milliseconds: 200));
      expect(r.sends, [
        'flood',
        'flood',
      ], reason: 'nobody answered: both flood when its 5 seconds are up');
    });
  });

  test("a Discover the user started counts as asked: the try asks nothing, "
      "and goes when that call's 5 seconds are up", () {
    fakeAsync((async) {
      final r = _Rig(async);
      r.svc.noteDiscoverSent();
      expect(r.svc.askWhoHearsMe(), isFalse, reason: 'on the one clock');
      async.elapse(const Duration(seconds: 1));
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(r.discovers, 0, reason: "the user's call is this try's ask");

      async.elapse(const Duration(milliseconds: 3900));
      expect(r.sends, isEmpty);
      // F5EE answered it: it is the one in use, with a route.
      r
        ..state = (inUse: 'F5EE', inDoubt: false, silent: false)
        ..routes = [_viaF5ee];
      async.elapse(const Duration(milliseconds: 200));
      expect(r.sends, ['f5eeaa77']);
    });
  });

  test('the ask in the pause after a silent try is the only one: the try '
      'after the pause asks nothing more and says no call was held', () {
    fakeAsync((async) {
      final r = _Rig(async)
        ..state = (inUse: 'A277', inDoubt: false, silent: false)
        ..routes = [_home];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast();
      r.afterReport = () => r
        ..state = _a277Silent
        ..routes = const [];
      async.elapse(
        Duration(milliseconds: TimeoutHelper.passOnWaitMs(_airtimeMs) + 1),
      );
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      async.flushMicrotasks();
      expect(r.discovers, 1, reason: 'asked in the pause');

      async.elapse(
        const Duration(milliseconds: MessageRetryService.retryBackoffMs + 1),
      );
      async.flushMicrotasks();
      expect(r.sends.last, 'flood', reason: 'nobody answered');
      expect(r.discovers, 1);
      expect(
        r.log.entries.where((e) => e.message.contains('held')),
        isEmpty,
        reason: 'nothing was held',
      );
    });
  });
}
