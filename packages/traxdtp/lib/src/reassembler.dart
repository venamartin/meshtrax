import 'dart:typed_data';

import 'layout.dart';
import 'packets.dart';

/// Identity of one transfer: what it is, who sends it, the sender's number
/// for it and the channel it is on. So a photo and a TREX from one sender
/// with the same id are two transfers.
class DtpKey {
  /// One of traxproto's `MeshTraxKind`.
  final int kind;
  final int senderPrefix;
  final int id;
  final int channelIndex;

  const DtpKey({
    required this.kind,
    required this.senderPrefix,
    required this.id,
    required this.channelIndex,
  });

  @override
  bool operator ==(Object other) =>
      other is DtpKey &&
      other.kind == kind &&
      other.senderPrefix == senderPrefix &&
      other.id == id &&
      other.channelIndex == channelIndex;

  @override
  int get hashCode => Object.hash(kind, senderPrefix, id, channelIndex);

  @override
  String toString() =>
      'DtpKey($kind: 0x'
      '${senderPrefix.toRadixString(16).padLeft(4, '0')}/$id@$channelIndex)';
}

/// What happened to a single received packet.
enum DtpStatus {
  /// Not a well-formed packet of the kind; ignored.
  malformed,

  /// It bears this radio's own sender prefix: one of its own transfers.
  fromSelf,

  /// Stored; the transfer is still incomplete.
  accepted,

  /// Already had this packet; ignored.
  duplicate,

  /// Conflicted with what was held for this transfer (a different `total`,
  /// or a different body for the same index). The transfer was started again
  /// from this packet.
  conflicting,

  /// This packet completed the transfer; [DtpOutcome.result] is set.
  completed,
}

/// Why a transfer was given up on.
enum DtpFailureReason {
  /// The window elapsed with packets still missing.
  expired,

  /// Dropped to keep the transfers being received within their cap.
  overflow,

  /// Dropped by [DtpReassembler.clear] (disconnect / new session).
  disconnected,

  /// Dropped by [DtpReassembler.clearChannel] because the radio slot it
  /// arrived on now holds a different channel.
  channelChanged,
}

/// A transfer received whole.
class DtpReceived {
  final DtpKey key;

  /// Its bodies, in order, and whether one was rebuilt from the repair
  /// packet.
  final DtpRebuilt rebuilt;

  /// Whether its repair packet came.
  final bool hadParity;

  /// When its first packet came, and the one that completed it.
  final DateTime firstSeen;
  final DateTime completedAt;

  /// The fewest repeaters any copy of its packets came through: 0 when this
  /// radio heard the sender's own. Null when no copy said.
  final int? fewestHops;

  /// When the transfer was reported incomplete ([DtpFailure] with this as
  /// its `expiredAt`), if its rest came after that; else null.
  final DateTime? incompleteSince;

  const DtpReceived({
    required this.key,
    required this.rebuilt,
    required this.hadParity,
    required this.firstSeen,
    required this.completedAt,
    this.fewestHops,
    this.incompleteSince,
  });
}

/// A transfer that didn't come whole: still incomplete at the end of its
/// window (its packets are kept on, for the rest to be asked for), or
/// dropped.
class DtpFailure {
  final DtpKey key;
  final int total;
  final int receivedDataChunks;
  final bool hadParity;
  final DateTime firstSeen;
  final DateTime expiredAt;

  /// As [DtpReceived.fewestHops], of the packets that came.
  final int? fewestHops;

  final DtpFailureReason reason;

  const DtpFailure({
    required this.key,
    required this.total,
    required this.receivedDataChunks,
    required this.hadParity,
    required this.firstSeen,
    required this.expiredAt,
    this.fewestHops,
    this.reason = DtpFailureReason.expired,
  });

  int get missingChunks => total - receivedDataChunks;

  @override
  String toString() =>
      'DtpFailure($key, '
      '$receivedDataChunks/$total, parity: $hadParity, ${reason.name})';
}

