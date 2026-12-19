import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/helpers/timeout_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:path_graph/path_graph.dart' show PathGraph, StartState;

// The tries follow Pathfinder's start: the one in use, in doubt or silent
// (dm-rules.md, section 2). One silent try moves nothing; a second puts the
// one in use in doubt; another repeater that proved itself since takes the
// start, and the message goes again at once from it.
//
// The repeaters and links are the home mesh as Pathfinder recorded it on
// 2026-12-02: A277 hears this radio at +11 dB, F5EE, BEEF and 1000 have
// proved they hear it too, and Bob hears AA77 best and 1000 as well. Every
// link below is one Pathfinder heard carry.

PathSelection _route(List<int> bytes, {double est = 0.6}) => PathSelection(
  pathBytes: bytes,
  hopCount: bytes.length ~/ 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: est,
);

final _home = _route([0xA2, 0x77, 0xAA, 0x77]);
final _fromF5ee = _route([0xF5, 0xEE, 0xAA, 0x77]);
final _from1000 = _route([0x10, 0x00, 0xAA, 0x77]);
final _fromBeef = _route([0xBE, 0xEF, 0xAA, 0x77]);
final _viaBeef = _route([0xA2, 0x77, 0xBE, 0xEF, 0xAA, 0x77]);
const _afterA277 = [0xAA, 0x77];
const _timeoutMs = 9000;
const _airtimeMs = 300;
final _wait = Duration(
  milliseconds: TimeoutHelper.passOnWaitMs(_airtimeMs) + 1,
);
const _unanswered = Duration(milliseconds: _timeoutMs + 1);
const _pause = Duration(milliseconds: MessageRetryService.retryBackoffMs);

const StartState _a277 = (inUse: 'A277', inDoubt: false, silent: false);
const StartState _a277InDoubt = (inUse: 'A277', inDoubt: true, silent: false);

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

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
  _Rig(FakeAsync async, {int budget = 5})
    : svc = MessageRetryService(
        clock: () => DateTime(2026, 12, 16, 9).add(async.elapsed),
      ) {
    svc.initialize(
      RetryServiceConfig(
        sendMessage: (_, text, attempt, ts) =>
            sends.add((text: text, attempt: attempt, ts: ts)),
        addMessage: (_, _) {},
        updateMessage: (m) {
          updates.add(m.waitingForRepeater);
          statuses.add(m.status);
        },
        clearContactPath: (_) => kinds.add('flood'),
        setContactPath: (_, bytes, _, _) {
          written.add(_hex(bytes));
          kinds.add(_hex(bytes));
        },
        calculateTimeout: (_, _, {contact}) => _timeoutMs,
        getSelfPublicKey: () => selfKey,
        pathHashByteWidth: () => 2,
        estimateAirtime: (_) => _airtimeMs,
        graphRoutes: (_, {bool Function(int)? oneChanceFor}) {
          // One chance, or two, on the home route's 4 bytes.
          chances.add(oneChanceFor?.call(_home.pathBytes.length) ?? false);
          return routes;
        },
        startState: () => state,
        tryStart: (first) =>
            PathGraph.tryStartOf(state, first, doubted.contains),
        sendsMeshTrax: (_) => meshTrax,
        oneChance: (contact, textBytes, routeBytes, attempt) =>
            oneChanceFor?.call(textBytes, routeBytes, attempt) ?? false,
        hearsPassOnBy: (_, _) => hears,
        askWhoHearsMe: () => discovers++,
        onPassedOn: (_, sel, {bool? counts, code, wire}) =>
            passOns.add((route: _hex(sel.pathBytes), counts: counts)),
        onAttemptResult: (_, sel, delivered, _, hopsHeard, {code, wire}) {
          reported.add((
            route: sel.useFlood ? 'flood' : _hex(sel.pathBytes),
            delivered: delivered,
            hopsHeard: hopsHeard,
          ));
          afterReport?.call();
        },
        debugLogService: log,
      ),
    );
    svc.setMaxRetries(budget);
  }

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
  final MessageRetryService svc;
  StartState state = _a277;
  // Pathfinder's outgoing repeaters in doubt, by code.
  final doubted = <String>{};
  // Whether DMs to Bob go as MeshTrax's own packets.
  bool meshTrax = false;
  List<PathSelection> routes = [_home];
  bool hears = true;
  // The connector's answer: the try goes as a standard DM with one chance.
  bool Function(int textBytes, int routeBytes, int attempt)? oneChanceFor;
  // What Pathfinder says next, once it has been told how a try went.
  void Function()? afterReport;
  int discovers = 0;
  // The log the retry service writes, as the owner reads it.
  final log = AppDebugLogService()..setEnabled(true);
  // Silent tries whose message went again at once from another start.
  int get wentAgainAtOnce => log.entries
      .where((e) => e.message.contains('goes again at once'))
      .length;
  final chances = <bool>[];
  final sends = <({String text, int attempt, int ts})>[];
  final updates = <bool>[];
  final statuses = <MessageStatus>[];
  final written = <String>[];
  final kinds = <String>[];
  final passOns = <({String route, bool? counts})>[];
  final reported = <({String route, bool delivered, int? hopsHeard})>[];

  int ackFor(int i) => MessageRetryService.computeExpectedAckHash(
    sends[i].ts,
    sends[i].attempt,
    sends[i].text,
    selfKey,
  );

  void sentLast({bool flood = false}) =>
      svc.updateMessageFromSent(ackFor(sends.length - 1), 0, isFlood: flood);

  void copyOf(int i, List<int> hopsLeft) => svc.noteOwnCopy(
    _bob.publicKeyHex,
    sends[i].ts,
    sends[i].attempt,
    utf8.encode(sends[i].text),
    hopsLeft,
    2,
  );
}

