import 'dart:math' as math;
import 'dart:typed_data';

import 'layout.dart';
import 'packets.dart';
import 'reassembler.dart';
import 'request.dart';

// Local repair ("Help others get the rest"): a phone that holds a transfer
// another phone asked its sender for packets of answers in the sender's
// place. Its packets are the sender's byte for byte, with the ask's answer
// number, so its answer, the sender's and every other repairer's are one
// packet to the repeaters, which pass each on once. Plain logic: it sends
// and times nothing. The app hears the asks and the copies, keeps the
// timers and hands the packets to the radio.

/// When a phone that repairs an ask may send, by how far the ask came: the
/// nearer phones first, each tier [tier] airtimes after the one before.
///
/// The airtime ("A") is how long a full packet (165 bytes) takes on the air
/// at the radio's settings. An ask heard through d repeaters (0 direct or
/// zero hop) is answered 2A + d x 14A + a random 0 to 6A after it was
/// heard ([start]); its tier's window closes when the next tier's opens
/// ([close]).
abstract final class DtpRepairTiming {
  /// The farthest ask a phone repairs: through 8 repeaters.
  static const int maxHops = 8;

  /// Airtimes before the nearest tier, between two tiers, and of a tier's
  /// random spread.
  static const int lead = 2;
  static const int tier = 14;
  static const int spread = 6;

  /// When tier [hops] opens after the ask, at [airtime] a packet.
  static Duration opens(int hops, Duration airtime) =>
      airtime * (lead + tier * hops);

  /// When an ask heard through [hops] repeaters is answered, at [random] in
  /// its tier.
  static Duration start(int hops, Duration airtime, math.Random random) =>
      opens(hops, airtime) + airtime * (spread * random.nextDouble());

  /// When tier [hops]'s window closes: a phone whose first packet hasn't
  /// gone by then gives up.
  static Duration close(int hops, Duration airtime) => opens(hops + 1, airtime);

  /// The latest a phone [maxHops] repeaters away starts its answer:
  /// (8 + 14 x 8) airtimes.
  static Duration latest(Duration airtime) =>
      opens(maxHops, airtime) + airtime * spread;

  /// Airtimes a phone that answered listens, after a packet's own airtime,
  /// for a repeater passing it on before it sends it again ([again]).
  static const int listen = 5;

  /// The times at most a packet goes again when no repeater is heard
  /// passing it on.
  static const int resends = 2;

  /// The airtimes the resends of an answer's last packet may take after it
  /// went: for each, its own airtime and [listen], and a random wait of up
  /// to [spread], twice that for the second; 30 in all.
  static const int tail = (1 + listen + spread) + (1 + listen + spread * 2);

  /// When a packet after the first goes, after the one before it went:
  /// [gap] and a fresh random 0 to [spread] airtimes, at [random].
  static Duration after(Duration gap, Duration airtime, math.Random random) =>
      gap + airtime * (spread * random.nextDouble());

  /// When a packet due while the radio was hearing others goes, after the
  /// air went quiet: a fresh random 0 to [spread] airtimes, at [random].
  /// Phones that heard the same packet see the air go quiet at the same
  /// moment; without it, helpers in one tier whose waits ended apart would
  /// send together (simulator, LR9, 2026-12-17: 0.7 s apart became 18 ms).
  static Duration afterQuiet(Duration airtime, math.Random random) =>
      after(Duration.zero, airtime, random);

  /// When a packet goes again, its [resend]th time (1 or 2), after it last
  /// went, no repeater heard passing it on: its own airtime and [listen],
  /// then a random 0 to [spread] airtimes, twice that the second time.
  static Duration again(int resend, Duration airtime, math.Random random) =>
      airtime * (1 + listen) +
      airtime * (spread * resend * random.nextDouble());

  /// How long an answer of [packets] packets takes at most from its first:
  /// each packet the [gap] and up to [spread] airtimes after the one before,
  /// and the last one's resends ([tail]): n x (gap + 6A) + 30A.
  static Duration answer(
    int packets, {
    required Duration airtime,
    required Duration gap,
  }) => (gap + airtime * spread) * packets + airtime * tail;

  /// How long an asker rests after asking for [packets] packets: [least]
  /// (its kind's [DtpRules.askRest]), or until the farthest phones that may
  /// answer have had their turn and sent the packets: [latest] and the
  /// [answer].
  static Duration rest(
    int packets, {
    required Duration airtime,
    required Duration gap,
    required Duration least,
  }) {
    final far = latest(airtime) + answer(packets, airtime: airtime, gap: gap);
    return far > least ? far : least;
  }
}

/// An answer packet as the area budget counts it: what kind it is, whose
/// transfer, which packet, and the answer number it went with.
typedef DtpAnswerPacket = ({
  int kind,
  int sender,
  int id,
  int index,
  int number,
});

/// The answers to asks a whole area sends: at most [packets] answer packets
/// in any [window], counted from every answer copy heard (any kind, from
/// any phone, this one's too), so however many phones help, the mesh
/// carries no more. And at most one ask of each asker repaired here per
/// [window]. One for every kind; the app keeps it across restarts
/// ([toJson]).
///
/// A packet counts once per flood: the copies of it heard within [repeat]
/// of its count are that flood, as the repeaters still know it; a copy
/// after that is a new flood, and counts again. An answer that hasn't come
/// yet counts from the ask ([reserve]): every phone that hears an ask
/// counts its packets at once, the same packets, and the answer's copies
/// heard later are that count.
class DtpRepairBudget {
  DtpRepairBudget();

