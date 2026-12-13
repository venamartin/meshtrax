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
          graphRoutes: (_) => routes,
          hearsPassOnBy: (_, _) => true,
          onPassedOn: (_, sel) => proofs.add(_hex(sel.pathBytes)),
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
      async.elapse(
          const Duration(milliseconds: MessageRetryService.repeaterCooldownMs));
      svc.noteRepeaterHeard();
      svc.noteHeardByRepeater();
      async.flushMicrotasks();
      expect(sends, hasLength(2));
      final resend = sends[1];
      expect(resend.attempt, greaterThan(2),
          reason: 'a resend goes out under a number above the ladder');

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
            pathBytes: [a, b, 0x13, 0x12],
            hopCount: 2,
            hashSize: 2,
            useFlood: false,
            source: RouteSource.graph,
            estDelivery: 0.6,
          );
      final viaX = via(0xC1, 0x11), viaY = via(0xD2, 0x22);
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
          graphRoutes: (_) => routes,
          hearsPassOnBy: (_, _) => true,
          onPassedOn: (_, sel) => proofs.add(_hex(sel.pathBytes)),
        ))
        ..setMaxRetries(3);
      svc.sendMessageWithRetry(contact: _bob, text: 'hi');
      async.flushMicrotasks();
      expect(sends, hasLength(1));
      // Y passes it on, with 1312 still to go.
      svc.noteOwnCopy(_bob.publicKeyHex, sends[0].ts, sends[0].attempt,
          utf8.encode('hi'), const [0x13, 0x12], 2);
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
          graphRoutes: (_) => routes,
          hearsPassOnBy: (_, _) => true,
          onAttemptResult: (_, sel, ok, _, _) {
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
      async.elapse(
          const Duration(milliseconds: MessageRetryService.repeaterCooldownMs));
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
}
