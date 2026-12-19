import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/timeout_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:path_graph/path_graph.dart' show PathGraph, StartState;

// Field 2026-11-24: a routed DM whose ACK did not come was waited out in
// full, then the next try went out as a flood, although the repeater 30 m
// away had most likely never got the packet (two radios sending at once).
// The radio hears its first repeater pass a routed packet on. Not heard,
// it goes out once more as a new packet of the same try, under a number of
// its own: a repeater that received the first drops the same bytes, passed
// on or not (owner, 2026-12-18: no packet twice).

PathSelection _route(List<int> bytes) => PathSelection(
      pathBytes: bytes,
      hopCount: bytes.length ~/ 2,
      hashSize: 2,
      useFlood: false,
      source: RouteSource.graph,
      estDelivery: 0.6,
    );

final _home = _route([0xA2, 0x77, 0xAA, 0x77]);
const _afterA277 = [0xAA, 0x77];
const _timeoutMs = 9000;
const _airtimeMs = 300;
final _wait = Duration(milliseconds: TimeoutHelper.passOnWaitMs(_airtimeMs) + 1);
// The second copy's ACK wait runs out with nothing heard of the try: only
// then is it settled that the mesh never carried it (owner, 2026-12-02).
const _unanswered = Duration(milliseconds: _timeoutMs + 1);

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

const StartState _a277 = (inUse: 'A277', inDoubt: false, silent: false);
const StartState _a277InDoubt = (inUse: 'A277', inDoubt: true, silent: false);

class _Rig {
  _Rig({int budget = 5, DateTime Function()? clock, int Function(int)? airtime})
      : svc = MessageRetryService(clock: clock) {
    svc.initialize(RetryServiceConfig(
      // As the connector does: wait for a quiet radio, then send only a
      // copy that is still wanted.
      sendMessage: (_, text, attempt, ts) async {
        if (quietWait > Duration.zero) await Future<void>.delayed(quietWait);
        if (!svc.awaitsAck(_bob.publicKeyHex, ts, text, attempt)) {
          skipped++;
          return;
        }
        sends.add((text: text, attempt: attempt, ts: ts));
        // As the connector says how each try went: a MeshTrax DM or not.
        if (meshTrax) {
          svc.noteSentVia(_bob.publicKeyHex, ts, text, meshTrax: true);
        }
      },
      addMessage: (_, _) {},
      updateMessage: (m) => updates.add(m.waitingForRepeater),
      clearContactPath: (_) => kinds.add('flood'),
      setContactPath: (_, bytes, _, _) {
        written.add(_hex(bytes));
        kinds.add(_hex(bytes));
      },
      calculateTimeout: (_, bytes, {contact}) {
        timedFor.add(bytes);
        return _timeoutMs;
      },
      getSelfPublicKey: () => selfKey,
      pathHashByteWidth: () => 2,
      estimateAirtime: airtime ?? (_) => _airtimeMs,
      graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
      startState: () => state,
      tryStart: (first) => PathGraph.tryStartOf(state, first, (_) => false),
      hearsPassOnBy: (hop, width) {
        asked.add(_hex(hop));
        return hears;
      },
      askWhoHearsMe: () => discovers++,
      onPassedOn: (_, sel, {bool? counts, code, wire}) =>
          proofs.add(_hex(sel.pathBytes)),
      onAttemptResult: (_, sel, delivered, _, hopsHeard, {code, wire}) {
        reported.add((
          route: sel.useFlood ? 'flood' : _hex(sel.pathBytes),
          delivered: delivered,
          hopsHeard: hopsHeard,
        ));
        afterReport?.call();
      },
      onArrivedAfterAll: (_, sel, hops, {code, wire}) {
        arrived.add(_hex(sel.pathBytes));
        arrivedHops.add(hops);
      },
      debugLogService: log,
    ));
    svc.setMaxRetries(budget);
  }

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
  bool hears = true;
  // Whether each try goes as a MeshTrax DM, which carries its own number.
  bool meshTrax = false;
  int discovers = 0;
  // Pathfinder's start: the one in use, in doubt or silent.
  StartState state = _a277;
  // What Pathfinder says next, once it has been told how a try went.
  void Function()? afterReport;

  /// The try told failed next is the second failed try of A277 since it
  /// last proved itself: A277 is in doubt, and nobody proved since.
  void doubtAtReport() => afterReport = () => state = _a277InDoubt;