  static const int packets = 15;
  static const Duration window = Duration(minutes: 10);

  /// How long the repeaters know a packet that passed (a ring of 160
  /// packets, about 2 minutes on a busy mesh): within this of its count, a
  /// copy is the same flood ([DtpRepairer.holdDown]).
  static const Duration repeat = DtpRepairer.holdDown;

  /// A time more than this after the time asked about is of a clock that
  /// stepped back since: it is dropped, so it never keeps the budget full.
  static const Duration ahead = Duration(minutes: 1);

  final Map<DtpAnswerPacket, _Counted> _counted = {};
  final Map<int, DateTime> _askers = {};

  /// Counts [packet], an answer copy heard or sent at [at]: a new flood
  /// unless a count of it covers [at] ([repeat] after its last copy's
  /// count, or an answer [reserve]d and not heard yet). The first copy of
  /// a reserved answer is that count, from then. True when it counted
  /// again; false for another copy of a flood counted, or when it isn't an
  /// answer ([DtpLayout.isAnswerNumber]).
  bool heard(DtpAnswerPacket packet, DateTime at) {
    if (!DtpLayout.isAnswerNumber(packet.number)) return false;
    final counted = _counted[packet];
    if (counted != null && at.isBefore(counted.until)) {
      if (counted.reserved && !at.isBefore(counted.times.last)) {
        counted
          ..reserved = false
          ..times.last = at
          ..until = at.add(repeat);
      }
      return false;
    }
    _count(packet, at, at.add(repeat), reserved: false);
    return true;
  }

  /// Counts [packet] at [at] for an answer that may go until [until],
  /// before any copy of it is heard: its copies until then, or [repeat]
  /// after the first, are that count. Nothing new when a count of it
  /// covers [at] already. True when it counted.
  bool reserve(DtpAnswerPacket packet, DateTime at, DateTime until) {
    if (!DtpLayout.isAnswerNumber(packet.number)) return false;
    final counted = _counted[packet];
    if (counted != null && at.isBefore(counted.until)) {
      if (counted.reserved && until.isAfter(counted.until)) {
        counted.until = until;
      }
      return false;
    }
    final least = at.add(repeat);
    _count(packet, at, until.isAfter(least) ? until : least, reserved: true);
    return true;
  }

  void _count(
    DtpAnswerPacket packet,
    DateTime at,
    DateTime until, {
    required bool reserved,
  }) {
    final counted = _counted[packet];
    if (counted == null) {
      _counted[packet] = _Counted(at, until, reserved: reserved);
      return;
    }
    counted
      ..times.add(at)
      ..until = until
      ..reserved = reserved;
  }

  /// The answer packets counted in the [window] up to [now].
  int used(DateTime now) {
    _forget(now);
    return _counted.values.fold(0, (sum, c) => sum + c.times.length);
  }

  /// Whether the answer [answer] still fits the budget at [now], whole:
  /// the packets of it a count doesn't cover at [now] (fresh: they would
  /// count), with the ones counted.
  bool fits(Iterable<DtpAnswerPacket> answer, DateTime now) {
    final counted = used(now);
    final fresh = answer.toSet().where((p) {
      final until = _counted[p]?.until;
      return until == null || !now.isBefore(until);
    });
    return counted + fresh.length <= packets;
  }

  /// Whether an ask of [asker] was repaired here in the [window] up to
  /// [now].
  bool repairedFor(int asker, DateTime now) {
    _forget(now);
    return _askers.containsKey(asker);
  }

  /// An ask of [asker] was repaired here, its first packet sent at [at].
  void repaired(int asker, DateTime at) => _askers[asker] = at;

  /// Forgets what is past the [window] at [now], and what is dated more
  /// than [ahead] after it.
  void _forget(DateTime now) {
    final latest = now.add(ahead);
    bool old(DateTime at) => now.difference(at) >= window || at.isAfter(latest);
    for (final counted in _counted.values) {
      counted.times.removeWhere(old);
    }
    _counted.removeWhere((_, counted) => counted.times.isEmpty);
    _askers.removeWhere((_, at) => old(at));
  }

  /// What it counts at [now], to keep across a restart ([fromJson]): for
  /// each packet, its counts and until when they cover its copies.
  Map<String, Object?> toJson(DateTime now) {
    _forget(now);
    return {
      'p': [
        for (final MapEntry(key: p, value: c) in _counted.entries)
          [
            p.kind,
            p.sender,
            p.id,
            p.index,
            p.number,
            c.until.millisecondsSinceEpoch,
            if (c.reserved) 1 else 0,
            for (final at in c.times) at.millisecondsSinceEpoch,
          ],
      ],
      'a': [
        for (final MapEntry(key: asker, value: at) in _askers.entries)
          [asker, at.millisecondsSinceEpoch],
      ],
    };
  }

