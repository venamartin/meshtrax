import 'dart:math' as math;

import 'graph_store.dart';

/// Tunables in one place. Defaults follow the design doc; the harness
/// exposes the ones users touch (β) and verification tunes the rest.
///
/// Each rule carries a RULE REVIEW line (owner, 2026-11-28: "see if they
/// add benefits or not ... tag the ones that need more testing"). A field
/// graph of 15,024 links and 878 routed contacts was replayed with each
/// rule switched off in turn. KEEP: it changed routes for the better.
/// NEEDS FIELD TEST: the replay could not judge it, with the reason; the
/// app's log says `rule[name]` whenever one decides a send
/// (PathGraphService), which is what a field log is read for.
class PathGraphConfig {
  const PathGraphConfig({
    this.beta = 0.95,
    this.trafficHalfLifeHours = 48,
    this.n0Min = 2,
    this.n0Max = 8,
    this.trafficConfidenceHalf = 6,
    this.heardHalf = 10,
    this.snrFullQualityDb = 8,
    this.snrZeroQualityDb = -18,
    this.pThreshold = 0.05,
    this.failureHalfLifeHours = 24,
    this.maxHops = 32,
    this.egressHalfLifeMinutes = 45,
    this.egressProvenDecayFactor = 4,
    this.ingressHalfLifeHours = 24 * 30,
    this.contactSupersedeFactor = 0.5,
    this.contactMissesBeforeLast = 2,
    this.newestBeforeRecord = false,
    this.selfProofStaleMinutes = 15,
    this.selfSupersedeFactor = 0.5,
    this.selfWeightCap = 12,
    this.doorstepWeight = 3,
    this.directFreshMinutes = 30,
    this.measuredSnrHalfLifeMinutes = 45,
    this.selfFailGate = 2,
    this.selfSilenceMinutes = 30,
    this.selfSilenceMinEvents = 3,
    this.relayedCopyGraceSeconds = 60,
    this.liveRouteMinutes = 10,
    this.newCodeConfirmMinutes = 10,
    this.mobileFreshMinutes = 15,
    this.mobileNewLinks = 5,
    this.mobileNewShare = 0.5,
    this.mobileMoveKm = 2,
    this.mobileTagDays = 14,
    this.mobileAutoTagsRoute = false,
    this.slashEpochMinutes = 2,
    this.slashFactorProven = 0.3,
    this.slashFactorInferred = 0.2,
    this.allowInferredEndpoints = false,
    this.contactFailGate = 2,
  });

  /// A contact's doorstep is a repeater heard carrying their packets, which
  /// proves it hears THEM; a route ending there assumes it also reaches
  /// them. A missed ACK alone says little: two radios sending at once
  /// explains it as well (owner, 2026-11-24). What counts is a send that
  /// missed through it followed by a delivery that came another way: by a
  /// route ending elsewhere, or by a flood whose path reply names another
  /// repeater or none. After this many of those in a row since its last
  /// proven delivery, the assumption is wrong for this pair (field
  /// 2026-10-24: F5EE heard Monterey Bay and this radio, the room did not
  /// hear F5EE, four posts failed on it) and it stops ending routes to that
  /// contact. Only a delivery through it resets the count — hearing them via
  /// it again proves the wrong direction. Negative-only, like
  /// [selfFailGate].
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: 2 of 878 routes changed with it
  /// off. Log: rule[contact-fail-gate].
  final int contactFailGate;

  /// Let a route START at a doorstep I only ever heard (a reciprocity
  /// guess about MY end). Off by default: a repeater that hears me is
  /// proven by a delivered send, a trace or a Discover answer. The
  /// contact's end is not gated by this — a repeater heard carrying
  /// their traffic as first hop reaches them by first-hop symmetry (see
  /// `ingressHalfLifeHours`). The harness turns this on to compare
  /// against the guess.
  ///
  /// RULE REVIEW 2026-11-28, KEEP OFF: on, it changed no route of 878; only
  /// tests set it.
  final bool allowInferredEndpoints;

  /// Hop tax: an extra hop hurts like ×β reliability.
  ///
  /// RULE REVIEW 2026-11-28, KEEP: 178 of 878 routes change without it.
  final double beta;

