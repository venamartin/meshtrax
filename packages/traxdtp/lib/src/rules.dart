import 'dart:math' as math;

import 'packets.dart';
import 'reassembler.dart';

/// An ask for packets of a transfer: when, and the packets, one bit each.
typedef DtpAsked = ({DateTime at, int packets});

/// The times a kind's transfers keep, and what they say of asking for a
/// transfer's lost packets. Plain logic: it keeps no time and sends nothing.
/// Its user asks it with the time it is, and keeps the timers.
class DtpRules {
  const DtpRules({
    required this.window,
    required this.askWithin,
    required this.keepFor,
    required this.askSilence,
    required this.askRest,
    required this.askWaitLeast,
    required this.askWaitMost,
    required this.askGather,
    required this.askRounds,
  });

  /// How long a transfer counts as coming in, from its first packet
  /// ([DtpReassembler.ttl]).
  final Duration window;

  /// How long after a transfer's first packet its lost packets can be asked
  /// for.
  final Duration askWithin;

  /// How long a receiver keeps an incomplete transfer's packets, and a
  /// sender its own transfer's, from the first: [askWithin], and [window]
  /// more for the answer to the last ask to come.
  final Duration keepFor;

  /// How long without a packet before a transfer's missing packets count as
  /// lost: longer than a sender spends on one packet under a message's
  /// rules.
  final Duration askSilence;

  /// After asking, how long before the rest can be asked for again; and the
  /// least time between two answers of the same packet.
  final Duration askRest;

  /// An ask waits between these two, at random, so that of the receivers
  /// missing the same packets one asks and the others hear it.
  final Duration askWaitLeast;
  final Duration askWaitMost;

  /// How long the sender gathers what a transfer's receivers ask for before
  /// the packets go again.
  final Duration askGather;

  /// At most so many times a transfer's packets go again because they were
  /// asked for.
  final int askRounds;

  /// A packet goes again only within this of the first packet of its group:
  /// later, the receivers no longer count the transfer as coming in.
  Duration get againWithin => window * 0.75;

  /// The packets of transfer [r] known lost by [now], one bit each: a
  /// missing one below the highest that came, as a sender finishes with a
  /// packet before the next; all that are missing once nothing came for
  /// [askSilence]. None while the repair packet may still come and rebuild
  /// the one lost.
  int lost(DtpReceiving r, DateTime now) {
    final silent = now.difference(r.lastSeen) >= askSilence;
    final lost = silent
        ? r.missing
        : r.missing & ((1 << r.highest.clamp(0, 16)) - 1);
    final repairMayCome = !r.hasParity && !silent;
    return repairMayCome && packetCount(lost) <= 1 ? 0 : lost;
  }

  /// Whether an ask made at [askedAt] still rests at [now]: the rest can be
  /// asked for again [askRest] after it.
  bool resting(DateTime? askedAt, DateTime now) =>
      askedAt != null && now.difference(askedAt) < askRest;

  /// Whether the rest of transfer [r] can be asked for at [now]: packets
  /// are known lost, within [askWithin] of its first, and no ask of this
  /// receiver's waits its turn ([asking]) or still rests ([askedAt], its
  /// last).
  bool canAsk(
    DtpReceiving r,
    DateTime now, {
    required bool asking,
    DateTime? askedAt,
  }) {
    final at = askableAt(r, now, asking: asking, askedAt: askedAt);
    return at != null && !at.isAfter(now);
  }

  /// When the rest of transfer [r] can be asked for if no more of it comes:
  /// [now] once packets are known lost, else when it has been silent for
  /// [askSilence]; and not before an ask of this receiver's has rested
  /// ([askedAt], its last). Null when nothing is missing, while an ask
  /// waits its turn ([asking]), or when that time is past [askWithin].
  DateTime? askableAt(
    DtpReceiving r,
    DateTime now, {
    required bool asking,
    DateTime? askedAt,
  }) {
    if (r.missing == 0 || asking) return null;
    var at = lost(r, now) != 0 ? now : r.lastSeen.add(askSilence);
    final rested = askedAt?.add(askRest);
    if (rested != null && rested.isAfter(at)) at = rested;
    return at.difference(r.firstSeen) < askWithin ? at : null;
  }

  /// How long an ask waits before it goes: [askWaitLeast] to [askWaitMost],
  /// at [random].
  Duration askWait(math.Random random) {
    final spread = askWaitMost - askWaitLeast;
    return spread > Duration.zero
        ? askWaitLeast + spread * random.nextDouble()
        : askWaitLeast;
  }

  /// Of the packets [lost], the ones to ask for at [now], one bit each: not
  /// those [others] asked the sender for within [askRest], which their
  /// answer brings.
  int toAsk(int lost, Iterable<DtpAsked> others, DateTime now) {
    var asked = 0;
    for (final a in others) {
      if (now.difference(a.at) < askRest) asked |= a.packets;
    }
    return lost & ~asked;
  }
}
