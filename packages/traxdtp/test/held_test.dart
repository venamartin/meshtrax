import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';

// What a phone holds of a transfer, for answering another phone's ask in
// its sender's place: the packets byte for byte, whether its first copy was
// the sender's own, whether its key held another transfer, and the retry
// counts heard on its packets.

const DtpLayout layout = DtpLayout(5);
const Duration window = Duration(minutes: 20);
const Duration keepFor = Duration(hours: 24, minutes: 20);
const int sender = 0x1234;
final DateTime start = DateTime(2026, 12, 15, 9);

List<Uint8List> bodiesOf(int count, {int seed = 7}) => [
  for (var n = 0; n < count; n++)
    Uint8List.fromList(
      List<int>.generate(
        n == count - 1 ? 40 : 150,
        (i) => (i * 37 + (seed + n) * 11) & 0xFF,
      ),
    ),
];

List<Uint8List> blobsOf(int count, {int id = 11, int seed = 7}) => layout.build(
  bodies: bodiesOf(count, seed: seed),
  senderPrefix: sender,
  id: id,
);

DtpReassembler reassembler() =>
    DtpReassembler(layout: layout, ttl: window, keepFor: keepFor);

DtpKey keyOf(int id, {int channelIndex = 0}) => DtpKey(
  kind: layout.kind,
  senderPrefix: sender,
  id: id,
  channelIndex: channelIndex,
);