/// Result of feeding one packet to [DtpReassembler.add].
class DtpOutcome {
  final DtpStatus status;
  final DtpHeader? header;
  final DtpReceived? result;

  const DtpOutcome(this.status, {this.header, this.result});

  bool get isComplete => status == DtpStatus.completed;
}

/// A transfer received recently, kept for the [DtpReassembler.keepFor] so a
/// late copy of one of its packets is told apart from a new transfer that
/// reuses its id.
class _Completed {
  final DateTime at;
  final DtpPackets packets;

  _Completed(this.at, this.packets);
}

/// A transfer being received, as it stands.
class DtpReceiving {
  final DtpKey key;

  /// Its data packets.
  final int total;

  /// The data packets in.
  final int received;

  /// The data packets it lacks, one bit each: packet i at bit i
  /// ([missingPacketBits]).
  final int missing;

  final bool hasParity;

  /// The highest packet index seen; the repair packet is [total].
  final int highest;

  final DateTime firstSeen;
  final DateTime lastSeen;
  final int? fewestHops;

  /// When it was reported incomplete, at the end of its window; null while
  /// it still counts as coming in.
  final DateTime? incompleteSince;

  const DtpReceiving({
    required this.key,
    required this.total,
    required this.received,
    required this.missing,
    required this.hasParity,
    required this.highest,
    required this.firstSeen,
    required this.lastSeen,
    this.fewestHops,
    this.incompleteSince,
  });
}

/// A transfer the reassembler holds, incomplete or finished, as it is kept
/// across a restart ([DtpReassembler.held], [DtpReassembler.restore]).
class DtpHeld {
  final DtpKey key;
  final int total;

  /// Its data packets' bodies by index, and its repair packet's.
  final Map<int, Uint8List> bodies;
  final Uint8List? parityBody;

  final DateTime firstSeen;
  final DateTime lastSeen;
  final int highest;
  final int? fewestHops;
  final DateTime? incompleteSince;

  /// When it came whole; null while incomplete.
  final DateTime? completedAt;

  const DtpHeld({
    required this.key,
    required this.total,
    required this.bodies,
    required this.parityBody,
    required this.firstSeen,
    required this.lastSeen,
    required this.highest,
    this.fewestHops,
    this.incompleteSince,
    this.completedAt,
  });
}

class _Pending {
  final DtpKey key;
  final DtpPackets packets;
  final DateTime firstSeen;
  DateTime lastSeen;

  /// The highest packet index seen; the repair packet is the data count.
  int highest = -1;

  /// The fewest repeaters any copy of a packet came through; null when none
  /// said.
  int? fewestHops;

  /// When it was reported incomplete; null while it counts as coming in.
  DateTime? incompleteSince;

  _Pending({required this.key, required this.packets, required this.firstSeen})
    : lastSeen = firstSeen;

  void heard(int? hops) {
    if (hops != null && (fewestHops == null || hops < fewestHops!)) {
      fewestHops = hops;
    }
  }

  DtpFailure failure(
    DateTime at, [
    DtpFailureReason reason = DtpFailureReason.expired,
  ]) => DtpFailure(
    key: key,
    total: packets.total,
    receivedDataChunks: packets.received,
    hadParity: packets.hasParity,
    firstSeen: firstSeen,
    fewestHops: fewestHops,
    expiredAt: at,
    reason: reason,
  );
}

/// Collects received packets of one kind ([layout]) into whole transfers, by
/// sender, id and channel; [DtpPackets] makes the bodies. Pure Dart,
/// injectable clock.
///
/// A transfer still incomplete [ttl] after its first packet is reported
/// through [onFailed], and its packets are kept on until [keepFor] after
/// the first, so the rest can still come ([DtpReceiving.incompleteSince]).
class DtpReassembler {
  /// The packets it takes: those of the layout's kind.
  final DtpLayout layout;

  /// Prefix of this radio's own public key: packets bearing it are its own
  /// transfers, not received ones. Null disables the check.
  final int? selfPrefix;

  final Duration ttl;
  final Duration keepFor;

