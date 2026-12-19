import 'package:drift/drift.dart';

/// One row per hash bucket. Hash alone is identity.
class GraphNodes extends Table {
  /// Uppercase hex at the graph's identity width.
  TextColumn get hashBytes => text()();
  TextColumn get name => text().nullable()();
  TextColumn get role => text().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lon => real().nullable()();

  /// Arrival-time millis (never wire timestamps).
  IntColumn get lastHeard => integer().nullable()();

  /// observed | advert
  TextColumn get source => text()();

  /// Full 64-hex pubkey when known (enables re-collapse at other widths).
  TextColumn get pubkey => text().nullable()();

  /// Moving repeaters: arrival millis of the last advert that showed it
  /// somewhere else; the user's override (moves | withMe | staysPut);
  /// the watching-only detectors' last sightings.
  IntColumn get movedAt => integer().nullable()();
  TextColumn get movingOverride => text().nullable()();
  IntColumn get autoMovingAt => integer().nullable()();
  IntColumn get autoRidesWithMeAt => integer().nullable()();

  /// The listening clock (graph_meta `listened_ms`) when this repeater was
  /// last seen: on any packet's path, on a path a packet gives, or by its
  /// own transmission. Unseen for [PathGraphConfig.offlineAfterHours] of
  /// listening, it is offline (dm-rules.md, "Offline repeaters").
  IntColumn get seenListened => integer().nullable()();

  @override
  Set<Column> get primaryKey => {hashBytes};
}

/// Directed edge — from→to and to→from are separate rows that never
/// copy each other. Everything here was observed by this radio.
@TableIndex(name: 'idx_edges_from', columns: {#fromHash})
class GraphEdges extends Table {
  TextColumn get fromHash => text()();
  TextColumn get toHash => text()();

  /// Attempt-counted evidence (successes / attempts over all time).
  IntColumn get s => integer().withDefault(const Constant(0))();
  IntColumn get n => integer().withDefault(const Constant(0))();

  /// Failed attempts still held against the link, fading at read from
  /// [lastFailed] ([PathGraphConfig.failureHalfLifeHours]).
  RealColumn get failWeight => real().withDefault(const Constant(0))();
  IntColumn get lastFailed => integer().nullable()();

  /// Passive-sighting EWMA (candidate ranking / tie-breaks, never p).
  RealColumn get trafficWeight => real().withDefault(const Constant(0))();

  /// Arrival-time millis of last observation.
  IntColumn get lastObserved => integer().nullable()();
  IntColumn get obsCount => integer().withDefault(const Constant(0))();
  TextColumn get source => text()();

  /// Trace-fed per-hop SNR EWMA.
  RealColumn get measuredSnr => real().nullable()();

  /// Arrival-time millis of the first observation; null for links from
  /// before v9.
  IntColumn get firstObserved => integer().nullable()();

  @override
  Set<Column> get primaryKey => {fromHash, toHash};
}

/// Weighted "who hears them" (and, for self rows keyed by radio pubkey,
/// "who hears me") lists. Evidence: proven | inferred | direct.
class ContactIngress extends Table {
  TextColumn get ownerPubkey => text()();
  TextColumn get repeaterHash => text()();
  RealColumn get weight => real()();
  IntColumn get lastSeen => integer()();
  TextColumn get evidence => text()();

  /// Arrival millis of the last proof in the SENDING direction (a
  /// delivered send, a trace, a Discover answer). Null = only ever
  /// heard, never proven to reach. Routes end only at proven rows.
  IntColumn get provenAt => integer().nullable()();

  /// Measured first-hop link, both directions (Discover): uplink = how
  /// well they heard US, downlink = how well we heard THEM.
  RealColumn get uplinkSnr => real().nullable()();
  RealColumn get downlinkSnr => real().nullable()();

  /// Self rows only: hub signature. A repeater that shows up second-to-
  /// last far more often than last is a hub I hear *through*, not a
  /// doorstep I can reach — the ratio demotes it.
  IntColumn get finalCount => integer().withDefault(const Constant(0))();
  IntColumn get penultimateCount =>
      integer().withDefault(const Constant(0))();

  /// Times this row was proven in the sending direction (delivered send,
  /// trace, Discover answer, my own echo) — "times it heard me" on my
  /// rows, "times it reached them" on a contact's.
  IntColumn get provenCount => integer().withDefault(const Constant(0))();

  /// Arrival millis of the last time this row was HEARD (its hop carried
  /// the owner's packet to me). A proof refreshes lastSeen but says
  /// nothing about hearing; the heard list ages from this.
  IntColumn get lastHeardAt => integer().nullable()();

  /// Self rows: failed tries started at this repeater since it last proved
  /// it hears me; any proof resets it. A contact's end in use: their
  /// packets since it last showed that other repeaters heard first and it
  /// heard on none of their copies. Two put it in doubt (dm-rules.md,
  /// "Doubt" and "Where a route may end").
  IntColumn get failedSinceProof => integer().withDefault(const Constant(0))();

  /// Self rows: the record (dm-rules.md, "Its record"), packets of mine it
  /// carried and packets of mine not heard passed on.
  RealColumn get carried => real().withDefault(const Constant(0))();
  RealColumn get notHeard => real().withDefault(const Constant(0))();

  /// A contact's rows: how often it showed it is theirs, and when it last
  /// did.
  IntColumn get showings => integer().withDefault(const Constant(0))();
  IntColumn get shownAt => integer().nullable()();

  /// The outgoing repeater in use (self rows), or a contact's end in use.
  /// Null on a row from before the record, which is read from what the
  /// row already holds the first time its owner is used.
  BoolColumn get inUse => boolean().nullable()();

  /// The order its last proof (self rows) or showing (a contact's) was
  /// filed in, so two in one millisecond keep their order across app
  /// starts (dm-rules.md, "How another repeater takes the start"). 0 on a
  /// row last proved or shown before the order was kept.
  IntColumn get filed => integer().withDefault(const Constant(0))();

  /// A contact's rows: the place in their newest list, the repeaters their
  /// phone said it hears best, the best first; null when that list does not
  /// name it (dm-rules.md, "Where a route may end"). The level it gave is
  /// [uplinkSnr].
  IntColumn get listRank => integer().nullable()();

  @override
  Set<Column> get primaryKey => {ownerPubkey, repeaterHash};
}

/// Which repeaters heard this radio in each area it has been: an opaque
/// cell key about 500 m across that the app computes from the radio's
/// own GPS, never a coordinate (owner, 2026-10-25), and a day, not a
/// time. A row makes a doorstep eligible to start a route from here; it
/// is never a proof.
class PlaceDoorsteps extends Table {
  TextColumn get selfPubkey => text()();
  TextColumn get cell => text()();
  TextColumn get repeaterHash => text()();
  RealColumn get uplinkSnr => real().nullable()();
  IntColumn get seenCount => integer().withDefault(const Constant(0))();
  IntColumn get lastSeenDay => integer()();
  BoolColumn get failedHere => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {selfPubkey, cell, repeaterHash};
}

/// Contact mirror fed exclusively by ingestContact (isolation invariant).
class KnownContacts extends Table {
  TextColumn get contactPubkey => text()();
  TextColumn get name => text()();
  RealColumn get lastKnownLat => real().nullable()();
  RealColumn get lastKnownLon => real().nullable()();
  IntColumn get lastRefreshed => integer()();

  @override
  Set<Column> get primaryKey => {contactPubkey};
}

/// Identity width stamp and counters.
class GraphMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