  /// Passive traffic EWMA half-life (infrastructure decays slowly —
  /// the decay *floor* is confidence fading, not topology).
  final double trafficHalfLifeHours;

  /// Prior confidence (pseudo-attempts) bounds; grows with traffic.
  final double n0Min;
  final double n0Max;

  /// Decayed traffic at which prior confidence is halfway to n0Max.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: [n0Min], [n0Max] and this
  /// changed no route: they only matter on a link
  /// this radio has sent over, and the replayed graph had almost no sends.
  final double trafficConfidenceHalf;

  /// A link's quality from how often it is heard carrying packets (owner,
  /// 2026-11-27: "If repeater A hears repeater B 1000 times it is good"):
  /// sightings still held / (sightings still held + this). Each sighting
  /// is one transmission the far repeater received; a link heard this many
  /// times lately is rated 50%, one heard hundreds of times nearly sure,
  /// and one not heard for days fades towards nothing
  /// ([trafficHalfLifeHours]). Replay of a field graph (15,024 links): with
  /// every unmeasured link at one fixed 50%, the weakest link of the best
  /// route had been heard 6 times (median) and not for three days on 60%
  /// of routes; rated this way, 66 times and 0%. The result barely moves
  /// from 3 to 150.
  ///
  /// A link heard one way is presumed to work the other way (owner,
  /// 2026-11-28: "A to B heard many times we have to presume B to A. If we
  /// find it fails, then it loses weight"). A radio hears packets on their
  /// way to it, so a far link is heard often coming in and seldom, or
  /// never, going out, and a send needs the way out: on the same field
  /// graph, on the best routes out, a link was heard 898 times the way a
  /// send goes and 3,424 times the other way (medians), 40% of links were
  /// only ever heard one way, and 68 of 368 far doorsteps had no route
  /// out at all. So a link is rated by the direction it is heard best in,
  /// in both directions ([Estimator.calibratedP], [Estimator.presumedP]),
  /// and what tells the two directions apart is what this radio's own
  /// sends find: a delivery or a failure counts for the direction it
  /// went.
  final double heardHalf;

  /// Monotone SNR→quality map anchors (dB).
  final double snrFullQualityDb;
  final double snrZeroQualityDb;

  /// Minimum calibrated p for an edge direction to count as usable. Low:
  /// the price of a weak link keeps routes off it; this only drops links
  /// faded to next to nothing.
  ///
  /// RULE REVIEW 2026-11-28, KEEP: at 0, 23 more contacts are routed over links
  /// faded to nothing; at 0.2,
  /// 37 fewer.
  final double pThreshold;

  /// Failed attempts fade with this half-life; deliveries and traces never
  /// do (owner, 2026-10-31). A failure cannot say which hop broke, so it is
  /// a suspicion on every link of the route, not a fact about any of them:
  /// the contact was off, or my first hop did not hear me. Held for good
  /// they shut out links heard thousands of times (a field graph had 242
  /// of its busiest links out that way).
  final double failureHalfLifeHours;

  /// Path budget: 64 wire bytes ÷ 2-byte hops.
  final int maxHops;

  /// Mobility: self-egress ages fast (my doorstep changes when I move).
  /// Verification finding (2026-08-05): a 10-minute half-life evaporates
  /// bench evidence between tests — minutes-scale must still survive a
  /// quiet coffee break. Movement, not the clock, is the real
  /// invalidator: see [selfProofStaleMinutes]. A proven row ages from
  /// its last proof — hearing a repeater says nothing about whether it
  /// still hears me.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: changed no route (the graph had
  /// one doorstep of mine), but with
  /// [measuredSnrHalfLifeMinutes] it is most of the percentage shown for a
  /// route: the median estimate is 17% as it is and 44% with the measured
  /// level not fading, on the same routes.
  final double egressHalfLifeMinutes;

  /// Proven egress (Discover response, delivered send, trace) decays
  /// this many times slower than an inferred last-hop guess.
  final double egressProvenDecayFactor;

