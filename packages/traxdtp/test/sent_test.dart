import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';

import 'todays_rules.dart';

// The sender's record of a transfer: its packets, the copies that went, and
// what it answers when its receivers ask.

const DtpLayout layout = DtpLayout(5);
final DateTime start = DateTime(2026, 12, 6, 9);

void main() {
  final soon = start.add(const Duration(seconds: 20));

  List<Uint8List> blobs({bool parity = true}) => layout.build(
    bodies: [for (var i = 0; i < 4; i++) Uint8List.fromList([i, i, i])],
    senderPrefix: 0x7777,
    id: 0x3a,
    parity: parity,
  );

  DtpSent sent({bool parity = true}) => DtpSent(
    layout: layout,
    id: 0x3a,
    blobs: blobs(parity: parity),
    hasRepair: parity,
    startedAt: start,
  );

  DtpRequest asks(int missing, {int total = 4, int? number}) => DtpRequest(
    id: 0x3a,
    total: total,
    missing: missing,
    answerNumber: number,
    fingerprintIndex: number == null ? null : 0,
    fingerprint: number == null ? null : 0x123456,
  );

  /// Request ids for [ask], each ask its own unless said.
  var requestIds = 100;

  /// A receiver asks [s] at [at] for packets [missing]: a request of
  /// 0xBEEF's unless said.
  int ask(
    DtpSent s,
    int missing,
    DateTime at, {
    int total = 4,
    int? number,
    int? requestId,
    int asker = 0xBEEF,
  }) => s.ask(
    asks(missing, total: total, number: number),
    at,
    rules,
    requestId: requestId ?? requestIds++,
    asker: asker,
  );

  // Local repair (2026-12-15): the sender's own copies count 0 to 7; 8 to 15
  // are answers' numbers. Up to 1.15.0 its copies used all 16 counts.
  test('each own copy of a packet counts one more in its retry byte, up to '
      '7; the counts after are answers\'', () {
    final s = sent();
    final packet = s.blobs[1];
    for (var n = 0; n <= DtpLayout.lastOwnCopy; n++) {
      final copy = s.copy(packet)!;
      expect(layout.read(copy)!.retry, n);
      expect(layout.read(copy)!.isAnswer, isFalse);
      expect(layout.same(copy, packet), isTrue);
      s.sends[1]++;
    }
    expect(s.copy(packet), isNull);
    expect(layout.read(s.copy(s.blobs[2])!)!.retry, 0);
  });

  // Review of 2026-12-15 (B7): with its own counts used up, a copy is
  // nothing, and sending it again would send nothing.
  test('has copies of its own left while every packet does', () {
    final s = sent();
    expect(s.hasCopiesLeft, isTrue);
    s.sends[2] = DtpLayout.lastOwnCopy;
    expect(s.hasCopiesLeft, isTrue);
    s.sends[2]++;
    expect(s.hasCopiesLeft, isFalse);
    expect(s.copy(s.blobs[2]), isNull);
  });

  // Review of 2026-12-15 (A3): the same ask came live and again from the
  // radio's queue minutes later, and was answered twice.
  test('takes an ask once: the same request of the same asker again is '
      'not a new ask', () {
    final s = sent();
    expect(ask(s, 0x06, soon, requestId: 7), 0x06);
    expect(s.takeAsked(soon, rules), [1, 2]);
    final later = soon.add(const Duration(minutes: 5));
    expect(ask(s, 0x06, later, requestId: 7), 0);
    expect(s.asked, 0);
    expect(s.took, {(0xBEEF, 7)});
    expect(ask(s, 0x06, later, requestId: 7, asker: 0xCAFE), 0x06);
    expect(ask(s, 0x06, later, requestId: 8), 0x06);
  });

  test('takes an ask for its packets, the repair packet too, and no '
      'others', () {
    final s = sent();
    expect(s.dataPackets, 4);
    expect(ask(s, 0x06, soon), 0x06);
    expect(ask(s, 0x10, soon), 0x10);
    expect(s.asked, 0x16);
    expect(ask(sent(parity: false), 0x16, soon), 0x06);
  });

  test('leaves alone an ask for another count of packets, or one after '
      'its receivers no longer keep the rest', () {
    final s = sent();
    expect(ask(s, 0x06, soon, total: 5), 0);
    expect(ask(s, 0x06, start.add(rules.keepFor)), 0);
    expect(s.asked, 0);
    final hoursOn = start.add(const Duration(hours: 5));
    expect(s.keptAt(hoursOn, rules), isTrue);
    expect(ask(s, 0x06, hoursOn), 0x06);
  });

  test('answers with the packets asked for, each once per rest', () {
    final s = sent();
    ask(s, 0x06, soon);
    ask(s, 0x04, soon);
    final first = s.takeAsked(soon, rules);
    expect(first, [1, 2]);
    expect(s.asked, 0);
    expect(s.answer(first, soon, rules), isTrue);
    expect(s.rounds, 1);

    // Asked again within the rest: packet 2 went just now, packet 4 not.
    final within = soon.add(const Duration(minutes: 1));
    ask(s, 0x0A, within);
    expect(s.takeAsked(within, rules), [3]);
    // After the rest, again.
    final after = soon.add(rules.askRest);
    ask(s, 0x02, after);
    expect(s.takeAsked(after, rules), [1]);
  });

  test('answers nothing once its receivers no longer keep the rest', () {
    final s = sent();
    ask(s, 0x06, soon);
    expect(s.takeAsked(start.add(rules.keepFor), rules), isEmpty);
    expect(s.asked, 0);
  });

  test('goes again as asked at most so many times', () {
    final s = sent();
    for (var round = 1; round <= rules.askRounds; round++) {
      expect(s.answer([1], soon, rules), isTrue);
      expect(s.rounds, round);
    }
    expect(s.answer([1], soon, rules), isFalse);
    expect(s.rounds, rules.askRounds);
  });

  test('an answer\'s packets may go again for three quarters of the '
      'window, and never past the receivers\' keeping the rest', () {
    expect(rules.againWithin, const Duration(minutes: 15));
    final s = sent();
    expect(s.againUntil(soon, rules), soon.add(rules.againWithin));
    final late = start.add(rules.keepFor - const Duration(minutes: 5));
    expect(s.againUntil(late, rules), start.add(rules.keepFor));
  });

  group('answering', () {
    test('an answer goes with the answer number the ask named, byte for '
        'byte the packet but for it', () {
      final s = sent();
      ask(s, 0x06, soon, number: 11);
      expect(s.takeAsked(soon, rules), [1, 2]);
      for (final i in [1, 2]) {
        final answer = s.answerCopy(i);
        expect(layout.read(answer)!.retry, 11);
        expect(layout.read(answer)!.isAnswer, isTrue);
        expect(layout.same(answer, s.blobs[i]), isTrue);
      }
      expect(s.sends, [0, 0, 0, 0, 0], reason: 'answers are not own copies');
    });

    test('an ask from 1.15.0 names no number: the answer goes with 12 to '
        '15, by its request id and asker, as every phone works it out', () {
      final s = sent();
      ask(s, 0x02, soon, requestId: 9, asker: 0xBEEF);
      // 12 + ((9 + 0xBE + 0xEF) & 3) = 12 + (434 & 3) = 14
      expect(layout.read(s.answerCopy(1))!.retry, 14);
      ask(s, 0x02, soon, requestId: 10, asker: 0xBEEF);
      expect(layout.read(s.answerCopy(1))!.retry, 15);
      ask(s, 0x02, soon, requestId: 11, asker: 0xBEEF);
      expect(layout.read(s.answerCopy(1))!.retry, 12);
    });

    test('two asks gathered: each packet goes once, with the latest ask\'s '
        'number', () {
      final s = sent();
      ask(s, 0x06, soon, number: 8, asker: 0xCAFE);
      ask(s, 0x04, soon.add(const Duration(seconds: 3)), number: 9);
      expect(s.takeAsked(soon.add(const Duration(seconds: 10)), rules), [1, 2]);
      expect(layout.read(s.answerCopy(1))!.retry, 8);
      expect(layout.read(s.answerCopy(2))!.retry, 9);
    });

    // Night of 2026-12-16 (LR3b): a helper's answer, the same bytes, heard
    // after the gather but before this phone's copy went, read as its own.
    test('a copy with its answer\'s number, heard before its own answer '
        'copy went, is another phone\'s, and that packet goes no more; once '
        'its copy went, such a copy is its own passed on', () {
      final s = sent();
      ask(s, 0x06, soon, number: 11);
      expect(s.takeAsked(soon, rules), [1, 2]);
      s.answerCopy(1);
      s.answerCopy(2);
      s.answerWent(1);
      final later = soon.add(const Duration(seconds: 12));
      expect(s.copyHeard(2, 11, later), isTrue);
      expect(s.answeredSinceAsk(2), isTrue);
      expect(s.ownAnswer(2, 11), isFalse);
      expect(s.copyHeard(1, 11, later), isFalse, reason: 'its own, passed on');
      expect(s.ownAnswer(1, 11), isTrue);
      expect(s.answeredSinceAsk(1), isFalse);
      s.answerWent(2);
      expect(s.ownAnswer(2, 11), isTrue);
    });

    test('a copy heard before the ask doesn\'t stop the answer at the '
        'last moment', () {
      final s = sent();
      ask(s, 0x02, soon, number: 9);
      s.heard(1, soon.subtract(const Duration(seconds: 1)));
      expect(s.takeAsked(soon, rules), [1]);
      expect(s.answeredSinceAsk(1), isFalse);
    });

    test('a packet heard going in another phone\'s answer since it was '
        'asked for doesn\'t go, and counts as answered for the rest', () {
      final s = sent();
      ask(s, 0x0E, soon, number: 8);
      s.heard(1, soon.subtract(const Duration(seconds: 1))); // before: no
      s.heard(2, soon.add(const Duration(seconds: 4)));
      s.heard(3, soon); // as it was asked for
      final gathered = soon.add(rules.askGather);
      expect(s.takeAsked(gathered, rules), [1]);
      expect(s.answered[2], soon.add(const Duration(seconds: 4)));
      expect(s.answered[3], soon);

      // Asked again within the rest: still answered. After it, again.
      final within = soon.add(const Duration(minutes: 1));
      ask(s, 0x04, within, number: 9);
      expect(s.takeAsked(within, rules), isEmpty);
      final after = soon.add(const Duration(seconds: 4)).add(rules.askRest);
      ask(s, 0x04, after, number: 9);
      expect(s.takeAsked(after, rules), [2]);
    });

    test('a copy of its packet is another phone\'s answer only with an '
        'answer number its own answers didn\'t go with', () {
      final s = sent();
      ask(s, 0x02, soon, number: 9);
      expect(s.takeAsked(soon, rules), [1]);
      s.answerCopy(1);
      s.answerWent(1);
      expect(s.answeredWith[1], {9});
      final later = soon.add(const Duration(seconds: 5));
      // Its own copy, and its own answer (gone), passed on by a repeater.
      expect(s.copyHeard(1, 3, later), isFalse);
      expect(s.copyHeard(1, 9, later), isFalse);
      expect(s.heardAt, isEmpty);
      // Another phone's answer to another ask.
      expect(s.copyHeard(1, 10, later), isTrue);
      expect(s.copyHeard(2, 9, later), isTrue);
      expect(s.heardAt, {1: later, 2: later});
    });

    test('a packet heard since the first ask of a gathering is answered, '
        'though asked again after', () {
      final s = sent();
      ask(s, 0x02, soon, number: 8);
      s.heard(1, soon.add(const Duration(seconds: 2)));
      ask(s, 0x02, soon.add(const Duration(seconds: 5)), number: 9);
      expect(s.takeAsked(soon.add(rules.askGather), rules), isEmpty);
    });
  });
}