  // The packet size each ACK wait was worked out for.
  final timedFor = <int>[];
  final updates = <bool>[];
  Duration quietWait = Duration.zero;
  int skipped = 0;
  List<PathSelection> routes = [_home];
  final asked = <String>[];
  final sends = <({String text, int attempt, int ts})>[];
  final written = <String>[];
  // What each send went out as: its route, or a flood.
  final kinds = <String>[];
  final proofs = <String>[];
  final reported = <({String route, bool delivered, int? hopsHeard})>[];
  // The tries told failed whose ACK came after all, and the hops each was
  // told with.
  final arrived = <String>[];
  final arrivedHops = <int?>[];
  // The log the retry service writes, as the owner reads it.
  final log = AppDebugLogService()..setEnabled(true);
  // Silent tries whose message went again at once from another start.
  int get wentAgainAtOnce => log.entries
      .where((e) => e.message.contains('goes again at once'))
      .length;
  final MessageRetryService svc;

  int ackFor(int i) => MessageRetryService.computeExpectedAckHash(
      sends[i].ts, sends[i].attempt, sends[i].text, selfKey);

  void sentLast({bool flood = false, int? packetBytes}) =>
      svc.updateMessageFromSent(ackFor(sends.length - 1), 0,
          isFlood: flood, packetBytes: packetBytes);

  /// A repeater's copy of send [i], heard with [hopsLeft] still to go.
  void copyOf(int i, List<int> hopsLeft, {String? text}) => svc.noteOwnCopy(
      _bob.publicKeyHex,
      sends[i].ts,
      sends[i].attempt,
      utf8.encode(text ?? sends[i].text),
      hopsLeft,
      2);
}

final _bob = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xAA + i)),
  name: 'Bob',
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 11, 24),
);

/// A repeater is heard hearing this radio: a waiting message goes at once
/// (dm-rules.md, section 2, Waiting).
void _wake(_Rig r, FakeAsync async) {
  r.svc.noteHeardByRepeater();
  async.flushMicrotasks();
}

