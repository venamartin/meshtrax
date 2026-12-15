import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';

// Local repair ("Help others get the rest"): a phone that holds a transfer
// another phone asked its sender for packets of answers in the sender's
// place, by the rules of the design the owner approved on 2026-12-15.

const DtpLayout layout = DtpLayout(5);
const int me = 0xAAAA;
const int sender = 0x1234;
const int asker = 0xBEEF;
const int id = 0x3a;
const Duration keepFor = Duration(hours: 24, minutes: 20);

/// A, a full packet's airtime, and the transfer's gap: round numbers here.
const Duration a = Duration(seconds: 1);
const Duration gap = Duration(seconds: 2);

/// What another phone's answer puts the rest back by, for each packet left:
/// the gap, 8 s and 3A.
const Duration unit = Duration(seconds: 2 + 8 + 3);

/// When the transfer came, and when the ask is heard.
final DateTime came = DateTime(2026, 12, 15, 9);
final DateTime heard = came.add(const Duration(minutes: 10));

final List<Uint8List> bodies = [
  for (var n = 0; n < 4; n++)
    Uint8List.fromList(List<int>.generate(100 + n, (i) => (i * 7 + n) & 0xFF)),
];
final List<Uint8List> blobs = layout.build(
  bodies: bodies,
  senderPrefix: sender,
  id: id,
);
const DtpKey key = DtpKey(
  kind: 5,
  senderPrefix: sender,
  id: id,
  channelIndex: 0,
);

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

/// A reassembler that took [these] packets at [at] (all of the transfer).
DtpReassembler holding({Iterable<Uint8List>? these, DateTime? at}) {
  final r = DtpReassembler(
    layout: layout,
    selfPrefix: me,
    ttl: const Duration(minutes: 20),
    keepFor: keepFor,
  );
  for (final blob in these ?? blobs) {
    r.add(blob, now: at ?? came);
  }
  return r;
}

DtpRequest request(
  int missing, {
  int number = 9,
  int fingerprintIndex = 0,
  int? fingerprint,
  bool legacy = false,
  int total = 4,
}) => legacy
    ? DtpRequest(id: id, total: total, missing: missing)
    : DtpRequest(
        id: id,
        total: total,
        missing: missing,
        answerNumber: number,
        fingerprintIndex: fingerprintIndex,
        fingerprint: fingerprint ?? dtpChecksum(bodies[fingerprintIndex]),
      );

DtpAsk ask(
  int missing, {
  DtpRequest? body,
  int hops = 0,
  DateTime? at,
  int from = asker,
  int requestId = 1,
  int to = sender,
}) => DtpAsk(
  request: body ?? request(missing),
  requestId: requestId,
  asker: from,
  sender: to,
  channelIndex: 0,
  hops: hops,
  at: at ?? heard,
);

DtpRepairFacts facts({
  bool on = true,
  bool live = true,
  bool sendModeMatches = true,
  bool loadHigh = false,
  Duration airtime = a,
}) => DtpRepairFacts(
  on: on,
  live: live,
  selfPrefix: me,
  sendModeMatches: sendModeMatches,
  loadHigh: loadHigh,
  airtime: airtime,
  gap: gap,
  keepFor: keepFor,
);

DtpRepairer repairer({DtpRepairBudget? budget, double random = 0}) =>
    DtpRepairer(
      layout: layout,
      budget: budget ?? DtpRepairBudget(),
      random: _Fixed(random),
    );

DtpRepairDecision hear(
  DtpRepairer repairer,
  DtpAsk ask, {
  DtpRepairFacts? given,
  DtpReassembler? held,
}) => repairer.overheard(
  ask,
  facts: given ?? facts(),
  lookup: (held ?? holding()).lookup,
);

/// A copy of packet [index] with retry count [retry], heard at [at].
void copy(DtpRepairer repairer, int index, int retry, DateTime at) =>
    repairer.copyHeard(
      layout.read(layout.again(blobs[index], retry))!,
      channelIndex: 0,
      at: at,
    );

