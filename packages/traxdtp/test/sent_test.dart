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

  DtpRequest asks(int missing, {int total = 4}) =>
      DtpRequest(id: 0x3a, total: total, missing: missing);

  test('each copy of a packet counts one more in its retry byte, up to '
      'the byte\'s ceiling', () {
    final s = sent();
    final packet = s.blobs[1];
    for (var n = 0; n < 16; n++) {
      final copy = s.copy(packet)!;
      expect(layout.read(copy)!.retry, n);
      expect(layout.same(copy, packet), isTrue);
      s.sends[1]++;
    }
    expect(s.copy(packet), isNull);
    expect(layout.read(s.copy(s.blobs[2])!)!.retry, 0);
  });

  test('takes an ask for its packets, the repair packet too, and no '
      'others', () {
    final s = sent();
    expect(s.dataPackets, 4);
    expect(s.ask(asks(0x06), soon, rules), 0x06);
    expect(s.ask(asks(0x10), soon, rules), 0x10);
    expect(s.asked, 0x16);
    expect(sent(parity: false).ask(asks(0x16), soon, rules), 0x06);
  });

  test('leaves alone an ask for another count of packets, or one after '
      'its receivers no longer keep the rest', () {
    final s = sent();
    expect(s.ask(asks(0x06, total: 5), soon, rules), 0);
    expect(s.ask(asks(0x06), start.add(rules.keepFor), rules), 0);
    expect(s.asked, 0);
    final hoursOn = start.add(const Duration(hours: 5));
    expect(s.keptAt(hoursOn, rules), isTrue);
    expect(s.ask(asks(0x06), hoursOn, rules), 0x06);
  });

  test('answers with the packets asked for, each once per rest', () {
    final s = sent();
    s.ask(asks(0x06), soon, rules);
    s.ask(asks(0x04), soon, rules);
    final first = s.takeAsked(soon, rules);
    expect(first, [1, 2]);
    expect(s.asked, 0);
    expect(s.answer(first, soon, rules), isTrue);
    expect(s.rounds, 1);

    // Asked again within the rest: packet 2 went just now, packet 4 not.
    final within = soon.add(const Duration(minutes: 1));
    s.ask(asks(0x0A), within, rules);
    expect(s.takeAsked(within, rules), [3]);
    // After the rest, again.
    final after = soon.add(rules.askRest);
    s.ask(asks(0x02), after, rules);
    expect(s.takeAsked(after, rules), [1]);
  });

  test('answers nothing once its receivers no longer keep the rest', () {
    final s = sent();
    s.ask(asks(0x06), soon, rules);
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
}