  /// What [toJson] wrote; anything it can't read is left out, and with
  /// [now], what is past the [window] or dated after it (the clock stepped
  /// back).
  factory DtpRepairBudget.fromJson(Object? json, {DateTime? now}) {
    final budget = DtpRepairBudget();
    if (json is! Map) return budget;
    DateTime at(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);
    if (json['p'] case final List<Object?> counted) {
      for (final entry in counted) {
        if (entry case [
          final int kind,
          final int sender,
          final int id,
          final int index,
          final int number,
          final int until,
          final int reserved,
          ...final List<Object?> times,
        ] when times.isNotEmpty && times.every((t) => t is int)) {
          final packet = (
            kind: kind,
            sender: sender,
            id: id,
            index: index,
            number: number,
          );
          if (!DtpLayout.isAnswerNumber(number)) continue;
          budget._counted[packet] = _Counted(
            at(times.first! as int),
            at(until),
            reserved: reserved == 1,
          )..times.addAll([for (final t in times.skip(1)) at(t! as int)]);
        }
      }
    }
    if (json['a'] case final List<Object?> askers) {
      for (final entry in askers) {
        if (entry case [final int asker, final int ms]) {
          budget.repaired(asker, at(ms));
        }
      }
    }
    if (now != null) budget._forget(now);
    return budget;
  }
}

/// An answer packet's counts in a [DtpRepairBudget]: when each of its
/// floods was counted, oldest first; until when a copy is its last; and
/// whether that last count is an answer reserved and not heard yet.
class _Counted {
  _Counted(DateTime at, this.until, {required this.reserved}) : times = [at];

  final List<DateTime> times;
  DateTime until;
  bool reserved;
}

/// An ask for packets of a transfer, of another phone, as heard here: the
/// channel request's [request] body, its id and asker, the transfer's
/// [sender] (the node asked), its channel, and how far it came.
class DtpAsk {
  const DtpAsk({
    required this.request,
    required this.requestId,
    required this.asker,
    required this.sender,
    required this.channelIndex,
    required this.hops,
    required this.at,
  });

  final DtpRequest request;

  /// The channel request's own id and the first 2 bytes of the asker's
  /// public key.
  final int requestId;
  final int asker;

  /// The first 2 bytes of the public key of the node asked: the transfer's
  /// sender.
  final int sender;

  final int channelIndex;

  /// The repeaters it came through: 0 direct, or zero hop.
  final int hops;

  /// When it was heard.
  final DateTime at;

  /// The retry count its answers go with ([DtpRequest.answerNumberFor]).
  int get answerNumber =>
      request.answerNumberFor(requestId: requestId, asker: asker);

  /// The transfer it asks about, of [kind].
  DtpKey key(int kind) => DtpKey(
    kind: kind,
    senderPrefix: sender,
    id: request.id,
    channelIndex: channelIndex,
  );
}

/// What only the app knows of an ask and this phone, for [DtpRepairer].
class DtpRepairFacts {
  const DtpRepairFacts({
    required this.on,
    required this.live,
    required this.selfPrefix,
    required this.sendModeMatches,
    required this.zeroHop,
    required this.loadHigh,
    required this.airtime,
    required this.gap,
    required this.keepFor,
    required this.askRest,
  });

  /// The setting "Help others get the rest" (off unless the owner turns it
  /// on).
  final bool on;

  /// The ask came in the radio's raw log as it was heard, with its hops;
  /// one only handed over as a channel datagram is not repaired.
  final bool live;

  /// The first 2 bytes of this radio's public key.
  final int selfPrefix;

  /// This phone sends on the channel as the ask came: zero hop or flood,
  /// with the same transport code (region).
  final bool sendModeMatches;

  /// This phone's answers on the channel go zero hop (Nearby only): no
  /// repeater passes them on, so none goes again ([DtpRepair.resends]).
  final bool zeroHop;

  /// The channel is busy: the Nearby channel load above 30%.
  final bool loadHigh;

  /// How long a full packet (165 bytes) takes on the air
  /// ([DtpRepairTiming]).
  final Duration airtime;

  /// The time between two of the transfer's packets.
  final Duration gap;

  /// How long a transfer can be asked for from its first packet
  /// ([DtpRules.keepFor]).
  final Duration keepFor;

  /// The kind's least rest after an ask ([DtpRules.askRest]): all an
  /// asker of 1.15.0 rests, whatever it asked for.
  final Duration askRest;
}

/// Why a phone doesn't repair an ask, or stopped.
enum DtpNoRepair {
  /// The setting is off.
  off,

  /// Heard only as a channel datagram, not live in the raw log.
  notLive,

  /// The same ask heard again (another copy of it): the first counts.
  again,

  /// This phone asked.
  ownAsk,

  /// This phone is the sender: it answers as the sender ([DtpSent]).
  ownTransfer,

  /// It came through more than [DtpRepairTiming.maxHops] repeaters.
  tooFar,

  /// It asks for no packet.
  nothingAsked,

  /// This phone doesn't hold every packet asked for.
  notHeld,

  /// This phone's transfer has another count of data packets.
  totalDiffers,

  /// This phone's first copy of the transfer was an answer, or isn't
  /// known: a transfer lives on only from its sender's own packets.
  notOriginal,

  /// This phone's first copy of the transfer came [DtpRules.keepFor] ago or
  /// more.
  tooOld,

  /// The ask's fingerprint is of another transfer.
  fingerprintDiffers,

  /// An ask from 1.15.0 (no fingerprint) for a transfer first heard here an
  /// hour ago or more ([DtpRepairer.legacyWithin]).
  legacyTooOld,

  /// An ask from 1.15.0 (no fingerprint) for a key that held another
  /// transfer too ([DtpHeld.conflicted]).
  legacyConflicted,

  /// An ask from 1.15.0, which asks again [DtpRepairFacts.askRest] after:
  /// this phone's tier closes, and its answer ([DtpRepairTiming.answer])
  /// takes longer than that ([DtpRepairer.overheard]).
  legacyTooFar,