  /// A contact's doorstep is a repeater that heard them, and it is kept
  /// for weeks without a word from them (owner, 2026-11-28: "I may not
  /// talk with my brother whose doorstep is AA77 for a week, but it
  /// doesn't mean that his doorstep disappeared"). Antenna gain is
  /// reciprocal and a handheld is out-transmitted by the repeater, so a
  /// repeater that heard them almost always reaches them: the heard-from
  /// row is a route end. What moves a contact is hearing them somewhere
  /// else, not time: every fresh sighting slashes the others
  /// ([contactSupersedeFactor]), and their own packets overrule a doorstep
  /// that stopped hearing them ([contactMissesBeforeLast]). It was 12
  /// hours, after which a contact not heard since yesterday had no known
  /// end and was flooded to.
  final double ingressHalfLifeHours;

  /// Every attributed first-hop sighting multiplies the contact's other
  /// doorstep rows by this. Alternating between two repeaters that both
  /// hear them keeps both alive; a move buries the old one in two or
  /// three messages. Copies of one packet are one sighting.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: acts as packets arrive, which a
  /// saved graph does not show.
  final double contactSupersedeFactor;

  /// A contact's own packets can overrule a doorstep's record (owner,
  /// 2026-11-22). A doorstep that passed one of their packets on from
  /// another repeater did not hear them, and one that was not a first hop
  /// of this many of their packets in a row has stopped hearing them: it is
  /// tried only after their other doorsteps, until it hears them first
  /// again. Its weight and proofs stay as they are. Field 2026-11-21: a
  /// contact 35 km from home was sent to through the home doorstep on every
  /// route attempt, while that doorstep stood fourth in the path of both of
  /// their DMs.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: changed no route: what it reads
  /// is kept in memory only, so a saved
  /// graph has none of it.
  final int contactMissesBeforeLast;

  /// THE SWITCH between the two orders for a contact's doorsteps (owner,
  /// 2026-11-22: "record first", and be able to swap).
  ///
  /// false, record first: doorsteps rank by their record (sightings and
  /// deliveries, the weight), as they always have, so a one-off sighting
  /// through another repeater changes nothing. The first reply after a move
  /// can go to the old doorstep once, when their packet's path gives no
  /// sign of the move.
  ///
  /// true, newest first: the doorsteps that heard their latest packet come
  /// before any that missed it, whatever the records. A move costs nothing;
  /// every one-off sighting costs one failed attempt.
  ///
  /// Either way nothing stored is changed, the doorsteps their own packets
  /// overruled come last ([contactMissesBeforeLast]), and each route
  /// attempt of one message ends at a different doorstep, so the other
  /// order's choice is the very next attempt. To swap, set this to true.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: set to true it changed no route,
  /// for the same reason as
  /// [contactMissesBeforeLast].
  final bool newestBeforeRecord;

  /// My own end's move rule, no position needed (field finding
  /// 2026-10-14: home doorstep A277 kept every route after a 20-mile
  /// move because nothing on my end forgot). When an echo of my flood or
  /// a Discover answer proves a doorstep — events every doorstep had the
  /// same chance to answer — every other proven doorstep whose last
  /// proof is older than this is multiplied by [selfSupersedeFactor],
  /// once per [slashEpochMinutes]. One that answers inside the same
  /// epoch gets its weight back, so echo order never ranks doorsteps
  /// that all heard the send; a quiet radio fades nothing.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: acts as proofs arrive, and the
  /// graph had one doorstep of mine. Wants a
  /// log from a drive.
  final double selfProofStaleMinutes;
  final double selfSupersedeFactor;

  /// Ceiling on my doorstep weights: days at home must not build a
  /// reserve that decay and supersede cannot dent (A277 reached 206).
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: changed no route with one
  /// doorstep of mine.
  final double selfWeightCap;

  /// How much a doorstep's strength counts against corridor length: one
  /// nat of doorstep confidence costs this many nats of corridor. A
  /// route must start at the repeater that hears me strongest and end at
  /// the one that hears them strongest; at 3, a weak doorstep with a
  /// shorter corridor only wins when the strong doorstep's corridor is
  /// about four passive hops longer (field finding 2026-09-25: at 1 the
  /// router picked a repeater that heard this radio weakly once because
  /// its corridor was a hop shorter).
  ///
  /// RULE REVIEW 2026-11-28, KEEP: at 1, 56 of 878 routes change.
  final double doorstepWeight;