void main() {
  group('a packet rebuilt from its body', () {
    test('is byte for byte the one the transfer was built with, its retry '
        'count as given', () {
      final bodies = bodiesOf(3);
      final blobs = layout.build(bodies: bodies, senderPrefix: sender, id: 9);
      for (var i = 0; i <= 3; i++) {
        final body = i < 3 ? bodies[i] : DtpLayout.parityBody(bodies);
        final packet = layout.packet(
          senderPrefix: sender,
          id: 9,
          index: i,
          total: 3,
          body: body,
        );
        expect(packet, blobs[i]);
        final answer = layout.packet(
          senderPrefix: sender,
          id: 9,
          index: i,
          total: 3,
          body: body,
          retry: 12,
        );
        expect(answer, layout.again(blobs[i], 12));
        expect(layout.read(answer)!.isAnswer, isTrue);
      }
    });

    test('retry counts 0 to 7 are the sender\'s own copies, 8 to 15 '
        'answers', () {
      for (var retry = 0; retry < 16; retry++) {
        expect(DtpLayout.isAnswerNumber(retry), retry >= 8);
        final copy = layout.again(blobsOf(1)[0], retry);
        expect(layout.read(copy)!.isAnswer, retry >= 8);
      }
    });
  });

  group('lookup', () {
    test('finds a transfer coming in and one held whole; none it doesn\'t '
        'hold', () {
      final r = reassembler();
      final coming = blobsOf(3, id: 1);
      r.add(coming[0], now: start);
      r.add(coming[2], now: start);
      for (final blob in blobsOf(2, id: 2)) {
        r.add(blob, now: start);
      }

      final partial = r.lookup(keyOf(1))!;
      expect(partial.completedAt, isNull);
      expect(partial.holds(0x05), isTrue);
      expect(partial.holds(0x02), isFalse);
      expect(partial.body(1), isNull);
      expect(partial.body(3), isNull, reason: 'no repair packet yet');

      final whole = r.lookup(keyOf(2))!;
      expect(whole.completedAt, start);
      expect(whole.holds(0x07), isTrue, reason: 'the repair packet too');
      expect(r.lookup(keyOf(3)), isNull);
      expect(r.lookup(keyOf(2, channelIndex: 1)), isNull);
    });

    test('rebuilds every packet of a transfer held whole, the repair packet '
        'too though it never came, with an answer\'s number', () {
      final r = reassembler();
      final blobs = blobsOf(3);
      for (final blob in blobs.take(3)) {
        r.add(blob, now: start);
      }
      final held = r.lookup(keyOf(11))!;
      expect(held.parityBody, isNull);
      for (var i = 0; i <= 3; i++) {
        expect(held.packet(layout, i, retry: 9), layout.again(blobs[i], 9));
      }
      expect(held.packet(layout, 4, retry: 9), isNull);
    });

    test('rebuilds the packet the repair packet stood in for as it was', () {
      final r = reassembler();
      final blobs = blobsOf(4);
      r.add(blobs[0], now: start);
      r.add(blobs[2], now: start);
      r.add(blobs[3], now: start);
      expect(
        r.add(blobs[4], now: start).result!.rebuilt.recoveredWithParity,
        isTrue,
      );
      final held = r.lookup(keyOf(11))!;
      expect(held.packet(layout, 1, retry: 0), blobs[1]);
    });

    test('is a copy: what it holds stays the reassembler\'s', () {
      final r = reassembler();
      r.add(blobsOf(3)[0], now: start);
      r.lookup(keyOf(11))!.bodies.clear();
      expect(r.lookup(keyOf(11))!.bodies, hasLength(1));
    });
  });

  group('the first copy here', () {
    test('of the sender\'s own makes a transfer that can be sent on; an '
        'answer\'s doesn\'t', () {
      final r = reassembler();
      final mine = blobsOf(2, id: 1);
      r.add(layout.again(mine[1], 3), now: start);
      r.add(mine[0], now: start);
      expect(r.lookup(keyOf(1))!.firstRetry, 3);
      expect(r.lookup(keyOf(1))!.firstCopyOriginal, isTrue);

      final answered = blobsOf(2, id: 2);
      r.add(layout.again(answered[0], 8), now: start);
      r.add(answered[1], now: start);
      expect(r.lookup(keyOf(2))!.firstRetry, 8);
      expect(r.lookup(keyOf(2))!.completedAt, start);
      expect(r.lookup(keyOf(2))!.firstCopyOriginal, isFalse);
    });

    test('not known (kept from before it was) makes one that can\'t', () {
      final held = DtpHeld(
        key: keyOf(1),
        total: 1,
        bodies: {0: Uint8List(3)},
        parityBody: null,
        firstSeen: start,
        lastSeen: start,
        highest: 0,
      );
      expect(held.firstCopyOriginal, isFalse);
    });

    test('is kept with the transfer held whole, and when it was', () {
      final r = reassembler();
      final blobs = blobsOf(2);
      r.add(blobs[0], now: start);
      final later = start.add(const Duration(minutes: 30));
      r.add(blobs[1], now: later);
      final held = r.lookup(keyOf(11))!;
      expect((held.firstSeen, held.completedAt), (start, later));
    });
  });

  group('a key that held two transfers', () {
    test('is marked when a packet\'s body conflicts', () {
      final r = reassembler();
      r.add(blobsOf(3, seed: 1)[0], now: start);
      expect(r.lookup(keyOf(11))!.conflicted, isFalse);
      final other = blobsOf(3, seed: 2);
      expect(r.add(other[0], now: start).status, DtpStatus.conflicting);
      expect(r.lookup(keyOf(11))!.conflicted, isTrue);
      r.add(other[1], now: start);
      r.add(other[2], now: start);
      expect(r.lookup(keyOf(11))!.completedAt, start);
      expect(r.lookup(keyOf(11))!.conflicted, isTrue, reason: 'ever');
    });

    test('is marked when its count of packets differs', () {
      final r = reassembler();
      r.add(blobsOf(3)[0], now: start);
      r.add(blobsOf(2)[0], now: start);
      expect(r.lookup(keyOf(11))!.conflicted, isTrue);
    });

    test('is marked when a transfer held whole meets another under its '
        'key, though that one is accepted as new', () {
      final r = reassembler();
      for (final blob in blobsOf(2, seed: 1)) {
        r.add(blob, now: start);
      }
      final outcome = r.add(blobsOf(2, seed: 2)[0], now: start);
      expect(outcome.status, DtpStatus.accepted);
      expect(r.lookup(keyOf(11))!.conflicted, isTrue);
    });
  });

  test('the retry counts heard on each packet are kept, late copies of a '
      'transfer held whole too', () {
    final r = reassembler();
    final blobs = blobsOf(2);
    r.add(blobs[0], now: start);
    r.add(layout.again(blobs[0], 1), now: start);
    r.add(layout.again(blobs[1], 9), now: start);
    expect(r.lookup(keyOf(11))!.completedAt, start);
    r.add(layout.again(blobs[1], 12), now: start);
    r.add(layout.again(blobs[2], 2), now: start);
    final held = r.lookup(keyOf(11))!;
    expect(held.retries, {0: 1 << 0 | 1 << 1, 1: 1 << 9 | 1 << 12, 2: 1 << 2});
    expect(held.retriesOn(0x03), 1 << 0 | 1 << 1 | 1 << 9 | 1 << 12);
    expect(held.retriesOn(0x04), 1 << 2);
  });

  test('the fingerprint of a packet it holds matches its body\'s checksum, '
      'and no other', () {
    final r = reassembler();
    final blobs = blobsOf(3);
    for (final blob in blobs.take(3)) {
      r.add(blob, now: start);
    }
    final held = r.lookup(keyOf(11))!;
    final bodies = bodiesOf(3);
    expect(held.fingerprintMatches(0, dtpChecksum(bodies[0])), isTrue);
    expect(held.fingerprintMatches(1, dtpChecksum(bodies[0])), isFalse);
    expect(
      held.fingerprintMatches(3, dtpChecksum(DtpLayout.parityBody(bodies))),
      isTrue,
    );
    expect(
      held.fingerprintMatches(0, dtpChecksum(bodiesOf(3, seed: 8)[0])),
      isFalse,
    );
    expect(held.fingerprintMatches(4, 0), isFalse);
  });

  test('what it knows of a transfer comes back after a restart', () {
    final before = reassembler();
    final coming = blobsOf(3, id: 1);
    before.add(layout.again(coming[0], 2), now: start);
    before.add(coming[2], now: start);
    final whole = blobsOf(2, id: 2, seed: 1);
    before.add(whole[0], now: start);
    before.add(blobsOf(2, id: 2, seed: 2)[0], now: start);
    before.add(blobsOf(2, id: 2, seed: 2)[1], now: start);
    final done = start.add(const Duration(minutes: 5));
    before.add(layout.again(blobsOf(2, id: 2, seed: 2)[2], 10), now: done);

    final after = reassembler()..restore(before.held);
    for (final id in [1, 2]) {
      final was = before.lookup(keyOf(id))!;
      final now = after.lookup(keyOf(id))!;
      expect(now.firstRetry, was.firstRetry);
      expect(now.conflicted, was.conflicted);
      expect(now.retries, was.retries);
      expect(now.firstSeen, was.firstSeen);
      expect(now.completedAt, was.completedAt);
    }
    expect(after.lookup(keyOf(1))!.firstRetry, 2);
    expect(after.lookup(keyOf(2))!.conflicted, isTrue);
    expect(after.lookup(keyOf(2))!.firstSeen, start);
  });
}