DtpRepairStep next(DtpRepair repair, DateTime now, {bool queueEmpty = true}) =>
    repair.next(now, queueEmpty: queueEmpty, loadHigh: false);

/// Sends what [repair] gives at [now] and says which packet went.
int sendAt(DtpRepair repair, DateTime now) {
  final step = next(repair, now);
  expect(step, isA<DtpRepairSend>(), reason: 'at $now');
  final send = step as DtpRepairSend;
  expect(repair.mayGo(send.index, now), isTrue);
  repair.went(send.index, now);
  return send.index;
}

DtpAnswerPacket answer(int index, int number, {int kind = 5}) =>
    (kind: kind, sender: sender, id: id, index: index, number: number);

void main() {
  group('timing', () {
    test('tier d opens 2A + d x 14A after the ask, starts within 6A of '
        'that, and closes as the next opens (SF11/250, A 1.5 s)', () {
      const a = Duration(milliseconds: 1500);
      Duration s(num seconds) =>
          Duration(microseconds: (seconds * 1000000).round());
      final tiers = {
        0: (s(3), s(12), s(24)),
        1: (s(24), s(33), s(45)),
        2: (s(45), s(54), s(66)),
        3: (s(66), s(75), s(87)),
        8: (s(171), s(180), s(192)),
      };
      for (final MapEntry(key: d, value: (first, last, close))
          in tiers.entries) {
        expect(DtpRepairTiming.start(d, a, _Fixed(0)), first, reason: '$d');
        expect(DtpRepairTiming.start(d, a, _Fixed(1)), last, reason: '$d');
        expect(DtpRepairTiming.close(d, a), close, reason: '$d');
      }
      expect(DtpRepairTiming.latest(a), s(180));
    });

    test('at SF7/62.5 (A about 0.59 s) tier 0 is 1.2 to 4.7 s and tier 8 '
        '67 to 71 s', () {
      const a = Duration(milliseconds: 588);
      int ms(Duration d) => (d.inMicroseconds / 1000).round();
      expect(ms(DtpRepairTiming.start(0, a, _Fixed(0))), 1176);
      expect(ms(DtpRepairTiming.start(0, a, _Fixed(1))), 4704);
      expect(ms(DtpRepairTiming.close(0, a)), 9408);
      expect(ms(DtpRepairTiming.start(8, a, _Fixed(0))), 67032);
      expect(ms(DtpRepairTiming.start(8, a, _Fixed(1))), 70560);
      expect(ms(DtpRepairTiming.close(8, a)), 75264);
    });

    test('the random part spreads over the 6A of a tier', () {
      final random = math.Random(3);
      for (var n = 0; n < 200; n++) {
        final start = DtpRepairTiming.start(2, a, random);
        expect(start, greaterThanOrEqualTo(a * 30));
        expect(start, lessThan(a * 36));
      }
    });

    test('a repair starts and closes by the hops its ask came through', () {
      final decision = hear(repairer(random: 0.5), ask(0x06, hops: 2));
      final repair = decision.repair!;
      expect(repair.startAt, heard.add(a * (2 + 28 + 3)));
      expect(repair.closeAt, heard.add(a * (2 + 14 * 3)));
      expect(repair.answerNumber, 9);
    });
  });

  group('who repairs', () {
    test('a phone that holds every packet asked for, with the setting on', () {
      final decision = hear(repairer(), ask(0x16));
      expect(decision.why, isNull);
      final repair = decision.repair!;
      expect(repair.packets.keys, [1, 2, 4]);
      for (final i in [1, 2, 4]) {
        expect(repair.packets[i], layout.again(blobs[i], 9));
      }
    });

    test('nobody with the setting off, or for an ask not heard live', () {
      expect(
        hear(repairer(), ask(0x06), given: facts(on: false)).why,
        DtpNoRepair.off,
      );
      expect(
        hear(repairer(), ask(0x06), given: facts(live: false)).why,
        DtpNoRepair.notLive,
      );
    });

    test('not the asker, nor the sender', () {
      expect(hear(repairer(), ask(0x06, from: me)).why, DtpNoRepair.ownAsk);
      expect(hear(repairer(), ask(0x06, to: me)).why, DtpNoRepair.ownTransfer);
    });

    test('would it, with the setting off: the same checks, nothing '
        'changed', () {
      final r = repairer();
      final off = facts(on: false);
      DtpNoRepair? would(DtpRepairFacts given, {DtpReassembler? held}) =>
          r.wouldRepair(
            ask(0x06),
            facts: given,
            lookup: (held ?? holding()).lookup,
          );
      expect(would(off), isNull);
      expect(r.repairs, isEmpty);
      expect(would(facts(on: false, live: false)), DtpNoRepair.notLive);
      expect(
        would(facts(on: false, sendModeMatches: false)),
        DtpNoRepair.sendModeDiffers,
      );
      expect(
        would(off, held: holding(these: blobs.take(2))),
        DtpNoRepair.notHeld,
      );
      // It took no note of the ask: with the setting on, it repairs it.
      expect(hear(r, ask(0x06)).why, isNull);
      copy(r, 1, 12, heard.subtract(a));
      copy(r, 2, 12, heard.subtract(a));
      expect(would(off), DtpNoRepair.heldDown);
    });

    test('an ask through up to 8 repeaters, not more', () {
      expect(hear(repairer(), ask(0x06, hops: 8)).why, isNull);
      expect(hear(repairer(), ask(0x06, hops: 9)).why, DtpNoRepair.tooFar);
    });

    test('not an ask for nothing', () {
      expect(hear(repairer(), ask(0)).why, DtpNoRepair.nothingAsked);
    });

    test('only holding every packet asked for, of a transfer of as many '
        'packets', () {
      final partial = holding(these: [blobs[0], blobs[1], blobs[3]]);
      expect(hear(repairer(), ask(0x02), held: partial).why, isNull);
      expect(
        hear(repairer(), ask(0x06), held: partial).why,
        DtpNoRepair.notHeld,
      );
      expect(
        hear(repairer(), ask(0x10), held: partial).why,
        DtpNoRepair.notHeld,
        reason: 'no repair packet, and not all the data to make it',
      );
      expect(
        hear(repairer(), ask(0x06), held: holding(these: [])).why,
        DtpNoRepair.notHeld,
      );
      expect(
        hear(repairer(), ask(0x06, body: request(0x06, total: 5))).why,
        DtpNoRepair.totalDiffers,
      );
    });

    test('only a transfer whose first copy here was the sender\'s own', () {
      final answered = holding(
        these: [layout.again(blobs[0], 8), ...blobs.skip(1)],
      );
      expect(
        hear(repairer(), ask(0x06), held: answered).why,
        DtpNoRepair.notOriginal,
      );
      final ownRetry = holding(
        these: [layout.again(blobs[0], 7), ...blobs.skip(1)],
      );
      expect(hear(repairer(), ask(0x06), held: ownRetry).why, isNull);
    });

    test('only a transfer first heard here less than its keeping ago', () {
      final r = holding();
      expect(
        hear(repairer(), ask(0x06, at: came.add(keepFor - a)), held: r).why,
        isNull,
      );
      expect(
        hear(repairer(), ask(0x06, at: came.add(keepFor)), held: r).why,
        DtpNoRepair.tooOld,
      );
    });

    test('only the transfer the ask\'s fingerprint names', () {
      expect(
        hear(
          repairer(),
          ask(0x06, body: request(0x06, fingerprintIndex: 3)),
        ).why,
        isNull,
      );
      expect(
        hear(
          repairer(),
          ask(0x06, body: request(0x06, fingerprint: 0x123456)),
        ).why,
        DtpNoRepair.fingerprintDiffers,
      );
      // A packet it doesn't hold can't be told by.
      final partial = holding(these: [blobs[1], blobs[2], blobs[3]]);
      expect(
        hear(repairer(), ask(0x06), held: partial).why,
        DtpNoRepair.fingerprintDiffers,
      );
    });

    test('only sending as the ask came, on a channel not busy', () {
      expect(
        hear(repairer(), ask(0x06), given: facts(sendModeMatches: false)).why,
        DtpNoRepair.sendModeDiffers,
      );
      expect(
        hear(repairer(), ask(0x06), given: facts(loadHigh: true)).why,
        DtpNoRepair.loadHigh,
      );
    });

    group('an ask from 1.15.0, with no number and no fingerprint', () {
      DtpAsk old({DateTime? at, int requestId = 1}) => ask(
        0x06,
        body: request(0x06, legacy: true),
        at: at,
        requestId: requestId,
      );

      test('is answered with 12 to 15 by its request id and asker', () {
        for (final requestId in [1, 2, 3, 4]) {
          final repair = hear(repairer(), old(requestId: requestId)).repair!;
          final number = DtpRequest.legacyAnswerNumber(
            requestId: requestId,
            asker: asker,
          );
          expect(repair.answerNumber, number);
          expect(layout.read(repair.packets[1]!)!.retry, number);
        }
      });

      test('only for a transfer first heard here less than an hour ago', () {
        final r = holding();
        final hour = came.add(const Duration(hours: 1));
        expect(
          hear(repairer(), old(at: hour.subtract(a)), held: r).why,
          isNull,
        );
        expect(
          hear(repairer(), old(at: hour), held: r).why,
          DtpNoRepair.legacyTooOld,
        );
      });

      test('never for a key that held another transfer too', () {
        final other = layout.build(
          bodies: [
            Uint8List.fromList([1, 2, 3]),
          ],
          senderPrefix: sender,
          id: id,
        );
        final r = holding(these: [other[0], ...blobs]);
        expect(r.lookup(key)!.conflicted, isTrue);
        expect(
          hear(repairer(), old(), held: r).why,
          DtpNoRepair.legacyConflicted,
        );
        // An ask with a fingerprint tells the transfers apart.
        expect(hear(repairer(), ask(0x06), held: r).why, isNull);
      });
    });
  });

  group('sending', () {
    test('ascending, each once, the transfer\'s gap apart, then done', () {
      final repair = hear(repairer(), ask(0x16)).repair!;
      final start = repair.startAt;
      expect(start, heard.add(a * 2));
      final early = next(repair, heard);
      expect((early as DtpRepairWait).until, start);
      expect(sendAt(repair, start), 1);
      final wait = next(repair, start.add(a));
      expect((wait as DtpRepairWait).until, start.add(gap));
      expect(sendAt(repair, start.add(gap)), 2);
      expect(sendAt(repair, start.add(gap * 2)), 4);
      expect(repair.end, isA<DtpRepairDone>());
      expect(next(repair, start.add(gap * 3)), isA<DtpRepairDone>());
      expect(repair.sent, {1, 2, 4});
    });

    test('gives up when its first packet can\'t go before the next tier '
        'opens', () {
      final repair = hear(repairer(), ask(0x06, hops: 1)).repair!;
      expect(repair.closeAt, heard.add(a * 30));
      final step = next(repair, repair.closeAt);
      expect((step as DtpRepairStopped).why, DtpNoRepair.late);

      // The radio takes it too late: the window closed while it waited for
      // a quiet channel.
      final other = hear(repairer(), ask(0x06)).repair!;
      expect(next(other, other.startAt), isA<DtpRepairSend>());
      expect(other.mayGo(1, other.closeAt), isFalse);
      expect((other.end as DtpRepairStopped).why, DtpNoRepair.late);
    });

    test('a packet after the first may go after the window closed', () {
      final repair = hear(repairer(), ask(0x06)).repair!;
      expect(sendAt(repair, repair.startAt), 1);
      expect(sendAt(repair, repair.closeAt.add(gap)), 2);
    });

    test('gives up with its own sending not done, or the channel busy, '
        'when its turn comes', () {
      final busy = hear(repairer(), ask(0x06)).repair!;
      final step = next(busy, busy.startAt, queueEmpty: false);
      expect((step as DtpRepairStopped).why, DtpNoRepair.busy);

      final loaded = hear(repairer(), ask(0x06)).repair!;
      final load = loaded.next(
        loaded.startAt,
        queueEmpty: true,
        loadHigh: true,
      );
      expect((load as DtpRepairStopped).why, DtpNoRepair.loadHigh);
    });

    test('stopped by the app, it sends nothing more', () {
      final repair = hear(repairer(), ask(0x06)).repair!;
      repair.stop();
      expect((repair.end as DtpRepairStopped).why, DtpNoRepair.stopped);
      expect(repair.mayGo(1, repair.startAt), isFalse);
    });
  });

  group('standing down', () {
    test('a packet heard from another phone since the ask is not sent', () {
      final r = repairer();
      final repair = hear(r, ask(0x16)).repair!;
      copy(r, 2, 9, heard.add(const Duration(milliseconds: 500)));
      expect(repair.skipped, {2});
      expect(repair.left, [1, 4]);
    });

    test('a copy heard before the ask doesn\'t count', () {
      final r = repairer();
      final repair = hear(r, ask(0x06)).repair!;
      copy(r, 1, 0, heard.subtract(a));
      expect(repair.left, [1, 2]);
    });

    test('hearing another phone\'s answer puts the rest back by (packets '
        'left) x (gap + 8 s + 3A); what is still unheard then goes', () {
      final r = repairer();
      final repair = hear(r, ask(0x1E)).repair!; // 1, 2, 3, 4
      final start = repair.startAt;
      expect(sendAt(repair, start), 1);
      final other = start.add(const Duration(milliseconds: 300));
      copy(r, 2, 9, other);
      expect(repair.left, [3, 4]);
      final back = other.add(unit * 2);
      expect(repair.dueAt, back);
      expect((next(repair, start.add(gap)) as DtpRepairWait).until, back);

      // The other phone sent packet 3 too, then stalled.
      copy(r, 3, 9, other.add(gap));
      expect(repair.left, [4]);
      expect(repair.dueAt, back, reason: 'never brought forward');
      expect(sendAt(repair, back), 4);
      expect(repair.end, isA<DtpRepairDone>());
      expect(repair.sent, {1, 4});
    });

    test('pushed back before its first packet past its window, it gives '
        'up', () {
      final r = repairer();
      final repair = hear(r, ask(0x0E)).repair!; // 1, 2, 3
      copy(r, 1, 9, heard.add(a));
      expect(repair.dueAt, heard.add(a + unit * 2));
      expect(repair.dueAt.isAfter(repair.closeAt), isTrue);
      final step = next(repair, heard.add(a * 2));
      expect((step as DtpRepairStopped).why, DtpNoRepair.late);
    });

    test('every packet heard from others: done, nothing sent', () {
      final r = repairer();
      final repair = hear(r, ask(0x06)).repair!;
      copy(r, 1, 9, heard.add(a));
      copy(r, 2, 9, heard.add(a * 2));
      expect(repair.end, isA<DtpRepairDone>());
      expect(repair.sent, isEmpty);
      expect(r.repairOf(key), isNull);
    });

    test('checked again just before the radio takes each packet', () {
      final r = repairer();
      final repair = hear(r, ask(0x0E)).repair!; // 1, 2, 3
      final start = repair.startAt;
      expect(sendAt(repair, start), 1);
      final step = next(repair, start.add(gap)) as DtpRepairSend;
      expect(step.index, 2);
      // While it waited for a quiet channel, another phone sent packet 2.
      copy(r, 2, 9, start.add(gap + a));
      expect(repair.mayGo(2, start.add(gap * 2)), isFalse);
      // ... and the rest waits.
      expect(repair.mayGo(3, start.add(gap * 2)), isFalse);
      final resume = start.add(gap + a + unit);
      expect((next(repair, start.add(gap * 2)) as DtpRepairWait).until, resume);
      expect(sendAt(repair, resume), 3);
    });

    test('its own packets heard back change nothing', () {
      final r = repairer();
      final repair = hear(r, ask(0x06)).repair!;
      final start = repair.startAt;
      expect(sendAt(repair, start), 1);
      copy(r, 1, 9, start.add(a));
      expect(repair.dueAt, start.add(gap));
      expect(repair.left, [2]);
    });
  });

  group('hold-down', () {
    test('a packet sent here is not sent again for 2 minutes', () {
      final r = repairer();
      final first = hear(r, ask(0x02)).repair!;
      final sentAt = first.startAt;
      expect(sendAt(first, sentAt), 1);

      final soon = sentAt.add(const Duration(minutes: 1));
      final second = hear(r, ask(0x06, from: 0xCAFE, at: soon)).repair!;
      expect(second.packets.keys, [2]);
      final later = sentAt.add(DtpRepairer.holdDown);
      final third = hear(r, ask(0x06, from: 0xD00D, at: later)).repair!;
      expect(third.packets.keys, [1, 2]);
    });

    test('nor one heard going in an answer; a copy of the sender\'s own '
        'doesn\'t hold it down', () {
      final r = repairer();
      copy(r, 1, 12, heard.subtract(const Duration(minutes: 1)));
      copy(r, 2, 3, heard.subtract(const Duration(minutes: 1)));
      expect(hear(r, ask(0x06)).repair!.packets.keys, [2]);
    });

    test('with every packet asked for held down, nothing', () {
      final r = repairer();
      copy(r, 1, 12, heard.subtract(a));
      copy(r, 2, 12, heard.subtract(a));
      expect(hear(r, ask(0x06)).why, DtpNoRepair.heldDown);
    });
  });

  group('one ask at a time for a transfer', () {
    test('a newer ask replaces the older one\'s repair', () {
      final r = repairer();
      final older = hear(r, ask(0x06)).repair!;
      final newer = hear(r, ask(0x04, from: 0xCAFE, at: heard.add(a)));
      expect(newer.replaced, same(older));
      expect((older.end as DtpRepairStopped).why, DtpNoRepair.replaced);
      expect(next(older, older.startAt), older.end);
      expect(r.repairOf(key), same(newer.repair));
      expect(newer.repair!.packets.keys, [2]);
    });

    test('even one this phone doesn\'t take', () {
      final r = repairer();
      final older = hear(r, ask(0x06)).repair!;
      final newer = hear(
        r,
        ask(0x06, from: 0xCAFE, body: request(0x06, fingerprint: 1)),
      );
      expect(newer.why, DtpNoRepair.fingerprintDiffers);
      expect(newer.replaced, same(older));
      expect(r.repairOf(key), isNull);
    });

    test('another copy of the same ask changes nothing', () {
      final r = repairer(random: 0.1);
      final first = hear(r, ask(0x06)).repair!;
      final again = hear(r, ask(0x06, hops: 3, at: heard.add(a)));
      expect(again.why, DtpNoRepair.again);
      expect(again.repair, same(first));
      expect(again.replaced, isNull);
      expect(first.end, isNull);
      expect(first.startAt, heard.add(a * 2.6));
    });

    test('a copy heard first as a channel datagram only doesn\'t count; '
        'its live copy does', () {
      final r = repairer();
      expect(
        hear(r, ask(0x06), given: facts(live: false)).why,
        DtpNoRepair.notLive,
      );
      expect(hear(r, ask(0x06)).repair, isNotNull);
    });

    test('a packet the radio took as the repair was replaced still counts, '
        'and is held down', () {
      final budget = DtpRepairBudget();
      final r = repairer(budget: budget);
      final older = hear(r, ask(0x06)).repair!;
      final start = older.startAt;
      expect(next(older, start), isA<DtpRepairSend>());
      expect(older.mayGo(1, start), isTrue);
      final newer = hear(r, ask(0x06, from: 0xCAFE, at: start));
      older.went(1, start);
      expect(budget.used(start), 1);
      expect(budget.repairedFor(asker, start), isTrue);
      expect(newer.repair!.packets.keys, [1, 2], reason: 'heard before');
      final third = hear(r, ask(0x06, from: 0xD00D, at: start.add(a)));
      expect(third.repair!.packets.keys, [2]);
    });

    test('an ask for another transfer leaves it be', () {
      final r = repairer();
      final first = hear(r, ask(0x06)).repair!;
      hear(r, ask(0x06, to: 0x5678, from: 0xCAFE));
      expect(first.end, isNull);
    });
  });

  group('the area budget', () {
    test('counts each answer packet once, by kind, sender, transfer, packet '
        'and number; no copy of a sender\'s own', () {
      final budget = DtpRepairBudget();
      expect(budget.heard(answer(1, 9), heard), isTrue);
      expect(budget.heard(answer(1, 9), heard.add(a)), isFalse);
      expect(budget.used(heard), 1);
      budget.heard(answer(1, 10), heard);
      budget.heard(answer(2, 9), heard);
      budget.heard(answer(1, 9, kind: 6), heard);
      budget.heard((
        kind: 5,
        sender: 0x5678,
        id: id,
        index: 1,
        number: 9,
      ), heard);
      budget.heard((
        kind: 5,
        sender: sender,
        id: 7,
        index: 1,
        number: 9,
      ), heard);
      expect(budget.heard(answer(3, 7), heard), isFalse);
      expect(budget.used(heard), 6);
    });

    test('counts the last 10 minutes, from each packet\'s last copy', () {
      final budget = DtpRepairBudget();
      budget.heard(answer(1, 9), heard);
      budget.heard(answer(2, 9), heard);
      budget.heard(answer(2, 9), heard.add(const Duration(minutes: 5)));
      final ten = heard.add(DtpRepairBudget.window);
      expect(budget.used(ten.subtract(a)), 2);
      expect(budget.used(ten), 1);
      expect(budget.used(ten.add(const Duration(minutes: 5))), 0);
    });

    test('a whole answer must fit: 15 packets, the ones counted already '
        'free', () {
      final budget = DtpRepairBudget();
      for (var i = 0; i < 12; i++) {
        budget.heard(answer(i % 4, 8 + i ~/ 4), heard);
      }
      final three = [answer(1, 11), answer(2, 11), answer(3, 11)];
      expect(budget.fits(three, heard), isTrue);
      expect(budget.fits([...three, answer(0, 11)], heard), isFalse);
      expect(budget.fits([...three, answer(0, 8)], heard), isTrue);
    });

    test('an ask that doesn\'t fit isn\'t repaired, heard or at its turn', () {
      final budget = DtpRepairBudget();
      for (var i = 0; i < 14; i++) {
        budget.heard(answer(i % 4, 8 + i ~/ 4, kind: 6), heard);
      }
      expect(hear(repairer(budget: budget), ask(0x06)).why, DtpNoRepair.budget);
      expect(hear(repairer(budget: budget), ask(0x02)).why, isNull);

      final fresh = DtpRepairBudget();
      final repair = hear(repairer(budget: fresh), ask(0x06)).repair!;
      for (var i = 0; i < 14; i++) {
        fresh.heard(answer(i % 4, 8 + i ~/ 4, kind: 6), heard.add(a));
      }
      final step = next(repair, repair.startAt);
      expect((step as DtpRepairStopped).why, DtpNoRepair.budget);
    });

    test('one budget for every kind: another kind\'s answers count', () {
      final budget = DtpRepairBudget();
      final photos = repairer(budget: budget);
      final trex = DtpRepairer(layout: const DtpLayout(6), budget: budget);
      for (var i = 0; i < 4; i++) {
        trex.copyHeard(
          const DtpLayout(6).read(
            const DtpLayout(6).again(
              const DtpLayout(6).build(
                bodies: [Uint8List(3), Uint8List(3), Uint8List(3)],
                senderPrefix: 0x5678,
                id: 1,
              )[i],
              10,
            ),
          )!,
          channelIndex: 0,
          at: heard,
        );
      }
      expect(budget.used(heard), 4);
      final repair = hear(photos, ask(0x06)).repair!;
      sendAt(repair, repair.startAt);
      expect(budget.used(repair.startAt), 5, reason: 'its own count');
    });

    test('at most one ask of each asker repaired here in 10 minutes', () {
      final budget = DtpRepairBudget();
      final r = repairer(budget: budget);
      final first = hear(r, ask(0x06)).repair!;
      expect(budget.repairedFor(asker, first.startAt), isFalse);
      sendAt(first, first.startAt);
      expect(budget.repairedFor(asker, first.startAt), isTrue);

      final other = DtpKey(
        kind: 5,
        senderPrefix: 0x5678,
        id: id,
        channelIndex: 0,
      );
      DtpHeld? holdingOther(DtpKey k) => k == other
          ? DtpHeld(
              key: other,
              total: 4,
              bodies: {for (var i = 0; i < 4; i++) i: bodies[i]},
              parityBody: null,
              firstSeen: came,
              lastSeen: came,
              highest: 4,
              firstRetry: 0,
            )
          : null;
      DtpRepairDecision askOther(DateTime at, int requestId) => r.overheard(
        ask(0x06, to: 0x5678, at: at, requestId: requestId),
        facts: facts(),
        lookup: holdingOther,
      );
      expect(askOther(first.startAt.add(a), 2).why, DtpNoRepair.askerRepaired);
      final later = first.startAt.add(DtpRepairBudget.window);
      expect(askOther(later, 3).why, isNull);
    });

    test('an ask of an asker repaired here meanwhile gives up at its turn', () {
      final budget = DtpRepairBudget();
      final repair = hear(repairer(budget: budget), ask(0x06)).repair!;
      budget.repaired(asker, heard.add(a));
      final step = next(repair, repair.startAt);
      expect((step as DtpRepairStopped).why, DtpNoRepair.askerRepaired);
    });

    test('is kept across a restart as JSON, the old left out', () {
      final budget = DtpRepairBudget();
      budget.heard(answer(1, 9), heard.subtract(const Duration(minutes: 11)));
      budget.heard(answer(2, 9), heard);
      budget.heard(answer(3, 12, kind: 6), heard.add(a));
      budget.repaired(asker, heard);
      budget.repaired(0xCAFE, heard.subtract(const Duration(minutes: 20)));
      final json = jsonDecode(jsonEncode(budget.toJson(heard.add(a))));
      final back = DtpRepairBudget.fromJson(json);
      expect(back.used(heard.add(a)), 2);
      expect(back.fits([answer(2, 9), answer(3, 12, kind: 6)], heard), isTrue);
      expect(back.repairedFor(asker, heard.add(a)), isTrue);
      expect(back.repairedFor(0xCAFE, heard.add(a)), isFalse);
      final ten = heard.add(DtpRepairBudget.window);
      expect(back.used(ten), 1, reason: 'counted from its last copy');
    });

    test('anything it can\'t read starts it empty', () {
      for (final json in [
        null,
        'x',
        <String, Object?>{},
        {'p': 'x', 'a': 3},
        {
          'p': [
            [1, 2],
            'x',
          ],
          'a': [
            ['a', 1],
          ],
        },
      ]) {
        expect(DtpRepairBudget.fromJson(json).used(heard), 0);
      }
    });
  });

  test('clear stops every repair', () {
    final r = repairer();
    final repair = hear(r, ask(0x06)).repair!;
    r.clear();
    expect((repair.end as DtpRepairStopped).why, DtpNoRepair.stopped);
    expect(r.repairs, isEmpty);
  });
}