  /// Zero-hop direct wins while direct-reception evidence is this fresh,
  /// and until a later packet of theirs reaches me only through a
  /// repeater (field 2026-10-16: walking away from home, "direct" won for
  /// half an hour while their DMs arrived over 2-5 hops).
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: no contact was in direct range
  /// in the replay. Log: rule[direct].
  final double directFreshMinutes;

  /// A measured level (trace, Discover answer) belongs to the place it was
  /// measured: its share of a doorstep's confidence halves every this many
  /// minutes since the doorstep's last proof. Proven weights decay
  /// [egressProvenDecayFactor] times slower, which is why the dB needs its
  /// own clock (field 2026-10-17: a home measurement propped a doorstep
  /// 40 km away).
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: see [egressHalfLifeMinutes].
  final double measuredSnrHalfLifeMinutes;

  /// The route-start gate on my own doorsteps (owner, 2026-10-17). A
  /// failed one-hop route marks nothing down, Dijkstra never drops a
  /// source by weight and the ladder always tries the best route, so a
  /// stale home doorstep held every route 40 km away; only exclusion can
  /// turn that into a flood, whose echo and PATH reply then teach the
  /// graph where I am. Negative-only: nothing here mints a proof.
  ///
  /// [selfFailGate]: this many direct sends failed from a doorstep since
  /// its last proof and it stops starting routes (replay of that drive:
  /// at 2, 113 of 186 failed route attempts skipped, 2 of 7 deliveries
  /// blocked). A send whose packet the doorstep was heard passing on is
  /// not one of them: it heard me, and the failure lies further on
  /// ([PathGraph.reportSendResult], hopsHeard). [selfSilenceMinutes]: a doorstep this much quieter than
  /// the newest-heard of my doorsteps stops too — a repeater out-transmits
  /// a handheld, so not hearing it for that long while hearing others is
  /// as good as it not hearing me. Self-gated: the clock is my own
  /// newest hearing, so a quiet mesh excludes nothing, and silence only
  /// counts once [selfSilenceMinEvents] packets have been heard inside
  /// the window.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: neither gate held the one
  /// doorstep of mine in the replay. Log:
  /// rule[self-fail-gate], rule[silence-gate].
  final int selfFailGate;
  final double selfSilenceMinutes;
  final int selfSilenceMinEvents;

  /// Copies of one flood land within seconds of each other: a relayed
  /// copy this soon after a direct one is the same packet, not a move.
  final double relayedCopyGraceSeconds;

  /// A route a flood of mine just took to them, named in their PATH
  /// reply (or a path discovery), leads for this long, until a send on
  /// it fails or a newer one replaces it. It is the one corridor proven
  /// end to end this minute; history ranks it only after (field
  /// 2026-10-16: an older favourite that had stopped working replaced it
  /// within milliseconds, and the ACKs that followed were lost).
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: a live route is kept in memory
  /// only. Log: rule[live-route].
  final double liveRouteMinutes;

  /// A link heard on the air that touches a repeater code the graph never
  /// had is filed only when the same link is heard again at least this
  /// long after the first time. Field, 2026-10-23: some transmitter puts
  /// random bytes in flood paths and real repeaters relay them, so three
  /// codes in four were one-off junk, heard in a single burst and never
  /// again (copies of one packet land within seconds); a real link comes
  /// back. My own packets and decoded messages vouch for their paths.
  /// 0 files every link at once.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: acts as links are heard; the
  /// counter of links held is in the export.
  final double newCodeConfirmMinutes;

  /// A moving repeater (owner, 2026-10-19) collects links to every
  /// repeater it passes, and old ones make it a wormhole: "A hears it"
  /// in Oakland at 10:00 plus "it reaches B" in Sacramento at 14:00 reads
  /// as a two-hop corridor. Everything about one — its links, my doorstep
  /// row for it (from its last proof), a contact's row for it (from the
  /// last sighting) — counts for this long after it was last refreshed.
  /// A hard window, not a faster fade: a faded two-hop shortcut still
  /// beats a real five-hop corridor. One riding with me keeps my doorstep
  /// row; its links still expire.
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: 1 of 878 routes changed with it
  /// off. Log: rule[moving-window].
  final double mobileFreshMinutes;

  /// Watching-only detector ("keeps meeting new repeaters"): this many
  /// links first seen in the last three hours, spread over at least three
  /// of its half-hours, from a repeater known for a day, each to a
  /// repeater also known for a day (one-off codes are mostly garbage).
  final int mobileNewLinks;

