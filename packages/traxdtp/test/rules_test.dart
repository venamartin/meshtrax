import 'dart:math' as math;
import 'dart:typed_data';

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

  group('the rest after an ask', () {
    // Local repair: phones as far as 8 repeaters from the asker may still
    // answer (2 + 14 x 8 + 6) airtimes after the ask, and then send: each
    // packet the gap and up to 6 airtimes after the one before, and the
    // last one's resends 30 airtimes (2026-12-16).
    test('lasts until the farthest repairers have answered, and never less '
        'than the rest', () {
      const gap = Duration(seconds: 10);
      // SF11/250: a full packet about 1.5 s on the air.
      expect(
        rules.restAfterAsk(
          3,
          airtime: const Duration(milliseconds: 1500),
          gap: gap,
        ),
        const Duration(seconds: 180 + 3 * (10 + 9) + 45),
      );
      // SF8/62.5: about 1.06 s.
      expect(
        rules.restAfterAsk(
          2,
          airtime: const Duration(milliseconds: 1060),
          gap: gap,
        ),
        const Duration(milliseconds: 127200 + 2 * (10000 + 6360) + 31800),
      );
      // US preset: well inside the 2 minutes.
      expect(
        rules.restAfterAsk(
          15,
          airtime: const Duration(milliseconds: 300),
          gap: const Duration(seconds: 2),
        ),
        rules.askRest,
      );
    });

    test('an ask rests, and the rest waits, for the rest given', () {
      final r = coming(4, 0x09);
      const rest = Duration(minutes: 3);
      final after2 = soon.add(const Duration(minutes: 2, seconds: 30));
      expect(rules.resting(soon, after2), isFalse);
      expect(rules.resting(soon, after2, rest: rest), isTrue);
      expect(rules.canAsk(r, after2, asking: false, askedAt: soon), isTrue);
      expect(
        rules.canAsk(r, after2, asking: false, askedAt: soon, rest: rest),
        isFalse,
      );
      expect(
        rules.askableAt(r, after2, asking: false, askedAt: soon, rest: rest),
        soon.add(rest),
      );
      final others = [(at: soon, packets: 0x06)];
      expect(rules.toAsk(0x06, others, after2), 0x06);
      expect(rules.toAsk(0x06, others, after2, rest: rest), 0);
    });
  });

  group('the answer number an ask names', () {
    test('is the lowest of 8 to 15 not heard on a copy of the packets '
        'asked for, nor named by this phone before', () {
      expect(rules.answerNumber(), 8);
      expect(rules.answerNumber(seen: 1 << 0 | 1 << 3), 8);
      expect(rules.answerNumber(seen: 1 << 8 | 1 << 9), 10);
      expect(rules.answerNumber(earlier: [8]), 9);
      expect(rules.answerNumber(seen: 1 << 9, earlier: [8, 10]), 11);
    });

    test('with none left, is the one this phone named longest ago', () {
      final all = [8, 9, 10, 11, 12, 13, 14, 15];
      expect(rules.answerNumber(earlier: all), 8);
      expect(rules.answerNumber(earlier: [...all, 8, 9]), 10);
      expect(rules.answerNumber(seen: 0xFF00, earlier: [12, 9]), 12);
      expect(rules.answerNumber(seen: 0xFF00), 8);
    });
  });

  group('an ask', () {
    const key = DtpKey(
      kind: 5,
      senderPrefix: 0xBEEF,
      id: 0x3a,
      channelIndex: 0,
    );
    final bodies = [
      for (var i = 0; i < 4; i++) Uint8List.fromList([i, i, i, i]),
    ];

    DtpHeld holding(Map<int, Uint8List> data, {Uint8List? parity}) => DtpHeld(
      key: key,
      total: 4,
      bodies: data,
      parityBody: parity,
      firstSeen: start,
      lastSeen: start,
      highest: 3,
      firstRetry: 0,
    );

    test('names the lowest packet it holds for its fingerprint, the repair '
        'packet when it holds no other', () {
      expect(rules.fingerprintIndex(holding({2: bodies[2], 3: bodies[3]})), 2);
      expect(
        rules.fingerprintIndex(
          holding({}, parity: DtpLayout.parityBody(bodies)),
        ),
        4,
      );
      expect(rules.fingerprintIndex(holding({})), isNull);
    });

    test('names the packets, its answer number and its fingerprint; a phone '
        'holding the same transfer matches it', () {
      final asker = holding({0: bodies[0], 3: bodies[3]});
      final ask = rules.askFor(asker, 0x06, earlier: [8]);
      final read = DtpRequest.decode(ask.encode())!;
      expect((read.id, read.total, read.missing), (0x3a, 4, 0x06));
      expect((read.answerNumber, read.fingerprintIndex), (9, 0));
      expect(read.fingerprint, dtpChecksum(bodies[0]));
      final repairer = holding({for (var i = 0; i < 4; i++) i: bodies[i]});
      expect(
        repairer.fingerprintMatches(read.fingerprintIndex!, read.fingerprint!),
        isTrue,
      );
    });

    // Review of 2026-12-15 (A5): it looked only at the packets asked for,
    // which an asker never holds, so it never avoided anything.
    test('avoids the numbers heard on copies of any of the transfer\'s '
        'packets', () {
      final asker = DtpHeld(
        key: key,
        total: 4,
        bodies: {0: bodies[0]},
        parityBody: null,
        firstSeen: start,
        lastSeen: start,
        highest: 0,
        retries: {0: 1 << 8, 1: 1 << 0 | 1 << 8 | 1 << 9},
      );
      expect(rules.askFor(asker, 0x02).answerNumber, 10);
      expect(rules.askFor(asker, 0x04).answerNumber, 10);
      final held = DtpHeld(
        key: key,
        total: 4,
        bodies: {0: bodies[0], 3: bodies[3]},
        parityBody: null,
        firstSeen: start,
        lastSeen: start,
        highest: 3,
        retries: {0: 1 << 0 | 1 << 8, 3: 1 << 0},
      );
      expect(rules.askFor(held, 0x06).answerNumber, 9);
    });
  });
}