void main() {
  _Rig start(FakeAsync async, {bool hears = true, int budget = 5}) {
    final r = _Rig(budget: budget)..hears = hears;
    r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
    async.flushMicrotasks();
    r.sentLast();
    return r;
  }

  test('heard passed on: one copy is enough, and the wait for the ACK runs on',
      () {
    fakeAsync((async) {
      final r = start(async);
      expect(r.asked, ['a277'], reason: 'the first repeater of the route');
      async.elapse(const Duration(milliseconds: 900));
      r.copyOf(0, _afterA277);
      expect(r.proofs, [_hex(_home.pathBytes)]);

      async.elapse(_wait);
      expect(r.sends, hasLength(1));
      expect(r.reported, isEmpty);

      async.elapse(const Duration(milliseconds: _timeoutMs));
      expect(r.reported, [
        (route: _hex(_home.pathBytes), delivered: false, hopsHeard: 1),
      ]);
    });
  });

  test('not heard: it goes out once more as a new packet of the same try, '
      'under a number of its own', () {
    fakeAsync((async) {
      final r = start(async);
      async.elapse(_wait);
      async.flushMicrotasks();
      expect(r.sends, hasLength(2));
      expect((text: r.sends[1].text, ts: r.sends[1].ts),
          (text: r.sends[0].text, ts: r.sends[0].ts));
      expect(r.sends[1].attempt, 8,
          reason: "a number above the ladder's five, none of its tries used");
      expect(r.sends[1].attempt & 3, r.sends[0].attempt & 3,
          reason: 'its ACK still names the same try');
      expect(r.ackFor(1), r.ackFor(0));
      expect(r.log.entries.where((e) => e.message.startsWith('Try ')),
          hasLength(1), reason: 'a copy, not a new try');
      expect(r.reported, isEmpty, reason: 'the try is still running');
    });
  });

  test('the second copy is heard passed on: the try gets its full wait from '
      'there', () {
    fakeAsync((async) {
      final r = start(async);
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(const Duration(milliseconds: 800));
      r.copyOf(1, _afterA277);

      async.elapse(const Duration(milliseconds: _timeoutMs - 900));
      expect(r.reported, isEmpty, reason: 'counted from the second copy');
      async.elapse(const Duration(milliseconds: 200));
      expect(r.reported.single.hopsHeard, 1);
      expect(r.sends, hasLength(2), reason: 'never a third copy');
    });
  });

  // Rule audit, 2026-12-12: a delivery whose first repeater, listened for,
  // passed neither copy on was told to Pathfinder as carried by it, and so
  // proved that repeater hears this radio.
  test('not heard twice, then delivered: Pathfinder is told it was not heard',
      () {
    fakeAsync((async) {
      final r = start(async);
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(const Duration(milliseconds: 500));
      r.svc.handleAckReceived(r.ackFor(0), 1500);
      async.flushMicrotasks();
      expect(r.reported, [
        (route: _hex(_home.pathBytes), delivered: true, hopsHeard: 0),
      ]);
    });
  });

  // Owner, 2026-11-29: "On the first guess if we are wrong about where we
  // are ... we hear nothing repeated. ... It shouldn't count as a retry
  // over the mesh. Since the mesh never heard it." Field, 2026-11-30: in a
  // store a DM spent three routed tries and seven flood sends in two
  // minutes, and nothing had heard any of them. Owner, 2026-12-12, of a
  // repeater that hears the radio well but passes a send on unheard: "It
  // happens a lot." So one such try moves nothing (dm-rules.md, section 2,
  // A silent try does not count).
  test('not heard twice: the try does not count, and the message goes again '
      'from the one in use after the 5-second pause', () {
    fakeAsync((async) {
      final r = start(async);
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      expect(r.reported, [
        (route: _hex(_home.pathBytes), delivered: false, hopsHeard: 0),
      ], reason: 'Pathfinder hears of the repeater that did not hear');
      expect(r.sends, hasLength(2));

      async.elapse(
          const Duration(milliseconds: MessageRetryService.retryBackoffMs + 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(3), reason: 'no proof to wait for');
      expect(r.sends[2].attempt, 12,
          reason: 'the same try as a new packet, numbered above the '
              "ladder's five and its copy's 8: none of its tries is used");
      expect(r.written.last, _hex(_home.pathBytes));
      expect(r.updates, isNot(contains(true)), reason: 'never shown waiting');
    });
  });

  test('not heard twice, its start now in doubt: the message waits for a '
      'repeater that hears this radio', () {
    fakeAsync((async) {
      final r = start(async)..doubtAtReport();
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      expect(r.sends, hasLength(2));
      expect(r.updates.last, isTrue, reason: 'shown as waiting');

      // No next try by itself, however long.
      async.elapse(const Duration(minutes: 5));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2));

      r.svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(r.sends, hasLength(3));
      expect(r.sends.take(2).map((s) => s.attempt),
          isNot(contains(r.sends[2].attempt)),
          reason: 'woken, the next try: a new packet');
      expect(r.updates.last, isFalse);
    });
  });

  // Field, 2026-12-12: three DMs waited 47 s to 4 minutes after A277, which
  // never heard the radio, though AA77 had proved it does 10 to 22 s before.
  // F5EE,AA77 and A277,AA77 are links Pathfinder heard carry on the home
  // mesh.
  group('the start moved to a repeater that proved itself since', () {
    final fromF5ee = _route([0xF5, 0xEE, 0xAA, 0x77]);

    /// The first try goes, its two copies are not heard passed on, and its
    /// ACK wait runs out.
    void silent(_Rig r, FakeAsync async) {
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      async.flushMicrotasks();
    }

    /// Told of A277's silence, Pathfinder hands the start to F5EE, which
    /// proved it hears this radio after A277 last did.
    void f5eeTakesTheStart(_Rig r) => r.afterReport = () {
          r.state = (inUse: 'F5EE', inDoubt: false, silent: false);
          r.routes = [fromF5ee, _home];
        };

    // Third review, 2026-12-12: the original packet, passed on late by
    // A277, was credited to the route it was sent again on, and stopped
    // that send's watch.
    test('a late copy of the silent packet proves its own route, and the new '
        'one is still watched', () {
      fakeAsync((async) {
        final r = start(async);
        f5eeTakesTheStart(r);
        silent(r, async);
        expect(r.sends, hasLength(3), reason: 'again at once, from F5EE');
        r.sentLast();
        r.copyOf(0, _afterA277);
        expect(r.proofs, [_hex(_home.pathBytes)]);
        async.elapse(_wait);
        async.flushMicrotasks();
        expect(r.sends, hasLength(4),
            reason: 'the new packet was heard of by nobody: a second copy');
      });
    });

    // Final review, 2026-12-12: the earlier send's late copy proved its
    // first repeater, but its record stayed "never passed on", so its late
    // ACK was taken for a silent send's.
    test("a late copy of the silent packet: its late ACK is not a silent "
        "send's", () {
      fakeAsync((async) {
        final r = start(async);
        f5eeTakesTheStart(r);
        silent(r, async);
        expect(r.sends, hasLength(3), reason: 'again at once, from F5EE');
        r.sentLast();
        r.copyOf(0, _afterA277);
        r.svc.handleAckReceived(r.ackFor(0), 9000, wireAttempt: 0);
        async.flushMicrotasks();
        expect(r.arrived, [_hex(_home.pathBytes)]);
        expect(r.arrivedHops, [1]);
        async.elapse(const Duration(minutes: 30));
      });
    });

    // Second review, 2026-12-12: the route planned afresh started at the
    // silent repeater again, and went twice more on it at once.
    test('planned afresh, the route starts at the silent one again: it waits '
        'as before', () {
      fakeAsync((async) {
        final r = start(async);
        r.afterReport = () =>
            r.state = (inUse: 'F5EE', inDoubt: false, silent: false);
        silent(r, async);
        expect(r.sends, hasLength(2), reason: 'no new packet on A277');
        expect(r.updates.last, isTrue);
        expect(r.wentAgainAtOnce, 0);
      });
    });
  });

  test('nothing heard: a message whose start is in doubt keeps waiting', () {
    fakeAsync((async) {
      final r = start(async)..doubtAtReport();
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      async.elapse(const Duration(seconds: 31));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2));
      expect(r.updates.last, isTrue);
    });
  });

  // Field, 2026-11-30: inside a store the phone heard a repeater at 10 dB
  // that never heard the phone, and a waiting message went out again and
  // again.
  test('hearing a repeater does not wake a waiting message: this radio asks '
      'who hears it, once a minute at most', () {
    fakeAsync((async) {
      var now = DateTime(2026, 11, 30, 10);
      final r = _Rig(clock: () => now)..doubtAtReport();
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast();
      r.svc.noteRepeaterHeard();
      expect(r.discovers, 0, reason: 'nothing waits');
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);

      r.svc.noteRepeaterHeard();
      r.svc.noteRepeaterHeard();
      async.flushMicrotasks();
      expect(r.sends, hasLength(2), reason: 'heard is not heard by');
      expect(r.discovers, 1);
      now = now.add(const Duration(seconds: 59));
      r.svc.noteRepeaterHeard();
      expect(r.discovers, 1);
      now = now.add(const Duration(seconds: 2));
      r.svc.noteRepeaterHeard();
      expect(r.discovers, 2);
    });
  });

  test('no repeater hears this radio for the wait limit: the message fails',
      () {
    fakeAsync((async) {
      final r = start(async)..doubtAtReport();
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      async.elapse(MessageRetryService.parkLimit - const Duration(minutes: 1));
      expect(r.svc.hasPendingMessages, isTrue);
      async.elapse(const Duration(minutes: 2));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2));
      r.svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(r.sends, hasLength(2), reason: 'failed: not sent again');
    });
  });

  test('the last try waits too when nothing heard it', () {
    fakeAsync((async) {
      final r = start(async, budget: 1)..doubtAtReport();
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      expect(r.sends, hasLength(2), reason: 'once more, as a new packet');
      expect(r.reported.single.hopsHeard, 0);
      expect(r.updates.last, isTrue);
      _wake(r, async);
      expect(r.sends, hasLength(3));
    });
  });

  // Simulator, 2026-11-24: a message came in as the try went out, so the
  // second copy waited five seconds for a quiet radio. The try's ACK wait
  // ran out first, on one copy, and the copy then went out as the next try.
  test('the second copy waits for a quiet radio: the try waits with it', () {
    fakeAsync((async) {
      final r = start(async)..quietWait = const Duration(seconds: 12);
      async.elapse(_wait);
      async.elapse(const Duration(seconds: 11));
      expect(r.sends, hasLength(1));
      expect(r.reported, isEmpty, reason: 'the try is not over on one copy');

      async.elapse(const Duration(seconds: 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2));
      expect(r.sends[1].attempt, 8, reason: 'a new packet of the same try');
      r.quietWait = Duration.zero;
      r.sentLast();
      r.copyOf(1, _afterA277);
      async.elapse(const Duration(milliseconds: _timeoutMs - 100));
      expect(r.reported, isEmpty, reason: 'its ACK wait starts with the copy');
    });
  });

  test('a copy still waiting when its try ends is not sent: it would pass '
      'for the next try, and one unheard copy says nothing', () {
    fakeAsync((async) {
      final r = start(async)..quietWait = const Duration(seconds: 19);
      async.elapse(_wait);
      // The radio never takes the copy: the try ends on its safety timer.
      async.elapse(const Duration(seconds: 15));
      expect(r.reported, isEmpty);
      r.quietWait = Duration.zero;

      async.elapse(const Duration(seconds: 4));
      async.flushMicrotasks();
      expect(r.skipped, 1, reason: 'the copy came out of its wait too late');
      async.elapse(const Duration(seconds: 2));
      async.flushMicrotasks();
      expect(r.sends.map((s) => s.attempt), [0, 1]);
    });
  });

  // Bob hears C0DE too, which A277 reaches through 1000: links Pathfinder
  // heard carry on the home mesh.
  group('the next route ends at another repeater', () {
    const elsewhere = PathSelection(
      pathBytes: [0xA2, 0x77, 0x10, 0x00, 0xC0, 0xDE],
      hopCount: 3,
      hashSize: 2,
      useFlood: false,
      source: RouteSource.graph,
      estDelivery: 0.3,
    );

    _Rig begin(FakeAsync async) {
      final r = _Rig()..routes = [_home, elsewhere];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast();
      return r;
    }

    void nextTry(FakeAsync async) {
      async.elapse(
          const Duration(milliseconds: MessageRetryService.retryBackoffMs));
      async.flushMicrotasks();
    }

    // dm-rules.md, section 2: heard passed on, its missing ACK counts
    // nothing against its start, and whether it arrived is not known. The
    // ladder goes on in the chooser's order: the best route again.
    test('heard passed on and no ACK: the best route, likely to work, goes '
        'again before the other repeater', () {
      fakeAsync((async) {
        final r = begin(async);
        r.copyOf(0, _afterA277);
        async.elapse(const Duration(milliseconds: _timeoutMs + 1));
        nextTry(async);
        expect(r.written.last, _hex(_home.pathBytes));
      });
    });

    test('not heard passing on either copy: nothing of the route was tried, '
        'so it goes again after the pause', () {
      fakeAsync((async) {
        final r = begin(async);
        async.elapse(_wait);
        async.flushMicrotasks();
        r.sentLast();
        async.elapse(_unanswered);
        nextTry(async);
        expect(r.sends, hasLength(3), reason: 'one silent try moves nothing');
        expect(r.written.last, _hex(_home.pathBytes));
      });
    });

    test('after the pause, the route is planned afresh from what Pathfinder '
        'knows now', () {
      fakeAsync((async) {
        final r = begin(async);
        async.elapse(_wait);
        async.flushMicrotasks();
        r.sentLast();
        async.elapse(_unanswered);
        // In the pause Pathfinder came to rank the other way first.
        r.routes = [elsewhere, _home];
        nextTry(async);
        expect(r.written.last, _hex(elsewhere.pathBytes));
      });
    });
  });

  // Field, 2026-12-01 21:22: A277 passed the second copy on 1.66 s after
  // the radio took it, 0.23 s after the wait for it ran out. The try was
  // given up, the phone asked which repeaters hear it just as the ACK was
  // due back, and the DM arrived at once but was shown delivered 36 s
  // later. 2026-12-02 05:36, on 1.12.1: the same, 47 ms late.
  test('not heard twice, then heard late: the try counts, its ACK wait '
      'starts again from there, and it never waits for a repeater', () {
    fakeAsync((async) {
      final r = start(async);
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_wait);
      expect(r.reported, isEmpty,
          reason: 'only a guess while its ACK can still come');
      expect(r.updates.where((waiting) => waiting), isEmpty);

      async.elapse(const Duration(milliseconds: 230));
      r.copyOf(1, _afterA277);
      expect(r.proofs, [_hex(_home.pathBytes)]);
      async.elapse(const Duration(milliseconds: _timeoutMs - 100));
      expect(r.reported, isEmpty, reason: 'its ACK wait starts at the pass-on');

      async.elapse(const Duration(milliseconds: 200));
      expect(r.reported.single.hopsHeard, 1,
          reason: 'the mesh carried it: it is one of the tries');
      async.elapse(
          const Duration(milliseconds: MessageRetryService.retryBackoffMs));
      async.flushMicrotasks();
      expect(r.sends.map((s) => s.attempt), [0, 8, 1],
          reason: 'the next try, not this one again');
      expect(r.updates.where((waiting) => waiting), isEmpty);
    });
  });

  test('heard passed on while its second copy waits for a quiet radio: the '
      'copy is not sent, and the ACK wait runs from the pass-on', () {
    fakeAsync((async) {
      final r = start(async)..quietWait = const Duration(seconds: 4);
      async.elapse(_wait);
      async.elapse(const Duration(seconds: 1));
      r.copyOf(0, _afterA277);
      async.elapse(const Duration(seconds: 3));
      async.flushMicrotasks();
      expect(r.skipped, 1, reason: 'no longer needed');
      expect(r.sends, hasLength(1));

      async.elapse(const Duration(milliseconds: _timeoutMs - 3200));
      expect(r.reported, isEmpty);
      async.elapse(const Duration(milliseconds: 300));
      expect(r.reported.single.hopsHeard, 1);
    });
  });

  // Field, 2026-12-01: a 58-byte MeshTrax DM was watched for as long as a
  // 26-byte standard DM takes.
  test('the waits are sized from the packet that went: a MeshTrax DM gives '
      'its own size', () {
    fakeAsync((async) {
      final r = _Rig(airtime: (bytes) => bytes * 5);
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast(packetBytes: 58);
      expect(r.timedFor, [58], reason: 'its ACK wait too');

      final standard = txtMsgPacketBytes(2, hops: 4);
      final short = TimeoutHelper.passOnWaitMs(standard * 5);
      final long = TimeoutHelper.passOnWaitMs(58 * 5);
      async.elapse(Duration(milliseconds: short + 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(1), reason: 'its packet takes longer');
      async.elapse(Duration(milliseconds: long - short));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2));
    });
  });

  test('a standard DM is sized as the radio builds it, path and all', () {
    fakeAsync((async) {
      final r = start(async);
      expect(r.timedFor, [txtMsgPacketBytes(2, hops: 4)]);
    });
  });

  // Review, 2026-12-02: an echo of a flood to someone whose key starts
  // with the same byte counted for a routed try nobody passed on.
  test('an echo of a flood is never taken for a routed try', () {
    fakeAsync((async) {
      final r = start(async)..doubtAtReport();
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_wait);
      r.svc.noteOwnFloodEcho(_bob.publicKey[0]);
      async.elapse(const Duration(milliseconds: _timeoutMs));
      expect(r.reported.single.hopsHeard, 0);
      expect(r.updates.last, isTrue, reason: 'waiting for a repeater');
    });
  });

  // Review, 2026-12-02: a text too long for the radio's fifth try is sent
  // again under its own number. Owner, 2026-12-18: no packet twice. A copy
  // of it would be the same bytes, so it goes none, and its one send,
  // unheard and unanswered, is a silent try, told as one: told nothing, it
  // went again and again as the same bytes.
  test('a text too long for a number of its own goes no copy: its one send '
      'unheard is a silent try, and a parked try sent again is not a copy',
      () {
    fakeAsync((async) {
      final long = 'a' * 160;
      final r = _Rig()..doubtAtReport();
      r.svc.sendMessageWithRetry(contact: _bob, text: long);
      async.flushMicrotasks();
      r.sentLast(packetBytes: 90);
      bool copy() => r.svc.isCopy(_bob.publicKeyHex, r.sends[0].ts, long);
      expect(copy(), isFalse);

      async.elapse(_wait);
      async.flushMicrotasks();
      expect(r.sends, hasLength(1), reason: 'no copy: the same bytes');
      expect(copy(), isFalse);

      async.elapse(_unanswered);
      expect(r.reported, [
        (route: _hex(_home.pathBytes), delivered: false, hopsHeard: 0),
      ], reason: 'Pathfinder hears of the repeater that did not hear');
      expect(r.updates.last, isTrue, reason: 'its start in doubt: it waits');
      _wake(r, async);
      expect(r.sends, hasLength(2));
      expect(r.sends[1].attempt, 1,
          reason: 'woken, the next try: a new packet');
      expect(copy(), isFalse, reason: 'a new packet all the same');
    });
  });

  // Owner, 2026-12-18: a MeshTrax DM carries its own try number, so it
  // always goes as new bytes, a text at the box's limit too. A standard DM
  // too long for the radio's tail byte goes once a try: where it would go
  // again, the try is over and the ladder moves on.
  group('a text too long for the tail byte', () {
    test('as a MeshTrax DM, its copy goes under a number of its own', () {
      fakeAsync((async) {
        final long = 'a' * 160;
        final r = _Rig()..meshTrax = true;
        r.svc.sendMessageWithRetry(contact: _bob, text: long);
        async.flushMicrotasks();
        r.sentLast(packetBytes: 90);
        async.elapse(_wait);
        async.flushMicrotasks();
        expect(r.sends, hasLength(2), reason: 'not heard passed on: a copy');
        expect(r.sends[1].attempt, isNot(r.sends[0].attempt),
            reason: 'new bytes');
        expect(r.sends[1].attempt & 3, r.sends[0].attempt & 3,
            reason: 'the same try');
      });
    });

    test('as a standard DM, a silent try is never sent again: the next try '
        'goes instead', () {
      fakeAsync((async) {
        final long = 'a' * 160;
        final r = _Rig();
        r.svc.sendMessageWithRetry(contact: _bob, text: long);
        async.flushMicrotasks();
        r.sentLast(packetBytes: 90);
        async.elapse(_wait);
        async.flushMicrotasks();
        async.elapse(_unanswered);
        async.elapse(const Duration(
            milliseconds: MessageRetryService.retryBackoffMs + 1));
        async.flushMicrotasks();
        expect(r.sends, hasLength(2));
        expect(r.sends[1].attempt, 1, reason: 'the next try, new bytes');
      });
    });

    test('as a standard DM, its last try woken from a wait is not sent '
        'again: the ladder is spent, and it fails', () {
      fakeAsync((async) {
        final long = 'a' * 160;
        final r = _Rig(budget: 1)..doubtAtReport();
        r.svc.sendMessageWithRetry(contact: _bob, text: long);
        async.flushMicrotasks();
        r.sentLast(packetBytes: 90);
        async.elapse(_wait);
        async.flushMicrotasks();
        async.elapse(_unanswered);
        expect(r.updates.last, isTrue, reason: 'its start in doubt: it waits');
        _wake(r, async);
        expect(r.sends, hasLength(1), reason: 'never the same bytes again');
        expect(r.svc.isSendingTo(_bob.publicKeyHex), isFalse,
            reason: 'failed: the next message to Bob may go');
      });
    });
  });

  test('its ACK still counts after the try was called over', () {
    fakeAsync((async) {
      final r = start(async);
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      r.svc.handleAckReceived(r.ackFor(0), 6000);
      async.flushMicrotasks();
      expect(r.arrived, [_hex(_home.pathBytes)],
          reason: 'told it failed: the failure is taken back');
      expect(r.reported.map((e) => e.delivered), [false]);
      async.elapse(const Duration(seconds: 30));
      expect(r.sends, hasLength(2), reason: 'delivered: no further try');
    });
  });

  group('a try told failed, then sent again after the wait', () {
    _Rig resent(FakeAsync async) {
      final r = start(async)..doubtAtReport();
      async.elapse(_wait);
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      async.flushMicrotasks();
      _wake(r, async);
      async.elapse(const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(3), reason: 'a new packet');
      r.sentLast();
      return r;
    }

    // The new packet's ACK code is the old one's: only the try a MeshTrax
    // ACK names tells them apart.
    test('an ACK that names no try is taken for the new packet: a delivery '
        'of its own', () {
      fakeAsync((async) {
        final r = resent(async);
        expect(r.ackFor(2), isNot(r.ackFor(0)),
            reason: 'woken, the next try: an ACK of its own');
        r.svc.handleAckReceived(r.ackFor(2), 3000);
        async.flushMicrotasks();
        expect(r.arrived, isEmpty);
        expect(r.reported.map((e) => e.delivered), [false, true]);
      });
    });

    test('after a wait of more than 15 minutes, too', () {
      fakeAsync((async) {
        final r = _Rig(clock: async.getClock(DateTime(2026, 12, 12, 9)).now)
          ..hears = true
          ..doubtAtReport();
        r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
        async.flushMicrotasks();
        r.sentLast();
        async.elapse(_wait);
        async.flushMicrotasks();
        r.sentLast();
        async.elapse(_unanswered);
        async.flushMicrotasks();
        async.elapse(const Duration(minutes: 16));
        // Any ACK sweeps ACK codes over 15 minutes old: not those of a
        // message still on its way (second review, 2026-12-12).
        r.svc.handleAckReceived(0x01020304, 500);
        _wake(r, async);
        async.elapse(const Duration(milliseconds: 1));
        async.flushMicrotasks();
        expect(r.sends, hasLength(3));
        r.sentLast();
        r.svc.handleAckReceived(r.ackFor(0), 30000,
            exactWire: r.sends[0].attempt);
        async.flushMicrotasks();
        expect(r.arrived, [_hex(_home.pathBytes)]);
      });
    });

    // Third review, 2026-12-12: a firmware ACK heard on the air carries
    // its attempt byte, 3 or below for a first send.
    test('an ACK heard on the air with the byte of the first send takes its '
        'failure back', () {
      fakeAsync((async) {
        final r = resent(async);
        r.svc.handleAckReceived(r.ackFor(0), 30000,
            wireAttempt: r.sends[0].attempt);
        async.flushMicrotasks();
        expect(r.arrived, [_hex(_home.pathBytes)]);
      });
      fakeAsync((async) {
        final r = resent(async);
        r.svc.handleAckReceived(r.ackFor(2), 3000,
            wireAttempt: r.sends[2].attempt);
        async.flushMicrotasks();
        expect(r.arrived, isEmpty, reason: "the new packet's own byte");
      });
    });

    // Third review, 2026-12-12: a silent send told when it fell silent was
    // told again when the message failed, a second silence for one send.
    test('a silent send is told once, whatever ends the message', () {
      fakeAsync((async) {
        final r = start(async)..doubtAtReport();
        async.elapse(_wait);
        async.flushMicrotasks();
        r.sentLast();
        async.elapse(_unanswered);
        async.flushMicrotasks();
        expect(r.reported, hasLength(1));
        async.elapse(MessageRetryService.parkLimit +
            MessageRetryService.lateAckGrace +
            const Duration(minutes: 1));
        async.flushMicrotasks();
        expect(r.reported, hasLength(1));
      });
    });

    test('an ACK that names the try told failed takes its failure back', () {
      fakeAsync((async) {
        final r = resent(async);
        r.svc.handleAckReceived(r.ackFor(0), 30000,
            exactWire: r.sends[0].attempt);
        async.flushMicrotasks();
        expect(r.arrived, [_hex(_home.pathBytes)]);
        expect(r.reported.map((e) => e.delivered), [false]);
      });
    });
  });

  test('the last repeater heard too: two hops carried it, proved once', () {
    fakeAsync((async) {
      final r = start(async);
      r.copyOf(0, _afterA277);
      r.copyOf(0, const []);
      r.copyOf(0, _afterA277);
      expect(r.proofs, hasLength(1));
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      expect(r.reported.single.hopsHeard, 2);
    });
  });

  test('only the last repeater heard: the first heard this radio all the same',
      () {
    fakeAsync((async) {
      final r = start(async);
      r.copyOf(0, const []);
      expect(r.proofs, hasLength(1));
      async.elapse(_wait);
      expect(r.sends, hasLength(1));
    });
  });

  test('a repeater not heard lately is not listened for', () {
    fakeAsync((async) {
      final r = start(async, hears: false);
      async.elapse(_wait);
      async.flushMicrotasks();
      expect(r.sends, hasLength(1));
      async.elapse(const Duration(milliseconds: _timeoutMs));
      expect(r.reported.single.hopsHeard, isNull);
    });
  });

  test('a route of 1-byte codes is not listened for: too many repeaters '
      'share one', () {
    fakeAsync((async) {
      final r = _Rig()
        ..routes = [
          const PathSelection(
            pathBytes: [0xA2, 0xAA],
            hopCount: 2,
            hashSize: 1,
            useFlood: false,
            source: RouteSource.graph,
            estDelivery: 0.6,
          ),
        ];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast();
      async.elapse(_unanswered);
      async.flushMicrotasks();
      expect(r.asked, isEmpty);
      expect(r.sends, hasLength(1));
    });
  });

  test('a copy that is not this try is not counted', () {
    fakeAsync((async) {
      final r = start(async);
      r.copyOf(0, const [0xBE, 0xEF]); // not the rest of its route
      r.copyOf(0, _home.pathBytes); // nobody has passed it on yet
      r.copyOf(0, _afterA277, text: 'ho'); // another text
      r.svc.noteOwnCopy(_bob.publicKeyHex, r.sends[0].ts + 1,
          r.sends[0].attempt, utf8.encode('hi'), _afterA277, 2);
      r.svc.noteOwnCopy(_bob.publicKeyHex, r.sends[0].ts, 1,
          utf8.encode('hi'), _afterA277, 2);
      r.svc.noteOwnCopy(_bob.publicKeyHex, r.sends[0].ts, r.sends[0].attempt,
          utf8.encode('hi'), const [0x77], 1);
      expect(r.proofs, isEmpty);
      async.elapse(_wait);
      async.flushMicrotasks();
      expect(r.sends, hasLength(2));
    });
  });

  test('a delivered try says whether its first repeater was heard', () {
    fakeAsync((async) {
      final r = start(async);
      r.copyOf(0, _afterA277);
      r.svc.handleAckReceived(r.ackFor(0), 1500);
      async.flushMicrotasks();
      expect(r.reported, [
        (route: _hex(_home.pathBytes), delivered: true, hopsHeard: 1),
      ]);
    });
  });
}