  /// This phone sends on the channel otherwise than the ask came.
  sendModeDiffers,

  /// The channel is busy.
  loadHigh,

  /// Every packet asked for was sent or heard answered here within
  /// [DtpRepairer.holdDown].
  heldDown,

  /// An ask of the asker was repaired here within [DtpRepairBudget.window].
  askerRepaired,

  /// The answer doesn't fit the area's budget ([DtpRepairBudget]).
  budget,

  /// This phone's own sending wasn't done when its turn came.
  busy,

  /// Its first packet couldn't go before its tier's window closed
  /// ([DtpRepairTiming.close]).
  late,

  /// Its next packet, or one going again, couldn't go before the asker's
  /// rest after the ask ran out ([DtpRepair.endAt]): the asker may ask
  /// again by then.
  overdue,

  /// A newer ask for the transfer came.
  replaced,

  /// Stopped by the app ([DtpRepair.stop]).
  stopped,
}

/// What a [DtpRepair] does next ([DtpRepair.next]).
sealed class DtpRepairStep {
  const DtpRepairStep();
}

/// Nothing goes before [until]: ask again then.
final class DtpRepairWait extends DtpRepairStep {
  const DtpRepairWait(this.until);
  final DateTime until;
}

/// Packet [index] goes now: [packet], its bytes. With no retries and no
/// wait for a repeater, behind nothing (not ahead); [DtpRepair.mayGo] just
/// before the radio takes it. [resend] is 0 the first time, and
/// [DtpRepair.went] once the radio has it; 1 or 2 when it goes again, the
/// same bytes, no repeater heard passing it on, and [DtpRepair.resent].
final class DtpRepairSend extends DtpRepairStep {
  const DtpRepairSend(this.index, this.packet, {this.resend = 0});
  final int index;
  final Uint8List packet;
  final int resend;
}

/// Every packet asked for went, from here or another phone, and each sent
/// here was heard passed on by a repeater or went again as often as it
/// may.
final class DtpRepairDone extends DtpRepairStep {
  const DtpRepairDone();
}

/// It gave up, for [why].
final class DtpRepairStopped extends DtpRepairStep {
  const DtpRepairStopped(this.why);
  final DtpNoRepair why;
}

/// The asks of other phones for a kind's transfers that this phone answers
/// in their senders' place, and what it answers ([DtpRepair]). One per kind,
/// sharing one [budget].
///
/// The app hands it every ask it overhears ([overheard]) and every copy of
/// a packet of the kind it hears or sends in answer ([copyHeard]), and
/// drives each repair it starts ([DtpRepair.next]).
class DtpRepairer {
  DtpRepairer({required this.layout, required this.budget, math.Random? random})
    : _random = random ?? math.Random();

  /// A packet sent or heard answered here is not sent again for this long.
  static const Duration holdDown = Duration(minutes: 2);

  /// An ask from 1.15.0 is repaired only for a transfer first heard here
  /// this recently.
  static const Duration legacyWithin = Duration(hours: 1);

  /// Hearing another phone's answer puts this phone's packets back by this,
  /// and the gap, its random wait at most ([DtpRepairTiming.after]) and 3
  /// airtimes, for each packet left.
  static const Duration pushBack = Duration(seconds: 8);

  final DtpLayout layout;
  final DtpRepairBudget budget;
  final math.Random _random;

  final Map<DtpKey, DtpRepair> _repairs = {};
  final Map<(DtpKey, int), DateTime> _heldDown = {};
  final Map<(DtpKey, int, int), DateTime> _asks = {};

  /// The repair of transfer [key] under way, if any.
  DtpRepair? repairOf(DtpKey key) => _repairs[key];

  /// The repairs under way.
  Iterable<DtpRepair> get repairs => _repairs.values;

  /// Another phone's [ask] was heard: whether this phone repairs it, given
  /// [facts], and the transfer as it holds it ([lookup], by key). [now] is
  /// the time it is, when not the time the ask was heard ([DtpAsk.at]).
  ///
  /// An ask heard live counts in the [budget] at once, setting on or off
  /// ([reserve]). With [DtpRepairDecision.repair], the app wakes at its
  /// [DtpRepair.startAt] and asks it what to do ([DtpRepair.next]). A newer
  /// ask for a transfer that this phone repairs stops the repair of an
  /// older one ([DtpRepairDecision.replaced]); one it doesn't repair leaves
  /// it be, as does another copy of the same ask.
  DtpRepairDecision overheard(
    DtpAsk ask, {
    required DtpRepairFacts facts,
    required DtpHeld? Function(DtpKey key) lookup,
    DateTime? now,
  }) {
    if (!facts.live) {
      return const (repair: null, why: DtpNoRepair.notLive, replaced: null);
    }
    final at = now ?? ask.at;
    _forget(at);
    reserve(ask, facts: facts);
    if (!facts.on) {
      return const (repair: null, why: DtpNoRepair.off, replaced: null);
    }
    final key = ask.key(layout.kind);
    final id = (key, ask.asker, ask.requestId);
    if (_asks.containsKey(id)) {
      return (repair: _repairs[key], why: DtpNoRepair.again, replaced: null);
    }
    _asks[id] = at;

    final held = lookup(key);
    final (:why, :indexes) = _decide(ask, held, facts, at);
    if (why != null) return (repair: null, why: why, replaced: null);
    final replaced = _repairs[key]?.._stop(DtpNoRepair.replaced);
    final number = ask.answerNumber;
    final repair = DtpRepair._(
      this,
      key: key,
      ask: ask,
      answerNumber: number,
      packets: {
        for (final i in indexes) i: held!.packet(layout, i, retry: number)!,
      },
      startAt: ask.at.add(
        DtpRepairTiming.start(ask.hops, facts.airtime, _random),
      ),
      closeAt: ask.at.add(DtpRepairTiming.close(ask.hops, facts.airtime)),
      endAt: ask.at.add(restAfter(ask, facts)),
      airtime: facts.airtime,
      gap: facts.gap,
      resends: !facts.zeroHop,
    );
    _repairs[key] = repair;
    return (repair: repair, why: null, replaced: replaced);
  }