  /// ...and more than this share of its links heard in those hours are
  /// new: a busy fixed repeater meets new ones too, but keeps being heard
  /// with the ones it had; a moving one leaves them behind.
  final double mobileNewShare;

  /// An advert from the same key this far from its last real position
  /// marks the repeater as moving.
  final double mobileMoveKm;

  /// A moving sign (advert move, detector) lasts this long.
  final double mobileTagDays;

  /// Off: the traffic detectors only watch (shown, logged, exported),
  /// until a week of field data has set their thresholds (owner,
  /// 2026-10-19). The user's tags and advert moves always act.
  final bool mobileAutoTagsRoute;

  /// Supersede slash: epoch-limited, floored (proven keeps ≥ this).
  ///
  /// RULE REVIEW 2026-11-28, NEEDS FIELD TEST: acts as packets arrive, which a
  /// saved graph does not show.
  final double slashEpochMinutes;
  final double slashFactorProven;
  final double slashFactorInferred;

  double get tau => -math.log(beta);

  PathGraphConfig copyWith(
          {double? beta,
          double? pThreshold,
          int? maxHops,
          double? doorstepWeight,
          double? newCodeConfirmMinutes,
          double? mobileFreshMinutes,
          bool? mobileAutoTagsRoute,
          bool? allowInferredEndpoints,
          bool? newestBeforeRecord}) =>
      PathGraphConfig(
        beta: beta ?? this.beta,
        trafficHalfLifeHours: trafficHalfLifeHours,
        n0Min: n0Min,
        n0Max: n0Max,
        trafficConfidenceHalf: trafficConfidenceHalf,
        heardHalf: heardHalf,
        snrFullQualityDb: snrFullQualityDb,
        snrZeroQualityDb: snrZeroQualityDb,
        pThreshold: pThreshold ?? this.pThreshold,
        failureHalfLifeHours: failureHalfLifeHours,
        maxHops: maxHops ?? this.maxHops,
        egressHalfLifeMinutes: egressHalfLifeMinutes,
        egressProvenDecayFactor: egressProvenDecayFactor,
        ingressHalfLifeHours: ingressHalfLifeHours,
        contactSupersedeFactor: contactSupersedeFactor,
        contactMissesBeforeLast: contactMissesBeforeLast,
        newestBeforeRecord: newestBeforeRecord ?? this.newestBeforeRecord,
        selfProofStaleMinutes: selfProofStaleMinutes,
        selfSupersedeFactor: selfSupersedeFactor,
        selfWeightCap: selfWeightCap,
        doorstepWeight: doorstepWeight ?? this.doorstepWeight,
        directFreshMinutes: directFreshMinutes,
        measuredSnrHalfLifeMinutes: measuredSnrHalfLifeMinutes,
        selfFailGate: selfFailGate,
        selfSilenceMinutes: selfSilenceMinutes,
        selfSilenceMinEvents: selfSilenceMinEvents,
        relayedCopyGraceSeconds: relayedCopyGraceSeconds,
        liveRouteMinutes: liveRouteMinutes,
        newCodeConfirmMinutes:
            newCodeConfirmMinutes ?? this.newCodeConfirmMinutes,
        mobileFreshMinutes: mobileFreshMinutes ?? this.mobileFreshMinutes,
        mobileNewLinks: mobileNewLinks,
        mobileNewShare: mobileNewShare,
        mobileMoveKm: mobileMoveKm,
        mobileTagDays: mobileTagDays,
        mobileAutoTagsRoute: mobileAutoTagsRoute ?? this.mobileAutoTagsRoute,
        slashEpochMinutes: slashEpochMinutes,
        slashFactorProven: slashFactorProven,
        slashFactorInferred: slashFactorInferred,
        allowInferredEndpoints:
            allowInferredEndpoints ?? this.allowInferredEndpoints,
        contactFailGate: contactFailGate,
      );
}

/// Pure estimator functions over [EdgeState]. Lazy decay: nothing here
/// mutates state.
class Estimator {
  const Estimator(this.config);

  final PathGraphConfig config;

  double decayedTraffic(EdgeState e, int nowMillis) =>
      e.trafficAt(nowMillis, config.trafficHalfLifeHours);

