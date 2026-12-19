import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';

// A parked try goes out again under a new attempt number, above the
// ladder's, so the repeaters that heard the first copy don't drop it. When
// the radio learned a route meanwhile, that resend goes out routed, and a
// repeater's copy of it then carries the resend's number. The copy belongs
// to the try that sent it, not to the try with that number (regression
// audit, 2026-11-27).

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

final _bob = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xAA + i)),
  name: 'Bob',
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 11, 26),
);

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test('a routed resend\'s copy is filed under the try that sent it', () {
    fakeAsync((async) {
      var routes = const <PathSelection>[];
      final sends = <({int attempt, int ts, String text})>[];
      final proofs = <String>[];
      late final MessageRetryService svc;
      svc = MessageRetryService(
          clock: () => DateTime(2026, 11, 26).add(async.elapsed))
        ..initialize(RetryServiceConfig(
          sendMessage: (contact, text, attempt, ts) async {
            // As the connector does when the radio stored a route while the
            // try waited: the try is planned again on it.
            svc.rechooseRoute(contact, ts, text);
            sends.add((attempt: attempt, ts: ts, text: text));
          },
          addMessage: (_, _) {},
          updateMessage: (_) {},
          clearContactPath: (_) {},
          setContactPath: (_, _, _, _) {},
          calculateTimeout: (_, _, {contact}) => _timeoutMs,
          getSelfPublicKey: () =>
              Uint8List.fromList(List.generate(32, (i) => 0x42 + i)),
          pathHashByteWidth: () => 2,
          estimateAirtime: (_) => _airtimeMs,
          graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
          hearsPassOnBy: (_, _) => true,
          onPassedOn: (_, sel, {bool? counts, code, wire}) =>
              proofs.add(_hex(sel.pathBytes)),
        ))
        ..setMaxRetries(3);

      // A repeater was heard two minutes ago: no quick resend, a park.
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.elapse(const Duration(minutes: 2));
      svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(sends, hasLength(1));
      svc.updateMessageFromSent(
          MessageRetryService.computeExpectedAckHash(
              sends[0].ts, sends[0].attempt, 'hi',
              Uint8List.fromList(List.generate(32, (i) => 0x42 + i))),
          0,
          isFlood: true);
      // No echo, and no ACK in its wait: parked.
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      // The radio learns a route to Bob; then a repeater is heard.
      routes = [_home];
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(sends, hasLength(2));
      final resend = sends[1];
      expect(resend.attempt, 1,
          reason: 'woken, it goes as its next try, a new packet');

      // Its first repeater, A277, is heard passing it on.
      svc.noteOwnCopy(_bob.publicKeyHex, resend.ts, resend.attempt,
          utf8.encode('hi'), const [0xAA, 0x77], 2);
      expect(proofs, [_hex(_home.pathBytes)]);
    });
  });

  // Review, 2026-12-12: the route a send went on was noted before the radio
  // took it, so a route chosen again while it waited for quiet air left
  // the old one noted, and the new first repeater's pass-on proved the old.
  test("a route chosen again as the send waits: the pass-on is the new "
      "route's", () {
    fakeAsync((async) {
      PathSelection via(int a, int b) => PathSelection(
            pathBytes: [a, b, 0xAA, 0x77],
            hopCount: 2,
            hashSize: 2,
            useFlood: false,
            source: RouteSource.graph,
            estDelivery: 0.6,
          );
      final viaX = via(0xF5, 0xEE), viaY = via(0xBE, 0xEF);
      var routes = [viaX];
      final sends = <({int attempt, int ts})>[];
      final proofs = <String>[];
      late final MessageRetryService svc;
      svc = MessageRetryService(
          clock: () => DateTime(2026, 11, 26).add(async.elapsed))
        ..initialize(RetryServiceConfig(
          sendMessage: (contact, text, attempt, ts) async {
            routes = [viaY];
            svc.rechooseRoute(contact, ts, text);
            sends.add((attempt: attempt, ts: ts));
          },
          addMessage: (_, _) {},
          updateMessage: (_) {},
          clearContactPath: (_) {},
          setContactPath: (_, _, _, _) {},
          calculateTimeout: (_, _, {contact}) => _timeoutMs,
          getSelfPublicKey: () =>
              Uint8List.fromList(List.generate(32, (i) => 0x42 + i)),
          pathHashByteWidth: () => 2,
          estimateAirtime: (_) => _airtimeMs,
          graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
          hearsPassOnBy: (_, _) => true,
          onPassedOn: (_, sel, {bool? counts, code, wire}) =>
              proofs.add(_hex(sel.pathBytes)),
        ))
        ..setMaxRetries(3);
      svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(sends, hasLength(1));
      // BEEF passes it on, with AA77 still to go.
      svc.noteOwnCopy(_bob.publicKeyHex, sends[0].ts, sends[0].attempt,
          utf8.encode('hi'), const [0xAA, 0x77], 2);
      expect(proofs, [_hex(viaY.pathBytes)]);
      async.elapse(const Duration(minutes: 30));
    });
  });

  // Review, 2026-12-12: an ACK naming a send of the attempt never told
  // failed, a flood, was credited to the route the attempt had gone again
  // on since: that route's silence was wiped and its start proved.
  test("an ACK naming the flood is the flood's, not the route the attempt "
      "went again on", () {
    fakeAsync((async) {
      var routes = const <PathSelection>[];
      final sends = <({int attempt, int ts})>[];
      final delivered = <String>[];
      var floodsDelivered = 0;
      final me = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
      late final MessageRetryService svc;
      svc = MessageRetryService(
          clock: () => DateTime(2026, 11, 26).add(async.elapsed))
        ..initialize(RetryServiceConfig(
          sendMessage: (contact, text, attempt, ts) async {
            sends.add((attempt: attempt, ts: ts));
          },
          addMessage: (_, _) {},
          updateMessage: (_) {},
          clearContactPath: (_) {},
          setContactPath: (_, _, _, _) {},
          calculateTimeout: (_, _, {contact}) => _timeoutMs,
          getSelfPublicKey: () => me,
          pathHashByteWidth: () => 2,
          estimateAirtime: (_) => _airtimeMs,
          graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
          hearsPassOnBy: (_, _) => true,
          onAttemptResult: (_, sel, ok, _, _, {code, wire}) {
            if (ok) delivered.add(_hex(sel.pathBytes));
          },
          onFloodAttemptEnded: (_, {required delivered}) {
            if (delivered) floodsDelivered++;
          },
        ))
        ..setMaxRetries(3);
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.elapse(const Duration(minutes: 2));
      svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      final floodAck = MessageRetryService.computeExpectedAckHash(
          sends[0].ts, sends[0].attempt, 'hi', me);
      svc.updateMessageFromSent(floodAck, 0, isFlood: true);
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      routes = [_home];
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(sends, hasLength(2), reason: 'woken: it goes again routed');

      // Their ACK names the first send, the flood.
      svc.handleAckReceived(floodAck, 4000, exactWire: 0);
      async.flushMicrotasks();
      expect(delivered, isEmpty, reason: 'the route carried nothing');
      expect(floodsDelivered, 1);
      async.elapse(const Duration(minutes: 30));
    });
  });

  // Final review, 2026-12-12: a routed failure's record held every send of
  // the attempt not told before, the flood's too, so the flood's late ACK
  // took back the routed failure and proved the route's start.
  test("a flood's late ACK takes back no routed failure of the same attempt",
      () {
    fakeAsync((async) {
      var routes = const <PathSelection>[];
      final sends = <({int attempt, int ts})>[];
      final takenBack = <String>[];
      var floodsDelivered = 0;
      final me = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
      late final MessageRetryService svc;
      svc = MessageRetryService(
          clock: () => DateTime(2026, 11, 26).add(async.elapsed))
        ..initialize(RetryServiceConfig(
          sendMessage: (contact, text, attempt, ts) async {
            sends.add((attempt: attempt, ts: ts));
          },
          addMessage: (_, _) {},
          updateMessage: (_) {},
          clearContactPath: (_) {},
          setContactPath: (_, _, _, _) {},
          calculateTimeout: (_, _, {contact}) => _timeoutMs,
          getSelfPublicKey: () => me,
          pathHashByteWidth: () => 2,
          estimateAirtime: (_) => _airtimeMs,
          graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
          // Not heard lately: not listened for.
          hearsPassOnBy: (_, _) => false,
          onArrivedAfterAll: (_, sel, _, {code, wire}) => takenBack.add(_hex(sel.pathBytes)),
          onFloodAttemptEnded: (_, {required delivered}) {
            if (delivered) floodsDelivered++;
          },
        ))
        ..setMaxRetries(3);
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.elapse(const Duration(minutes: 2));
      svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      final ack = MessageRetryService.computeExpectedAckHash(
          sends[0].ts, sends[0].attempt, 'hi', me);
      svc.updateMessageFromSent(ack, 0, isFlood: true);
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      routes = [_home];
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(sends, hasLength(2), reason: 'woken: it goes again routed');
      svc.updateMessageFromSent(ack, 0, isFlood: false);
      // The routed send is not passed on, nor answered: told failed.
      async.elapse(const Duration(milliseconds: _timeoutMs * 2));
      async.flushMicrotasks();

      // Their ACK names the first send, the flood.
      svc.handleAckReceived(ack, 4000, exactWire: 0);
      async.flushMicrotasks();
      expect(takenBack, isEmpty, reason: 'the route carried nothing');
      expect(floodsDelivered, 1);
      async.elapse(const Duration(minutes: 30));
    });
  });

  // Final review, 2026-12-12: an ACK that names no send, of an attempt
  // that went by flood and by a route, may be either's: no route is
  // credited with it.
  test('an ACK naming no send, of an attempt that went two ways, credits '
      'no route',
      () {
    fakeAsync((async) {
      var routes = const <PathSelection>[];
      final sends = <({int attempt, int ts})>[];
      final takenBack = <String>[];
      final delivered = <String>[];
      final me = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
      late final MessageRetryService svc;
      svc = MessageRetryService(
          clock: () => DateTime(2026, 11, 26).add(async.elapsed))
        ..initialize(RetryServiceConfig(
          sendMessage: (contact, text, attempt, ts) async {
            sends.add((attempt: attempt, ts: ts));
          },
          addMessage: (_, _) {},
          updateMessage: (_) {},
          clearContactPath: (_) {},
          setContactPath: (_, _, _, _) {},
          calculateTimeout: (_, _, {contact}) => _timeoutMs,
          getSelfPublicKey: () => me,
          pathHashByteWidth: () => 2,
          estimateAirtime: (_) => _airtimeMs,
          graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
          // Not heard lately: not listened for.
          hearsPassOnBy: (_, _) => false,
          onArrivedAfterAll: (_, sel, _, {code, wire}) => takenBack.add(_hex(sel.pathBytes)),
          onAttemptResult: (_, sel, ok, _, _, {code, wire}) {
            if (ok) delivered.add(_hex(sel.pathBytes));
          },
        ))
        ..setMaxRetries(3);
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.elapse(const Duration(minutes: 2));
      svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      final ack = MessageRetryService.computeExpectedAckHash(
          sends[0].ts, sends[0].attempt, 'hi', me);
      svc.updateMessageFromSent(ack, 0, isFlood: true);
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      routes = [_home];
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(sends, hasLength(2), reason: 'woken: it goes again routed');
      svc.updateMessageFromSent(ack, 0, isFlood: false);
      // The routed send is not passed on, nor answered: told failed.
      async.elapse(const Duration(milliseconds: _timeoutMs * 2));
      async.flushMicrotasks();

      // A standard ACK that says nothing of which send it answers.
      svc.handleAckReceived(ack, 4000);
      async.flushMicrotasks();
      expect(takenBack, isEmpty);
      expect(delivered, isEmpty, reason: 'which way carried it is not known');
      async.elapse(const Duration(minutes: 30));
    });
  });

  // Final review, 2026-12-12: the second copy of a try, the same packet,
  // went on a route chosen again while it waited for quiet air; the first
  // copy's late pass-on was then read on the new route and proved its
  // first repeater, which never carried it. Both routes end the same way.
  // Owner, 2026-12-18: no packet twice. The copy is a new packet under a
  // number of its own, so a pass-on says which copy it is, and proves the
  // route that copy went on, never the other.
  test("a try's copies on two routes, each under its own number: a pass-on "
      "proves its own copy's route only", () {
    fakeAsync((async) {
      PathSelection via(int a, int b) => PathSelection(
            pathBytes: [a, b, 0xAA, 0x77],
            hopCount: 2,
            hashSize: 2,
            useFlood: false,
            source: RouteSource.graph,
            estDelivery: 0.6,
          );
      final viaX = via(0xF5, 0xEE), viaY = via(0xBE, 0xEF);
      var routes = [viaX];
      final sends = <({int attempt, int ts})>[];
      final proofs = <String>[];
      late final MessageRetryService svc;
      svc = MessageRetryService(
          clock: () => DateTime(2026, 11, 26).add(async.elapsed))
        ..initialize(RetryServiceConfig(
          sendMessage: (contact, text, attempt, ts) async {
            if (sends.isNotEmpty) {
              // The radio learned a route while the copy waited.
              routes = [viaY];
              svc.rechooseRoute(contact, ts, text);
            }
            sends.add((attempt: attempt, ts: ts));
          },
          addMessage: (_, _) {},
          updateMessage: (_) {},
          clearContactPath: (_) {},
          setContactPath: (_, _, _, _) {},
          calculateTimeout: (_, _, {contact}) => _timeoutMs,
          getSelfPublicKey: () =>
              Uint8List.fromList(List.generate(32, (i) => 0x42 + i)),
          pathHashByteWidth: () => 2,
          estimateAirtime: (_) => _airtimeMs,
          graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
          hearsPassOnBy: (_, _) => true,
          onPassedOn: (_, sel, {bool? counts, code, wire}) =>
              proofs.add(_hex(sel.pathBytes)),
        ))
        ..setMaxRetries(3);
      svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(sends, hasLength(1));
      svc.updateMessageFromSent(
          MessageRetryService.computeExpectedAckHash(sends[0].ts,
              sends[0].attempt, 'hi',
              Uint8List.fromList(List.generate(32, (i) => 0x42 + i))),
          0,
          isFlood: false);
      // Not heard passing it on: it goes once more, as a new packet.
      async.elapse(const Duration(seconds: 5));
      async.flushMicrotasks();
      expect(sends, hasLength(2));
      expect(sends[1].attempt, 4, reason: 'a number of its own');
      expect(sends[1].attempt & 3, sends[0].attempt & 3,
          reason: 'the same try');
      // F5EE's late pass-on of the first copy, with AA77 still to go.
      svc.noteOwnCopy(_bob.publicKeyHex, sends[0].ts, sends[0].attempt,
          utf8.encode('hi'), const [0xAA, 0x77], 2);
      expect(proofs, [_hex(viaX.pathBytes)],
          reason: 'the route the first copy went on, not the second');
      async.elapse(const Duration(minutes: 30));
    });
  });
}