  /// Cap on incomplete transfers held at once; the oldest is dropped (and
  /// reported as failed, unless it was already) beyond it.
  final int maxConcurrentStreams;

  /// Cap on remembered finished transfers; the oldest is forgotten beyond
  /// it.
  ///
  /// Without it the memory would be bounded only by [keepFor] times the
  /// packet rate. A lone repair packet with `total == 1, idx == 1` completes
  /// a whole transfer by itself, so every received packet (noise, a fuzzer,
  /// a hostile neighbour) could add an entry.
  final int maxCompletedStreams;

  final void Function(DtpReceived result)? onDone;
  final void Function(DtpFailure failure)? onFailed;

  final DateTime Function() _clock;

  final Map<DtpKey, _Pending> _pending = {};

  /// Transfers finished within the last [keepFor]. Needed because in the
  /// loss-free case the repair packet arrives AFTER the transfer is
  /// complete, and a packet sent again (its retry byte bumped, or asked for
  /// by another receiver hours later) can come later still; without this
  /// each would start a transfer that never finishes, later reported as
  /// incomplete.
  ///
  /// The bodies are kept (a transfer is a couple of KiB at most) so a late
  /// packet can be told apart from a NEW transfer that reuses the id: a
  /// sender that lost its count restarts at random, and can land on an id
  /// used minutes earlier.
  final Map<DtpKey, _Completed> _recentlyCompleted = {};

