import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxproto/traxproto.dart';

// Received packets of one kind, collected into whole transfers by sender, id
// and channel for the receive window; the bodies come back in order.

const int otherKind = 5;
const DtpLayout layout = DtpLayout(otherKind);

const Duration window = Duration(minutes: 20);
const Duration keepFor = Duration(hours: 24, minutes: 20);

const int senderA = 0x1234;
const int senderB = 0xBEEF;

/// [count] bodies, the last one short.
List<Uint8List> bodiesOf(int count, {int seed = 7}) => [
  for (var n = 0; n < count; n++)
    Uint8List.fromList(
      List<int>.generate(
        n == count - 1 ? 40 : 150,
        (i) => (i * 37 + (seed + n) * 11) & 0xFF,
      ),
    ),
];

List<Uint8List> blobsOf(
  int count, {
  int id = 11,
  int seed = 7,
  int sender = senderA,
  bool parity = true,
  DtpLayout of = layout,
}) => of.build(
  bodies: bodiesOf(count, seed: seed),
  senderPrefix: sender,
  id: id,
  parity: parity,
);

DtpReassembler reassembler({
  DtpLayout of = layout,
  int? selfPrefix,
  Duration ttl = window,
  int maxConcurrentStreams = 32,
  int maxCompletedStreams = 32,
  void Function(DtpReceived)? onDone,
  void Function(DtpFailure)? onFailed,
  DateTime Function()? clock,
}) => DtpReassembler(
  layout: of,
  selfPrefix: selfPrefix,
  ttl: ttl,
  keepFor: keepFor,
  maxConcurrentStreams: maxConcurrentStreams,
  maxCompletedStreams: maxCompletedStreams,
  onDone: onDone,
  onFailed: onFailed,
  clock: clock,
);

/// Feeds [blobs] to [r] in the given order and returns the transfer, if one
/// completed.
DtpReceived? feed(
  DtpReassembler r,
  List<Uint8List> blobs, {
  int channelIndex = 0,
  DateTime? now,
}) {
  DtpReceived? result;
  for (final blob in blobs) {
    final outcome = r.add(blob, channelIndex: channelIndex, now: now);
    result ??= outcome.result;
  }
  return result;
}

