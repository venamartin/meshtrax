import 'dart:math' as math;

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';

import 'todays_rules.dart';

final DateTime start = DateTime(2026, 12, 6, 9);

/// A transfer of [total] data packets coming in, with the packets [here] in
/// (bit i: packet i, bit [total]: the repair packet), the last of them at
/// [start].
DtpReceiving coming(int total, int here) {
  final all = (1 << total) - 1;
  var highest = -1;
  for (var i = 0; i <= total; i++) {
    if (here & (1 << i) != 0) highest = i;
  }
  return DtpReceiving(
    key: const DtpKey(kind: 5, senderPrefix: 0xBEEF, id: 1, channelIndex: 0),
    total: total,
    received: packetCount(here & all),
    missing: all & ~here,
    hasParity: here & (1 << total) != 0,
    highest: highest,
    firstSeen: start,
    lastSeen: start,
  );
}

class _Fixed implements math.Random {
  _Fixed(this.value);
  final double value;
  @override
  double nextDouble() => value;
  @override
  bool nextBool() => throw UnimplementedError();
  @override
  int nextInt(int max) => throw UnimplementedError();
}

void main() {
  final soon = start.add(const Duration(seconds: 20));

  group('the packets known lost', () {
    test('a missing packet below the highest that came is lost', () {
      // Packets 1 and 4 of 4 came: 2 and 3 were lost on the way.
      expect(rules.lost(coming(4, 0x09), soon), 0x06);
      // Packet 4 is still to come.
      expect(rules.lost(coming(5, 0x09), soon), 0x06);
    });

    test('nothing is lost while the packets come in order', () {
      expect(rules.lost(coming(4, 0x01), soon), 0);
      expect(rules.lost(coming(4, 0x03), soon), 0);
    });

    test('one missing packet is not lost while the repair packet may still '
        'come and rebuild it; two are', () {
      expect(rules.lost(coming(4, 0x0B), soon), 0);
      expect(rules.lost(coming(4, 0x09), soon), 0x06);
    });

    test('with the repair packet in, what it couldn\'t rebuild is lost', () {
      expect(rules.lost(coming(4, 0x19), soon), 0x06);
    });

    test('once nothing came for the silence, every missing packet is', () {
      final r = coming(4, 0x03);
      final justBefore = start.add(
        rules.askSilence - const Duration(seconds: 1),
      );
      expect(rules.lost(r, justBefore), 0);
      expect(rules.lost(r, start.add(rules.askSilence)), 0x0C);
      // One missing packet too: no repair packet comes any more.
      expect(rules.lost(coming(4, 0x0B), start.add(rules.askSilence)), 0x04);
    });
  });

  group('asking is allowed', () {
    final r = coming(4, 0x09);

    test('with packets lost, within a day of the first packet', () {
      expect(rules.canAsk(r, soon, asking: false), isTrue);
      expect(rules.canAsk(coming(4, 0x03), soon, asking: false), isFalse);
      final lastMinute = start.add(
        rules.askWithin - const Duration(minutes: 1),
      );
      expect(rules.canAsk(r, lastMinute, asking: false), isTrue);
      expect(
        rules.canAsk(r, start.add(rules.askWithin), asking: false),
        isFalse,
      );
    });

    test('not while an ask waits its turn, nor for the rest after one', () {
      expect(rules.canAsk(r, soon, asking: true), isFalse);
      expect(rules.canAsk(r, soon, asking: false, askedAt: start), isFalse);
      expect(rules.resting(start, soon), isTrue);
      final rested = start.add(rules.askRest);
      expect(rules.resting(start, rested), isFalse);
      expect(rules.resting(null, soon), isFalse);
      expect(rules.canAsk(r, rested, asking: false, askedAt: start), isTrue);
    });
  });

  // Martin, 2026-12-07: "When waiting for a photo or a Trex to arrive (the
  // person receiving) it is hard to know when you have the option to
  // request lost packets."
  group('when asking will be allowed', () {
    test('now, once packets are known lost', () {
      expect(rules.askableAt(coming(4, 0x09), soon, asking: false), soon);
    });

    test('while the packets come in order, once nothing came for the '
        'silence', () {
      final quiet = start.add(rules.askSilence);
      final inOrder = coming(4, 0x03);
      expect(rules.askableAt(inOrder, soon, asking: false), quiet);
      // One missing below the highest, with the repair packet still to come.
      expect(rules.askableAt(coming(4, 0x0B), soon, asking: false), quiet);
      // At that time it can.
      expect(rules.canAsk(inOrder, quiet, asking: false), isTrue);
      expect(
        rules.canAsk(
          inOrder,
          quiet.subtract(const Duration(seconds: 1)),
          asking: false,
        ),
        isFalse,
      );
    });

    test('after an ask, once it has rested', () {
      final r = coming(4, 0x09);
      expect(
        rules.askableAt(r, soon, asking: false, askedAt: start),
        start.add(rules.askRest),
      );
      // The silence ends after the rest: the later of the two.
      final asked = start.subtract(const Duration(minutes: 1, seconds: 30));
      expect(
        rules.askableAt(coming(4, 0x03), soon, asking: false, askedAt: asked),
        start.add(rules.askSilence),
      );
    });

    test('never while an ask waits its turn, for a whole transfer, or past '
        'the time to ask in', () {
      expect(rules.askableAt(coming(4, 0x09), soon, asking: true), isNull);
      expect(rules.askableAt(coming(4, 0x0F), soon, asking: false), isNull);
      final late = start.add(rules.askWithin);
      expect(rules.askableAt(coming(4, 0x09), late, asking: false), isNull);
    });
  });

  group('an ask', () {
    test('waits 5 to 30 seconds, at random', () {
      expect(rules.askWait(_Fixed(0)), const Duration(seconds: 5));
      expect(rules.askWait(_Fixed(0.5)), const Duration(milliseconds: 17500));
      final random = math.Random(1);
      for (var i = 0; i < 100; i++) {
        final wait = rules.askWait(random);
        expect(wait, greaterThanOrEqualTo(rules.askWaitLeast));
        expect(wait, lessThan(rules.askWaitMost));
      }
    });

    test('leaves out the packets others asked for within the rest', () {
      DtpAsked ask(int packets, Duration ago) =>
          (at: soon.subtract(ago), packets: packets);
      expect(rules.toAsk(0x06, const [], soon), 0x06);
      expect(
        rules.toAsk(0x06, [ask(0x02, const Duration(seconds: 10))], soon),
        0x04,
      );
      expect(
        rules.toAsk(0x06, [
          ask(0x02, const Duration(seconds: 10)),
          ask(0x0C, const Duration(seconds: 50)),
        ], soon),
        0,
      );
      // An ask older than the rest is answered already: it doesn't count.
      expect(rules.toAsk(0x06, [ask(0x06, rules.askRest)], soon), 0x06);
    });
  });
}