  DtpReassembler({
    required this.layout,
    this.selfPrefix,
    required this.ttl,
    required this.keepFor,
    this.maxConcurrentStreams = 32,
    this.maxCompletedStreams = 32,
    this.onDone,
    this.onFailed,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// The packets of a transfer of [total] data packets, empty: a kind with
  /// rules for its bodies collects them in its own [DtpPackets].
  DtpPackets newPackets(int total) => DtpPackets(total: total);

  /// Number of transfers being received.
  int get pendingCount => _pending.length;

  /// Keys of the transfers being received (test/debug aid).
  Iterable<DtpKey> get pendingKeys => _pending.keys;

  /// The transfers being received, as they stand.
  List<DtpReceiving> get receiving => [
    for (final entry in _pending.values)
      DtpReceiving(
        key: entry.key,
        total: entry.packets.total,
        received: entry.packets.received,
        missing: missingPacketBits(entry.packets),
        hasParity: entry.packets.hasParity,
        highest: entry.highest,
        firstSeen: entry.firstSeen,
        lastSeen: entry.lastSeen,
        fewestHops: entry.fewestHops,
        incompleteSince: entry.incompleteSince,
      ),
  ];

  /// Everything held, to keep across a restart ([restore]).
  List<DtpHeld> get held => [
    for (final entry in _pending.values)
      DtpHeld(
        key: entry.key,
        total: entry.packets.total,
        bodies: Map.of(entry.packets.bodies),
        parityBody: entry.packets.parityBody,
        firstSeen: entry.firstSeen,
        lastSeen: entry.lastSeen,
        highest: entry.highest,
        fewestHops: entry.fewestHops,
        incompleteSince: entry.incompleteSince,
      ),
    for (final MapEntry(:key, value: done) in _recentlyCompleted.entries)
      DtpHeld(
        key: key,
        total: done.packets.total,
        bodies: Map.of(done.packets.bodies),
        parityBody: done.packets.parityBody,
        firstSeen: done.at,
        lastSeen: done.at,
        highest: done.packets.total,
        completedAt: done.at,
      ),
  ];

  /// Takes back what an earlier run held ([held]), reporting nothing: a
  /// transfer it already has again is left as it is.
  void restore(Iterable<DtpHeld> transfers) {
    for (final transfer in transfers) {
      final key = transfer.key;
      if (_pending.containsKey(key) || _recentlyCompleted.containsKey(key)) {
        continue;
      }
      final packets = newPackets(transfer.total);
      DtpHeader header(int index) => DtpHeader(
        senderPrefix: key.senderPrefix,
        id: key.id,
        index: index,
        total: transfer.total,
      );
      transfer.bodies.forEach(
        (index, body) => packets.add(header(index), body),
      );
      final parity = transfer.parityBody;
      if (parity != null) packets.add(header(transfer.total), parity);
      final done = transfer.completedAt;
      if (done != null) {
        _recentlyCompleted[key] = _Completed(done, packets);
        continue;
      }
      _pending[key] =
          _Pending(key: key, packets: packets, firstSeen: transfer.firstSeen)
            ..lastSeen = transfer.lastSeen
            ..highest = transfer.highest
            ..fewestHops = transfer.fewestHops
            ..incompleteSince = transfer.incompleteSince;
    }
  }

  /// Number of finished transfers remembered for late copies.
  int get completedCount => _recentlyCompleted.length;

  /// Keys of the remembered finished transfers (test/debug aid).
  Iterable<DtpKey> get completedKeys => _recentlyCompleted.keys;

  /// Drops everything. Transfers still coming in are reported through
  /// [onFailed] right away.
  void clear({DateTime? now}) {
    final at = now ?? _clock();
    final dropped = _pending.values.toList();
    _pending.clear();
    _recentlyCompleted.clear();
    for (final entry in dropped) {
      if (entry.incompleteSince != null) continue;
      onFailed?.call(entry.failure(at, DtpFailureReason.disconnected));
    }
  }

  /// Drops every transfer that arrived on [channelIndex], whose radio slot
  /// now holds a different channel, so a new transfer there can never be
  /// completed with the old channel's bytes. Transfers still coming in are
  /// reported through [onFailed].
  void clearChannel(int channelIndex, {DateTime? now}) {
    final at = now ?? _clock();
    _recentlyCompleted.removeWhere(
      (key, _) => key.channelIndex == channelIndex,
    );
    final dropped = _pending.values
        .where((entry) => entry.key.channelIndex == channelIndex)
        .toList();
    for (final entry in dropped) {
      _pending.remove(entry.key);
      if (entry.incompleteSince != null) continue;
      onFailed?.call(entry.failure(at, DtpFailureReason.channelChanged));
    }
  }

  /// Feeds one received packet, [blob]. [hops]: how many repeaters this copy
  /// came through, 0 when heard from the sender's own radio; null when not
  /// known. The transfer keeps the fewest.
  ///
  /// [now] overrides the clock for tests. Expired transfers are swept first,
  /// so a caller that only ever calls [add] still gets the window.
  DtpOutcome add(
    Uint8List blob, {
    int channelIndex = 0,
    int? hops,
    DateTime? now,
  }) {
    final at = now ?? _clock();
    evictExpired(now: at);

    final header = layout.read(blob);
    if (header == null) {
      return const DtpOutcome(DtpStatus.malformed);
    }
    if (selfPrefix != null && header.senderPrefix == selfPrefix) {
      return DtpOutcome(DtpStatus.fromSelf, header: header);
    }

    final key = DtpKey(
      kind: layout.kind,
      senderPrefix: header.senderPrefix,
      id: header.id,
      channelIndex: channelIndex,
    );
    final body = Uint8List.sublistView(blob, header.bodyOffset);
    if (!newPackets(header.total).fits(header, body)) {
      return DtpOutcome(DtpStatus.malformed, header: header);
    }

    final completed = _recentlyCompleted[key];
    if (completed != null) {
      if (completed.packets.repeats(header, body)) {
        // A late copy of a transfer already received (often the repair
        // packet, or a packet sent again).
        return DtpOutcome(DtpStatus.duplicate, header: header);
      }
      // Same key, other content: a NEW transfer reusing the id, not a late
      // copy. Forget the finished one so a fresh transfer starts; dropping
      // this as a duplicate would lose the transfer with no trace at all.
      _recentlyCompleted.remove(key);
    }

    var conflicted = false;
    var entry = _pending[key];
    if (entry != null && entry.packets.total != header.total) {
      // Same key, different shape: an id wrap or a new transfer reusing the
      // id.
      _pending.remove(key);
      entry = null;
      conflicted = true;
    }
    if (entry == null) {
      entry = _Pending(
        key: key,
        packets: newPackets(header.total),
        firstSeen: at,
      );
      _pending[key] = entry;
      _evictOverflow(at);
    }
    entry.lastSeen = at;
    entry.heard(hops);
    if (header.index > entry.highest) entry.highest = header.index;

    switch (entry.packets.add(header, body)) {
      case DtpPacketAdded.duplicate:
        return DtpOutcome(DtpStatus.duplicate, header: header);
      case DtpPacketAdded.conflicting:
        // Same index, different content: a new transfer on a reused id.
        _pending.remove(key);
        final fresh = _Pending(
          key: key,
          packets: newPackets(header.total),
          firstSeen: at,
        );
        fresh.packets.add(header, body);
        fresh.heard(hops);
        fresh.highest = header.index;
        _pending[key] = fresh;
        return DtpOutcome(DtpStatus.conflicting, header: header);
      case DtpPacketAdded.accepted:
        break;
    }

    final rebuilt = entry.packets.rebuild();
    if (rebuilt == null) {
      return DtpOutcome(
        conflicted ? DtpStatus.conflicting : DtpStatus.accepted,
        header: header,
      );
    }
    _pending.remove(key);
    // Remembered whatever its user makes of the bodies: a verbatim re-send
    // of the same packets must not start the transfer again, while a new
    // transfer (different bytes) still fails `repeats` and starts a fresh
    // one.
    _remember(key, at, entry.packets);
    final result = DtpReceived(
      key: key,
      rebuilt: rebuilt,
      hadParity: entry.packets.hasParity,
      firstSeen: entry.firstSeen,
      completedAt: at,
      fewestHops: entry.fewestHops,
      incompleteSince: entry.incompleteSince,
    );
    onDone?.call(result);
    return DtpOutcome(DtpStatus.completed, header: header, result: result);
  }

  /// Reports each transfer still incomplete [ttl] after its first packet
  /// through [onFailed], once, and keeps its packets; removes the ones whose
  /// first packet is older than [keepFor]. Returns the failures reported,
  /// oldest first.
  List<DtpFailure> evictExpired({DateTime? now}) {
    final at = now ?? _clock();
    _recentlyCompleted.removeWhere((_, c) => at.difference(c.at) >= keepFor);
    final expired = <DtpFailure>[];
    _pending.removeWhere((key, entry) {
      final age = at.difference(entry.firstSeen);
      if (age < ttl) return false;
      if (entry.incompleteSince == null) {
        entry.incompleteSince = at;
        expired.add(entry.failure(at));
      }
      return age >= keepFor;
    });
    expired.sort((a, b) => a.firstSeen.compareTo(b.firstSeen));
    for (final failure in expired) {
      onFailed?.call(failure);
    }
    return expired;
  }

  /// Records a finished transfer and keeps [_recentlyCompleted] within
  /// [maxCompletedStreams], oldest first.
  void _remember(DtpKey key, DateTime at, DtpPackets packets) {
    _recentlyCompleted[key] = _Completed(at, packets);
    while (_recentlyCompleted.length > maxCompletedStreams) {
      DtpKey? oldestKey;
      DateTime? oldest;
      _recentlyCompleted.forEach((k, c) {
        if (oldest == null || c.at.isBefore(oldest!)) {
          oldest = c.at;
          oldestKey = k;
        }
      });
      if (oldestKey == null) return;
      _recentlyCompleted.remove(oldestKey);
    }
  }

  void _evictOverflow(DateTime at) {
    while (_pending.length > maxConcurrentStreams) {
      DtpKey? oldestKey;
      DateTime? oldest;
      _pending.forEach((key, entry) {
        if (oldest == null || entry.firstSeen.isBefore(oldest!)) {
          oldest = entry.firstSeen;
          oldestKey = key;
        }
      });
      if (oldestKey == null) return;
      final victim = _pending.remove(oldestKey)!;
      if (victim.incompleteSince != null) continue;
      onFailed?.call(victim.failure(at, DtpFailureReason.overflow));
    }
  }
}
