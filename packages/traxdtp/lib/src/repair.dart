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
class DtpRepairBudget {
  DtpRepairBudget();

  static const int packets = 15;
  static const Duration window = Duration(minutes: 10);

  final Map<DtpAnswerPacket, DateTime> _heard = {};
  final Map<int, DateTime> _askers = {};

  /// Counts [packet], an answer copy heard or sent at [at]. Its copies are
  /// one packet; it counts from the last heard. False when it isn't an
  /// answer ([DtpLayout.isAnswerNumber]), or was counted already.
  bool heard(DtpAnswerPacket packet, DateTime at) {
    if (!DtpLayout.isAnswerNumber(packet.number)) return false;
    final last = _heard[packet];
    if (last == null || at.isAfter(last)) _heard[packet] = at;
    return last == null;
  }

  /// The answer packets heard in the [window] up to [now].
  int used(DateTime now) {
    _forget(now);
    return _heard.length;
  }

  /// Whether the answer [answer] still fits the budget at [now], whole:
  /// the packets of it not counted yet, with the ones that are.
  bool fits(Iterable<DtpAnswerPacket> answer, DateTime now) {
    final counted = used(now);
    final fresh = answer.toSet().where((p) => !_heard.containsKey(p));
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

  void _forget(DateTime now) {
    _heard.removeWhere((_, at) => now.difference(at) >= window);
    _askers.removeWhere((_, at) => now.difference(at) >= window);
  }

  /// What it counts at [now], to keep across a restart ([fromJson]).
  Map<String, Object?> toJson(DateTime now) {
    _forget(now);
    return {
      'p': [
        for (final MapEntry(key: p, value: at) in _heard.entries)
          [
            p.kind,
            p.sender,
            p.id,
            p.index,
            p.number,
            at.millisecondsSinceEpoch,
          ],
      ],
      'a': [
        for (final MapEntry(key: asker, value: at) in _askers.entries)
          [asker, at.millisecondsSinceEpoch],
      ],
    };
  }

  /// What [toJson] wrote; anything it can't read is left out.
  factory DtpRepairBudget.fromJson(Object? json) {
    final budget = DtpRepairBudget();
    if (json is! Map) return budget;
    DateTime at(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);
    if (json['p'] case final List<Object?> heard) {
      for (final entry in heard) {
        if (entry case [
          final int kind,
          final int sender,
          final int id,
          final int index,
          final int number,
          final int ms,
        ]) {
          budget.heard((
            kind: kind,
            sender: sender,
            id: id,
            index: index,
            number: number,
          ), at(ms));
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
    return budget;
  }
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
    required this.loadHigh,
    required this.airtime,
    required this.gap,
    required this.keepFor,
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

/// Packet [index] goes now: [packet], its bytes. Once, with no retries and
/// no wait for a repeater, behind nothing (not ahead); [DtpRepair.mayGo]
/// just before the radio takes it, and [DtpRepair.went] once it has.
final class DtpRepairSend extends DtpRepairStep {
  const DtpRepairSend(this.index, this.packet);
  final int index;
  final Uint8List packet;
}

/// Every packet asked for went, from here or another phone.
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
  /// and the gap and 3 airtimes, for each packet left.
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
  /// [facts], and the transfer as it holds it ([lookup], by key).
  ///
  /// With [DtpRepairDecision.repair], the app wakes at its
  /// [DtpRepair.startAt] and asks it what to do ([DtpRepair.next]). A newer
  /// ask for a transfer stops the repair of an older one
  /// ([DtpRepairDecision.replaced]); another copy of the same ask changes
  /// nothing.
  DtpRepairDecision overheard(
    DtpAsk ask, {
    required DtpRepairFacts facts,
    required DtpHeld? Function(DtpKey key) lookup,
  }) {
    final now = ask.at;
    _forget(now);
    if (!facts.on) {
      return const (repair: null, why: DtpNoRepair.off, replaced: null);
    }
    if (!facts.live) {
      return const (repair: null, why: DtpNoRepair.notLive, replaced: null);
    }
    final key = ask.key(layout.kind);
    final id = (key, ask.asker, ask.requestId);
    if (_asks.containsKey(id)) {
      return (repair: _repairs[key], why: DtpNoRepair.again, replaced: null);
    }
    _asks[id] = now;
    final replaced = _repairs[key]?.._stop(DtpNoRepair.replaced);

    final held = lookup(key);
    final (:why, :indexes) = _decide(ask, held, facts);
    if (why != null) return (repair: null, why: why, replaced: replaced);
    final number = ask.answerNumber;
    final repair = DtpRepair._(
      this,
      key: key,
      ask: ask,
      answerNumber: number,
      packets: {
        for (final i in indexes) i: held!.packet(layout, i, retry: number)!,
      },
      startAt: now.add(DtpRepairTiming.start(ask.hops, facts.airtime, _random)),
      closeAt: now.add(DtpRepairTiming.close(ask.hops, facts.airtime)),
      airtime: facts.airtime,
      gap: facts.gap,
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
    return _decide(ask, lookup(ask.key(layout.kind)), facts).why;
  }

  /// Why [ask] isn't repaired, or the packets that would go.
  ({DtpNoRepair? why, List<int> indexes}) _decide(
    DtpAsk ask,
    DtpHeld? held,
    DtpRepairFacts facts,
  ) {
    final why = _check(ask, held, facts);
    if (why != null) return (why: why, indexes: const <int>[]);
    final now = ask.at;
    final key = ask.key(layout.kind);
    final indexes = [
      for (final i in packetIndexes(ask.request.missing))
        if (!_isHeldDown(key, i, now)) i,
    ];
    if (indexes.isEmpty) return (why: DtpNoRepair.heldDown, indexes: indexes);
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
  /// was heard at [at], or sent in answer to an ask (by this phone as the
  /// transfer's sender too). An answer copy counts in the [budget] and
  /// holds its packet down ([holdDown]); any copy of a packet a repair
  /// here still has to send, heard since its ask, is not sent, and puts
  /// the rest back ([DtpRepair]).
  void copyHeard(
    DtpHeader header, {
    required int channelIndex,
    required DateTime at,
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
      repair._heard(header.index, at);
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
    if (!now.isBefore(repair.closeAt)) return DtpNoRepair.late;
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
/// ascending order, each once, [gap] apart, not before [startAt]; given up
/// if the first can't go before [closeAt].
///
/// A packet any copy of which is heard since the ask, from another phone,
/// is not sent, and the rest wait (packets left) x (gap + 8 s + 3A) from
/// then: another phone is answering. What is still unheard after that
/// goes.
class DtpRepair {
  DtpRepair._(
    this._repairer, {
    required this.key,
    required this.ask,
    required this.answerNumber,
    required this.packets,
    required this.startAt,
    required this.closeAt,
    required this.airtime,
    required this.gap,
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
  final Duration airtime;
  final Duration gap;

  final Set<int> _sent = {};
  final Set<int> _skipped = {};
  DateTime? _resumeAt;
  DateTime? _lastSentAt;
  DtpRepairStep? _end;

  /// The packets it sent, and the ones it leaves to another phone's
  /// answer.
  Set<int> get sent => Set.unmodifiable(_sent);
  Set<int> get skipped => Set.unmodifiable(_skipped);

  /// The packets still to send, lowest first.
  List<int> get left => [
    for (final i in packets.keys.toList()..sort())
      if (!_sent.contains(i) && !_skipped.contains(i)) i,
  ];

  bool get started => _sent.isNotEmpty;

  /// How it ended ([DtpRepairDone] or [DtpRepairStopped]); null while
  /// under way.
  DtpRepairStep? get end => _end;

  /// When its next packet may go: its start, after another phone's answer
  /// put it back, and [gap] after its last.
  DateTime get dueAt {
    var due = startAt;
    final resume = _resumeAt;
    if (resume != null && resume.isAfter(due)) due = resume;
    final last = _lastSentAt?.add(gap);
    if (last != null && last.isAfter(due)) due = last;
    return due;
  }

  /// What to do at [now]: wait, send a packet, or nothing more. Its first
  /// packet goes only before [closeAt], with this phone's own sending done
  /// ([queueEmpty]), the channel not busy ([loadHigh]), no ask of the
  /// asker's repaired here lately, and the whole answer within the area's
  /// budget.
  DtpRepairStep next(
    DateTime now, {
    required bool queueEmpty,
    required bool loadHigh,
  }) {
    final end = _end;
    if (end != null) return end;
    final left = this.left;
    if (left.isEmpty) return _finish(const DtpRepairDone());
    final due = dueAt;
    if (!started && !due.isBefore(closeAt)) {
      return _finish(const DtpRepairStopped(DtpNoRepair.late));
    }
    if (now.isBefore(due)) return DtpRepairWait(due);
    if (!started) {
      final why = _repairer._cannotStart(
        this,
        now,
        queueEmpty: queueEmpty,
        loadHigh: loadHigh,
      );
      if (why != null) return _finish(DtpRepairStopped(why));
    }
    return DtpRepairSend(left.first, packets[left.first]!);
  }

  /// Whether packet [index] still goes at [now], just before the radio
  /// takes it (after the app's wait for a quiet channel): no copy of it
  /// heard meanwhile, not put back, and, for the first, its tier's window
  /// still open. When not, the app asks [next] again.
  bool mayGo(int index, DateTime now) {
    if (_end != null || !left.contains(index)) return false;
    final resume = _resumeAt;
    if (resume != null && now.isBefore(resume)) return false;
    if (!started && !now.isBefore(closeAt)) {
      _finish(const DtpRepairStopped(DtpNoRepair.late));
      return false;
    }
    return true;
  }

  /// Packet [index] went to the radio at [at]: it counts in the budget and
  /// is held down, and the first counts as an ask of the asker's repaired;
  /// so even when the repair was stopped as the radio took it.
  void went(int index, DateTime at) {
    if (!packets.containsKey(index) || _sent.contains(index)) return;
    if (!started) _repairer.budget.repaired(ask.asker, at);
    _sent.add(index);
    _lastSentAt = at;
    _repairer._went(this, index, at);
    if (_end == null && left.isEmpty) _finish(const DtpRepairDone());
  }

  /// Gives it up: the app stopped it.
  void stop() => _stop(DtpNoRepair.stopped);

  void _heard(int index, DateTime at) {
    if (_end != null || !left.contains(index)) return;
    _skipped.add(index);
    final count = left.length;
    if (count == 0) {
      _finish(const DtpRepairDone());
      return;
    }
    final back = at.add((gap + DtpRepairer.pushBack + airtime * 3) * count);
    final resume = _resumeAt;
    if (resume == null || back.isAfter(resume)) _resumeAt = back;
  }

  void _stop(DtpNoRepair why) {
    if (_end == null) _finish(DtpRepairStopped(why));
  }

  DtpRepairStep _finish(DtpRepairStep end) {
    _end = end;
    _repairer._ended(this);
    return end;
  }
}