  /// Monotone dB → [0,1].
  double snrQuality(double db) {
    final span = config.snrFullQualityDb - config.snrZeroQualityDb;
    return ((db - config.snrZeroQualityDb) / span).clamp(0.0, 1.0);
  }

  /// How often this direction of a link is heard, as a rating
  /// ([PathGraphConfig.heardHalf]).
  double heardQuality(EdgeState e, int nowMillis) {
    final heard = decayedTraffic(e, nowMillis);
    return heard / (heard + config.heardHalf);
  }

  /// Prior quality q₀ of a link in one direction: a traced SNR when that
  /// direction has one, else how often the link is heard in the direction
  /// it is heard best in ([e] this direction, [reverse] the other; either
  /// may never have been heard).
  double priorQuality(EdgeState? e, int nowMillis, {EdgeState? reverse}) {
    if (e?.measuredSnr != null) return snrQuality(e!.measuredSnr!);
    return math.max(
      e == null ? 0.0 : heardQuality(e, nowMillis),
      reverse == null ? 0.0 : heardQuality(reverse, nowMillis),
    );
  }

  /// Prior confidence n₀: how often the link has been seen scales trust in
  /// q₀.
  double priorConfidence(EdgeState e, int nowMillis, {EdgeState? reverse}) =>
      _confidence(e, reverse, nowMillis);

  double _confidence(EdgeState? e, EdgeState? reverse, int nowMillis) {
    final t = math.max(
      e == null ? 0.0 : decayedTraffic(e, nowMillis),
      reverse == null ? 0.0 : decayedTraffic(reverse, nowMillis),
    );
    final scale = t / (t + config.trafficConfidenceHalf);
    return config.n0Min + (config.n0Max - config.n0Min) * scale;
  }

  /// Failures still held against this direction right now.
  double decayedFailures(EdgeState e, int nowMillis) =>
      e.failuresAt(nowMillis, config.failureHalfLifeHours);

  double _p(EdgeState? e, EdgeState? reverse, int nowMillis) {
    final n0 = _confidence(e, reverse, nowMillis);
    final s = e?.s ?? 0;
    final failed = e == null ? 0.0 : decayedFailures(e, nowMillis);
    return (s + priorQuality(e, nowMillis, reverse: reverse) * n0) /
        (s + failed + n0);
  }

  /// Calibrated delivery probability of a link in the direction [e]:
  /// this radio's own sends that way override the prior. Deliveries count
  /// for good, failures only while recent. [reverse] is the same link the
  /// other way.
  double calibratedP(EdgeState e, int nowMillis, {EdgeState? reverse}) =>
      _p(e, reverse, nowMillis);

  /// The same for a link never heard, sent on or traced in this direction,
  /// only in the other ([heardOtherWay]): presumed to work this way too.
  double presumedP(EdgeState heardOtherWay, int nowMillis) =>
      _p(null, heardOtherWay, nowMillis);

  /// Any evidence the link exists: a sighting, a delivery or a trace. A
  /// failed attempt alone is not one.
  bool hasEvidence(EdgeState e) =>
      e.s > 0 || e.obsCount > 0 || e.measuredSnr != null;

  /// Usable in this direction: there is evidence of the link, in either
  /// direction, and what this radio's sends found has not brought it
  /// below the cut-off.
  bool usable(EdgeState e, int nowMillis, {EdgeState? reverse}) =>
      (hasEvidence(e) || (reverse != null && hasEvidence(reverse))) &&
      calibratedP(e, nowMillis, reverse: reverse) >= config.pThreshold;

  /// Edge cost for the search: −log(p) + τ.
  double edgeCost(EdgeState e, int nowMillis, {EdgeState? reverse}) =>
      _cost(calibratedP(e, nowMillis, reverse: reverse));

  /// The cost of a link presumed from its other direction ([presumedP]).
  double presumedCost(EdgeState heardOtherWay, int nowMillis) =>
      _cost(presumedP(heardOtherWay, nowMillis));

  double _cost(double p) => -math.log(p.clamp(0.01, 1.0)) + config.tau;
}

/// Great-circle distance between two advert positions.
double haversineKm(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLon = rad(lon2 - lon1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}
