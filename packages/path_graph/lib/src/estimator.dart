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
/// app's log says `choice[rule]` for every way it picks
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
    this.selfWeightCap = 12,
    this.doorstepWeight = 3,
    this.directFreshMinutes = 30,
    this.relayedCopyGraceSeconds = 60,
    this.liveRouteMinutes = 10,
    this.newCodeConfirmMinutes = 10,
    this.mobileFreshMinutes = 15,
    this.mobileNewLinks = 5,
    this.mobileNewShare = 0.5,
    this.mobileMoveKm = 2,
    this.mobileTagDays = 14,
    this.mobileAutoTagsRoute = false,
    this.allowInferredEndpoints = false,
    this.heardNowMinutes = 2,
    this.hearsBestMinutes = 30,
    this.provenStartMinutes = 10,
    this.silencesToMoveBack = 2,
    this.twoChancesShare = 0.9,
    this.wayBackWorksMinutes = 10,
    this.endDoubtPackets = 2,
    this.offlineAfterHours = 72,
    this.listeningAfterPacketMinutes = 10,
  });

  /// A repeater this radio has listened this many hours for without seeing
  /// it is offline: in no route until it is seen again (dm-rules.md,
  /// "Offline repeaters"). A MeshCore repeater floods its advert every 47
  /// hours by default.
  final double offlineAfterHours;

  /// Listening: the time after each packet heard over a repeater that
  /// counts, this many minutes at most (dm-rules.md, "Offline repeaters").
  /// With nothing heard, the radio is off, away or on another mesh.
  final double listeningAfterPacketMinutes;

  /// Rule 2: their way back works while a routed DM or room post of
  /// theirs reached this radio itself (the copy from its last repeater) in
  /// this many minutes (dm-rules.md, rule 2).
  final double wayBackWorksMinutes;

  /// Packets of theirs since a contact's end in use last showed, heard
  /// first by other repeaters and by it on none of their copies, and tries
  /// of mine to it that got no ACK past their first repeater, that put it
  /// in doubt (dm-rules.md, "Where a route may end").
  final int endDoubtPackets;

  /// A route to one of a contact's best repeaters that passes another of
  /// them on its way goes first when it is rated at least this share as
  /// likely to arrive as the best route to that end: their phone opens a
  /// MeshTrax packet from any repeater on its route it hears, so it has
  /// two chances (owner, 2026-12-01).
  final double twoChancesShare;

  /// Rule 2: another repeater, proved or not, counts as heard now when
  /// this radio heard it within this many minutes (dm-rules.md, rule 2).
  /// The list of the repeaters this radio hears best names, once any was
  /// heard this lately, only those heard this lately too
  /// ([PathGraph.hearsBest]).
  final double heardNowMinutes;

  /// The list of the repeaters this radio hears best, which every MeshTrax
  /// DM and ACK carries, names only those heard within this many minutes
  /// ([PathGraph.hearsBest]; dm-rules.md, "What each packet carries").
  final double hearsBestMinutes;

  /// A repeater neither heard nor proved for this many minutes is silent:
  /// it starts nothing, and a silent one in use is in doubt (dm-rules.md,
  /// "Silent"). Rule 2 leaves the way back's repeater behind after as long.
  final double provenStartMinutes;

  /// Failed tries started at an outgoing repeater since it last proved
  /// itself that put it in doubt (dm-rules.md, "Doubt"). One does not: on
  /// a busy mesh such a repeater often passes a send on unheard, or misses
  /// one (owner, 2026-12-12: "It happens a lot"; field, the same day:
  /// a phone heard AA77, at +12 dB, pass on neither copy of two DMs, and
  /// both were delivered on that very try).
  final int silencesToMoveBack;

  /// Let a contact's route END at a row of theirs that is neither proven
  /// nor heard carrying their packets (a DIRECT row minted by a delivered
  /// empty-path send, for one). Off by default. A route starts only at an
  /// outgoing repeater that proved it hears this radio, whatever this says
  /// (dm-rules.md, "Where a route may start").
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

  /// A route back to this radio ([PathGraph.findReturnPath], a trace's way
  /// home) ends at a repeater it hears lately: how often it heard it, with
  /// half the weight this many minutes after it last did. A repeater that
  /// proved it hears this radio fades [egressProvenDecayFactor] times
  /// slower. Nothing that starts or ends a DM's route fades (dm-rules.md).
  final double egressHalfLifeMinutes;

  /// How many times slower a repeater that proved it hears this radio
  /// fades from that heard list ([egressHalfLifeMinutes]).
  final double egressProvenDecayFactor;

  /// Ceiling on the weight that tallies my doorsteps' sightings and
  /// proofs for display, and on how often a repeater was heard for a route
  /// back to this radio (A277 reached 206). It rates no route of a DM.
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
  /// in the replay. Log: choice[direct].
  final double directFreshMinutes;

  /// Copies of one flood land within seconds of each other: a relayed
  /// copy this soon after a direct one is the same packet, not a move.
  final double relayedCopyGraceSeconds;

  /// How long the way a flood of mine took to them (their PATH reply, or
  /// a path discovery), or the way their newest packet came, gives how far
  /// away they are ([PathGraph.liveRouteHops]). Kept in memory only.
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
  /// off.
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

  double get tau => -math.log(beta);

  PathGraphConfig copyWith(
          {double? beta,
          double? pThreshold,
          int? maxHops,
          double? doorstepWeight,
          double? newCodeConfirmMinutes,
          double? mobileFreshMinutes,
          bool? mobileAutoTagsRoute,
          bool? allowInferredEndpoints}) =>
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
        selfWeightCap: selfWeightCap,
        doorstepWeight: doorstepWeight ?? this.doorstepWeight,
        directFreshMinutes: directFreshMinutes,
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
        allowInferredEndpoints:
            allowInferredEndpoints ?? this.allowInferredEndpoints,
        heardNowMinutes: heardNowMinutes,
        hearsBestMinutes: hearsBestMinutes,
        provenStartMinutes: provenStartMinutes,
        silencesToMoveBack: silencesToMoveBack,
        twoChancesShare: twoChancesShare,
        wayBackWorksMinutes: wayBackWorksMinutes,
        endDoubtPackets: endDoubtPackets,
        offlineAfterHours: offlineAfterHours,
        listeningAfterPacketMinutes: listeningAfterPacketMinutes,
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