  /// Why this phone wouldn't repair [ask] were the setting on, or null when
  /// it would: the checks of [overheard] but [DtpRepairFacts.on], changing
  /// nothing, so the app can offer the setting to its owner when an ask
  /// comes that this phone could have answered.
  DtpNoRepair? wouldRepair(
    DtpAsk ask, {
    required DtpRepairFacts facts,
    required DtpHeld? Function(DtpKey key) lookup,
  }) {
    if (!facts.live) return DtpNoRepair.notLive;
    return _decide(ask, lookup(ask.key(layout.kind)), facts, ask.at).why;
  }

  /// How long the asker of [ask] rests after it: its answer, from any
  /// phone, is over by then ([DtpRules.restAfterAsk]). An asker of 1.15.0
  /// rests [DtpRepairFacts.askRest], whatever it asked for.
  static Duration restAfter(DtpAsk ask, DtpRepairFacts facts) =>
      ask.request.legacy
      ? facts.askRest
      : DtpRepairTiming.rest(
          packetCount(ask.request.missing),
          airtime: facts.airtime,
          gap: facts.gap,
          least: facts.askRest,
        );

  /// Counts the answer to [ask], an ask heard live, in the [budget] now:
  /// each packet asked for with the ask's number, as its answer's copies
  /// count, until the asker's rest after it is over ([restAfter]). Every
  /// phone that hears the ask counts the same packets, and the copies of
  /// them heard later are that count ([DtpRepairBudget.reserve]). The
  /// transfer's sender calls it for an ask of its own transfer heard live;
  /// [overheard] does for others.
  void reserve(DtpAsk ask, {required DtpRepairFacts facts}) {
    final key = ask.key(layout.kind);
    final number = ask.answerNumber;
    final until = ask.at.add(restAfter(ask, facts));
    for (final i in packetIndexes(ask.request.missing)) {
      budget.reserve(_answer(key, i, number), ask.at, until);
    }
  }

  /// Why [ask] isn't repaired at [now], or the packets that would go.
  ({DtpNoRepair? why, List<int> indexes}) _decide(
    DtpAsk ask,
    DtpHeld? held,
    DtpRepairFacts facts,
    DateTime now,
  ) {
    final why = _check(ask, held, facts);
    if (why != null) return (why: why, indexes: const <int>[]);
    final key = ask.key(layout.kind);
    final indexes = [
      for (final i in packetIndexes(ask.request.missing))
        if (!_isHeldDown(key, i, now)) i,
    ];
    if (indexes.isEmpty) return (why: DtpNoRepair.heldDown, indexes: indexes);
    // An asker of 1.15.0 asks again after its fixed rest: the whole answer
    // must have gone by then.
    if (ask.request.legacy &&
        DtpRepairTiming.close(ask.hops, facts.airtime) +
                DtpRepairTiming.answer(
                  indexes.length,
                  airtime: facts.airtime,
                  gap: facts.gap,
                ) >
            facts.askRest) {
      return (why: DtpNoRepair.legacyTooFar, indexes: indexes);
    }
    if (budget.repairedFor(ask.asker, now)) {
      return (why: DtpNoRepair.askerRepaired, indexes: indexes);
    }
    final number = ask.answerNumber;
    if (!budget.fits(indexes.map((i) => _answer(key, i, number)), now)) {
      return (why: DtpNoRepair.budget, indexes: indexes);
    }
    return (why: null, indexes: indexes);
  }

  DtpNoRepair? _check(DtpAsk ask, DtpHeld? held, DtpRepairFacts facts) {
    final request = ask.request;
    if (ask.asker == facts.selfPrefix) return DtpNoRepair.ownAsk;
    if (ask.sender == facts.selfPrefix) return DtpNoRepair.ownTransfer;
    if (ask.hops < 0 || ask.hops > DtpRepairTiming.maxHops) {
      return DtpNoRepair.tooFar;
    }
    if (request.missing == 0) return DtpNoRepair.nothingAsked;
    if (held == null) return DtpNoRepair.notHeld;
    if (held.total != request.total) return DtpNoRepair.totalDiffers;
    if (!held.holds(request.missing)) return DtpNoRepair.notHeld;
    if (!held.firstCopyOriginal) return DtpNoRepair.notOriginal;
    final age = ask.at.difference(held.firstSeen);
    if (age >= facts.keepFor) return DtpNoRepair.tooOld;
    final index = request.fingerprintIndex;
    final fingerprint = request.fingerprint;
    if (index == null || fingerprint == null) {
      // From 1.15.0: no fingerprint to tell the transfer by.
      if (age >= legacyWithin) return DtpNoRepair.legacyTooOld;
      if (held.conflicted) return DtpNoRepair.legacyConflicted;
    } else if (!held.fingerprintMatches(index, fingerprint)) {
      return DtpNoRepair.fingerprintDiffers;
    }
    if (!facts.sendModeMatches) return DtpNoRepair.sendModeDiffers;
    if (facts.loadHigh) return DtpNoRepair.loadHigh;
    return null;
  }

