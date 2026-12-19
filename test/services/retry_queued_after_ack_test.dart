// Check, 2026-12-12: nothing guarded the order a queued DM's plan depends
// on: the result of the DM ahead is filed with Pathfinder first, then the
// queued DM is planned. In the field, a try told failed at its timeout had
// its ACK 0.25 s later, and the DM queued behind it went 11 ms after that.
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';

PathSelection _route(List<int> bytes, double est) => PathSelection(
  pathBytes: bytes,
  hopCount: bytes.length ~/ 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: est,
);

final _viaA277 = _route(const [0xA2, 0x77], 0.24);
final _viaAa77 = _route(const [0xAA, 0x77, 0xA2, 0x77], 0.94);
const _timeoutMs = 9000;

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

final _bob = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x30 + i)),
  name: 'Bob',
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 12),
);

class _Rig {
  _Rig() {
    svc
      ..initialize(
        RetryServiceConfig(
          sendMessage: (_, text, attempt, ts) =>
              sends.add((text: text, attempt: attempt, ts: ts, on: onRadio)),
          addMessage: (_, _) {},
          updateMessage: (_) {},
          clearContactPath: (_) => onRadio = 'flood',
          setContactPath: (_, bytes, _, _) => onRadio = _hex(bytes),
          calculateTimeout: (_, _, {contact}) => _timeoutMs,
          getSelfPublicKey: () => selfKey,
          pathHashByteWidth: () => 2,
          graphRoutes: (_, {bool Function(int)? oneChanceFor}) => routes,
          // Pathfinder as the field showed it: a failure on AA77 turns the
          // ranking to A277 first; a delivery on AA77, or its failure taken
          // back, turns it back.
          onAttemptResult: (_, sel, delivered, _, _, {code, wire}) {
            filed.add(
              '${delivered ? 'delivered' : 'failed'} ${_hex(sel.pathBytes)}',
            );
            if (_hex(sel.pathBytes) == 'aa77a277') {
              routes = delivered ? [_viaAa77, _viaA277] : [_viaA277, _viaAa77];
            }
          },
          onArrivedAfterAll: (_, sel, _, {code, wire}) {
            filed.add('taken back ${_hex(sel.pathBytes)}');
            if (_hex(sel.pathBytes) == 'aa77a277') {
              routes = [_viaAa77, _viaA277];
            }
          },
        ),
      )
      ..setMaxRetries(3);
  }

  var onRadio = '';
  var routes = [_viaAa77, _viaA277];
  final filed = <String>[];
  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
  final sends = <({String text, int attempt, int ts, String on})>[];
  final svc = MessageRetryService();

  int ackOf(({String text, int attempt, int ts, String on}) s) =>
      MessageRetryService.computeExpectedAckHash(
        s.ts,
        s.attempt,
        s.text,
        selfKey,
      );

  List<String> firstRoutes(String text) => [
    for (final s in sends)
      if (s.text == text) s.on,
  ];
}

void main() {
  test('the DM ahead is delivered on AA77: the queued one goes on AA77', () {
    fakeAsync((async) {
      final r = _Rig();
      r.svc.sendMessageWithRetry(contact: _bob, text: 'Ready');
      async.flushMicrotasks();
      expect(r.sends.single.on, 'aa77a277');
      r.svc.updateMessageFromSent(r.ackOf(r.sends.single), 0, isFlood: false);

      // A failed try in flight elsewhere has turned the ranking round
      // while Set is typed.
      r.routes = [_viaA277, _viaAa77];
      r.svc.sendMessageWithRetry(contact: _bob, text: 'Set');
      async.flushMicrotasks();
      expect(r.firstRoutes('Set'), isEmpty, reason: 'Set waits its turn');

      // Ready's ACK: Pathfinder files the delivery on AA77, then Set goes.
      r.svc.handleAckReceived(r.ackOf(r.sends.single), 1200);
      async.flushMicrotasks();
      expect(r.filed, ['delivered aa77a277']);
      expect(r.firstRoutes('Set').first, 'aa77a277');
    });
  });

  test('the DM ahead\'s late ACK takes back the failure that turned the '
      'ranking: the queued one goes on AA77', () {
    fakeAsync((async) {
      final r = _Rig();
      r.svc.sendMessageWithRetry(contact: _bob, text: 'Ready');
      async.flushMicrotasks();
      final first = r.sends.single;
      expect(first.on, 'aa77a277');
      r.svc.updateMessageFromSent(r.ackOf(first), 0, isFlood: false);

      // Its ACK wait runs out: told failed at once, the ranking turns.
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      expect(r.filed, ['failed aa77a277']);
      expect(r.routes.first, _viaA277);

      // Set is typed in the backoff, while the ranking is turned.
      r.svc.sendMessageWithRetry(contact: _bob, text: 'Set');
      async.flushMicrotasks();

      // Ready's ACK, a second late: the failure is taken back, then Set goes.
      async.elapse(const Duration(seconds: 1));
      r.svc.handleAckReceived(r.ackOf(first), 10200);
      async.flushMicrotasks();
      expect(r.filed, ['failed aa77a277', 'taken back aa77a277']);
      expect(r.firstRoutes('Set').first, 'aa77a277');
    });
  });
}