void main() {
  group('whole transfers', () {
    test('a transfer completes, once, with its bodies in order, and its '
        'repair packet after it is a duplicate', () {
      final results = <DtpReceived>[];
      final r = reassembler(selfPrefix: senderB, onDone: results.add);
      feed(r, blobsOf(3));
      expect(results, hasLength(1));
      expect(results.single.rebuilt.bodies, bodiesOf(3));
      expect(results.single.rebuilt.recoveredWithParity, isFalse);
      expect(results.single.key.kind, otherKind);
      expect(results.single.hadParity, isFalse);
      expect(r.pendingCount, 0, reason: 'trailing repair must not linger');
    });

    test('duplicates are ignored and the repair packet rebuilds one lost',
        () {
      final blobs = blobsOf(2);
      final r = reassembler();
      expect(r.add(blobs[0]).status, DtpStatus.accepted);
      expect(r.add(blobs[0]).status, DtpStatus.duplicate);
      final done = r.add(blobs[2]);
      expect(done.status, DtpStatus.completed);
      expect(done.isComplete, isTrue);
      expect(done.result!.rebuilt.bodies, bodiesOf(2));
      expect(done.result!.rebuilt.recoveredWithParity, isTrue);
      expect(done.result!.hadParity, isTrue);
    });

    test('two senders interleaved on one channel do not mix', () {
      final a = blobsOf(2, id: 5, seed: 1);
      final b = blobsOf(2, id: 5, seed: 2, sender: senderB);
      final got = <int, List<Uint8List>>{};
      final r = reassembler(
        onDone: (res) => got[res.key.senderPrefix] = res.rebuilt.bodies,
      );
      feed(r, [a[0], b[1], a[1], b[0]]);
      expect(got[senderA], bodiesOf(2, seed: 1));
      expect(got[senderB], bodiesOf(2, seed: 2));
    });

    test('the same id on different channels stays separate', () {
      final blobs = blobsOf(2, id: 8);
      final r = reassembler();
      expect(r.add(blobs[0], channelIndex: 0).status, DtpStatus.accepted);
      expect(r.add(blobs[1], channelIndex: 1).status, DtpStatus.accepted);
      expect(r.pendingCount, 2);
    });

    // A photo and a TREX from one sender with the same id never merge.
    test('the same sender, id and channel in two kinds are two transfers',
        () {
      const photo = DtpLayout(MeshTraxKind.photo);
      final ours = blobsOf(2, id: 9, seed: 1, parity: false);
      final theirs = blobsOf(2, id: 9, seed: 2, parity: false, of: photo);
      final done = <DtpReceived>[];
      final r = reassembler(onDone: done.add);
      final p = reassembler(of: photo, onDone: done.add);
      for (final blob in [ours[0], theirs[1], theirs[0], ours[1]]) {
        final mine = layout.read(blob) != null;
        expect(
          r.add(blob).status,
          mine ? isNot(DtpStatus.malformed) : DtpStatus.malformed,
        );
        expect(
          p.add(blob).status,
          mine ? DtpStatus.malformed : isNot(DtpStatus.malformed),
        );
      }
      expect(done, hasLength(2));
      final byKind = {for (final d in done) d.key.kind: d};
      expect(byKind[otherKind]!.rebuilt.bodies, bodiesOf(2, seed: 1));
      expect(byKind[MeshTraxKind.photo]!.rebuilt.bodies, bodiesOf(2, seed: 2));
      expect(done[0].key, isNot(done[1].key));
      expect({done[0].key, done[1].key}, hasLength(2));
      expect(
        done[0].key,
        DtpKey(
          kind: done[0].key.kind,
          senderPrefix: senderA,
          id: 9,
          channelIndex: 0,
        ),
      );
    });

    test('clearChannel stops a reused slot finishing with old bytes', () {
      final old = blobsOf(2, id: 9, seed: 1);
      final fresh = blobsOf(2, id: 9, seed: 2, parity: false);
      final failures = <DtpFailure>[];
      final r = reassembler(onFailed: failures.add);
      r.add(old[0], channelIndex: 3);
      r.add(old[0], channelIndex: 4);

      r.clearChannel(3);
      expect(failures.single.key.channelIndex, 3);
      expect(failures.single.reason, DtpFailureReason.channelChanged);
      expect(r.pendingKeys.single.channelIndex, 4);

      // Without the clear, these would complete with the old packet 0.
      expect(feed(r, [fresh[1]], channelIndex: 3), isNull);
      expect(
        feed(r, [fresh[0]], channelIndex: 3)!.rebuilt.bodies,
        bodiesOf(2, seed: 2),
      );
    });
  });

  group('a packet sent again', () {
    test('fills the one that was lost', () {
      final blobs = blobsOf(3, parity: false);
      final r = reassembler();
      r.add(blobs[0]);
      r.add(blobs[2]);
      final done = r.add(layout.again(blobs[1], 1));
      expect(done.status, DtpStatus.completed);
      expect(done.result!.rebuilt.bodies, bodiesOf(3));
    });

    test('after the transfer is whole is a late copy, not a new transfer',
        () {
      final blobs = blobsOf(2);
      final failures = <DtpFailure>[];
      final r = reassembler(onFailed: failures.add);
      feed(r, blobs.sublist(0, 2));
      for (final again in [
        layout.again(blobs[0], 1),
        layout.again(blobs[1], 2),
        layout.again(blobs[2], 1),
      ]) {
        expect(r.add(again).status, DtpStatus.duplicate);
      }
      expect(r.pendingCount, 0);
      expect(r.evictExpired(now: DateTime.now().add(window)), isEmpty);
      expect(failures, isEmpty);
    });
  });

  group('the window', () {
    test('a transfer whose packets come 15 minutes apart still completes, by '
        'the clock it was given', () {
      final blobs = blobsOf(2, parity: false);
      var now = DateTime(2026, 5, 6);
      final r = reassembler(clock: () => now);
      r.add(blobs[0]);
      now = now.add(const Duration(minutes: 15));
      expect(r.add(blobs[1]).result, isNotNull);
    });

    test('a transfer still incomplete at the end of its window is reported, '
        'once, and its packets are kept: the rest still completes it', () {
      final blobs = blobsOf(3);
      final failures = <DtpFailure>[];
      final delivered = <DtpReceived>[];
      final start = DateTime(2026, 1, 1, 12);
      final r = reassembler(
        ttl: const Duration(seconds: 60),
        onDone: delivered.add,
        onFailed: failures.add,
      );
      r.add(blobs[0], now: start);
      r.add(blobs[1], now: start.add(const Duration(seconds: 30)));
      expect(
        r.evictExpired(now: start.add(const Duration(seconds: 59))),
        isEmpty,
      );
      expect(r.receiving.single.incompleteSince, isNull);
      final at = start.add(const Duration(minutes: 2));
      final expired = r.evictExpired(now: at);
      expect(expired.single.total, 3);
      expect(expired.single.receivedDataChunks, 2);
      expect(expired.single.hadParity, isFalse);
      expect(expired.single.missingChunks, 1);
      expect(expired.single.expiredAt, at);
      expect(expired.single.reason, DtpFailureReason.expired);
      expect(r.receiving.single.incompleteSince, at);
      expect(r.receiving.single.received, 2);

      expect(
        r.evictExpired(now: start.add(const Duration(minutes: 3))),
        isEmpty,
      );
      expect(failures, hasLength(1));

      final end = start.add(const Duration(hours: 9));
      final rest = r.add(blobs[2], now: end);
      expect(rest.result!.incompleteSince, at);
      expect(rest.result!.firstSeen, start);
      expect(rest.result!.completedAt, end);
      expect(delivered.single.rebuilt.bodies, bodiesOf(3));
      expect(failures, hasLength(1));
      expect(r.pendingCount, 0);
    });

    test('what came of it is dropped at the end of its keeping, with no '
        'second report', () {
      final blobs = blobsOf(2, id: 40);
      final failures = <DtpFailure>[];
      final start = DateTime(2026, 5, 5);
      final r = reassembler(onFailed: failures.add);
      r.add(blobs[0], now: start);
      r.evictExpired(now: start.add(window));
      r.evictExpired(now: start.add(keepFor - const Duration(minutes: 1)));
      expect(r.pendingCount, 1);
      r.evictExpired(now: start.add(keepFor));
      expect(r.pendingCount, 0);
      expect(failures, hasLength(1));

      // A packet after that doesn't bring the old data back.
      final late = r.add(
        blobs[1],
        now: start.add(keepFor + const Duration(minutes: 1)),
      );
      expect(late.status, DtpStatus.accepted);
      expect(late.result, isNull);
    });

    test('add reports the transfers past their window', () {
      final failures = <DtpFailure>[];
      final start = DateTime(2026, 1, 1);
      final r = reassembler(onFailed: failures.add);
      r.add(blobsOf(3, id: 30)[0], now: start);
      r.add(
        blobsOf(2, id: 31, sender: senderB)[0],
        now: start.add(window + const Duration(minutes: 1)),
      );
      expect(failures.single.key.id, 30);
      expect(r.pendingCount, 2);
    });

    test('what it holds comes back after a restart: the incomplete transfer '
        'to be completed, the whole one to know its packets by', () {
      final partial = blobsOf(3, id: 60);
      final whole = blobsOf(2, id: 61, sender: senderB);
      final start = DateTime(2026, 6, 6);
      final before = reassembler();
      before.add(partial[0], hops: 2, now: start);
      before.add(partial[2], hops: 1, now: start);
      feed(before, whole, now: start);
      final at = start.add(window);
      before.evictExpired(now: at);

      final delivered = <DtpReceived>[];
      final failures = <DtpFailure>[];
      final after = reassembler(
        onDone: delivered.add,
        onFailed: failures.add,
      )..restore(before.held);
      expect(delivered, isEmpty);
      expect(failures, isEmpty);
      final line = after.receiving.single;
      expect((line.received, line.total, line.fewestHops), (2, 3, 1));
      expect((line.missing, line.highest, line.hasParity), (0x02, 2, false));
      expect(line.firstSeen, start);
      expect(line.incompleteSince, at);

      final later = start.add(const Duration(hours: 3));
      expect(after.add(whole[1], now: later).status, DtpStatus.duplicate);
      final rest = after.add(partial[1], now: later);
      expect(rest.result!.rebuilt.bodies, bodiesOf(3));
      expect(rest.result!.incompleteSince, at);
      expect(failures, isEmpty);
    });

    test('too many transfers at once drops the oldest', () {
      final start = DateTime(2026, 2, 2);
      final failures = <DtpFailure>[];
      final r = reassembler(maxConcurrentStreams: 2, onFailed: failures.add);
      for (var i = 0; i < 3; i++) {
        r.add(
          blobsOf(2, id: 50 + i)[0],
          now: start.add(Duration(seconds: i)),
        );
      }
      expect(r.pendingCount, 2);
      expect(failures.single.key.id, 50);
      expect(failures.single.reason, DtpFailureReason.overflow);
    });
  });

  group('odd packets', () {
    test('a wrapped id reusing a key starts the transfer again', () {
      final first = blobsOf(3, id: 77, seed: 1);
      final second = blobsOf(2, id: 77, seed: 2);
      final r = reassembler();
      expect(r.add(first[0]).status, DtpStatus.accepted);
      expect(r.add(second[0]).status, DtpStatus.conflicting);
      final done = r.add(second[1]);
      expect(done.status, DtpStatus.completed);
      expect(done.result!.rebuilt.bodies, bodiesOf(2, seed: 2));
    });

    test('packets bearing our own prefix are ours, not received', () {
      final r = reassembler(selfPrefix: senderA);
      expect(r.add(blobsOf(2)[0]).status, DtpStatus.fromSelf);
      expect(r.pendingCount, 0);
    });

    test('malformed blobs are rejected, not stored', () {
      final r = reassembler();
      expect(
        r.add(Uint8List.fromList([1, 2, 3])).status,
        DtpStatus.malformed,
      );
      expect(
        r.add(Uint8List.fromList([5, 1, 2, 0x00, 0, 0x00])).status,
        DtpStatus.malformed,
        reason: 'total 0',
      );
      expect(
        r.add(Uint8List.fromList([5, 1, 2, 0x00, 0, 0x32])).status,
        DtpStatus.malformed,
        reason: 'index past total',
      );
      expect(
        r.add(Uint8List(DtpLayout.blobBytes + 1)).status,
        DtpStatus.malformed,
      );
      expect(r.pendingCount, 0);
    });

    test('a data body past the cap is rejected and the repair packet can\'t '
        'overrun', () {
      final r = reassembler();
      final oversized = Uint8List.fromList([
        layout.firstByte, 0x12, 0x34, 0, 5, (0 << 4) | 2, //
        ...List<int>.filled(DtpLayout.bodyBytes + 1, 0xAA),
      ]);
      expect(oversized.length, DtpLayout.blobBytes);
      final outcome = r.add(oversized);
      expect(outcome.status, DtpStatus.malformed);
      expect(outcome.header, isNotNull);
      final parity = Uint8List.fromList([
        layout.firstByte, 0x12, 0x34, 0, 5, (2 << 4) | 2, //
        ...List<int>.filled(DtpLayout.bodyBytes + 1, 0x55),
      ]);
      expect(() => r.add(parity), returnsNormally);
    });
  });

  group('transfers received before', () {
    test('a new transfer reusing a just-finished id is not swallowed', () {
      final delivered = <DtpReceived>[];
      final failed = <DtpFailure>[];
      final r = reassembler(onDone: delivered.add, onFailed: failed.add);
      feed(r, blobsOf(2, id: 42, seed: 1));
      feed(r, blobsOf(2, id: 42, seed: 99));
      expect(delivered, hasLength(2));
      expect(delivered.last.rebuilt.bodies, bodiesOf(2, seed: 99));
      expect(failed, isEmpty);
    });

    test('a verbatim re-send of a delivered transfer is all duplicates', () {
      final delivered = <DtpReceived>[];
      final r = reassembler(onDone: delivered.add);
      final blobs = blobsOf(2, id: 42, seed: 1);
      feed(r, blobs);
      for (final blob in blobs) {
        expect(r.add(blob).status, DtpStatus.duplicate);
      }
      expect(delivered, hasLength(1));
      expect(r.pendingCount, 0);
    });

    test('are capped, oldest forgotten first', () {
      /// A lone repair packet of a 1-packet transfer completes it by itself.
      Uint8List loneParity(int id) => blobsOf(1, id: id)[1];
      final start = DateTime(2026, 3, 3);
      final r = reassembler(maxCompletedStreams: 3);
      for (var i = 0; i < 20; i++) {
        r.add(loneParity(100 + i), now: start.add(Duration(seconds: i)));
        expect(r.completedCount, lessThanOrEqualTo(3));
      }
      expect(r.completedKeys.map((k) => k.id).toList()..sort(), [
        117,
        118,
        119,
      ]);
    });

    test('are forgotten at the end of their keeping', () {
      final blobs = blobsOf(2, id: 9);
      final start = DateTime(2026, 3, 3);
      final r = reassembler();
      feed(r, blobs, now: start);
      r.evictExpired(now: start.add(keepFor - const Duration(minutes: 1)));
      expect(r.completedCount, 1);
      r.evictExpired(now: start.add(keepFor));
      expect(r.completedCount, 0);
    });

    test('clear() reports transfers being received and forgets the finished',
        () {
      final failed = <DtpFailure>[];
      final r = reassembler(onFailed: failed.add);
      feed(r, blobsOf(1, id: 9));
      r.add(blobsOf(3, id: 8)[0]);
      expect(r.completedCount, 1);
      r.clear();
      expect(r.pendingCount, 0);
      expect(r.completedCount, 0);
      expect(failed.single.reason, DtpFailureReason.disconnected);
    });
  });

  // Field, 2026-12-31: a transfer received whole before the app was closed,
  // and late copies of its packets once it was opened again: answers to
  // other phones' asks, which the radio kept meanwhile.
  group('transfers received whole, after a restart', () {
    final start = DateTime(2026, 12, 30, 19);
    final done = start.add(const Duration(minutes: 10));

    /// What a run that received transfer [id] whole, at [at], kept.
    List<DtpHeld> keptOf({int id = 11, DateTime? at}) {
      final before = reassembler();
      final blobs = blobsOf(3, id: id);
      before.add(blobs[0], now: start);
      before.add(blobs[1], now: start);
      before.add(blobs[2], now: at ?? done);
      return before.held;
    }

    test('come back, and a late copy of any of their packets, the repair '
        'packet too, starts nothing', () {
      final delivered = <DtpReceived>[];
      final failures = <DtpFailure>[];
      final after = reassembler(onDone: delivered.add, onFailed: failures.add)
        ..restore(keptOf());
      expect(after.completedCount, 1);
      final later = done.add(const Duration(hours: 12));
      for (final blob in blobsOf(3)) {
        final copy = layout.again(blob, 9);
        expect(after.add(copy, now: later).status, DtpStatus.duplicate);
      }
      expect(after.pendingCount, 0);
      expect(after.evictExpired(now: later.add(window)), isEmpty);
      expect(delivered, isEmpty);
      expect(failures, isEmpty);
    });

    test('another transfer under the same key is a new one', () {
      final delivered = <DtpReceived>[];
      final after = reassembler(onDone: delivered.add)..restore(keptOf());
      final later = done.add(const Duration(hours: 12));
      final other = blobsOf(3, seed: 2);
      expect(after.add(other[0], now: later).status, DtpStatus.accepted);
      feed(after, other.sublist(1), now: later);
      expect(delivered.single.rebuilt.bodies, bodiesOf(3, seed: 2));
    });

    test('are forgotten at the end of their keeping, from when they came '
        'whole', () {
      final after = reassembler()..restore(keptOf());
      final copy = layout.again(blobsOf(3)[1], 9);
      final last = done.add(keepFor - const Duration(minutes: 1));
      expect(after.add(copy, now: last).status, DtpStatus.duplicate);
      expect(
        after.add(copy, now: done.add(keepFor)).status,
        DtpStatus.accepted,
      );
    });

    test('stay within their cap, the newest kept', () {
      final kept = [
        for (var id = 104; id >= 100; id--)
          ...keptOf(
            id: id,
            at: done.add(Duration(minutes: id - 100)),
          ),
      ];
      final after = reassembler(maxCompletedStreams: 3)..restore(kept);
      expect(
        after.completedKeys.map((k) => k.id),
        unorderedEquals([102, 103, 104]),
      );
    });

    test('a channel cleared forgets them', () {
      final after = reassembler()..restore(keptOf());
      after.clearChannel(0);
      expect(after.completedCount, 0);
      expect(
        after.add(layout.again(blobsOf(3)[0], 9), now: done).status,
        DtpStatus.accepted,
      );
    });
  });

  group('how far a transfer came', () {
    test('it keeps the fewest repeaters any copy came through', () {
      final blobs = blobsOf(3, id: 40);
      final r = reassembler();
      r.add(blobs[0], hops: 2);
      // The same packet again, heard from the sender's own radio.
      r.add(blobs[0], hops: 0);
      r.add(blobs[1], hops: 1);
      expect(r.add(blobs[2], hops: 3).result!.fewestHops, 0);
    });

    test('unknown when no copy said', () {
      expect(feed(reassembler(), blobsOf(3, id: 42))!.fewestHops, isNull);
    });

    test('an incomplete transfer says it too', () {
      final failures = <DtpFailure>[];
      final start = DateTime(2026, 1, 1, 12);
      final r = reassembler(onFailed: failures.add);
      r.add(blobsOf(3, id: 43)[0], hops: 1, now: start);
      r.evictExpired(now: start.add(window + const Duration(minutes: 1)));
      expect(failures.single.fewestHops, 1);
    });
  });

  group('cancelled by the user', () {
    const key = DtpKey(
      kind: otherKind,
      senderPrefix: senderA,
      id: 11,
      channelIndex: 0,
    );

    test('what came is dropped, reported to no one, and the rest of it is '
        'ignored', () {
      final done = <DtpReceived>[];
      final failed = <DtpFailure>[];
      final r = reassembler(onDone: done.add, onFailed: failed.add);
      final blobs = blobsOf(3);
      r.add(blobs[0]);
      expect(r.cancel(key), isTrue);
      expect(r.pendingCount, 0);
      expect(r.lookup(key), isNull, reason: 'never sent on to an asker');
      for (final blob in blobs.skip(1)) {
        expect(r.add(blob).status, DtpStatus.duplicate);
      }
      expect(r.add(blobs[0]).status, DtpStatus.duplicate);
      expect(r.pendingCount, 0);
      expect(done, isEmpty);
      expect(failed, isEmpty);
    });

    test('one reported incomplete can be cancelled too', () {
      var now = DateTime(2026, 12, 19, 10);
      final r = reassembler(clock: () => now);
      final blobs = blobsOf(3);
      r.add(blobs[0]);
      now = now.add(window);
      r.evictExpired();
      expect(r.receiving.single.incompleteSince, isNotNull);
      expect(r.cancel(key), isTrue);
      expect(r.receiving, isEmpty);
      expect(r.add(blobs[1]).status, DtpStatus.duplicate);
    });

    test('nothing held: nothing to cancel', () {
      expect(reassembler().cancel(key), isFalse);
    });

    test('a new transfer on its id, of another size, starts as one', () {
      final r = reassembler();
      r.add(blobsOf(3)[0]);
      r.cancel(key);
      expect(feed(r, blobsOf(2, seed: 3)), isNotNull);
    });

    test('it stays cancelled across a restart, and is forgotten once its '
        'sender\'s copies can no longer come', () {
      var now = DateTime(2026, 12, 19, 10);
      final before = reassembler(clock: () => now);
      final blobs = blobsOf(3);
      before.add(blobs[0]);
      before.cancel(key);
      final after = reassembler(clock: () => now)..restore(before.held);
      expect(after.held.single.cancelledAt, now);
      expect(after.held.single.bodies, isEmpty);
      expect(after.add(blobs[1]).status, DtpStatus.duplicate);
      now = now.add(keepFor);
      expect(after.add(blobs[1]).status, DtpStatus.accepted);
    });

    test('a channel cleared forgets it', () {
      final r = reassembler();
      final blobs = blobsOf(3);
      r.add(blobs[0]);
      r.cancel(key);
      r.clearChannel(0);
      expect(r.add(blobs[1]).status, DtpStatus.accepted);
    });
  });
}