  /// A copy of [header], a packet of the kind on channel [channelIndex],
  /// was heard at [at] through [hops] repeaters, or sent in answer to an
  /// ask (by this phone as the transfer's sender too, 0 hops). An answer
  /// copy counts in the [budget] and holds its packet down ([holdDown]);
  /// any copy of a packet a repair here still has to send, heard since its
  /// ask, is not sent, and puts the rest back; one a repeater passed on
  /// (1 hop or more) with the repair's number, of a packet it sent, goes
  /// no more ([DtpRepair]).
  void copyHeard(
    DtpHeader header, {
    required int channelIndex,
    required DateTime at,
    required int hops,
  }) {
    final key = DtpKey(
      kind: layout.kind,
      senderPrefix: header.senderPrefix,
      id: header.id,
      channelIndex: channelIndex,
    );
    if (header.isAnswer) {
      budget.heard(_answer(key, header.index, header.retry), at);
      _holdDown(key, header.index, at);
    }
    final repair = _repairs[key];
    if (repair != null && !at.isBefore(repair.ask.at)) {
      repair._heard(header.index, at, hops: hops, number: header.retry);
    }
  }

  /// Stops every repair: the radio changed, or went.
  void clear() {
    for (final repair in [..._repairs.values]) {
      repair._stop(DtpNoRepair.stopped);
    }
    _heldDown.clear();
    _asks.clear();
  }

  DtpAnswerPacket _answer(DtpKey key, int index, int number) => (
    kind: key.kind,
    sender: key.senderPrefix,
    id: key.id,
    index: index,
    number: number,
  );

  void _holdDown(DtpKey key, int index, DateTime at) {
    final last = _heldDown[(key, index)];
    if (last == null || at.isAfter(last)) _heldDown[(key, index)] = at;
  }

  bool _isHeldDown(DtpKey key, int index, DateTime now) {
    final at = _heldDown[(key, index)];
    return at != null && now.difference(at) < holdDown;
  }

  void _forget(DateTime now) {
    _heldDown.removeWhere((_, at) => now.difference(at) >= holdDown);
    _asks.removeWhere((_, at) => now.difference(at) >= DtpRepairBudget.window);
  }

  /// Why [repair] can't start at [now], if it can't.
  DtpNoRepair? _cannotStart(
    DtpRepair repair,
    DateTime now, {
    required bool queueEmpty,
    required bool loadHigh,
  }) {
    if (!repair._putBack && !now.isBefore(repair.closeAt)) {
      return DtpNoRepair.late;
    }
    if (loadHigh) return DtpNoRepair.loadHigh;
    if (!queueEmpty) return DtpNoRepair.busy;
    if (budget.repairedFor(repair.ask.asker, now)) {
      return DtpNoRepair.askerRepaired;
    }
    final left = repair.left.map(
      (i) => _answer(repair.key, i, repair.answerNumber),
    );
    if (!budget.fits(left, now)) return DtpNoRepair.budget;
    return null;
  }

  /// [repair] starts at [now]: every packet it has left counts in the
  /// [budget] at once, until its end ([DtpRepair.endAt]), each as its copy
  /// will.
  void _starts(DtpRepair repair, DateTime now) {
    for (final i in repair.left) {
      budget.reserve(
        _answer(repair.key, i, repair.answerNumber),
        now,
        repair.endAt,
      );
    }
  }

  void _went(DtpRepair repair, int index, DateTime at) {
    budget.heard(_answer(repair.key, index, repair.answerNumber), at);
    _holdDown(repair.key, index, at);
  }

  void _ended(DtpRepair repair) {
    if (identical(_repairs[repair.key], repair)) _repairs.remove(repair.key);
  }
}

/// What [DtpRepairer.overheard] made of an ask: the [repair] this phone
/// starts, or [why] not; and the older ask's repair it stopped, if any.
typedef DtpRepairDecision = ({
  DtpRepair? repair,
  DtpNoRepair? why,
  DtpRepair? replaced,
});

/// This phone's answer to one ask, in the sender's place: [packets] in
/// ascending order, not before [startAt], each after the first the [gap]
/// and a fresh random 0 to 6A after the one before
/// ([DtpRepairTiming.after]); given up if the first can't go before
/// [closeAt], or the next before [endAt].
///
/// A packet any copy of which is heard since the ask, from another phone,
/// is not sent, and the rest wait (packets left) x (gap + 6A + 8 s + 3A)
/// from then, plus its own tier's time again if it hadn't started: another
/// phone is answering. What is still unheard after that goes, its tier's
/// window no longer applying (before [endAt] still).
///
/// A packet it sent that no repeater is heard passing on (a copy with its
/// number through 1 repeater or more) goes again, the same bytes, at most
/// twice ([resends], [DtpRepairTiming.again]): phones by the same repeater
/// that can't hear each other may have sent theirs at once, and the
/// repeater heard neither. A copy passed on, heard at any time, means it
/// flooded: it goes no more. None goes again from [endAt] on, nor
/// [DtpRepairer.holdDown] after it first went, when the repeaters may no
/// longer know it and it would flood again.
class DtpRepair {
  DtpRepair._(
    this._repairer, {
    required this.key,
    required this.ask,
    required this.answerNumber,
    required this.packets,
    required this.startAt,
    required this.closeAt,
    required this.endAt,
    required this.airtime,
    required this.gap,
    required this.resends,
  });

