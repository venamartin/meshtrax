import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';

// Review, 2026-12-17: two messages to one contact in one second, "ok" and a
// reaction, carry the same time. A try is named by the ACK code it expects
// and its number on the wire, so each failure is held, and taken back, by
// its own name (dm-rules.md, section 2: "A delivery takes back only the try
// it names"). A standard DM named by its time in their MeshTrax ACK
// (section 4, "It names the DM") is delivered only when it is the one
// message to them carrying that second, and a try of it went.

PathSelection _route(List<int> bytes) => PathSelection(
  pathBytes: bytes,
  hopCount: bytes.length ~/ 2,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: 0.6,
);

// A277,BEEF: links of the owner's real mesh.
final _home = _route([0xA2, 0x77, 0xBE, 0xEF]);
const _timeoutMs = 2000;

final _bob = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0xAA + i)),
  name: 'Bob',
  type: 1,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 2,
  lastSeen: DateTime(2026, 12, 17),
);

class _Rig {
  _Rig() {
    svc.initialize(
      RetryServiceConfig(
        sendMessage: (_, text, attempt, ts) =>
            sends.add((text: text, attempt: attempt, ts: ts)),
        addMessage: (_, m) => added.add(m),
        updateMessage: (m) => messages[m.messageId] = m,
        clearContactPath: (_) {},
        setContactPath: (_, _, _, _) {},
        calculateTimeout: (_, _, {contact}) => _timeoutMs,
        getSelfPublicKey: () => selfKey,
        pathHashByteWidth: () => 2,
        graphRoutes: (_, {bool Function(int)? oneChanceFor}) => [_home],
        onAttemptResult: (_, sel, delivered, _, _, {code, wire}) {
          if (!delivered) failed.add((code: code, wire: wire));
        },
        onArrivedAfterAll: (_, sel, _, {code, wire}) =>
            takenBack.add((code: code, wire: wire)),
      ),
    );
    svc.setMaxRetries(3);
  }

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0x42 + i));
  final sends = <({String text, int attempt, int ts})>[];
  final added = <Message>[];
  final messages = <String, Message>{};

  /// The status of the [i]th message made, as last told.
  MessageStatus statusOf(int i) =>
      (messages[added[i].messageId] ?? added[i]).status;
  final failed = <({int? code, int? wire})>[];
  final takenBack = <({int? code, int? wire})>[];
  final svc = MessageRetryService();

  int ackFor(int i) => MessageRetryService.computeExpectedAckHash(
    sends[i].ts,
    sends[i].attempt,
    sends[i].text,
    selfKey,
  );

  void sentLast() => svc.updateMessageFromSent(ackFor(sends.length - 1), 0);
}

/// Waits, in real time, for a second to begin: two messages made now carry
/// the same second.
void _startOfASecond() {
  while (DateTime.now().millisecond > 500) {}
}

void main() {
  test('"ok" and a reaction in one second: each try is held and taken back '
      'by its own name', () {
    fakeAsync((async) {
      final r = _Rig();
      _startOfASecond();
      r.svc.sendMessageWithRetry(contact: _bob, text: 'ok');
      r.svc.sendMessageWithRetry(contact: _bob, text: '+1');
      async.flushMicrotasks();
      expect(r.sends.single.text, 'ok', reason: 'the reaction waits its turn');
      r.sentLast();
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      // Its ACK comes late: "ok" is delivered, and the reaction goes.
      r.svc.handleAckReceived(r.ackFor(0), 9000);
      async.flushMicrotasks();
      expect(r.sends.last.text, '+1');
      expect(r.sends.last.ts, r.sends.first.ts, reason: 'the same second');
      r.sentLast();
      async.elapse(const Duration(milliseconds: _timeoutMs + 1));
      r.svc.handleAckReceived(r.ackFor(1), 9000);
      async.flushMicrotasks();

      expect(r.failed, [
        (code: r.ackFor(0), wire: 0),
        (code: r.ackFor(1), wire: 0),
      ]);
      expect(r.failed[0], isNot(r.failed[1]), reason: 'two names');
      expect(r.takenBack, r.failed, reason: 'each takes back its own');
    });
  });

  group('a standard DM named by its time', () {
    test('"ok" and a reaction in one second: the name delivers neither', () {
      fakeAsync((async) {
        final r = _Rig();
        _startOfASecond();
        r.svc.sendMessageWithRetry(contact: _bob, text: 'ok');
        r.svc.sendMessageWithRetry(contact: _bob, text: '+1');
        async.flushMicrotasks();
        r.sentLast();
        r.svc.deliveredByName(_bob.publicKeyHex, r.sends.first.ts, 'ok');
        async.flushMicrotasks();

        expect(
          r.statusOf(0),
          isNot(MessageStatus.delivered),
          reason: 'two messages carry that second',
        );
        expect(r.statusOf(1), isNot(MessageStatus.delivered));
      });
    });

    test('DM1 delivered, DM2 queued in the same second: DM1\'s name, late, '
        'delivers nothing', () {
      fakeAsync((async) {
        final r = _Rig();
        _startOfASecond();
        r.svc.sendMessageWithRetry(contact: _bob, text: 'ok');
        // The same text again: only the try that went tells them apart.
        r.svc.sendMessageWithRetry(contact: _bob, text: 'ok');
        async.flushMicrotasks();
        r.sentLast();
        r.svc.handleAckReceived(r.ackFor(0), 900);
        async.flushMicrotasks();
        expect(r.sends, hasLength(2), reason: 'DM2 handed over');
        expect(r.statusOf(0), MessageStatus.delivered);
        expect(r.statusOf(1), isNot(MessageStatus.delivered));

        // Before the radio takes DM2, DM1's name comes.
        r.svc.deliveredByName(_bob.publicKeyHex, r.sends.first.ts, 'ok');
        async.flushMicrotasks();

        expect(
          r.statusOf(1),
          isNot(MessageStatus.delivered),
          reason: 'no try of DM2 went on the air',
        );
      });
    });

    test('the one message in that second, on the air: delivered', () {
      fakeAsync((async) {
        final r = _Rig();
        r.svc.sendMessageWithRetry(contact: _bob, text: 'ok');
        async.flushMicrotasks();
        r.sentLast();
        r.svc.deliveredByName(_bob.publicKeyHex, r.sends.first.ts, 'ok');
        async.flushMicrotasks();

        expect(r.statusOf(0), MessageStatus.delivered);
        expect(r.failed, isEmpty);
        expect(r.takenBack, isEmpty, reason: 'it names no try');
      });
    });
  });
}