_Rig _start(FakeAsync async, {String text = 'hi'}) {
  final r = _Rig(async);
  r.svc.sendMessageWithRetry(contact: _bob, text: text);
  async.flushMicrotasks();
  r.sentLast();
  return r;
}

/// The try in flight is not heard passed on, nor its one copy, and its ACK
/// wait runs out.
void _silent(_Rig r, FakeAsync async) {
  async.elapse(_wait);
  async.flushMicrotasks();
  r.sentLast();
  async.elapse(_unanswered);
  async.flushMicrotasks();
}

void main() {
  test('one silent try moves nothing: after the 5-second pause the message '
      'goes again from the one in use, with no Discover', () {
    fakeAsync((async) {
      final r = _start(async);
      _silent(r, async);
      expect(
        r.reported.single.hopsHeard,
        0,
        reason: 'Pathfinder hears of the silence at once',
      );
      expect(r.sends, hasLength(2), reason: 'the try and its one copy');

      async.elapse(_pause - const Duration(milliseconds: 100));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2), reason: 'nothing goes in the pause');
      async.elapse(const Duration(milliseconds: 200));
      async.flushMicrotasks();
      expect(
        r.sends,
        hasLength(3),
        reason: 'it goes again after the pause, with no proof to wait for',
      );
      expect(r.written.last, _hex(_home.pathBytes));
      expect(
        r.sends[2].attempt,
        isNot(r.sends[0].attempt),
        reason: 'a new packet',
      );
      expect(r.discovers, 0);
      expect(r.updates, isNot(contains(true)), reason: 'never shown waiting');
    });
  });

  test('a second failed try puts the one in use in doubt: one Discover in the '
      'pause, then the message waits, and a proof sends it at once', () {
    fakeAsync((async) {
      final r = _start(async);
      r.afterReport = () => r.state = _a277InDoubt;
      _silent(r, async);
      async.elapse(_pause + const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(r.discovers, 1, reason: 'asked in the pause');
      expect(r.sends, hasLength(2), reason: 'nobody answered: it waits');

      async.elapse(const Duration(minutes: 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2));
      expect(r.updates.last, isTrue, reason: 'shown waiting');

      r.svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(r.sends, hasLength(3), reason: 'a proof ends the wait at once');
      expect(r.written.last, _hex(_home.pathBytes));
    });
  });

  // Owner, 2026-12-18: "wake only from a proved start". A new DM queued
  // behind one waiting, or a DM from the contact, sent it at once through
  // A277 in doubt, with no proof and no Discover.
  group('a message waiting while the one in use is in doubt', () {
    _Rig waiting(FakeAsync async) {
      final r = _start(async);
      r.afterReport = () => r.state = _a277InDoubt;
      _silent(r, async);
      async.elapse(_pause + const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(2), reason: 'nobody answered: it waits');
      expect(r.updates.last, isTrue);
      return r;
    }

    test('a new DM to them leaves it waiting, and queues behind it', () {
      fakeAsync((async) {
        final r = waiting(async);
        r.svc.sendMessageWithRetry(contact: _bob, text: 'and another');
        async.flushMicrotasks();
        expect(r.sends, hasLength(2), reason: 'nothing through A277 in doubt');
        expect(r.updates.last, isTrue, reason: 'still shown waiting');
      });
    });

    test('a DM from them leaves it waiting; the ask once a minute goes on, '
        'and an answer sends it', () {
      fakeAsync((async) {
        final r = waiting(async);
        r.svc.noteHeardFrom(_bob.publicKeyHex);
        async.flushMicrotasks();
        expect(r.sends, hasLength(2), reason: 'nothing through A277 in doubt');
        final asked = r.discovers;
        async.elapse(const Duration(minutes: 1));
        async.flushMicrotasks();
        expect(r.discovers, asked + 1);
        expect(r.sends, hasLength(2));
        r.state = _a277;
        r.svc.noteHeardByRepeater();
        async.flushMicrotasks();
        expect(r.sends, hasLength(3), reason: 'A277 answered: it goes');
        expect(r.written.last, _hex(_home.pathBytes));
      });
    });

    test('once A277 proved itself again, a DM from them sends it at once', () {
      fakeAsync((async) {
        final r = waiting(async);
        r.state = _a277;
        r.svc.noteHeardFrom(_bob.publicKeyHex);
        async.flushMicrotasks();
        expect(r.sends, hasLength(3));
      });
    });
  });

  // Simulator, 2026-12-18, A5 seed 2: A277 answered a Discover at +12 dB;
  // 36 s later Ann walked into a store, where no repeater hears her. Two
  // tries through A277 went unheard and put it in doubt, the flood after
  // them too, and the answer from before them still let every try go on:
  // the ladder was spent and the DM failed. A proof from before the failed
  // tries that put a repeater in doubt says nothing of now (dm-rules.md,
  // "Doubt").
  test('an answer, then two tries at A277 and a flood nobody passed on: the '
      'message waits, and does not fail', () {
    fakeAsync((async) {
      // A277 answered: in use, proved, neither in doubt nor silent.
      final r = _Rig(async, budget: 4)..state = _a277;
      r.svc.noteRepeaterHeard();
      var told = 0;
      r.afterReport = () {
        if (++told >= 2) r.state = _a277InDoubt;
      };
      r.svc.sendMessageWithRetry(contact: _bob, text: 'in the store');
      async.flushMicrotasks();
      // Nobody passes anything on, and no ACK comes: each send is taken.
      var taken = 0;
      for (var i = 0; i < 4 * 180; i++) {
        if (r.sends.length > taken) {
          taken = r.sends.length;
          r.sentLast(flood: r.kinds.last == 'flood');
        }
        async.elapse(const Duration(milliseconds: 250));
        async.flushMicrotasks();
      }
      expect(told, greaterThanOrEqualTo(2), reason: 'A277 is in doubt');
      expect(r.statuses, isNot(contains(MessageStatus.failed)));
      expect(r.updates.last, isTrue, reason: 'it waits for a repeater');
      expect(r.discovers, greaterThan(0), reason: 'and asks who hears it');
    });
  });

  // dm-rules.md:162, "A silent try does not count": with no answer the
  // message waits, "unless the one in use is silent: then the try floods
  // at once"; dm-rules.md:98: "A silent one starts nothing".
  test('a silent try that leaves the one in use silent: one Discover in the '
      'pause, and with no answer the try floods, never shown waiting', () {
    fakeAsync((async) {
      final r = _start(async);
      r.afterReport = () {
        r.state = (inUse: 'A277', inDoubt: true, silent: true);
        r.routes = const [];
      };
      _silent(r, async);
      expect(r.discovers, 1, reason: 'asked in the pause');
      expect(r.sends, hasLength(2));

      async.elapse(_pause + const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(3), reason: 'nobody answered: it floods');
      expect(r.kinds.last, 'flood');
      expect(r.updates, isNot(contains(true)));
    });
  });

  // Field, 2026-12-12: three DMs waited 47 s to 4 minutes after A277 while
  // AA77 had proved itself 10 to 22 s before.
  group('the start moved to a repeater that proved itself since', () {
    test('the message goes again at once from it, asks nothing, and is never '
        'shown waiting', () {
      fakeAsync((async) {
        final r = _start(async);
        r.afterReport = () {
          r.state = (inUse: 'F5EE', inDoubt: false, silent: false);
          r.routes = [_fromF5ee, _home];
        };
        _silent(r, async);
        expect(r.sends, hasLength(3), reason: 'at once, not after the pause');
        expect(r.written.last, _hex(_fromF5ee.pathBytes));
        expect(
          r.sends[2].attempt,
          isNot(r.sends[0].attempt),
          reason: 'a new packet',
        );
        expect(r.wentAgainAtOnce, 1);
        expect(r.discovers, 0, reason: "F5EE's proof answers it");
        expect(r.updates, isNot(contains(true)));
      });
    });

    test('twice at most, then it waits', () {
      fakeAsync((async) {
        final r = _start(async);
        final moves = [
          ('F5EE', [_fromF5ee, _home]),
          ('1000', [_from1000, _fromF5ee, _home]),
          ('BEEF', [_fromBeef]),
        ];
        var move = 0;
        r.afterReport = () {
          final (start, routes) = moves[move++];
          r.state = (inUse: start, inDoubt: false, silent: false);
          r.routes = routes;
        };
        _silent(r, async);
        expect(r.sends, hasLength(3), reason: 'F5EE at once');
        r.sentLast();
        _silent(r, async);
        expect(r.sends, hasLength(5), reason: '1000 at once');
        expect(r.written.last, _hex(_from1000.pathBytes));
        r.sentLast();
        _silent(r, async);
        async.elapse(_pause + const Duration(seconds: 1));
        async.flushMicrotasks();
        expect(r.sends, hasLength(6), reason: 'the third silence waits');
        expect(r.wentAgainAtOnce, 2);
        expect(r.updates.last, isTrue);
      });
    });

    // Final review, 2026-12-12: the second reroute went straight back to
    // the repeater whose silence caused the first.
    test('never back to a start silent for this message: planned afresh from '
        'A277 again, it waits', () {
      fakeAsync((async) {
        final r = _start(async);
        r.afterReport = () {
          r.state = (inUse: 'F5EE', inDoubt: false, silent: false);
          r.routes = [_home, _fromF5ee];
        };
        _silent(r, async);
        expect(r.sends, hasLength(2), reason: 'no new packet on A277');
        expect(r.wentAgainAtOnce, 0);
        expect(r.updates.last, isTrue);
      });
    });
  });

  // Owner's decision, 2026-12-17: a backup that no longer heard this
  // radio, while it still heard the backup, had each silent try given back,
  // so the DM went through it again every 25 seconds without end. A try
  // that would start at a repeater in doubt behind the one in use asks
  // first and, with no answer, waits (dm-rules.md, "Doubt"). A277 has no
  // route to Bob here; 1000 proved it hears this radio after A277 last did.
  group('a backup in doubt behind the one in use', () {
    _Rig startOn1000(FakeAsync async) {
      final r = _Rig(async)..routes = [_from1000];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'On my way');
      async.flushMicrotasks();
      r.sentLast();
      r.afterReport = () => r.doubted.add('1000');
      _silent(r, async);
      async.elapse(_pause + const Duration(milliseconds: 1));
      async.flushMicrotasks();
      return r;
    }

    test('a first silent try at it moves nothing: again after the pause, '
        'with no Discover', () {
      fakeAsync((async) {
        final r = _Rig(async)..routes = [_from1000];
        r.svc.sendMessageWithRetry(contact: _bob, text: 'On my way');
        async.flushMicrotasks();
        r.sentLast();
        _silent(r, async);
        async.elapse(_pause + const Duration(milliseconds: 1));
        async.flushMicrotasks();
        expect(r.sends, hasLength(3));
        expect(r.written.last, _hex(_from1000.pathBytes));
        expect(r.discovers, 0);
      });
    });

    test('once in doubt: one Discover in the pause, then the message waits '
        'and goes no more', () {
      fakeAsync((async) {
        final r = startOn1000(async);
        expect(r.discovers, 1, reason: 'asked when the pause ended');
        expect(r.sends, hasLength(2), reason: 'nobody answered: it waits');
        expect(r.updates.last, isTrue, reason: 'shown waiting');
        async.elapse(const Duration(minutes: 5));
        async.flushMicrotasks();
        expect(r.sends, hasLength(2), reason: 'never again every 25 seconds');
      });
    });

    test('the one in use answers: the backup is out of the start, and the '
        'message floods at once', () {
      fakeAsync((async) {
        final r = startOn1000(async);
        r.routes = const [];
        r.svc.noteHeardByRepeater();
        async.flushMicrotasks();
        expect(r.sends, hasLength(3));
        expect(r.kinds.last, 'flood');
        expect(r.discovers, 1);
      });
    });

    test('the backup answers: its doubt ends, and the try goes through it',
        () {
      fakeAsync((async) {
        final r = startOn1000(async);
        r.doubted.remove('1000');
        r.svc.noteHeardByRepeater();
        async.flushMicrotasks();
        expect(r.sends, hasLength(3));
        expect(r.written.last, _hex(_from1000.pathBytes));
      });
    });

    // Review, 2026-12-17: the start moved to F5EE, which has no route to
    // Bob; the route planned afresh starts at 1000, in doubt from other
    // DMs.
    test('a quick reroute onto a backup in doubt asks first, and waits', () {
      fakeAsync((async) {
        final r = _start(async);
        r.afterReport = () {
          r.state = (inUse: 'F5EE', inDoubt: false, silent: false);
          r.routes = [_from1000];
          r.doubted.add('1000');
        };
        _silent(r, async);
        expect(r.sends, hasLength(2), reason: 'nothing at once onto 1000');
        expect(r.wentAgainAtOnce, 0);
        expect(r.discovers, 1);
        expect(r.updates.last, isTrue);
      });
    });

    // Review, 2026-12-17: BEEF, proved since A277 and not in doubt, goes
    // before 1000 once 1000 is in doubt.
    test('another backup not in doubt goes first: after the pause the try '
        'goes through it, with no Discover', () {
      fakeAsync((async) {
        final r = _Rig(async)..routes = [_from1000];
        r.svc.sendMessageWithRetry(contact: _bob, text: 'On my way');
        async.flushMicrotasks();
        r.sentLast();
        r.afterReport = () {
          r.doubted.add('1000');
          r.routes = [_fromBeef, _from1000];
        };
        _silent(r, async);
        async.elapse(_pause + const Duration(milliseconds: 1));
        async.flushMicrotasks();
        expect(r.sends, hasLength(3));
        expect(r.written.last, _hex(_fromBeef.pathBytes));
        expect(r.discovers, 0);
        expect(r.updates, isNot(contains(true)));
      });
    });

    // Review, 2026-12-17: F5EE answered every Discover with no route of its
    // own, and the message went through 1000 again each minute, 182 sends
    // in 148 minutes, never failing.
    test("another repeater's proof leaves it waiting, with no send; its wait "
        'limit counts from when it began', () {
      fakeAsync((async) {
        final r = startOn1000(async);
        for (var i = 0; i < 59; i++) {
          async.elapse(const Duration(minutes: 1));
          r.svc.noteHeardByRepeater();
          async.flushMicrotasks();
        }
        expect(r.sends, hasLength(2), reason: 'never through 1000 again');
        expect(r.kinds, isNot(contains('flood')), reason: 'no flood either');
        expect(r.statuses.last, isNot(MessageStatus.failed));
        async.elapse(const Duration(minutes: 2));
        async.flushMicrotasks();
        expect(r.statuses.last, MessageStatus.failed);
        expect(r.sends, hasLength(2));
      });
    });

    test('with the one in use silent too, it asks and waits: no flood while '
        '1000 has the only route', () {
      fakeAsync((async) {
        final r = _Rig(async)..routes = [_from1000];
        r.svc.sendMessageWithRetry(contact: _bob, text: 'On my way');
        async.flushMicrotasks();
        r.sentLast();
        r.afterReport = () {
          r.doubted.add('1000');
          r.state = (inUse: 'A277', inDoubt: true, silent: true);
        };
        _silent(r, async);
        async.elapse(_pause + const Duration(seconds: 6));
        async.flushMicrotasks();
        expect(r.discovers, 1);
        expect(r.sends, hasLength(2));
        expect(r.kinds, isNot(contains('flood')));
        expect(r.updates.last, isTrue);
      });
    });
  });

  // Simulator, 2026-12-17 (D10): planned when no route was known, every
  // rung was a flood; a route found after a Discover went unused, and the
  // next try flooded too.
  test('a route found after a try planned with none is used: only the '
      "ladder's closing floods are owed", () {
    fakeAsync((async) {
      final r = _Rig(async, budget: 4)
        ..hears = false
        ..routes = const [];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'anyone');
      async.flushMicrotasks();
      expect(r.kinds, ['flood']);
      r.routes = [_home];
      r.sentLast(flood: true);
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      async.elapse(_pause);
      async.flushMicrotasks();
      expect(r.kinds.last, _hex(_home.pathBytes),
          reason: 'the route found since goes, not another flood');
    });
  });

  // Simulator, 2026-12-17: the last try, a standard DM only their radio
  // answers, went as the ladder's second flood; its answer was lost 4
  // times in 10, and their MeshTrax was never found not running.
  for (final meshTrax in [true, false]) {
    test('the last try to a contact ${meshTrax ? 'on' : 'not on'} MeshTrax '
        'goes ${meshTrax ? 'on the best route' : 'as the second flood'}',
        () {
      fakeAsync((async) {
        final r = _Rig(async, budget: 4)
          ..hears = false
          ..meshTrax = meshTrax;
        r.svc.sendMessageWithRetry(contact: _bob, text: 'anyone home');
        async.flushMicrotasks();
        for (var i = 0; i < 3; i++) {
          r.sentLast(flood: r.kinds.last == 'flood');
          async.elapse(const Duration(milliseconds: _timeoutMs + 1));
          async.elapse(_pause);
          async.flushMicrotasks();
        }
        final home = _hex(_home.pathBytes);
        expect(r.kinds,
            [home, home, 'flood', meshTrax ? home : 'flood']);
      });
    });
  }

  // Review, 2026-12-18: the last try went on the route planned for try 1,
  // though its start had fallen into doubt since. It is planned when it
  // goes, by the chooser every try is planned by, and floods when the
  // chooser has no route then.
  for (final (label, now, last) in [
    ('the route from BEEF', [_fromBeef], _hex(_fromBeef.pathBytes)),
    ('no route', const <PathSelection>[], 'flood'),
  ]) {
    test('the last try to a contact on MeshTrax goes on Pathfinder\'s best '
        'route when it goes, not on try 1\'s: $label', () {
      fakeAsync((async) {
        final r = _Rig(async, budget: 4)
          ..hears = false
          ..meshTrax = true;
        r.svc.sendMessageWithRetry(contact: _bob, text: 'anyone home');
        async.flushMicrotasks();
        for (var i = 0; i < 3; i++) {
          // A277 no longer leads once the flood has gone.
          if (i == 2) r.routes = now;
          r.sentLast(flood: r.kinds.last == 'flood');
          async.elapse(const Duration(milliseconds: _timeoutMs + 1));
          async.elapse(_pause);
          async.flushMicrotasks();
        }
        final home = _hex(_home.pathBytes);
        expect(r.kinds, [home, home, 'flood', last]);
      });
    });
  }

  // Simulator, 2026-11-24: a contact who had moved kept the old way back,
  // and only floods were answered. The page no longer has a rule for it:
  // Pathfinder's ladder is the same for every message.
  test('routed tries that went unanswered change no later ladder', () {
    fakeAsync((async) {
      final r = _Rig(async)
        ..hears = false
        ..routes = [_home, _viaBeef];
      final home = _hex(_home.pathBytes);
      final viaBeef = _hex(_viaBeef.pathBytes);

      void send(String text) {
        r.svc.sendMessageWithRetry(contact: _bob, text: text);
        async.flushMicrotasks();
      }

      void fail() {
        r.sentLast();
        async.elapse(const Duration(milliseconds: _timeoutMs + 1));
        async.elapse(_pause);
        async.flushMicrotasks();
      }

      void deliverByFlood() {
        r.sentLast(flood: true);
        r.svc.handleAckReceived(r.ackFor(r.sends.length - 1), 1500);
        async.flushMicrotasks();
      }

      send('one');
      fail();
      fail();
      fail();
      deliverByFlood();
      expect(r.kinds, [home, home, viaBeef, 'flood']);
      r.kinds.clear();

      send('two');
      fail();
      fail();
      fail();
      deliverByFlood();
      expect(r.kinds, [
        home,
        home,
        viaBeef,
        'flood',
      ], reason: 'the same ladder as the message before');
    });
  });

  // Owner, 2026-12-15: their radio alone opens a standard DM only from its
  // last repeater's copy; their phone opens it on its way only when it fits
  // the 173 bytes their radio hands it.
  test('one chance follows the DM: a standard DM too long for their phone '
      'asks Pathfinder for one-chance routes, a short one does not', () {
    bool tooLong(int textBytes, int routeBytes, int attempt) =>
        txtMsgPacketBytes(textBytes + (attempt > 3 ? 2 : 0), hops: routeBytes) >
        heardPacketMaxBytes;
    final long = 'a' * 156;
    expect(
      tooLong(utf8.encode(long).length, 0, 0),
      isTrue,
      reason: 'too long with any route, none at all included',
    );
    expect(tooLong(20, 2 * 64, 4), isFalse, reason: 'fits with any route');

    fakeAsync((async) {
      final r = _Rig(async)..oneChanceFor = tooLong;
      r.svc.sendMessageWithRetry(contact: _bob, text: long);
      async.flushMicrotasks();
      expect(r.sends, hasLength(1));
      expect(r.chances, contains(true));
    });
    fakeAsync((async) {
      final r = _Rig(async)..oneChanceFor = tooLong;
      r.svc.sendMessageWithRetry(contact: _bob, text: 'a' * 20);
      async.flushMicrotasks();
      expect(r.sends, hasLength(1));
      expect(r.chances, isNotEmpty);
      expect(r.chances, isNot(contains(true)));
    });
  });

  test('a silent try from a start behind the one in use asks nothing: after '
      'its second silence the message goes on the plan from A277', () {
    fakeAsync((async) {
      final r = _Rig(async)..routes = [_fromBeef];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast();
      _silent(r, async);
      async.elapse(_pause + const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(3), reason: 'one silence moves nothing');
      expect(r.written.last, _hex(_fromBeef.pathBytes));
      r.sentLast();

      // BEEF is in doubt now; A277, the one in use, is not.
      r.afterReport = () {
        r.routes = [_home];
        r.doubted.add('BEEF');
      };
      _silent(r, async);
      async.elapse(_pause + const Duration(milliseconds: 1));
      async.flushMicrotasks();
      expect(r.sends, hasLength(5));
      expect(r.written.last, _hex(_home.pathBytes));
      expect(r.discovers, 0, reason: 'the one in use is not in doubt');
    });
  });

  test("a pass-on enters the start's record once, and only when it was "
      'listened for', () {
    fakeAsync((async) {
      final r = _Rig(async)..hears = false;
      r.svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      r.sentLast();
      r.copyOf(0, _afterA277);
      expect(r.passOns, [
        (route: _hex(_home.pathBytes), counts: false),
      ], reason: 'A277 not heard lately: it proves, outside the record');
    });
    fakeAsync((async) {
      final r = _start(async);
      r.copyOf(0, _afterA277);
      r.copyOf(0, const []);
      expect(r.passOns, [
        (route: _hex(_home.pathBytes), counts: true),
      ], reason: "A277's copy and AA77's are one packet");
    });
  });
}