  final DtpRepairer _repairer;
  final DtpKey key;
  final DtpAsk ask;

  /// The retry count its packets go with.
  final int answerNumber;

  /// The packets it sends, by index: the ones asked for, but those held
  /// down when the ask came ([DtpRepairer.holdDown]).
  final Map<int, Uint8List> packets;

  final DateTime startAt;
  final DateTime closeAt;

  /// When the asker's rest after the ask is over ([DtpRepairer.restAfter]):
  /// it may ask again then, so nothing goes from then on, however long its
  /// packets waited (behind this phone's own, or an app put to sleep).
  final DateTime endAt;

  final Duration airtime;
  final Duration gap;

  /// Whether a packet no repeater is heard passing on goes again: not when
  /// its answers go zero hop ([DtpRepairFacts.zeroHop]).
  final bool resends;

  final Set<int> _sent = {};
  final Set<int> _skipped = {};
  DateTime? _resumeAt;
  DateTime? _nextAt;
  DtpRepairStep? _end;

  /// When each packet sent first went.
  final Map<int, DateTime> _wentAt = {};

  /// The packets heard passed on by a repeater with its number.
  final Set<int> _passedOn = {};

  /// The packets sent that go again unless a repeater is heard passing
  /// them on first: when, and which time (1 or 2).
  final Map<int, ({DateTime at, int resend})> _resends = {};

  /// The packets it sent, and the ones it leaves to another phone's
  /// answer.
  Set<int> get sent => Set.unmodifiable(_sent);
  Set<int> get skipped => Set.unmodifiable(_skipped);

  /// The packets it sent that a repeater was heard passing on.
  Set<int> get echoed => {
    for (final i in _sent)
      if (_passedOn.contains(i)) i,
  };

  /// The packets still to send, lowest first.
  List<int> get left => [
    for (final i in packets.keys.toList()..sort())
      if (!_sent.contains(i) && !_skipped.contains(i)) i,
  ];

  bool get started => _sent.isNotEmpty;

  /// Put back by another phone's answer: its tier's window no longer
  /// applies; it fills in what that phone leaves unsent.
  bool get _putBack => _resumeAt != null;

  /// How it ended ([DtpRepairDone] or [DtpRepairStopped]); null while
  /// under way.
  DtpRepairStep? get end => _end;

  /// When its next packet may go: its start, after another phone's answer
  /// put it back, and the gap and a fresh random wait after its last
  /// ([DtpRepairTiming.after]).
  DateTime get dueAt {
    var due = startAt;
    final resume = _resumeAt;
    if (resume != null && resume.isAfter(due)) due = resume;
    final next = _nextAt;
    if (next != null && next.isAfter(due)) due = next;
    return due;
  }

  /// How long a packet due while the radio was hearing others waits after
  /// the air went quiet ([DtpRepairTiming.afterQuiet]); the app asks [next]
  /// again then.
  Duration afterQuiet() =>
      DtpRepairTiming.afterQuiet(airtime, _repairer._random);

  /// The packet that goes again soonest, if any: which, when, and which
  /// time.
  ({int index, DateTime at, int resend})? get _nextResend {
    ({int index, DateTime at, int resend})? soonest;
    for (final MapEntry(key: index, value: (:at, :resend))
        in _resends.entries) {
      if (soonest == null || at.isBefore(soonest.at)) {
        soonest = (index: index, at: at, resend: resend);
      }
    }
    return soonest;
  }

  /// What to do at [now]: wait, send a packet or one again, or nothing
  /// more; of a packet due and one going again, the one due first. Its
  /// first packet goes only before [closeAt], with this phone's own
  /// sending done ([queueEmpty]), the channel not busy ([loadHigh]), no ask
  /// of the asker's repaired here lately, and the whole answer within the
  /// area's budget, where it then counts at once. Nothing goes from
  /// [endAt] on. Done once every packet went, from here or another phone,
  /// and none sent here goes again.
  DtpRepairStep next(
    DateTime now, {
    required bool queueEmpty,
    required bool loadHigh,
  }) {
    final end = _end;
    if (end != null) return end;
    // Reached too late (the app asleep): the repeaters may no longer know
    // the packet, and it would flood again.
    _resends.removeWhere(
      (i, _) => !now.isBefore(_wentAt[i]!.add(DtpRepairer.holdDown)),
    );
    final left = this.left;
    final again = _nextResend;
    if (left.isEmpty && again == null) return _finish(const DtpRepairDone());
    final due = left.isEmpty ? null : dueAt;
    if (due != null && !started && !_putBack && !due.isBefore(closeAt)) {
      return _finish(const DtpRepairStopped(DtpNoRepair.late));
    }
    final resend = again != null && (due == null || again.at.isBefore(due))
        ? again
        : null;
    final first = resend?.at ?? due!;
    if (!now.isBefore(endAt) || !first.isBefore(endAt)) {
      return _finish(const DtpRepairStopped(DtpNoRepair.overdue));
    }
    if (now.isBefore(first)) return DtpRepairWait(first);
    if (resend != null) {
      return DtpRepairSend(
        resend.index,
        packets[resend.index]!,
        resend: resend.resend,
      );
    }
    if (!started) {
      final why = _repairer._cannotStart(
        this,
        now,
        queueEmpty: queueEmpty,
        loadHigh: loadHigh,
      );
      if (why != null) return _finish(DtpRepairStopped(why));
      _repairer._starts(this, now);
    }
    return DtpRepairSend(left.first, packets[left.first]!);
  }

  /// Whether packet [index] still goes at [now], just before the radio
  /// takes it (after the app's wait for a quiet channel): no copy of it
  /// heard meanwhile, not put back, before [endAt], and, for the first,
  /// its tier's window still open. One going again: no repeater heard
  /// passing it on meanwhile, before [endAt], and the repeaters still
  /// know it ([DtpRepairer.holdDown] after it first went). When not, the
  /// app asks [next] again.
  bool mayGo(int index, DateTime now) {
    if (_end != null) return false;
    if (!left.contains(index)) return _mayGoAgain(index, now);
    final resume = _resumeAt;
    if (resume != null && now.isBefore(resume)) return false;
    if (!started && !_putBack && !now.isBefore(closeAt)) {
      _finish(const DtpRepairStopped(DtpNoRepair.late));
      return false;
    }
    if (!now.isBefore(endAt)) {
      _finish(const DtpRepairStopped(DtpNoRepair.overdue));
      return false;
    }
    return true;
  }

  bool _mayGoAgain(int index, DateTime now) {
    if (!_resends.containsKey(index)) return false;
    if (!now.isBefore(endAt)) {
      _finish(const DtpRepairStopped(DtpNoRepair.overdue));
      return false;
    }
    if (!now.isBefore(_wentAt[index]!.add(DtpRepairer.holdDown))) {
      _resends.remove(index);
      return false;
    }
    return true;
  }

  /// Packet [index] went: the radio took it at [at]. It counts in the
  /// budget and is held down, and the first counts as an ask of the
  /// asker's repaired; so even when the repair was stopped as the radio
  /// took it. The next packet goes the gap and a fresh random wait after
  /// it, and this one again unless a repeater is heard passing it on. The
  /// app calls it only once the radio said it has the packet.
  void went(int index, DateTime at) {
    if (!packets.containsKey(index) || _sent.contains(index)) return;
    if (!started) _repairer.budget.repaired(ask.asker, at);
    _sent.add(index);
    _wentAt[index] = at;
    if (left.isNotEmpty) {
      _nextAt = at.add(DtpRepairTiming.after(gap, airtime, _repairer._random));
    }
    _goAgain(index, at, 1);
    _repairer._went(this, index, at);
    _doneIfSettled();
  }

  /// Packet [index] went again ([DtpRepairSend.resend]): the radio took it
  /// at [at]. It is the same packet in the budget, counted once, and held
  /// down from then; unless a repeater was heard passing it on meanwhile,
  /// it goes a second time after the first. The app calls it only once the
  /// radio said it has the packet.
  void resent(int index, DateTime at) {
    if (!_sent.contains(index)) return;
    _repairer._went(this, index, at);
    if (_resends.remove(index) case final pending?) {
      _goAgain(index, at, pending.resend + 1);
    }
    _doneIfSettled();
  }

  /// Packet [index], which last went at [from], goes again, its [resend]th
  /// time, unless a repeater is heard passing it on first; not for answers
  /// zero hop, after [DtpRepairTiming.resends], from [endAt] on, or once
  /// the repeaters may no longer know it ([DtpRepairer.holdDown] after it
  /// first went).
  void _goAgain(int index, DateTime from, int resend) {
    if (_end != null ||
        !resends ||
        resend > DtpRepairTiming.resends ||
        _passedOn.contains(index)) {
      return;
    }
    final at = from.add(
      DtpRepairTiming.again(resend, airtime, _repairer._random),
    );
    final known = _wentAt[index]!.add(DtpRepairer.holdDown);
    if (!at.isBefore(endAt) || !at.isBefore(known)) return;
    _resends[index] = (at: at, resend: resend);
  }

  /// Gives it up: the app stopped it.
  void stop() => _stop(DtpNoRepair.stopped);

  /// A copy of packet [index] with retry count [number] was heard at [at],
  /// through [hops] repeaters.
  void _heard(
    int index,
    DateTime at, {
    required int hops,
    required int number,
  }) {
    if (_end != null) return;
    if (hops > 0 && number == answerNumber) {
      // A repeater passed it on: it flooded, so it goes no more.
      _passedOn.add(index);
      _resends.remove(index);
    }
    if (!left.contains(index)) {
      _doneIfSettled();
      return;
    }
    _skipped.add(index);
    final count = left.length;
    if (count == 0) {
      _doneIfSettled();
      return;
    }
    // One that hasn't started waits its own tier's time again on top, so
    // that, should the other phone stall, the nearest still goes first.
    final tier = started ? Duration.zero : startAt.difference(ask.at);
    final back = at.add(
      (gap + airtime * (DtpRepairTiming.spread + 3) + DtpRepairer.pushBack) *
              count +
          tier,
    );
    final resume = _resumeAt;
    if (resume == null || back.isAfter(resume)) _resumeAt = back;
  }

  void _stop(DtpNoRepair why) {
    if (_end == null) _finish(DtpRepairStopped(why));
  }

  /// Done once nothing is left to send and nothing sent goes again.
  void _doneIfSettled() {
    if (_end == null && left.isEmpty && _resends.isEmpty) {
      _finish(const DtpRepairDone());
    }
  }

  DtpRepairStep _finish(DtpRepairStep end) {
    _end = end;
    _resends.clear();
    _repairer._ended(this);
    return end;
  }
}
