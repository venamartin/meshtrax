import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';

import 'db/database.dart';
import 'estimator.dart';
import 'evidence.dart';
import 'graph_store.dart';
import 'in_use.dart';
import 'listening.dart';
import 'mesh_id.dart';
import 'moving.dart';
import 'place_store.dart';
import 'retention.dart';
import 'search.dart';

export 'estimator.dart' show Estimator, PathGraphConfig, haversineKm;
export 'evidence.dart' show Candidate, EvidenceTier, directHash;
export 'graph_store.dart' show EdgeState, MovingOverride, NodeState, NodeSource;
export 'mesh_id.dart' show MeshId;
export 'place_store.dart' show PlaceRow;
export 'moving.dart' show MovingCheck, MovingReason, MovingStatus;
export 'retention.dart' show RetentionPolicy, RetentionReport;

/// Attribution quality of an observed path's originator.
sealed class ObservationOrigin {
  const ObservationOrigin();

  /// Sender identity cryptographically confirmed (DM decrypt, path
  /// return, signed advert).
  const factory ObservationOrigin.pubkeyConfirmed(String contactPubkey) =
      PubkeyConfirmedOrigin;

  /// Channel message whose display name matched exactly one contact.
  const factory ObservationOrigin.uniqueName(String contactPubkey) =
      UniqueNameOrigin;

  /// Unknown or ambiguous sender — edges only, no ingress attribution.
  const factory ObservationOrigin.anonymous() = AnonymousOrigin;
}

class PubkeyConfirmedOrigin extends ObservationOrigin {
  const PubkeyConfirmedOrigin(this.contactPubkey);
  final String contactPubkey;
}

class UniqueNameOrigin extends ObservationOrigin {
  const UniqueNameOrigin(this.contactPubkey);
  final String contactPubkey;
}

class AnonymousOrigin extends ObservationOrigin {
  const AnonymousOrigin();
}

/// A single repeater's answer to a zero-hop Discover.
class DiscoverResponse {
  const DiscoverResponse(
      {required this.repeaterHash, this.uplinkSnr, this.rxSnr});

  /// Hash bucket in hex, at the graph's identity width.
  final String repeaterHash;

  /// dB at which the repeater heard OUR request (control payload byte
  /// 1) — the direction that matters for sending.
  final double? uplinkSnr;

  /// dB at which WE heard the response (frame header) — the reverse
  /// direction of the same exchange.
  final double? rxSnr;
}

/// Why Pathfinder would like one Discover now ([PathGraph.selfAdvice]):
/// each is a doubt about MY side of the air that one zero-hop request
/// settles for a packet, where a flood would cost the whole mesh.
enum DiscoverReason {
  /// The outgoing repeater in use is in doubt (two failed tries since its
  /// last proof) or silent, and none that proved itself since may take
  /// the start: it may not hear me now.
  doorstepSilent,

  /// No outgoing repeater is in use (a new radio, or its row is gone): no
  /// route can start.
  noProvenStart,

  /// A whole ladder, flood included, went unanswered and no repeater
  /// echoed any of it.
  ladderUnanswered,
}

/// Geographic position of a repeater, from its advert.
class GeoPosition {
  const GeoPosition(this.lat, this.lon);
  final double lat;
  final double lon;
}

/// Why findPath returned flood — surfaced in the why-this-path UI.
enum FloodReason {
  noEvidence,

  /// No outgoing repeater is in use: none has proved it hears this radio
  /// (a new radio, or its row is gone; a repeater only heard proves
  /// nothing), or none is known to reach them. Any proof makes one the one
  /// in use (dm-rules.md, "At the update, and on a new radio").
  noProvenEndpoint,
  noCorridor,
  overBudget,

  /// The one in use is silent, and so is every repeater that proved it
  /// hears this radio after it last did: nothing says a repeater hears this
  /// radio now ([PathGraphConfig.provenStartMinutes]; dm-rules.md,
  /// "Silent").
  notHeardNow,

  /// The contact's own radio answers by the way back it stored, and that
  /// way ends at a repeater this radio no longer hears while it hears
  /// others: the radio has moved, and a flood teaches theirs the new way.
  wayBackLeftBehind,

  /// Every doorstep of mine that could start a route is a moving repeater
  /// that has not proved it hears me for
  /// [PathGraphConfig.mobileFreshMinutes].
  doorstepsMoving,


}

/// The three-tier return contract: direct | bidirectional path | flood.
sealed class PathResult {
  const PathResult();

  const factory PathResult.direct() = DirectResult;
  const factory PathResult.path(
    Uint8List pathBytes,
    double estDelivery, {
    List<double> hopProbabilities,
    bool egressProven,
    bool ingressProven,
  }) = RouteResult;
  const factory PathResult.flood(FloodReason reason) = FloodResult;
}

/// Zero-hop: a delivered empty-path send proved they hear this radio —
/// send with an empty path while that is fresh.
class DirectResult extends PathResult {
  const DirectResult();
}

/// A route over links heard in either direction. [pathBytes] is wire
/// format (hops at the graph's identity width); truncate each hop to
/// its first byte for 1-byte-mode targets. The evidence rides along so
/// the caller can see why this option ranks where it does.
class RouteResult extends PathResult {
  const RouteResult(
    this.pathBytes,
    this.estDelivery, {
    this.hopProbabilities = const [],
    this.egressProven = true,
    this.ingressProven = true,
  });
  final Uint8List pathBytes;
  final double estDelivery;

  /// Calibrated p of each between-hop link, in path order.
  final List<double> hopProbabilities;

  /// Whether the first hop was proven to hear this radio (always, unless
  /// the graph was configured to allow inferred endpoints), and whether
  /// the last hop was proven to reach the target by a delivery — false
  /// when the route ends at a doorstep only heard carrying their
  /// traffic.
  final bool egressProven;
  final bool ingressProven;
}

class FloodResult extends PathResult {
  const FloodResult(this.reason);
  final FloodReason reason;
}

/// Observation counters (graph_meta backed; snapshot for UI/debug).
class PathGraphCounters {
  const PathGraphCounters({
    required this.observationsApplied,
    required this.droppedNarrow,
    this.linksHeld = 0,
  });

  final int observationsApplied;

  /// Paths whose stride was narrower than the graph's bucket width —
  /// unusable for identity (a 1-byte hash can't be widened to 2).
  final int droppedNarrow;

  /// Sightings of links to codes the graph never had, held back until
  /// heard again ([PathGraphConfig.newCodeConfirmMinutes]).
  final int linksHeld;
}

/// The module. Push-in, never read-out: this API is the complete
/// inventory of everything the module will ever know.
class PathGraph {
  /// [hashWidthBytes] is the graph's identity width — every node, edge
  /// and ingress key is the first N bytes of a pubkey. 2 is right for
  /// today's meshes; the knob exists so a regional mesh outgrowing 2
  /// bytes moves to 3 or 4 by re-collecting (or re-collapsing stored
  /// pubkeys), not by hunting hardcoded 2s. The width is stamped into
  /// the database, exports, and session checkpoints — mixing widths is
  /// refused rather than silently mangled.
  PathGraph(
    QueryExecutor executor, {
    DateTime Function()? now,
    PathGraphConfig config = const PathGraphConfig(),
    this.hashWidthBytes = 2,
    this.mesh,
  })  : assert(hashWidthBytes >= 2 && hashWidthBytes <= 4,
            'wire path hops are 1–4 bytes; buckets below 2 are useless'),
        _db = PathGraphDatabase(executor),
        _now = now ?? DateTime.now,
        _estimator = Estimator(config) {
    _store = GraphStore(_db,
        hashWidthBytes: hashWidthBytes,
        failureHalfLifeHours: config.failureHalfLifeHours,
        trafficHalfLifeHours: config.trafficHalfLifeHours,
        listening:
            Listening((config.listeningAfterPacketMinutes * 60000).round()))
      ..onLinkSeen = _onLinkSeen;
    _evidence = EvidenceStore(_db, config, hashWidthBytes: hashWidthBytes);
    _places = PlaceStore(_db);
  }

  final int hashWidthBytes;

  /// The radio preset this graph is for, when the caller knows it. Stamped
  /// into exports and checkpoints; a checkpoint from another mesh is
  /// refused, since its codes name other repeaters.
  final MeshId? mesh;

  final PathGraphDatabase _db;
  final DateTime Function() _now;
  Estimator _estimator;

  Estimator get estimator => _estimator;
  PathGraphConfig get config => _estimator.config;

  /// Live retune (β slider, thresholds). Affects routing immediately;
  /// stored evidence is untouched.
  void updateConfig(PathGraphConfig config) {
    _estimator = Estimator(config);
    _evidence.config = config;
  }
  late final GraphStore _store;
  late final EvidenceStore _evidence;
  late final PlaceStore _places;

  Timer? _flushTimer;
  static const _flushDelay = Duration(seconds: 30);

  String? _selfPubkey;
  int _selfStride = 2;

  int _observationsApplied = 0;
  int _droppedNarrow = 0;
  int _linksHeld = 0;
  // Links to codes the graph never had, waiting to be heard again
  // (PathGraphConfig.newCodeConfirmMinutes): when first heard. Oldest
  // first; memory only.
  final Map<(String, String), int> _heldLinks = {};
  static const _heldLinksCap = 20000;
  // (messageId|first hop) of own echoes already proved; insertion-ordered.
  final Set<String> _ownEchoSeen = <String>{};
  // Per contact: the way their newest packet came, turned round, or a
  // flood of mine took to them, and when: the freshest distance to them
  // ([liveRouteHops]). Never a route: their packet does not say where mine
  // starts. Memory only.
  final Map<String, ({List<String> hops, int at, double? snr})> _liveRoutes =
      {};
  // Per contact, their last few packets and which repeaters heard the
  // latest first. Memory only.
  final Map<String, _OwnPackets> _ownPackets = {};

  // Watching-only moving-repeater detectors (PathGraphConfig.mobileNewLinks)
  // and, per node, the first sighting of its oldest link (0 = from before
  // first sightings were kept), built on first use. Memory only.
  final _strangerNovelty = NoveltyCounter(sliceMs: 30 * 60 * 1000);
  final _riderNovelty = NoveltyCounter(sliceMs: 20 * 60 * 1000);
  Map<String, int>? _knownSince;
  // reason|hash → when a vetoed check was last told. Memory only.
  final Map<String, int> _vetoToldAt = {};

  /// Told when a watching-only detector starts seeing [hash] move, or
  /// would have but still hears it with its old links ([MovingCheck.tagged]
  /// false) — each at most once a day per repeater and reason.
  void Function(String hash, MovingReason reason, MovingCheck check)?
      onMovingSign;

  /// Loads persisted state into the in-memory working set.
  Future<void> init() async {
    // The identity width is a property of the collected data, not of
    // the code — refuse a database collected at another width rather
    // than silently mangling its keys. (Databases from before the
    // stamp were all width-2.)
    final stamp = await (_db.select(_db.graphMeta)
          ..where((t) => t.key.equals('hash_width')))
        .getSingleOrNull();
    // No stamp + existing rows = a database from before the stamp,
    // which was always collected at width 2.
    final dbWidth = stamp != null
        ? int.tryParse(stamp.value) ?? 2
        : (await (_db.select(_db.graphNodes)..limit(1)).get()).isEmpty
            ? hashWidthBytes
            : 2;
    if (dbWidth != hashWidthBytes) {
      throw StateError(
          'database was collected at hash width $dbWidth, this PathGraph '
          'runs at $hashWidthBytes — re-collect or re-collapse; widths '
          'cannot mix');
    }
    await _db.into(_db.graphMeta).insertOnConflictUpdate(
        GraphMetaCompanion.insert(
            key: 'hash_width', value: '$hashWidthBytes'));

    await _store.load();
    await _evidence.load();
    await _places.load();
    // Heal rows minted before wide hops truncated into buckets.
    _store.normalizeKeys();
    _evidence.normalizeKeys();

    // A database from before sightings faded as they were added holds
    // lifetime counts. Stamped after the rows are saved: cut short, it
    // runs again and changes nothing more.
    final faded = await (_db.select(_db.graphMeta)
          ..where((t) => t.key.equals(_trafficFadedKey)))
        .getSingleOrNull();
    if (faded == null) {
      _store.fadeLifetimeCounts();
      await _store.flush();
      await _db.into(_db.graphMeta).insertOnConflictUpdate(
          GraphMetaCompanion.insert(key: _trafficFadedKey, value: '1'));
    }
    final listened = await (_db.select(_db.graphMeta)
          ..where((t) => t.key.equals(_listenedUntilKey)))
        .getSingleOrNull();
    _listenedUntil = listened == null ? null : int.tryParse(listened.value);
    final clock = await (_db.select(_db.graphMeta)
          ..where((t) => t.key.equals(_listenedMsKey)))
        .getSingleOrNull();
    if (clock == null) {
      _seedListening(_listenedUntil ?? _arrivalMillis);
      await flush();
    } else {
      _store.listening.ms = int.tryParse(clock.value) ?? 0;
    }
    final days = await (_db.select(_db.graphMeta)
          ..where((t) => t.key.equals(_listeningDaysKey)))
        .getSingleOrNull();
    if (days != null) {
      _setListeningDays(_listeningDaysOf(jsonDecode(days.value)));
    }
  }

  static const _listenedMsKey = 'listened_ms';
  static const _listeningDaysKey = 'listening_days';

  List<List<int>> get _listeningDaysJson =>
      [for (final (mark, listened) in _store.listening.days) [mark, listened]];

  static List<(int, int)> _listeningDaysOf(Object? json) => [
        for (final day in (json as List? ?? const []).cast<List>())
          ((day[0] as num).toInt(), (day[1] as num).toInt()),
      ];

  void _setListeningDays(List<(int, int)> days) => _store.listening.days
    ..clear()
    ..addAll(days);

  /// At the update, or from a backup without it: the listening clock starts
  /// at 0, and each repeater as last seen the time from its last sighting
  /// to [listenedUntil], the last moment this graph was fed, before it
  /// (dm-rules.md, tests: "at the update, the time from last seen to the
  /// last listening counts"). App-off stretches before were never
  /// recorded, so they count as listening here; a working repeater comes
  /// back at its first sighting.
  void _seedListening(int listenedUntil) {
    _store.listening
      ..ms = 0
      ..dirty = true;
    for (final MapEntry(key: hash, value: n) in _store.nodes.entries) {
      n.seenListened =
          -math.max(0, listenedUntil - (n.lastHeard ?? listenedUntil));
      _store.markNodeDirty(hash);
    }
  }

  static const _trafficFadedKey = 'traffic_faded';

  // Sightings fade with the time the radio was listened to, not with the
  // clock: a week with the app off, or away on another mesh, says nothing
  // about a link (replay of a field graph: after seven days not listening,
  // 156 of 292 far doorsteps were still routable). [_listenedUntil] is the
  // last moment this graph was being fed, kept in the database so a killed
  // app is a gap too.
  static const _listenedUntilKey = 'listened_until';
  static const _deafGapMillis = 60 * 60 * 1000;
  // Longer, and the clock was wrong, not the radio away: no link's sightings
  // are held that long.
  static const _maxDeafGapMillis = 365 * 24 * 60 * 60 * 1000;
  bool _listening = false;
  int? _listenedUntil;
  bool _listenedDirty = false;

  /// Whether heard packets are reaching this graph now (the radio is
  /// connected and on this graph's mesh). When it starts again after an
  /// hour or more, the sightings held are given back the time in between.
  void setListening(bool listening) {
    if (listening == _listening) return;
    final now = _arrivalMillis;
    final until = _listenedUntil;
    if (listening &&
        until != null &&
        now - until >= _deafGapMillis &&
        now - until <= _maxDeafGapMillis) {
      _store.unfade(now - until, config.trafficHalfLifeHours, now);
    }
    _listening = listening;
    _listenedUntil = now;
    _listenedDirty = true;
    _scheduleFlush();
  }

  Future<void> _flushListened() async {
    final listening = _store.listening;
    if (listening.dirty) {
      listening.dirty = false;
      try {
        await _db.into(_db.graphMeta).insertOnConflictUpdate(
            GraphMetaCompanion.insert(
                key: _listenedMsKey, value: '${listening.ms}'));
        await _db.into(_db.graphMeta).insertOnConflictUpdate(
            GraphMetaCompanion.insert(
                key: _listeningDaysKey,
                value: jsonEncode(_listeningDaysJson)));
      } catch (_) {
        listening.dirty = true;
        rethrow;
      }
    }
    if (_listening) _listenedUntil = _arrivalMillis;
    final until = _listenedUntil;
    if (until == null || !(_listening || _listenedDirty)) return;
    _listenedDirty = false;
    try {
      await _db.into(_db.graphMeta).insertOnConflictUpdate(
          GraphMetaCompanion.insert(key: _listenedUntilKey, value: '$until'));
    } catch (_) {
      _listenedDirty = true;
      rethrow;
    }
  }

  /// Disposed: no save is scheduled again.
  bool _disposed = false;

  Future<void> dispose() async {
    _disposed = true;
    _flushTimer?.cancel();
    await flush();
    await _db.close();
  }

  /// The save running now, if one is.
  Future<void>? _flushing;

  /// Persists dirty state now (also runs on a debounce after writes). One
  /// at a time: a save that started earlier ends first, so this one writes
  /// what is dirty after it, what it failed to write too, and its own
  /// error is the caller's.
  Future<void> flush() async {
    _flushTimer?.cancel();
    _flushTimer = null;
    final before = _flushing;
    late final Future<void> run;
    run = () async {
      if (before != null) {
        // Its error went to its own caller.
        await before.catchError((Object _) {});
      }
      await _store.flush();
      await _evidence.flush();
      await _places.flush();
      await _flushListened();
    }();
    _flushing = run;
    try {
      await run;
    } finally {
      if (identical(_flushing, run)) _flushing = null;
    }
  }

  /// A save on the debounce failed (the disk is full, say): what it held is
  /// kept, and goes with the next one, tried again on the debounce.
  void Function(Object error)? onFlushError;

  void _scheduleFlush() {
    if (_disposed) return;
    _flushTimer ??= Timer(_flushDelay, () {
      _flushTimer = null;
      unawaited(flush().catchError((Object e) {
        onFlushError?.call(e);
        _scheduleFlush();
      }));
    });
  }

  int get _arrivalMillis => _now().millisecondsSinceEpoch;

  /// Hash-native identity: a hop is always its first [hashWidthBytes]
  /// bytes, whatever width the sender used. Hashes are pubkey prefixes,
  /// so a wider hop truncates losslessly into the bucket the rest of
  /// the graph knows — found live: a stride-3 path minted 'A27782'
  /// beside 'A277', the same repeater counted twice.
  String _hopHex(Uint8List path, int stride, int hopIndex) {
    final start = hopIndex * stride;
    final b = StringBuffer();
    for (var i = start; i < start + hashWidthBytes; i++) {
      b.write(path[i].toRadixString(16).padLeft(2, '0').toUpperCase());
    }
    return b.toString();
  }

  /// Identity of the connected radio; scopes egress rows and default
  /// observation stride.
  void setRadioIdentity(String selfPubkey, int stride) {
    if (_selfPubkey != selfPubkey.toLowerCase()) {
      clearHints();
      setPlace(null, const {});
    }
    _selfPubkey = selfPubkey.toLowerCase();
    _selfStride = stride;
    _evidence
      ..self = EvidenceStore.ownRows(_selfPubkey!)
      ..adoptOwnRows(_selfPubkey!);
  }

  // Where the radio is, as an opaque cell key the app computes from the
  // radio's own GPS (about 500 m across) plus the cells around it. Never
  // a coordinate, never stored, never logged: the owner's rule is that
  // no precise location is kept (2026-10-25). Null when the radio has no
  // live fix.
  String? _cell;
  Set<String> _nearCells = const {};

  /// Contacts whose phone picks the way back itself, from what this radio
  /// tells it of its own end with every message (a MeshTrax phone, which
  /// answers with MeshTrax's ACK on its own Pathfinder's route). The way
  /// back their radio holds is not what their answer rides on
  /// ([_wayBackLeftBehind]).
  final Set<String> _picksOwnWayBack = {};

  void setPicksOwnWayBack(String contactPubkey, bool picks) {
    final key = contactPubkey.toLowerCase();
    picks ? _picksOwnWayBack.add(key) : _picksOwnWayBack.remove(key);
  }

  // Per contact: the repeater their radio's way back ends at, from the
  // newest of: the last hop still to go on a passing copy of their routed
  // packet, the last repeater of their flood, the first repeater of a send
  // of mine that reached them ([_wayBackLeftBehind]). Memory only.
  final Map<String, String> _reachedBy = {};

  // Per contact: their routed packet whose passing copy named the end in
  // [_reachedBy] last, and when a routed packet of theirs last reached this
  // radio itself. Memory only.
  final Map<String, String> _passingPacket = {};
  final Map<String, int> _wayBackWorkedAt = {};

  /// Forgets what this radio knew of each contact's way back: it was
  /// learned with the rest ([clearLearnedData], [loadSession]).
  void _clearWayBack() {
    _reachedBy.clear();
    _passingPacket.clear();
    _wayBackWorkedAt.clear();
  }

  void setPlace(String? cell, Set<String> near) {
    final firstFix = cell != null && _cell == null;
    _cell = cell;
    _nearCells = cell == null ? const {} : {cell, ...near};
    if (firstFix) _backfillPlace(cell);
  }

  /// Doorsteps that proved they hear me in the minutes before the area
  /// became known were almost certainly proving it here: a radio on its
  /// first fix after connecting has not gone anywhere. Filed under the
  /// new cell so the first send here does not flood over proofs the
  /// graph already holds (simulator 2026-10-25). Never on a move.
  final Map<String, ({int at, double? uplinkSnr})> _recentSelfProofs = {};
  static const _placeBackfillMinutes = 3;

  void _backfillPlace(String cell) {
    final self = _selfPubkey;
    if (self == null) return;
    final cutoff = _arrivalMillis - _placeBackfillMinutes * 60 * 1000;
    for (final e in _recentSelfProofs.entries) {
      if (e.value.at < cutoff) continue;
      _places.note(self, cell, e.key, _today, uplinkSnr: e.value.uplinkSnr);
    }
    _recentSelfProofs.clear();
    _scheduleFlush();
  }

  /// A flood of mine was delivered to them: their radio holds a way back
  /// from where I am now, and which repeater it ends at is not known until
  /// a path reply or a packet of theirs says ([_wayBackLeftBehind]).
  void reportFloodDelivered(String contactPubkey) {
    _reachedBy.remove(contactPubkey.toLowerCase());
  }

  int? _unansweredLadderAt;
  static const _unansweredAdviceMinutes = 10;

  /// A ladder to [contactPubkey] ended. [echoHeard]: whether any repeater
  /// was heard echoing a flood of it; null when no flood of it could have
  /// been observed (nothing to conclude).
  void reportLadderEnded(String contactPubkey,
      {required bool delivered, required bool? echoHeard}) {
    if (!delivered && echoHeard == false) _unansweredLadderAt = _arrivalMillis;
  }

  /// Whether a route may start now at a repeater in no doubt: the one in
  /// use is neither in doubt nor silent ([startState]). Without one, a DM
  /// asks with a Discover first (dm-rules.md, section 2, "A Discover
  /// before a try").
  bool hasSoundStart() {
    final start = startState();
    return start.inUse != null && !start.inDoubt;
  }

  /// Whether one Discover would settle a doubt about my side of the air,
  /// and which. Null when there is none.
  DiscoverReason? selfAdvice() {
    final self = _evidence.self;
    if (self == null) return null;
    final now = _arrivalMillis;
    final start = startState();
    if (start.inUse == null) return DiscoverReason.noProvenStart;
    if (start.inDoubt) return DiscoverReason.doorstepSilent;
    final unanswered = _unansweredLadderAt;
    if (unanswered != null &&
        now - unanswered <= _unansweredAdviceMinutes * 60 * 1000) {
      return DiscoverReason.ladderUnanswered;
    }
    return null;
  }

  String? get currentCell => _cell;
  Set<String> get nearCells => _nearCells;

  /// Whether any area remembers which repeaters heard this radio: what a
  /// checkpoint would carry with [saveSession] includePlaces.
  bool get hasPlaces => _places.rows.isNotEmpty;

  /// Which repeaters heard me around here, for display: hash → row.
  Map<String, PlaceRow> placesHere() {
    final self = _selfPubkey;
    if (self == null || _cell == null) return const {};
    final out = <String, PlaceRow>{};
    for (final e in _places.rows.entries) {
      if (e.key.$1 != self || !_nearCells.contains(e.key.$2)) continue;
      final have = out[e.key.$3];
      if (have == null || e.value.lastSeenDay > have.lastSeenDay) {
        out[e.key.$3] = e.value;
      }
    }
    return out;
  }

  int get _today => _arrivalMillis ~/ Duration.millisecondsPerDay;

  /// A repeater proved it hears me, and the radio knows where it is:
  /// remember that for this area. Only a Discover answer or a trace
  /// brings a level; a proof without one leaves the level alone.
  void _notePlace(String repeater, {double? uplinkSnr}) {
    final upper = repeater.toUpperCase();
    _unansweredLadderAt = null;
    final self = _selfPubkey, cell = _cell;
    if (self == null) return;
    if (cell == null) {
      _recentSelfProofs[upper] = (at: _arrivalMillis, uplinkSnr: uplinkSnr);
      return;
    }
    _places.note(self, cell, upper, _today, uplinkSnr: uplinkSnr);
  }

  /// Forgets which repeaters heard each contact's last packets: another
  /// radio, another mesh, or the graph was cleared.
  void clearHints() => _ownPackets.clear();

  String? get selfPubkey => _selfPubkey;
  int get selfStride => _selfStride;

  /// Any received path (already parsed by the caller — the module never
  /// touches wire frames). Rejects strides narrower than the bucket
  /// width (counted, not silent). Wider hops truncate losslessly into
  /// buckets.
  /// [messageId] enables union-per-message dedup across flood variants.
  /// [lastHopHeard]: true for paths physically received over RF (their
  /// final hop is a repeater *I heard* → feeds the last-hop prior);
  /// false for payload-embedded paths (path-return contents, firmware
  /// out_paths) whose final hop proves nothing about my RX.
  void observePath(
    Uint8List pathBytes,
    int stride,
    ObservationOrigin origin, {
    double? rxSnr,
    String? messageId,
    bool lastHopHeard = true,
  }) {
    final arrival = _arrivalMillis;

    var contact = switch (origin) {
      PubkeyConfirmedOrigin(:final contactPubkey) => contactPubkey.toLowerCase(),
      UniqueNameOrigin(:final contactPubkey) => contactPubkey.toLowerCase(),
      AnonymousOrigin() => null,
    };
    // A packet under my own key is an echo of my own flood: its first
    // hop heard me, nothing else. It must not be filed as a contact
    // sighting of myself, which would call a zero-hop copy "direct". Each
    // flood copy of one packet proves its first hop once; the path itself
    // is still a heard corridor, filed anonymously below.
    if (contact != null && contact == _selfPubkey) {
      final firstHop = pathBytes.isEmpty || stride < hashWidthBytes
          ? ''
          : _hopHex(pathBytes, stride, 0);
      if (messageId == null || _ownEchoSeen.add('$messageId|$firstHop')) {
        if (_ownEchoSeen.length > 256) _ownEchoSeen.remove(_ownEchoSeen.first);
        observeOwnEcho(pathBytes, stride);
      }
      contact = null;
    }

    // A packet over a repeater: this radio was listening.
    if (pathBytes.isNotEmpty) _store.listening.packet(arrival);

    // Empty path + known sender = direct reception (zero-hop evidence).
    if (pathBytes.isEmpty) {
      if (contact != null) {
        _evidence.recordDirect(contact, arrival);
        _observationsApplied++;
        _scheduleFlush();
      }
      return;
    }

    if (stride < hashWidthBytes) {
      _droppedNarrow++;
      return;
    }
    if (pathBytes.length % stride != 0) return;

    final hopCount = pathBytes.length ~/ stride;
    final hops = [
      for (var i = 0; i < hopCount; i++) _hopHex(pathBytes, stride, i),
    ];
    // A packet that is mine or decoded as a contact's vouches for its path;
    // anything else heard on the air may carry junk codes.
    final vouched =
        origin is! AnonymousOrigin || config.newCodeConfirmMinutes <= 0;
    bool known(String hash) => vouched || _store.nodes.containsKey(hash);
    for (var i = 0; i < hopCount - 1; i++) {
      _fileLink(hops[i], hops[i + 1], arrival, messageId, vouched: vouched);
    }
    if (hopCount == 1 && known(hops[0])) {
      _store.heard(hops[0], NodeSource.observed, arrival);
    }

    // Contact ingress: path[0] of traffic they originated.
    // [contact] is the normalised key, and null for anonymous traffic and
    // for my own echoes (edges only).
    if (contact != null) {
      _creditContactDoorstep(contact, hops,
          confirmed: origin is PubkeyConfirmedOrigin,
          arrival: arrival,
          messageId: messageId);
    }

    // Self egress: final hop is the last-hop prior; penultimate feeds
    // the hub-signature demotion. RF-received paths only, and only codes
    // the graph knows: a junk last hop heard loud is still junk.
    final self = _evidence.self;
    if (self != null && lastHopHeard && known(hops.last)) {
      _heardMine(hops.last, arrival, downlinkSnr: rxSnr);
      if (hopCount >= 2 && known(hops[hopCount - 2])) {
        _evidence.recordPenultimate(self, hops[hopCount - 2]);
      }
    }

    _observationsApplied++;
    _scheduleFlush();
  }

  /// Files the link [from]→[to] at once when it is vouched for or both
  /// codes are known. A link to a code the graph never had waits until it
  /// is heard again [PathGraphConfig.newCodeConfirmMinutes] later — junk
  /// codes never come back, and copies of one packet arrive within
  /// seconds — and is then filed with both sightings.
  void _fileLink(String from, String to, int at, String? messageId,
      {required bool vouched}) {
    if (vouched ||
        (_store.nodes.containsKey(from) && _store.nodes.containsKey(to))) {
      _store.observeEdge(from, to, at, messageId: messageId);
      return;
    }
    final key = (from, to);
    final first = _heldLinks[key];
    final waitMs =
        (config.newCodeConfirmMinutes * Duration.millisecondsPerMinute).round();
    if (first != null && at - first >= waitMs) {
      _heldLinks.remove(key);
      _store.observeEdge(from, to, at,
          messageId: messageId, heardBefore: first);
      return;
    }
    _linksHeld++;
    if (first == null) {
      _heldLinks[key] = at;
      if (_heldLinks.length > _heldLinksCap) {
        _heldLinks.remove(_heldLinks.keys.first);
      }
    }
  }

  /// A channel message the app decrypted: [senderName] is the "name: "
  /// prefix of the text, [pathBytes] the path the packet arrived on. A
  /// name that matches exactly one known contact is a packet of theirs, as
  /// a DM from them is: its first hop heard them, and it is their latest
  /// packet (owner, 2026-11-29: "A name match is pretty darn good
  /// information. We are updating a directed graph not transferring money
  /// from a bank"; field, same day: a contact came in on a channel through
  /// a new repeater and three DM tries went to the old one). The freshest
  /// sighting decides where a route ends, as the newest sequence number
  /// does in DSDV (Perkins and Bhagwat, 1994). Anything else is dropped,
  /// and so is a message that came with no repeater: only a proven key may
  /// say they are in range of this radio. [messageId] is the same for
  /// every copy of one packet. Two things a key proves and a name does not
  /// are left out ([observeContactSender]'s byName): a copy that came over
  /// a repeater does not end their being in direct range, and a doorstep
  /// seen passing the packet on is not overruled by that alone (review,
  /// 2026-11-29: one message under their name moved a route with twenty
  /// deliveries behind it). Returns whether it was filed.
  bool observeChannelSender(
      String senderName, Uint8List pathBytes, int stride,
      {String? messageId}) {
    final pk = _evidence.contactByUniqueName(senderName);
    if (pk == null || pathBytes.isEmpty) return false;
    return observeContactSender(pk, pathBytes, stride,
        confirmed: true, messageId: messageId, byName: true);
  }

  /// A packet from [contactPubkey] heard on [pathBytes]: a DM or room
  /// post the radio decrypted ([confirmed] — the MAC proved the key) or a
  /// channel message matched by name. Attribution only — the same packet
  /// already reached [observePath] anonymously through the raw feed, so
  /// edges and my own last-hop prior are not counted again here. An
  /// empty path means they reached me with no repeater in between, which
  /// only a proven key may claim. Returns whether anything was filed.
  /// [messageId] is the same for every copy of one packet: the copies are
  /// one sighting, heard by each copy's first hop.
  /// [addressed]: a routed packet, which its sender addressed to its first
  /// repeater and no other forwards (Mesh.cpp:89). That repeater heard
  /// them; their other doorsteps were not asked, so none is pushed down
  /// and none has missed a packet (audit, 2026-11-28: two routed packets
  /// overruled a record doorstep). A unicast packet is evidence for the
  /// link it was sent on only, which is why link estimators probe by
  /// broadcast (De Couto et al., ETX, 2003).
  /// [byName]: theirs by a name on a channel message, not by their key
  /// ([observeChannelSender]).
  bool observeContactSender(
      String contactPubkey, Uint8List pathBytes, int stride,
      {required bool confirmed,
      String? messageId,
      bool addressed = false,
      bool byName = false}) {
    contactPubkey = contactPubkey.toLowerCase();
    if (contactPubkey == _selfPubkey) {
      observeOwnEcho(pathBytes, stride);
      return true;
    }
    final arrival = _arrivalMillis;
    if (pathBytes.isEmpty) {
      // A name match proves nothing about who was in range: DIRECT would
      // route every send without a repeater for half an hour.
      if (!confirmed) return false;
      _evidence.recordDirect(contactPubkey, arrival);
      _observationsApplied++;
      _scheduleFlush();
      return true;
    }
    if (stride < hashWidthBytes) {
      _droppedNarrow++;
      return false;
    }
    if (pathBytes.length % stride != 0) return false;
    final hops = [
      for (var i = 0; i < pathBytes.length ~/ stride; i++)
        _hopHex(pathBytes, stride, i)
    ];
    _creditContactDoorstep(contactPubkey, hops,
        confirmed: confirmed,
        arrival: arrival,
        messageId: messageId,
        addressed: addressed,
        byName: byName);
    _observationsApplied++;
    _scheduleFlush();
    return true;
  }

  /// [contactPubkey]'s phone said these are the repeaters it hears best,
  /// the best first ([hashes]; each also told to [observeContactHears]):
  /// their newest list, which replaces the one before. It leads the ends a
  /// route to them is tried to ([_ends]) until they send a newer one: no
  /// clock ends its lead, and it is kept with their rows (dm-rules.md,
  /// "Where a route may end"; owner, 2026-12-01: "knowing what repeaters the
  /// other hears best is very important"). A repeater it names that has no
  /// row of theirs yet gets one, whichever is told first.
  void observeContactBest(String contactPubkey, List<String> hashes) {
    contactPubkey = contactPubkey.toLowerCase();
    final codes = [
      for (final h in hashes)
        if (h.length == hashWidthBytes * 2) h.toUpperCase()
    ];
    if (codes.isEmpty || contactPubkey == _selfPubkey) return;
    for (final code in codes) {
      _store.nodeFor(code, NodeSource.observed);
    }
    _evidence.setTheirList(contactPubkey, codes, _arrivalMillis);
    _scheduleFlush();
  }

  /// [contactPubkey]'s own phone says it hears the repeater [hash] where
  /// it is now, at [snr] dB when it gave a level (owner, 2026-11-27: "We
  /// know what we can hear and we know what can hear us. Pathfinder can
  /// fill in the middle"). A packet that leaves that repeater reaches them,
  /// which is what a route to them ends on: the same proof a delivery
  /// through it gives, measured at their end. Their newest word on it
  /// replaces the one before. Their phone names the repeaters it hears in
  /// its list ([observeContactBest], told after this for each of them): a
  /// word on one their newest list does not name is a newer list, of that
  /// one. A code of another width than the graph's is dropped and counted,
  /// like any other.
  void observeContactHears(String contactPubkey, String hash, {double? snr}) {
    contactPubkey = contactPubkey.toLowerCase();
    if (contactPubkey == _selfPubkey) return;
    final code = hash.toUpperCase();
    if (code.length != hashWidthBytes * 2) {
      _droppedNarrow++;
      return;
    }
    final arrival = _arrivalMillis;
    _store.nodeFor(code, NodeSource.observed);
    _evidence.recordTheyHear(contactPubkey, code, arrival, snr);
    if (!_evidence.theirList(contactPubkey).contains(code)) {
      _evidence.setTheirList(contactPubkey, [code], arrival);
    }
    _observationsApplied++;
    _scheduleFlush();
  }

  /// A packet surely [contactPubkey]'s came to me by [pathBytes] (in the
  /// order it travelled), heard at [snr] dB: how far away they are while it
  /// is fresh ([liveRouteHops]), and the repeater of mine their way back
  /// ends at. It never says where a route of mine starts (owner,
  /// 2026-12-12). Of the copies of one packet, which come within seconds,
  /// the one heard best is kept: the first to arrive came the shortest
  /// way, often over the weakest link (field, 2026-11-30).
  ///
  /// [routed]: a routed packet of theirs, on the route their phone picked:
  /// how far away they are, and nothing of the way back their radio stores
  /// (dm-rules.md, "Their way back": a routed ACK of theirs says nothing of
  /// it).
  void observeTheirWay(String contactPubkey, Uint8List pathBytes, int stride,
      {required double snr, bool routed = false}) {
    contactPubkey = contactPubkey.toLowerCase();
    if (contactPubkey == _selfPubkey || pathBytes.isEmpty) return;
    if (stride < hashWidthBytes || pathBytes.length % stride != 0) return;
    final hops = [
      for (var i = pathBytes.length ~/ stride - 1; i >= 0; i--)
        _hopHex(pathBytes, stride, i)
    ];
    if (hops.length > config.maxHops) return;
    final arrival = _arrivalMillis;
    final have = _liveRoutes[contactPubkey];
    if (have != null &&
        have.snr != null &&
        arrival - have.at <= _copiesWithinMs &&
        have.snr! >= snr) {
      return;
    }
    _liveRoutes[contactPubkey] = (hops: hops, at: arrival, snr: snr);
    if (!routed) _reachedBy[contactPubkey] = hops.first;
  }

  static const _copiesWithinMs = 3000;

  /// Another copy of the keyed packet from [contactPubkey] that
  /// [observeContactSender] filed last, heard on [pathBytes]: its first hop
  /// heard them too. One already theirs shows once for the packet, so their
  /// end in use is in no doubt for a packet it heard on any copy
  /// ([_packetShown]). [message]: a copy of a DM or room post of theirs,
  /// with its bytes, so surely theirs: its first repeater shows though it
  /// was not theirs before (owner, 2026-12-16; dm-rules.md, "Where a route
  /// may end"). The raw feed already filed the corridor.
  void observeInboundCopy(
      String contactPubkey, Uint8List pathBytes, int stride,
      {bool message = false}) {
    contactPubkey = contactPubkey.toLowerCase();
    if (contactPubkey == _selfPubkey || pathBytes.isEmpty) return;
    if (stride < hashWidthBytes || pathBytes.length % stride != 0) return;
    final hash = _hopHex(pathBytes, stride, 0);
    final own = _ownPackets.putIfAbsent(contactPubkey, _OwnPackets.new);
    final heard = own.heard(hash, copy: true);
    if (!heard.shows) return;
    final arrival = _arrivalMillis;
    if (message && _evidence.entries[(contactPubkey, hash)] == null) {
      _evidence.recordIngress(contactPubkey, hash,
          pubkeyConfirmed: true, arrival: arrival);
    }
    _packetShown(contactPubkey, own, hash, arrival, latest: heard.latest);
    _scheduleFlush();
  }

  /// An echo of my own flood, heard back with the path it travelled.
  /// Only the FIRST hop proves anything about me: it heard me directly,
  /// in the sending direction, so it is a confirmed doorstep. The hops
  /// after it forwarded each other — I may hear them, they did not
  /// necessarily hear me — and the raw feed files the corridor and the
  /// heard-last guess for the same packet, so nothing else is counted
  /// here. No level is recorded: a repeater does not report how loud it
  /// heard me. It stays out of every record: a flood goes to every
  /// repeater, so one that did not echo it has not shown that it missed it.
  ///
  /// My own packet vouches for its path: every repeater on it is seen, as
  /// a pass-on or a Discover answer sees its repeater. The raw feed counts
  /// a last hop as heard only once its code is known ([observePath], a
  /// code never had may be junk), so a repeater known only from echoes of
  /// mine was never heard, however loud (simulator, 2026-12-17: AA77,
  /// heard at +12 dB on Bob's echoes and on others' floods, was never in
  /// the list his phone sent).
  void observeOwnEcho(Uint8List pathBytes, int stride) {
    if (_selfPubkey == null || pathBytes.isEmpty) return;
    if (stride < hashWidthBytes) {
      _droppedNarrow++;
      return;
    }
    if (pathBytes.length % stride != 0) return;
    observeWayGiven(pathBytes, stride);
    final first = _hopHex(pathBytes, stride, 0);
    final at = _arrivalMillis;
    _mine(at, (self) => _evidence.recordProvenEgress(self, first, at),
        proved: [first]);
    _notePlace(first);
    _observationsApplied++;
    _scheduleFlush();
  }

  /// The first hop of [pathBytes] was heard passing on a routed packet of
  /// mine sent on that route, a DM try or an ACK: it heard me, and carried
  /// that packet ([counts], its record). Unlike a flood's echo it says
  /// nothing about my other outgoing repeaters (only this one was asked),
  /// so none is pushed down for it. Each packet counts once: its two
  /// copies, its pass-on and its delivery are one.
  ///
  /// [counts] false: it proves without entering the record (not listened
  /// for, or a photo packet). [wasNotHeard]: the packet was counted as not
  /// heard passed on ([reportNotPassedOn], or a silent try told failed),
  /// and this pass-on, heard late, turns that into carried (dm-rules.md,
  /// "Its record").
  void observePassedOn(Uint8List pathBytes, int stride,
      {bool counts = true, bool wasNotHeard = false}) {
    if (_selfPubkey == null || pathBytes.isEmpty) return;
    if (stride < hashWidthBytes) {
      _droppedNarrow++;
      return;
    }
    if (pathBytes.length % stride != 0) return;
    final first = _hopHex(pathBytes, stride, 0);
    final at = _arrivalMillis;
    // Heard passing it on, it was heard sending (dm-rules.md, "Heard").
    _seen([first], at);
    _mine(at, (self) {
      _evidence.recordProvenEgress(self, first, at);
      // Heard passing it on, it was heard.
      _evidence.entries[(self, first)]?.lastHeardAt = at;
      if (!counts) return;
      if (wasNotHeard) _evidence.takeBack(self, first, failedTry: false);
      _evidence.count(self, first, 1);
    }, proved: [first]);
    _notePlace(first);
    _observationsApplied++;
    _scheduleFlush();
  }

  /// A routed ACK of mine was listened for and neither copy was heard
  /// passed on: not heard in its first repeater's record, and no failed
  /// try, so no doubt. Its copy heard late is told with [observePassedOn]'s
  /// wasNotHeard; their next DM saying it arrived, with [takeBackSilence]'s
  /// failedTry false.
  void reportNotPassedOn(Uint8List pathBytes, int stride) {
    if (stride < hashWidthBytes || pathBytes.length < stride) return;
    final first = _hopHex(pathBytes, stride, 0);
    _mine(_arrivalMillis, (self) => _evidence.count(self, first, 0));
    _scheduleFlush();
  }

  /// A try of mine on [pathBytes] did not arrive: [contactPubkey]'s next
  /// version-1 DM leaves it out (dm-rules.md, section 2, "A try with no
  /// ACK"). It is held against each link of the route nobody was heard
  /// carrying it over ([hopsHeard] of its hops were, as its timeout was
  /// told; none for a silent try), each its share ([_failureShare]); never
  /// against its first repeater, nor against their end: only news from
  /// them moves an end. Its late ACK takes this back
  /// ([reportArrivedAfterAll]'s notArrived).
  void reportNotArrived(Uint8List pathBytes,
      {required String contactPubkey, int? stride, int? hopsHeard}) {
    stride ??= _selfStride;
    if (pathBytes.isEmpty ||
        stride < hashWidthBytes ||
        pathBytes.length % stride != 0) {
      return;
    }
    final arrival = _arrivalMillis;
    final hopCount = pathBytes.length ~/ stride;
    final share = _failureShare(hopCount, hopsHeard);
    for (var i = 0; i < hopCount - 1; i++) {
      if (_heardCarried(i, hopsHeard)) continue;
      final from = _hopHex(pathBytes, stride, i);
      final to = _hopHex(pathBytes, stride, i + 1);
      _routeLink(from, to, arrival)
          .addFailure(arrival, config.failureHalfLifeHours, share: share);
      _store.nodeFor(from, NodeSource.observed);
      _store.nodeFor(to, NodeSource.observed);
    }
    _scheduleFlush();
  }

  /// A routed DM or room post of [contactPubkey]'s heard on its way to this
  /// radio, with [hopsToGo] still ahead of it: their way back ends at the
  /// last of them (dm-rules.md, "Their way back"). It never names the
  /// repeater that sent this copy, and does not say this radio hears that
  /// end, so nothing else is filed. [packetId] is the same for every copy
  /// of one packet.
  void observeTheirPassingCopy(
      String contactPubkey, Uint8List hopsToGo, int stride,
      {required String packetId}) {
    contactPubkey = contactPubkey.toLowerCase();
    if (contactPubkey == _selfPubkey || hopsToGo.isEmpty) return;
    if (stride < hashWidthBytes || hopsToGo.length % stride != 0) return;
    _reachedBy[contactPubkey] =
        _hopHex(hopsToGo, stride, hopsToGo.length ~/ stride - 1);
    _passingPacket[contactPubkey] = packetId;
  }

  /// A routed DM or room post of [contactPubkey]'s, [packetId], reached
  /// this radio itself, the copy from its last repeater: their way back
  /// works ([PathGraphConfig.wayBackWorksMinutes]). Its end holds only
  /// until their next routed packet, so one whose end this radio did not
  /// see (it heard no copy with hops still to go) leaves nothing known of
  /// their way back (dm-rules.md, "Their way back").
  void observeTheirRoutedArrival(String contactPubkey,
      {required String packetId}) {
    contactPubkey = contactPubkey.toLowerCase();
    if (_passingPacket[contactPubkey] != packetId) {
      _reachedBy.remove(contactPubkey);
    }
    _wayBackWorkedAt[contactPubkey] = _arrivalMillis;
  }

  /// A repeater's own zero-hop transmission reached this radio (an
  /// overheard discover reply, for one). That is the heard-last fact a
  /// received path gives — I hear it, measured — and nothing about
  /// whether it hears me.
  void observeRepeaterHeard(String hash, {double? rxSnr}) {
    if (_selfPubkey == null) return;
    final arrival = _arrivalMillis;
    _seen([hash.toUpperCase()], arrival);
    _heardMine(hash.toUpperCase(), arrival, downlinkSnr: rxSnr);
    _observationsApplied++;
    _scheduleFlush();
  }

  /// [hash]'s own advert came in with a good signature, passed on or not,
  /// whether or not the radio files it (it files none no newer than the
  /// last it holds of that key): the repeater is seen (dm-rules.md,
  /// "Offline repeaters"). Nothing else is learned: an advert passed on
  /// says nothing of whether this radio hears its sender.
  void observeAdvertSeen(String hash) {
    _seen([hash.toUpperCase()], _arrivalMillis);
    _scheduleFlush();
  }

  /// A packet heard over a repeater gave [pathBytes] as a way, or a part of
  /// one: the two ends their ACK gives of a long flood of mine. Every
  /// repeater on it is seen (dm-rules.md, "Offline repeaters": "or gives a
  /// path that does (a path reply, the way an ACK gives ...)"). Nothing
  /// else is learned.
  void observeWayGiven(Uint8List pathBytes, int stride) {
    if (pathBytes.isEmpty) return;
    if (stride < hashWidthBytes) {
      _droppedNarrow++;
      return;
    }
    if (pathBytes.length % stride != 0) return;
    _seen([
      for (var i = 0; i < pathBytes.length ~/ stride; i++)
        _hopHex(pathBytes, stride, i)
    ], _arrivalMillis);
    _scheduleFlush();
  }

  /// A packet heard over a repeater at [arrival] named [hops], gave them as
  /// a way, or was sent by them: this radio was listening, and saw each
  /// of them (dm-rules.md, "Offline repeaters").
  void _seen(Iterable<String> hops, int arrival) {
    _store.listening.packet(arrival);
    for (final hash in hops) {
      _store.heard(hash, NodeSource.observed, arrival);
    }
  }

  /// This radio heard [hash]. A silent one in use handed the start on when
  /// it went silent ([_mine]): hearing it again gives no start back.
  void _heardMine(String hash, int arrival, {double? downlinkSnr}) => _mine(
      arrival,
      (self) => _evidence.recordLastHop(self, hash, arrival,
          downlinkSnr: downlinkSnr));

  /// One sighting of a contact on [hops] (travel order): the first hop
  /// heard them, and shows it is theirs ([_packetShown]). Copies of one
  /// packet ([messageId]) are one sighting: each copy's first hop shows
  /// once (dm-rules.md, "Where a route may end"; review, 2026-11-29: two
  /// packets sent seconds apart come as copies in any order).
  void _creditContactDoorstep(String pk, List<String> hops,
      {required bool confirmed,
      required int arrival,
      String? messageId,
      bool addressed = false,
      bool byName = false}) {
    final hash = hops.first;
    final own = _ownPackets.putIfAbsent(pk, _OwnPackets.new);
    final heard = own.heard(hash, id: messageId);
    if (heard.packet) {
      final end = _evidence.inUseOf(pk);
      own.found = (
        end: end,
        missed: _evidence.entries[(pk, end)]?.failedSinceProof ?? 0,
        routed: addressed,
      );
    }
    _evidence.recordIngress(pk, hash,
        pubkeyConfirmed: confirmed, arrival: arrival);
    // A name's copy over a repeater does not end their being in range:
    // the copy heard with no repeater was not counted either.
    if (confirmed && !byName) _evidence.recordRelayedSighting(pk, arrival);
    if (heard.shows) _packetShown(pk, own, hash, arrival, latest: heard.latest);
  }

  /// Of [rows], a contact's repeaters, the ones that may end a route, in
  /// the order they are tried (dm-rules.md, "Where a route may end"):
  /// first their newest list, the repeaters their phone said it hears best,
  /// in the order it gave ([observeContactBest]); then the ones shown to be
  /// theirs, by the rule this radio uses for its start: their end in use,
  /// the ones that showed after it last did, best share first, and last the
  /// ones that showed before ([_endOrder]). No other row ends a route: one
  /// a newer list left out that never showed, or one from before the
  /// update that never showed, proved only by an older list or by a
  /// delivery that did not show which copy they opened. None of them ends
  /// a route while it is [offline], their newest list's included
  /// (dm-rules.md, "Offline repeaters"), nor one their newest list gives
  /// -18 dB or less, which rates it 0 ([PathFinder.confidence]).
  ///
  /// A repeater that heard them may end a route though nothing says they
  /// hear it: their weak signal reached it, so its strong one reaches them
  /// (owner, 2026-12-12: "A repeater that can hear them has about a 99.9%
  /// chance of going the other way."). The other way round it does not
  /// hold: a repeater this radio hears may not hear this radio, and only
  /// one that proved it does starts a route ([_starts]).
  ///
  /// An end in doubt ([_endRule]) goes after every end that is not, their
  /// newest list's included: the next end in that order takes over. With
  /// every end in doubt, the order stands.
  List<Candidate> _ends(
      String contactPubkey, List<Candidate> rows, Set<String> offline) {
    final byHash = {for (final c in rows) c.repeaterHash: c};
    final finder = PathFinder(estimator.config, estimator);
    final ends = [
      for (final hash in {
        ..._evidence.theirList(contactPubkey),
        ..._endOrder(contactPubkey),
      })
        if (byHash[hash] case final c?
            when !offline.contains(hash) && finder.confidence(c) > 0)
          c,
    ];
    bool inDoubt(Candidate c) => c.failedSinceProof >= config.endDoubtPackets;
    return [...ends.where((c) => !inDoubt(c)), ...ends.where(inDoubt)];
  }

  /// The rule [rows], a contact's, follow for their end in use: the start's,
  /// applied to their side (dm-rules.md, "Where a route may end"). Each
  /// end's share is (its showings + 1) / (all their showings + 2), and an
  /// end is in doubt after [PathGraphConfig.endDoubtPackets] packets of
  /// theirs heard first by other repeaters, or tries of mine to it that got
  /// no ACK past their first repeater ([_endTryFailed]).
  InUse _endRule(Map<String, IngressEntry> rows) {
    final all = rows.values.fold(0, (n, e) => n + e.showings);
    return InUse(
        at: (e) => e.shownAt,
        share: (e) => e.endShare(all),
        inDoubt: (e) => e.failedSinceProof >= config.endDoubtPackets);
  }

  /// [contactPubkey]'s repeaters shown to be theirs, in the order tried:
  /// the end in use, those that showed after it last did, best share
  /// first, then those that showed before, best share first (owner,
  /// 2026-12-16).
  List<String> _endOrder(String contactPubkey) {
    final rows = _evidence.rowsOf(contactPubkey);
    return _endRule(rows)
        .order(_evidence.inUseOf(contactPubkey), rows, before: true);
  }

  /// [hash] heard a copy of a packet of [pk]'s first, and showed it is
  /// theirs. The copies of their latest packet are one moment, as the
  /// echoes of one flood of mine are for the start: the end in use that
  /// packet found missed it unless it heard one of its copies (a routed
  /// packet misses nobody: only the repeater it was sent to could pass it
  /// on; audit, 2026-11-28), and the best share among those that heard it
  /// first takes over only when better (dm-rules.md, "Where a route may
  /// end"). Each copy settles that moment again from where the packet found
  /// it, so the end in use's own copy, coming second, takes back a hand-over
  /// the first copy made. A late copy of an older packet is a moment of its
  /// own.
  void _packetShown(String pk, _OwnPackets own, String hash, int arrival,
      {required bool latest}) {
    _evidence.recordShowing(pk, hash, arrival);
    final found = own.found;
    if (!latest || found == null) {
      _endMoment(pk, [hash], _evidence.inUseOf(pk));
      return;
    }
    if (found.end case final end?) {
      _evidence.setMissed(pk, end,
          own.latest.contains(end) ? 0 : found.missed + (found.routed ? 0 : 1));
    }
    _endMoment(pk, [...own.latest], found.end);
  }

  /// [hash] showed it is [pk]'s by a send of mine that showed which copy
  /// they opened: a moment of its own, which closes their latest packet's.
  void _endShown(String pk, String hash, int arrival) {
    _evidence.recordShowing(pk, hash, arrival);
    _ownPackets[pk]?.found = null;
    _endMoment(pk, [hash], _evidence.inUseOf(pk));
  }

  /// [pk]'s end in use once [moment], repeaters that showed they are theirs
  /// at one moment in the order heard, did: the best share among them takes
  /// over from [from] only when better, and an end in use in doubt hands it
  /// on ([_endRule]).
  void _endMoment(String pk, List<String> moment, String? from) {
    final rows = _evidence.rowsOf(pk);
    final rule = _endRule(rows);
    _setInUse(pk, rule.settle(rule.take(from, rows, moment), rows));
  }

  /// [route], from [start], ends at one of the repeaters on
  /// [contactPubkey]'s newest list. A way from the same start to that same
  /// end whose repeater before it is another of them goes instead, when it
  /// is rated at least
  /// [PathGraphConfig.twoChancesShare] as likely to arrive, both chances
  /// counted: their phone opens a MeshTrax packet from any repeater on its
  /// route it hears, so it may hear it at the other one, or else at the end
  /// (owner, 2026-12-01: "an extra bonus is if
  /// pathfinder can find a path that hits more than one at a time (only if
  /// possible) because of our sniffer").
  RouteFound _twoChances(
    String contactPubkey,
    PathFinder finder,
    RouteFound route,
    List<Candidate> start,
    List<Candidate> rows,
    Map<String, List<Step>> adjacency,
    int now,
  ) {
    final best = _evidence.theirList(contactPubkey);
    if (best.length < 2) return route;
    final hops = route.hops;
    final end = hops.last;
    if (!best.contains(end)) return route;
    if (hops.length >= 2 && best.contains(hops[hops.length - 2])) return route;
    final endRow = rows.where((c) => c.repeaterHash == end).firstOrNull;
    if (endRow == null) return route;
    for (final other in best) {
      if (other == end ||
          !(adjacency[other]?.any((step) => step.$1 == end) ?? false)) {
        continue;
      }
      final otherRow = rows.where((c) => c.repeaterHash == other).firstOrNull;
      if (otherRow == null) continue;
      final toOther = finder.search(
        egress: start,
        ingress: [otherRow],
        edges: _store.edges,
        nowMillis: now,
        adjacency: adjacency,
      );
      // Never longer than the route it would replace: on busy air each
      // repeater more is another chance to lose it, and their phone already
      // opens the copy of a repeater it hears on the way (simulator,
      // 2026-12-17: detours of 4 and 5 rated 90% and 98% arrived on the
      // first try 68% and 70% of the time, A277,AA77 78%, and 1-2 s later).
      if (toOther == null ||
          toOther.hops.contains(end) ||
          toOther.hops.length + 1 > hops.length) {
        continue;
      }
      final both = finder.score(
        [...toOther.hops, end],
        egress: start,
        ingress: [endRow],
        edges: _store.edges,
        nowMillis: now,
      );
      // Heard at the other one, or else carried on and heard at the end.
      final twice = toOther.estDelivery +
          (1 - finder.confidence(otherRow)) * both.estDelivery;
      if (twice >= route.estDelivery * config.twoChancesShare) {
        return RouteFound(both.hops, twice.clamp(0.0, 1.0),
            both.hopProbabilities,
            egressProven: both.egressProven,
            ingressProven: both.ingressProven);
      }
    }
    return route;
  }

  /// The answers to one Discover call. Each proves its repeater hears this
  /// radio, and its level is one packet of its record; every other record
  /// is left alone (dm-rules.md, "Its record"). The answers are one moment:
  /// the best share among them may take the start ([_mine]). An answer that
  /// reached this radio was heard too: the repeater's own zero-hop
  /// transmission, as an answer to another's request is
  /// ([observeRepeaterHeard]). Its level is the answer's [rxSnr], filed
  /// with the proof. A Discover takes nothing from a repeater that did not
  /// answer.
  void observeDiscoverResults(List<DiscoverResponse> responses) {
    final at = _arrivalMillis;
    _seen([for (final r in responses) r.repeaterHash.toUpperCase()], at);
    _mine(at, (self) {
      _evidence.applyDiscover(
        self,
        [
          for (final r in responses)
            (hash: r.repeaterHash, snr: r.uplinkSnr, rxSnr: r.rxSnr)
        ],
        at,
      );
      for (final r in responses) {
        _evidence.recordLastHop(self, r.repeaterHash, at);
      }
    }, proved: [for (final r in responses) r.repeaterHash.toUpperCase()]);
    for (final r in responses) {
      _notePlace(r.repeaterHash, uplinkSnr: r.uplinkSnr);
    }
    _scheduleFlush();
  }

  /// Delivery outcome for a path we sent on. Success proves every
  /// forward hop (s+1, n+1): the first hop heard us (proven egress) and,
  /// with [contactPubkey], the last hop reached them (proven ingress).
  /// Failure is the small forward penalty (n+1 only — the break can't be
  /// localized). The ACK's own route is never inferred. An empty path
  /// delivered to [contactPubkey] proves the zero-hop link.
  ///
  /// [tally] false is for a route the firmware learned (a contact's
  /// out_path after a flood): it is the first flood copy to arrive, a
  /// race won on hop count, not reliability. It still proves both
  /// doorsteps, but the corridor links are only marked as seen in the
  /// forward direction — no success tally, and the return direction is
  /// not inferred. Its hop count is their freshest distance
  /// ([liveRouteHops]) for [PathGraphConfig.liveRouteMinutes].
  ///
  /// [stride] is the hash width the path was written at — a contact's
  /// stored route keeps the width of the packet that built it, which
  /// need not be the radio's own. Default: the radio's stride
  /// ([setRadioIdentity]). A path narrower than the graph's bucket is
  /// dropped and counted, like any other observation: reading 1-byte
  /// hashes two at a time would mint repeaters that do not exist.
  ///
  /// A link of the route nothing was heard on in that direction (presumed
  /// from its other direction, [PathFinder.links]) is recorded like any
  /// other: a delivery proves it, a failure is held against it (owner,
  /// 2026-11-28: "If we find it fails, then it loses weight").
  ///
  /// [hopsHeard]: how many hops of the route were heard passing the packet
  /// on; the links up to the last hop heard carried it. A failure with no
  /// ACK and no pass-on heard is a failed try of its first repeater, which
  /// two since its last proof put in doubt, whatever end of theirs the
  /// route went to (dm-rules.md, "Doubt"): 0, listened for and not heard,
  /// the same packet sent twice, also enters its record as not heard; null,
  /// nobody could be listened for, enters no record. Heard at all, my
  /// outgoing repeater heard me and is not charged (owner, 2026-12-12: "It
  /// happens a lot").
  ///
  /// A try to [contactPubkey] that timed out holds nothing against a link:
  /// whether it arrived is not known until their ACK, late, or their next
  /// DM settles it (dm-rules.md, section 2, "A try with no ACK"). Heard
  /// passed on by its first repeater, it counts toward its end's doubt
  /// ([_endTryFailed]). Any other failure is charged to the links nobody
  /// was heard carrying it over, each its share ([_failureShare]).
  ///
  /// [chargeDoorstep] false: an ACK of mine that did not arrive. Nobody
  /// listened for it, and it is known lost only because they sent again;
  /// the route's links are held to it, my doorstep and their end are not
  /// (audit, 2026-11-28: two lost ACKs closed a doorstep for every
  /// contact).
  ///
  /// [showsEnd] false: a delivery that does not show which copy they
  /// opened, as their phone opens a MeshTrax DM from any copy: their end
  /// is neither shown nor proved by it.
  void reportSendResult(
    Uint8List pathBytes,
    bool success, {
    int? tripTimeMs,
    String? contactPubkey,
    int? stride,
    bool tally = true,
    bool proveEgress = true,
    int? hopsHeard,
    bool chargeDoorstep = true,
    bool showsEnd = true,
  }) {
    contactPubkey = contactPubkey?.toLowerCase();
    final arrival = _arrivalMillis;
    if (pathBytes.isEmpty) {
      if (contactPubkey == null) return;
      if (success) {
        _evidence.recordDirect(contactPubkey, arrival, proven: true);
        _scheduleFlush();
      } else {
        // No answer with no repeater between us: not tried again until
        // they are heard directly.
        _evidence.endDirect(contactPubkey);
      }
      return;
    }
    stride ??= _selfStride;
    if (stride < hashWidthBytes) {
      _droppedNarrow++;
      return;
    }
    if (pathBytes.length % stride != 0) return;
    final hopCount = pathBytes.length ~/ stride;
    final first = _hopHex(pathBytes, stride, 0);
    if (!success && chargeDoorstep && (hopsHeard ?? 0) == 0) {
      _mine(arrival, (self) {
        _evidence.recordFailed(self, first, at: arrival);
        if (hopsHeard == 0) _evidence.count(self, first, 0);
      });
    }
    final hops = [
      for (var i = 0; i < hopCount; i++) _hopHex(pathBytes, stride, i)
    ];
    // A route the firmware learned is the way a packet gave: every hop of
    // it is seen, a lone one too ([observeWayGiven]).
    if (!tally && success) _seen(hops, arrival);
    if (contactPubkey != null) {
      if (success) _reachedBy[contactPubkey] = hops.first;
      if (!tally && success && hopCount <= config.maxHops) {
        _liveRoutes[contactPubkey] = (hops: hops, at: arrival, snr: null);
      } else if (!success &&
          _liveRoutes[contactPubkey]?.hops.join('>') == hops.join('>')) {
        _liveRoutes.remove(contactPubkey);
      }
    }
    final timedOutTry = chargeDoorstep && contactPubkey != null;
    final share = _failureShare(hopCount, hopsHeard);
    for (var i = 0; i < hopCount - 1; i++) {
      final from = hops[i];
      final to = hops[i + 1];
      if (!tally) {
        _store.observeEdge(from, to, arrival);
        continue;
      }
      // A packet that never left my doorstep tried no link.
      if (!success && hopsHeard == 0) continue;
      final edge = _routeLink(from, to, arrival);
      edge.n++;
      if (success || _heardCarried(i, hopsHeard)) {
        // The packet travelled every hop. Only a hop heard passing it on
        // was seen: their phone may have opened it from an earlier one
        // (dm-rules.md, "Offline repeaters": "A delivery alone is no
        // sighting").
        edge.s++;
        edge.addTraffic(1, arrival, config.trafficHalfLifeHours);
        if (_heardCarried(i, hopsHeard)) {
          _store.heard(from, NodeSource.observed, arrival);
          _store.heard(to, NodeSource.observed, arrival);
        } else {
          _store.nodeFor(from, NodeSource.observed);
          _store.nodeFor(to, NodeSource.observed);
        }
      } else if (!timedOutTry) {
        // Nothing was seen; a suspicion that fades
        // (PathGraphConfig.failureHalfLifeHours), shared with the other
        // places the packet may have been lost ([_failureShare]).
        edge.addFailure(arrival, config.failureHalfLifeHours, share: share);
        _store.nodeFor(from, NodeSource.observed);
        _store.nodeFor(to, NodeSource.observed);
      }
    }
    if (success) {
      // [proveEgress] false: an echo of this very send already proved the
      // first hop heard me; counting the delivery too would double it.
      // A route the firmware learned ([tally] false) is the path a flood
      // of mine took: its first hop forwarded that flood. A delivery
      // stays out of the record: its pass-on, when heard, entered it.
      if (proveEgress) {
        _mine(arrival,
            (self) => _evidence.recordProvenEgress(self, first, arrival),
            proved: [first]);
        _notePlace(first);
      }
      if (contactPubkey != null && showsEnd) {
        final end = _hopHex(pathBytes, stride, hopCount - 1);
        _evidence.recordProvenIngress(contactPubkey, end, arrival);
        _endShown(contactPubkey, end, arrival);
      }
    } else if (timedOutTry && (hopsHeard ?? 0) > 0) {
      _endTryFailed(contactPubkey, hops.last);
    }
    _scheduleFlush();
  }

  /// A try of mine to [pk] on a route ending at [end], heard passed on by
  /// its first repeater, got no ACK: it counts toward that end's doubt, as
  /// a packet of theirs heard first by other repeaters does, and an end in
  /// use in doubt hands the end on (dm-rules.md, "Where a route may end";
  /// field, 2026-12-18: four such tries to C8E6 moved nothing).
  void _endTryFailed(String pk, String end) {
    final missed = _evidence.entries[(pk, end)]?.failedSinceProof;
    if (missed == null) return;
    _evidence.setMissed(pk, end, missed + 1);
    _endMoment(pk, const [], _evidence.inUseOf(pk));
  }

  /// One failed send is one failure, wherever it happened (owner's review,
  /// 2026-11-28). The packet was lost on one of the links nobody was heard
  /// passing it over, or at the contact's own end (their radio off or away,
  /// two radios sending at once), and nothing says which: each of those
  /// links is charged its share, not a whole failure each, and their end's
  /// share is held against nothing (only news from them moves an end).
  /// Field, same day: a contact off frequency for a minute left a full
  /// failure on every link of two good routes.
  static double _failureShare(int hopCount, int? hopsHeard) {
    final heardLinks = hopsHeard == null ? 0 : math.max(0, hopsHeard - 1);
    final unheard = math.max(0, hopCount - 1 - heardLinks);
    return 1 / (unheard + 1);
  }

  /// Whether the link from hop [link] of a route of mine to the next was
  /// heard carrying a packet: that next hop, the [link] + 2nd of the route,
  /// was heard passing it on ([hopsHeard] of its hops were).
  static bool _heardCarried(int link, int? hopsHeard) =>
      hopsHeard != null && hopsHeard >= link + 2;

  /// The link [from]→[to] of a route of mine, new when nothing was filed
  /// on it before, marked to be saved.
  EdgeState _routeLink(String from, String to, int arrival) {
    _store.markEdgeDirty(from, to);
    return _store.edges.putIfAbsent((from, to),
        () => EdgeState(source: 'observed', firstObserved: arrival));
  }

  /// A send on [pathBytes] that [reportSendResult] was told had failed did
  /// arrive: their ACK of a later try lists it among the tries that
  /// reached them, so it was its ACK that was lost and not the packet
  /// (owner, 2026-11-28: the ACK's data must not go to waste). It counts as
  /// the delivery it was, and what its failure held against it is taken
  /// back: it was late, not lost (dm-rules.md, section 2, "A timed-out try
  /// is told at once"). [hopsHeard] and [chargeDoorstep] as the failure was
  /// told: a DM try of mine that timed out held nothing against a link,
  /// so its arrival takes nothing back from one, and a failure of the same
  /// link another send holds stays; a lost ACK of mine ([chargeDoorstep]
  /// false) was held against the links nobody was heard carrying it over,
  /// and only its own arrival takes that back. [notArrived]: a DM try their
  /// next DM had left out ([reportNotArrived]), which held it against those
  /// links: its arrival takes that back too.
  ///
  /// [proveEgress] false: its first repeater was credited when it was
  /// heard passing the send on, and is not proved anew now: a silence of
  /// it since stands (final review, 2026-12-12).
  ///
  /// [showsEnd] as [reportSendResult]'s.
  void reportArrivedAfterAll(
    Uint8List pathBytes, {
    required String contactPubkey,
    int? stride,
    int? hopsHeard,
    bool chargeDoorstep = true,
    bool notArrived = false,
    bool proveEgress = true,
    bool showsEnd = true,
  }) {
    contactPubkey = contactPubkey.toLowerCase();
    stride ??= _selfStride;
    if (pathBytes.isEmpty ||
        stride < hashWidthBytes ||
        pathBytes.length % stride != 0) {
      return;
    }
    final arrival = _arrivalMillis;
    final hopCount = pathBytes.length ~/ stride;
    final share = _failureShare(hopCount, hopsHeard);
    for (var i = 0; i < hopCount - 1; i++) {
      // Heard passing the packet on, this link was credited then.
      if (_heardCarried(i, hopsHeard)) continue;
      final from = _hopHex(pathBytes, stride, i);
      final to = _hopHex(pathBytes, stride, i + 1);
      final edge = _routeLink(from, to, arrival);
      // A packet thought never to have left my outgoing repeater tried no
      // link at its timeout, and a lost ACK of mine that was silent was
      // held against none.
      if (hopsHeard == 0) edge.n++;
      if (notArrived || (!chargeDoorstep && hopsHeard != 0)) {
        edge.takeBackFailure(arrival, config.failureHalfLifeHours,
            share: share);
      }
      edge.s++;
      edge.addTraffic(1, arrival, config.trafficHalfLifeHours);
      // A delivery alone is no sighting ([reportSendResult]).
      _store.nodeFor(from, NodeSource.observed);
      _store.nodeFor(to, NodeSource.observed);
    }
    final first = _hopHex(pathBytes, stride, 0);
    if (proveEgress) {
      _mine(
          arrival, (self) => _evidence.recordProvenEgress(self, first, arrival),
          proved: [first]);
      _notePlace(first);
    }
    final end = _hopHex(pathBytes, stride, hopCount - 1);
    if (chargeDoorstep && (hopsHeard ?? 0) > 0) {
      // Counted toward its end's doubt at its timeout ([_endTryFailed]).
      final missed = _evidence.entries[(contactPubkey, end)]?.failedSinceProof;
      if (missed != null && missed > 0) {
        _evidence.setMissed(contactPubkey, end, missed - 1);
      }
    }
    if (showsEnd) {
      _evidence.recordProvenIngress(contactPubkey, end, arrival);
      _endShown(contactPubkey, end, arrival);
    }
    _scheduleFlush();
  }

  /// Trace result: top-grade evidence — the only source of middle-hop
  /// SNR. [hops] are bucket-width hash hex in traversal order; [snrs][i] is
  /// the level at which hops[i] heard the *previous* transmission (so
  /// snrs[0] is my first hop hearing ME → proven egress, measured). The
  /// firmware appends one more value, how I heard hops.last, so a
  /// full list is `hops.length + 1` long: hops.last reached me directly
  /// (a heard doorstep, measured downlink), and on a round trip (A,B,A)
  /// my doorstep is measured both ways from one trace. Each hop pair
  /// gets measuredSnr plus an attempt-counted success; round trips fill
  /// the reverse edges by the same rule, no special case.
  void observeTrace(List<String> hops, List<double> snrs) {
    if (hops.isEmpty) return;
    final arrival = _arrivalMillis;
    _store.listening.packet(arrival);
    _store.heard(hops[0].toUpperCase(), NodeSource.observed, arrival);

    if (snrs.isNotEmpty) {
      // Its first level is one dB reading of my first hop's record.
      final first = hops[0].toUpperCase();
      _mine(arrival, (self) {
        _evidence
          ..recordProvenEgress(self, first, arrival, uplinkSnr: snrs[0])
          ..count(self, first, _evidence.carriedPart(snrs[0]));
        if (snrs.length > hops.length) {
          _evidence.recordLastHop(self, hops.last.toUpperCase(), arrival,
              downlinkSnr: snrs[hops.length]);
        }
      }, proved: [first]);
      _notePlace(first, uplinkSnr: snrs[0]);
    }
    for (var i = 1; i < hops.length; i++) {
      final from = hops[i - 1].toUpperCase();
      final to = hops[i].toUpperCase();
      final edge = _store.edges.putIfAbsent(
          (from, to), () => EdgeState(source: 'trace', firstObserved: arrival));
      if (i < snrs.length) {
        // EWMA so repeated traces refine rather than overwrite.
        edge.measuredSnr = edge.measuredSnr == null
            ? snrs[i]
            : edge.measuredSnr! * 0.6 + snrs[i] * 0.4;
      }
      edge.s++;
      edge.n++;
      edge.addTraffic(1, arrival, config.trafficHalfLifeHours);
      _store.markEdgeDirty(from, to);
      _store.heard(to, NodeSource.observed, arrival);
    }
    _scheduleFlush();
  }

  /// Repeater advert metadata enrichment (advert outranks import). An
  /// advert without a position fix (0,0) leaves the known position alone.
  /// The same key advertising a real position [PathGraphConfig.mobileMoveKm]
  /// from its last one marks the repeater as moving; another key on the
  /// same hash is a code twin, not a move.
  void ingestNode(
    String hashBytes, {
    String? name,
    String? pubkey,
    double? lat,
    double? lon,
  }) {
    final hash = hashBytes.toUpperCase();
    final real = isRealPosition(lat, lon);
    final before = _store.nodes[hash];
    if (real &&
        before != null &&
        before.source == NodeSource.advert &&
        pubkey != null &&
        before.pubkey?.toLowerCase() == pubkey.toLowerCase() &&
        isRealPosition(before.lat, before.lon) &&
        haversineKm(before.lat!, before.lon!, lat!, lon!) >=
            config.mobileMoveKm) {
      before.movedAt = _arrivalMillis;
    }
    _store.enrichNode(
      hash,
      NodeSource.advert,
      name: name,
      pubkey: pubkey,
      lat: real ? lat : null,
      lon: real ? lon : null,
    );
    _store.listening.packet(_arrivalMillis);
    _store.heard(hash, NodeSource.advert, _arrivalMillis);
    _scheduleFlush();
  }

  /// Whether [hash] moves, and why; null for a fixed repeater. A traffic
  /// tag on a code several known keys use says so
  /// ([MovingReason.sharedCode]).
  MovingStatus? movingStatus(String hash) {
    final key = hash.toUpperCase();
    final node = _store.nodes[key];
    final status =
        node == null ? null : movingStatusOf(node, config, _arrivalMillis);
    return status?.reason == MovingReason.newLinks
        ? _sharedCode(key, status!, _contactKeysByCode())
        : status;
  }

  /// Every repeater tagged as moving, acting or watching-only.
  Map<String, MovingStatus> movingRepeaters() {
    final now = _arrivalMillis;
    final tagged = {
      for (final e in _store.nodes.entries)
        if (movingStatusOf(e.value, config, now) case final status?)
          e.key: status,
    };
    if (tagged.values.every((s) => s.reason != MovingReason.newLinks)) {
      return tagged;
    }
    final keys = _contactKeysByCode();
    return tagged.map((hash, s) => MapEntry(hash, _sharedCode(hash, s, keys)));
  }

  /// [status] as [MovingReason.sharedCode] when it is a [MovingReason.newLinks]
  /// tag and contacts plus the node's own advert show 2+ keys on [hash].
  MovingStatus _sharedCode(String hash, MovingStatus status,
      Map<String, Set<String>> contactKeys) {
    if (status.reason != MovingReason.newLinks) return status;
    final advertKey = _store.nodes[hash]?.pubkey?.toLowerCase();
    final keys = {...?contactKeys[hash], if (advertKey != null) advertKey};
    return keys.length < 2
        ? status
        : MovingStatus(MovingReason.sharedCode,
            acts: status.acts, sharedKeys: keys.length);
  }

  /// Code → the distinct contact keys that use it.
  Map<String, Set<String>> _contactKeysByCode() {
    final width = hashWidthBytes * 2;
    final byCode = <String, Set<String>>{};
    for (final pubkey in _evidence.knownContacts.keys) {
      if (pubkey.length < width) continue;
      final key = pubkey.toLowerCase();
      (byCode[key.substring(0, width).toUpperCase()] ??= {}).add(key);
    }
    return byCode;
  }

  /// Every sighting of a link feeds the detectors. One the graph already
  /// had, from before their window, says both ends still have that
  /// neighbour. A new one is news for both ends: one that proved it hears
  /// me in each of the last three 20-minute slices and keeps meeting new
  /// repeaters rides with me (no stationary gate: I move with it). Anyone
  /// else known for a day that keeps meeting repeaters also known for a
  /// day (a one-off code is mostly garbage) while I stay put moves — "stay
  /// put" being no repeater new to me for an hour, so my own drive does
  /// not make fixed ones look new. Either way it must also have left its
  /// old neighbours behind ([PathGraphConfig.mobileNewShare]).
  void _onLinkSeen(String from, String to, int at,
      {required bool created, int? firstObserved}) {
    if (!created) {
      for (final hash in [from, to]) {
        _strangerNovelty.seen(hash, (from, to), at, firstObserved);
        _riderNovelty.seen(hash, (from, to), at, firstObserved);
      }
      return;
    }
    final known = _knownSince ??= _buildKnownSince();
    final lastNew = _evidence.lastNewSelfRowAt;
    final stationary =
        lastNew == null || at - lastNew > Duration.millisecondsPerHour;
    final minLinks = config.mobileNewLinks;
    final since = {
      from: known.putIfAbsent(from, () => at),
      to: known.putIfAbsent(to, () => at),
    };
    bool knownADay(String hash) =>
        at - since[hash]! >= Duration.millisecondsPerDay;
    for (final hash in [from, to]) {
      final other = hash == from ? to : from;
      final meetsSteadily = _riderNovelty.add(hash, at, minLinks: minLinks);
      if (_selfPubkey != null &&
          _evidence.provenInEachSlice(hash, at,
              sliceMs: _riderNovelty.sliceMs, slices: 3)) {
        if (meetsSteadily) {
          _judgeMoving(_riderNovelty, hash, MovingReason.ridesWithMe, at);
        }
      } else if (stationary &&
          knownADay(hash) &&
          knownADay(other) &&
          _strangerNovelty.add(hash, at, minLinks: minLinks)) {
        _judgeMoving(_strangerNovelty, hash, MovingReason.newLinks, at);
      }
    }
  }

  /// [hash] keeps meeting new repeaters; it moves only if they outnumber
  /// the old ones it is still heard with.
  void _judgeMoving(
      NoveltyCounter counter, String hash, MovingReason reason, int at) {
    final fresh = counter.newLinks(hash);
    final old = counter.oldLinks(hash, at);
    final check = (
      newLinks: fresh,
      oldLinks: old,
      tagged: fresh > config.mobileNewShare * (fresh + old),
    );
    if (check.tagged) {
      _markMoving(hash, reason, at, check);
      return;
    }
    final key = '${reason.name}|$hash';
    final last = _vetoToldAt[key];
    if (last == null || at - last > Duration.millisecondsPerDay) {
      _vetoToldAt[key] = at;
      onMovingSign?.call(hash, reason, check);
    }
  }

  void _markMoving(String hash, MovingReason reason, int at, MovingCheck check) {
    final node = _store.nodeFor(hash, NodeSource.observed);
    final rides = reason == MovingReason.ridesWithMe;
    final last = rides ? node.autoRidesWithMeAt : node.autoMovingAt;
    if (rides) {
      node.autoRidesWithMeAt = at;
    } else {
      node.autoMovingAt = at;
    }
    _store.markNodeDirty(hash);
    if (last == null || at - last > Duration.millisecondsPerDay) {
      onMovingSign?.call(hash, reason, check);
    }
  }

  Map<String, int> _buildKnownSince() {
    final known = <String, int>{};
    for (final e in _store.edges.entries) {
      final t = e.value.firstObserved ?? 0;
      for (final h in [e.key.$1, e.key.$2]) {
        final k = known[h];
        if (k == null || t < k) known[h] = t;
      }
    }
    return known;
  }

  /// The user's word on [hash]; null hands it back to the detectors.
  void setMovingOverride(String hash, MovingOverride? value) {
    final key = hash.toUpperCase();
    _store.nodeFor(key, NodeSource.observed).movingOverride = value;
    _store.markNodeDirty(key);
    _scheduleFlush();
  }

  /// Cheap sizes for before/after comparisons (a snapshot copies).
  int get nodeCount => _store.nodes.length;
  int get edgeCount => _store.edges.length;

  /// Whether the graph already holds repeater [hash] and, when it knows
  /// that repeater's key, that the key is [pubkey] (or starts the same: a
  /// Discover answer may carry only a prefix). A code a repeater on another
  /// mesh shares is not this one.
  bool knowsRepeater(String hash, {String? pubkey}) {
    final node = _store.nodes[hash.toUpperCase()];
    if (node == null) return false;
    final known = node.pubkey?.toLowerCase();
    final heard = pubkey?.toLowerCase();
    return known == null ||
        heard == null ||
        known.startsWith(heard) ||
        heard.startsWith(known);
  }

  /// The keys of every repeater the graph has heard advertise, lowercase.
  List<String> repeaterKeys() => [
        for (final node in _store.nodes.values)
          if (node.pubkey case final key?) key.toLowerCase(),
      ];

  /// [hash]'s name, when known: [snapshot] without copying the graph.
  String? nodeName(String hash) => _store.nodes[hash]?.name;

  /// Read-only view of the working set for UI/debug rendering.
  ({Map<String, NodeState> nodes, Map<(String, String), EdgeState> edges})
      snapshot() => (
            nodes: Map.unmodifiable(_store.nodes),
            edges: Map.unmodifiable(_store.edges),
          );

  /// Contact mirror feed (full PK→name refresh on connect, add/rename).
  void ingestContact(String contactPubkey, String name) {
    _evidence.ingestContact(contactPubkey.toLowerCase(), name, _arrivalMillis);
    _scheduleFlush();
  }

  /// Channel attribution against the module's own mirror: exactly one
  /// name match → uniqueName origin, else anonymous.
  ObservationOrigin resolveName(String name) {
    final pk = _evidence.contactByUniqueName(name);
    return pk == null
        ? const ObservationOrigin.anonymous()
        : ObservationOrigin.uniqueName(pk);
  }

  /// Best path TO a repeater itself (repeater/room login, map tap):
  /// the target is the node — no contact ingress list involved. A
  /// repeater that is also my own doorstep yields a single-hop path.
  PathResult findPathToRepeater(String repeaterHash) {
    final now = _arrivalMillis;
    final self = _evidence.self;
    if (self == null) return const PathResult.flood(FloodReason.noEvidence);
    final starts = _starts(self, now);
    if (starts.groups.isEmpty) return PathResult.flood(starts.gate);
    final finder = PathFinder(estimator.config, estimator);
    final adjacency = _links(now);
    for (final egress in starts.groups) {
      final route = finder.search(
        egress: egress,
        // The repeater IS the destination — full-confidence virtual
        // target, no far-side doorstep uncertainty to price in.
        ingress: [_selfTarget(repeaterHash)],
        edges: _store.edges,
        nowMillis: now,
        adjacency: adjacency,
      );
      if (route != null) return _toResult(route);
    }
    return const PathResult.flood(FloodReason.noCorridor);
  }

  /// The route a packet from [contactPubkey] would take BACK to this
  /// radio, over links their packets travelled: from a repeater heard
  /// carrying their packets (their doorstep) to one this radio heard
  /// last (mine). The same "heard" rows the forward query refuses as
  /// guesses are the proof here — hearing is evidence for the direction
  /// the packet travelled. Diagnostic: the ACK's real route is chosen by
  /// their radio, not ours.
  PathResult findReturnPath(String contactPubkey) {
    contactPubkey = contactPubkey.toLowerCase();
    final now = _arrivalMillis;
    final self = _evidence.self;
    if (self == null) return const PathResult.flood(FloodReason.noEvidence);
    final theirs = _freshRows(
        _evidence.heardCandidatesFor(contactPubkey, now, isSelf: false), now);
    final mine =
        _freshRows(_evidence.heardCandidatesFor(self, now, isSelf: true), now);
    if (theirs.isEmpty || mine.isEmpty) {
      return const PathResult.flood(FloodReason.noEvidence);
    }
    final route = PathFinder(estimator.config, estimator).search(
      egress: theirs,
      ingress: mine,
      edges: _store.edges,
      nowMillis: now,
      moving: _movingNow(now),
      offline: _offlineNow(now),
    );
    if (route == null) {
      return const PathResult.flood(FloodReason.noCorridor);
    }
    return _toResult(route);
  }

  /// The route back from repeater [repeaterHash] to this radio, over
  /// links heard in that direction: the repeater → … → one this radio
  /// heard last. The map's "route & trace" return leg, so a trace comes
  /// home on links that work that way instead of mirroring the way out.
  PathResult findReturnPathFromRepeater(String repeaterHash) {
    final now = _arrivalMillis;
    final self = _evidence.self;
    if (self == null) return const PathResult.flood(FloodReason.noEvidence);
    final mine = _regularlyHeard(
        _freshRows(_evidence.heardCandidatesFor(self, now, isSelf: true), now));
    if (mine.isEmpty) return const PathResult.flood(FloodReason.noEvidence);
    final route = PathFinder(estimator.config, estimator).search(
      egress: [_selfTarget(repeaterHash)],
      ingress: mine,
      edges: _store.edges,
      nowMillis: now,
      moving: _movingNow(now),
      offline: _offlineNow(now),
    );
    if (route == null) {
      return const PathResult.flood(FloodReason.noCorridor);
    }
    return _toResult(route);
  }

  /// Up to [count] divergent routes back from repeater [repeaterHash] to
  /// this radio, over the same heard rows [findReturnPathFromRepeater]
  /// uses.
  List<RouteResult> findReturnAlternativesFromRepeater(String repeaterHash,
      {int count = 3}) {
    final now = _arrivalMillis;
    final self = _evidence.self;
    if (self == null) return const [];
    return _divergentRoutes(
      egress: [_selfTarget(repeaterHash)],
      ingress: _regularlyHeard(
          _freshRows(_evidence.heardCandidatesFor(self, now, isSelf: true), now)),
      count: count,
      now: now,
    );
  }

  /// Up to [count] divergent routes BACK from [contactPubkey] to this
  /// radio, over the same heard rows [findReturnPath] uses: their
  /// doorstep → … → mine. Diagnostic, like the single return path.
  List<RouteResult> findReturnAlternatives(String contactPubkey,
      {int count = 3}) {
    contactPubkey = contactPubkey.toLowerCase();
    final now = _arrivalMillis;
    final self = _evidence.self;
    if (self == null) return const [];
    return _divergentRoutes(
      egress: _freshRows(
          _evidence.heardCandidatesFor(contactPubkey, now, isSelf: false), now),
      ingress:
          _freshRows(_evidence.heardCandidatesFor(self, now, isSelf: true), now),
      count: count,
      now: now,
    );
  }

  /// A traceable route from this radio to repeater [b] that passes
  /// through repeater [a]: my proven doorstep → … → A → … → B. Built for
  /// the map's "route & trace": the app sends a round-trip trace along
  /// it, and the trace result proves (or refutes) every hop in both
  /// directions. Pass [a] equal to [b] to route to a single repeater.
  PathResult findRouteVia(String a, String b) {
    final first = findPathToRepeater(a);
    if (first is! RouteResult) return first;
    final aHash = a.toUpperCase();
    final bHash = b.toUpperCase();
    if (aHash == bHash) return first;

    final leg = PathFinder(estimator.config, estimator).search(
      egress: [_selfTarget(aHash)],
      ingress: [_selfTarget(bHash)],
      edges: _store.edges,
      nowMillis: _arrivalMillis,
      moving: _movingNow(_arrivalMillis),
      offline: _offlineNow(_arrivalMillis),
    );
    if (leg == null) {
      return const PathResult.flood(FloodReason.noCorridor);
    }
    final hops = [..._bytesToHops(first.pathBytes), ...leg.hops.skip(1)];
    if (hops.length > config.maxHops) {
      return const PathResult.flood(FloodReason.overBudget);
    }
    return RouteResult(
      _hopsToBytes(hops),
      first.estDelivery * leg.estDelivery,
      hopProbabilities: [...first.hopProbabilities, ...leg.hopProbabilities],
      egressProven: first.egressProven,
      ingressProven: true,
    );
  }

  List<String> _bytesToHops(Uint8List bytes) => [
        for (var i = 0; i + hashWidthBytes <= bytes.length; i += hashWidthBytes)
          [
            for (var b = 0; b < hashWidthBytes; b++)
              bytes[i + b].toRadixString(16).padLeft(2, '0').toUpperCase()
          ].join()
      ];

  bool get _provenOnly => !config.allowInferredEndpoints;

  /// The rule this radio's outgoing repeater in use follows at [now]
  /// (dm-rules.md, "The one in use"): another takes the start only by
  /// proving it hears this radio after it last did, with a better share, or
  /// while it is in doubt: [PathGraphConfig.silencesToMoveBack] failed
  /// tries since its last proof, or silent ([_silent]). The one place
  /// doubt is decided.
  InUse _startRule(int now) => InUse(
      at: (e) => e.provenAt,
      share: (e) => e.share,
      inDoubt: (e) =>
          e.failedSinceProof >= config.silencesToMoveBack || _silent(e, now));

  /// The moment [e] goes silent: this radio has neither heard it nor had it
  /// prove itself for [PathGraphConfig.provenStartMinutes], how long it
  /// listens for its pass-on after it last heard it. A silent repeater
  /// starts nothing: no one says it hears this radio now (owner,
  /// 2026-12-14: "Why in the world would you EVER EVER try sending to a
  /// repeater that can't hear you!").
  int _silentFrom(IngressEntry e) =>
      math.max(e.lastHeardAt ?? 0, e.provenAt ?? 0) +
      (config.provenStartMinutes * 60 * 1000).round() +
      1;

  bool _silent(IngressEntry e, int now) => now >= _silentFrom(e);

  /// By radio, the time up to which its start has been settled: every
  /// silence of the one in use before it has been judged. Memory only.
  final Map<String, int> _startSettledAt = {};

  /// This radio's outgoing repeater in use at [at], nothing of its own
  /// having been filed since the start was last settled: the one in use is
  /// in doubt from the moment it went silent, so the repeater that proved
  /// itself since with the best share, neither in doubt nor silent then,
  /// took the start at that moment (dm-rules.md, "Doubt"). The answer is
  /// the same whenever it is asked.
  String? _startAt(String self, int at) {
    final rows = _evidence.rowsOf(self);
    final since = _startSettledAt[self];
    _startSettledAt[self] = at;
    var inUse = _evidence.inUseOf(self);
    for (var e = rows[inUse]; e != null; e = rows[inUse]) {
      final silentAt = _silentFrom(e);
      if (silentAt > at || (since != null && silentAt <= since)) break;
      final next = _startRule(silentAt).settle(inUse, rows);
      if (next == inUse) break;
      _setInUse(self, next);
      inUse = next;
    }
    return inUse;
  }

  /// Files [write], a change to this radio's own rows, at [at], in the
  /// order things happen: the start is first settled up to [at]
  /// ([_startAt]); then [proved], the outgoing repeaters that proved they
  /// hear this radio at this one moment, in the order heard, take it when
  /// none is in use or their best share is better than the one in use's
  /// (owner, 2026-12-12: "If you have a repeater next to you with 12db why
  /// on Earth would you go to one that you can't reach or have hardly ever
  /// reached?"); then the one in use, in doubt, hands it on.
  void _mine(int at, void Function(String self) write,
      {List<String> proved = const []}) {
    final self = _evidence.self;
    if (self == null) return;
    _startAt(self, at);
    write(self);
    final rule = _startRule(at);
    final rows = _evidence.rowsOf(self);
    _setInUse(self,
        rule.settle(rule.take(_evidence.inUseOf(self), rows, proved), rows));
  }

  /// [owner]'s repeater in use is [repeaterHash]: this radio's outgoing
  /// repeater in use, or a contact's end in use. Kept with the rows.
  void _setInUse(String owner, String? repeaterHash) {
    if (_evidence.inUseOf(owner) == repeaterHash) return;
    _evidence.setInUse(owner, repeaterHash);
    _scheduleFlush();
  }

  /// Where a route may start now (dm-rules.md, "Where a route may
  /// start"), in the groups searched one after another: the one in use,
  /// unless it is silent; then the outgoing repeaters that proved they hear
  /// this radio after it last did and are not silent, best share first,
  /// those in doubt after them, equal shares and doubts in one group, where
  /// the order their ends are tried decides. No other repeater starts a
  /// route: nothing says it hears this radio now. A moving repeater that
  /// has not proved itself lately starts nothing ([doorstepHold]). [gate]:
  /// why none may start, for the flood. [mine]: every outgoing repeater.
  ({List<List<Candidate>> groups, FloodReason gate, List<Candidate> mine})
      _starts(String self, int now) {
    final rows = _evidence.rowsOf(self);
    if (rows.isEmpty) {
      return (groups: const [], gate: FloodReason.noEvidence, mine: const []);
    }
    final inUse = _startAt(self, now);
    final rule = _startRule(now);
    final mine = _evidence.candidatesFor(self, isSelf: true);
    final byHash = {for (final c in mine) c.repeaterHash: c};
    var gate =
        inUse == null ? FloodReason.noProvenEndpoint : FloodReason.notHeardNow;
    final offline = _offlineNow(now);
    final groups = <List<Candidate>>[];
    for (final hash in rule.order(inUse, rows)) {
      if (offline.contains(hash)) continue;
      final c = byHash[hash]!;
      if (doorstepHold(c, now: now) case final hold?) {
        gate = hold;
        continue;
      }
      if (_silent(rows[hash]!, now)) continue;
      final last = groups.lastOrNull?.last;
      if (last != null &&
          last.repeaterHash != inUse &&
          last.share == c.share &&
          rule.inDoubt(rows[last.repeaterHash]!) == rule.inDoubt(rows[hash]!)) {
        groups.last.add(c);
      } else {
        groups.add([c]);
      }
    }
    return (groups: groups, gate: gate, mine: mine);
  }

  /// A packet of mine started at the first hop of [pathBytes], counted as
  /// not heard passed on, arrived after all: a DM try told failed with its
  /// first repeater silent ([reportSendResult], hopsHeard 0) that their ACK
  /// or next DM names, or, with [failedTry] false, an ACK of mine their next
  /// DM says arrived ([reportNotPassedOn]; dm-rules.md, "Where a route may
  /// start": "judged the same way"). Its "not heard" is taken back, and a
  /// DM try's failed try when it was told failed ([toldAt]) after that
  /// repeater last proved itself: a proof since ended the doubt it made, and
  /// a later failure is never taken back in its place (section 2, "A
  /// timed-out try is told at once"). Without [toldAt] the try is taken as
  /// told since. Nothing is proved: whether that repeater carried it, or
  /// they heard this radio another way, is not known (owner, 2026-12-12: a
  /// repeater that hears this radio often passes a send on unheard). Its
  /// pass-on heard late is told with [observePassedOn]'s wasNotHeard.
  void takeBackSilence(Uint8List pathBytes, int stride,
      {DateTime? toldAt, bool failedTry = true}) {
    if (stride < hashWidthBytes || pathBytes.length < stride) return;
    final first = _hopHex(pathBytes, stride, 0);
    final told = toldAt?.millisecondsSinceEpoch;
    _mine(_arrivalMillis, (self) {
      final provenAt = _evidence.entries[(self, first)]?.provenAt;
      _evidence.takeBack(self, first,
          failedTry: failedTry &&
              (told == null || provenAt == null || told >= provenAt));
    });
    _scheduleFlush();
  }

  /// Whether [repeaterHash] has ever proved it hears this radio, however
  /// long ago.
  bool hasProvedItHearsMe(String repeaterHash) {
    final self = _evidence.self;
    if (self == null) return false;
    return _evidence.entries[(self, repeaterHash.toUpperCase())]?.proven ??
        false;
  }

  /// Whether a route may start at [repeaterHash] right now ([startOrder]).
  bool startsRoutesNow(String repeaterHash) =>
      startOrder().contains(repeaterHash.toUpperCase());

  /// Whether this radio's row for [repeaterHash] is in doubt now
  /// ([_startRule]). A DM try about to start at a repeater in doubt behind
  /// the one in use asks first, and waits for its answer (dm-rules.md,
  /// "Doubt").
  bool inDoubt(String repeaterHash) {
    final self = _evidence.self;
    if (self == null) return false;
    final e = _evidence.entries[(self, repeaterHash.toUpperCase())];
    return e != null && _startRule(_arrivalMillis).inDoubt(e);
  }

  /// The way to the repeater or room [contactPubkey] itself, when the
  /// chooser floods to it for want of ends of its own: the repeaters before
  /// its code, from the first start that has one, in the order routes start
  /// ([_starts]), over the links usable now, cheapest first; empty when its
  /// code is that start. Null when no repeater may start a route now (one
  /// in use silent, offline or held, and none behind it), or none has a way
  /// to it (simulator, 2026-12-18, Q4: logins to AA77 flooded though A277
  /// and its link to AA77 were known). Null under rule 2 too: only a flood
  /// teaches their radio the new way back (dm-rules.md, rule 2; review,
  /// 2026-12-18: logins started at a silent one in use, and a room's flood
  /// for its way back was skipped for a route).
  List<String>? routeToRepeater(String contactPubkey) {
    final self = _evidence.self;
    if (self == null) return null;
    final key = contactPubkey.toLowerCase();
    final now = _arrivalMillis;
    if (key.length < hashWidthBytes * 2 ||
        _wayBackLeftBehind(self, key, now)) {
      return null;
    }
    final target = key.substring(0, hashWidthBytes * 2).toUpperCase();
    final links = _links(now);
    for (final group in _starts(self, now).groups) {
      for (final start in group) {
        if (_cheapestWay(start.repeaterHash, target, links) case final hops?) {
          return hops;
        }
      }
    }
    return null;
  }

  /// The repeaters before [target] on the cheapest way to it from [start]
  /// over [links]; empty when it is [start]; null with no way.
  static List<String>? _cheapestWay(
      String start, String target, Map<String, List<Step>> links) {
    final cost = <String, double>{start: 0};
    final before = <String, String>{};
    final done = <String>{};
    while (true) {
      String? at;
      for (final MapEntry(:key, :value) in cost.entries) {
        if (!done.contains(key) && (at == null || value < cost[at]!)) {
          at = key;
        }
      }
      if (at == null) return null;
      if (at == target) break;
      done.add(at);
      for (final (to, _, c) in links[at] ?? const <Step>[]) {
        final next = cost[at]! + c;
        if (next < (cost[to] ?? double.infinity)) {
          cost[to] = next;
          before[to] = at;
        }
      }
    }
    final hops = <String>[];
    for (var h = before[target]; h != null; h = before[h]) {
      hops.insert(0, h);
    }
    return hops;
  }

  /// This radio's outgoing repeater in use (null with none: a new radio,
  /// or its row is gone), whether it is in doubt, and whether it is silent.
  StartState startState() {
    final self = _evidence.self;
    const none = (inUse: null, inDoubt: false, silent: false);
    if (self == null) return none;
    final now = _arrivalMillis;
    final inUse = _startAt(self, now);
    final e = _evidence.entries[(self, inUse)];
    if (e == null) return none;
    return (
      inUse: inUse,
      inDoubt: _startRule(now).inDoubt(e),
      // An offline one starts nothing either (dm-rules.md, "Offline
      // repeaters").
      silent: _silent(e, now) || _offlineNow(now).contains(inUse),
    );
  }

  /// What a try whose route starts at [first] does before it goes now
  /// ([tryStartOf]). [first]: null for a try that starts at no repeater of
  /// its own, a flood planned because none may start a route now.
  TryStart tryStart(String? first) =>
      tryStartOf(startState(), first?.toUpperCase(), inDoubt);

  /// What a try whose route starts at [first] does before it goes, by this
  /// radio's start [state] and which repeaters are [inDoubt] (dm-rules.md,
  /// "Doubt", and section 2, "A Discover before a try"): it goes only from a
  /// start a repeater proved itself at, the one in use neither in doubt nor
  /// silent or one behind it not in doubt; otherwise it asks first. The one
  /// rule a try, a waiting message's wake and a quick reroute follow (owner,
  /// 2026-12-18: "wake only from a proved start").
  static TryStart tryStartOf(
      StartState state, String? first, bool Function(String hash) inDoubt) {
    if (first != null && first != state.inUse && inDoubt(first)) {
      return TryStart.backupInDoubt;
    }
    if (state.inUse == null || state.silent) return TryStart.noStart;
    if (first != null && state.inDoubt) return TryStart.inUseInDoubt;
    return TryStart.proved;
  }

  /// The repeaters a route may start at now, in the order they are
  /// searched ([_starts]).
  List<String> startOrder() {
    final self = _evidence.self;
    if (self == null) return const [];
    return [
      for (final group in _starts(self, _arrivalMillis).groups)
        for (final c in group) c.repeaterHash
    ];
  }

  /// Whether a route the radio stores may start at [repeaterHash]: the one
  /// in use, or one that proved it hears this radio after it last did.
  /// Silence alone moves no stored route (dm-rules.md, "Doubt").
  bool mayStartRoutes(String repeaterHash) {
    final self = _evidence.self;
    if (self == null) return false;
    final now = _arrivalMillis;
    final hash = repeaterHash.toUpperCase();
    if (_offlineNow(now).contains(hash)) return false;
    final current = _evidence.entries[(self, _startAt(self, now))];
    final e = _evidence.entries[(self, hash)];
    if (current == null || e == null) return false;
    return e == current || _startRule(now).after(e, current);
  }

  /// Whether [repeaterHash] is offline now ([_offlineNow]).
  bool isOffline(String repeaterHash) =>
      _offlineNow(_arrivalMillis).contains(repeaterHash.toUpperCase());

  /// The repeater [contactPubkey]'s end in use is: the first to show it is
  /// theirs, until another shows after it with a better share, or it is in
  /// doubt (dm-rules.md, "Where a route may end").
  String? endInUse(String contactPubkey) =>
      _evidence.inUseOf(contactPubkey.toLowerCase());

  /// Why [c], one of my proven doorsteps, may not start a route right now,
  /// or null when it may: it is a moving repeater that has not proved it
  /// hears me lately ([PathGraphConfig.mobileFreshMinutes]).
  FloodReason? doorstepHold(Candidate c, {int? now}) {
    final self = _evidence.self;
    if (self == null || !c.isSelf || !c.proven) return null;
    now ??= _arrivalMillis;
    if (_staleMoving(c, now, byProof: true)) return FloodReason.doorstepsMoving;
    return null;
  }

  /// A contact's route end may be a doorstep proven by a delivery or one
  /// merely heard carrying their traffic: a repeater that hears a
  /// handheld reaches it (first-hop symmetry, 2026-09-25). Only rows
  /// that are neither — e.g. a DIRECT row minted by a delivered
  /// empty-path send — stay out. How long ago they were last heard by one
  /// takes none out, on a moving repeater too: only news from them moves an
  /// end (dm-rules.md, "What decides nothing"). The links to a moving
  /// repeater still count only while fresh ([PathFinder.links]).
  List<Candidate>? _ingressCandidates(String contactPubkey) {
    final all =
        _evidence.candidatesFor(contactPubkey.toLowerCase(), isSelf: false);
    if (all.isEmpty) return null;
    return _provenOnly ? all.where((c) => c.proven || c.heard).toList() : all;
  }

  int get _mobileFreshMs => (config.mobileFreshMinutes * 60 * 1000).round();

  /// Repeaters whose moving tag acts on routing right now.
  Set<String> _movingNow(int now) => {
        for (final e in _store.nodes.entries)
          if (movingStatusOf(e.value, config, now)?.acts ?? false) e.key,
      };

  /// Every link usable at [now] ([PathFinder.links]).
  Map<String, List<Step>> _links(int now) =>
      PathFinder(estimator.config, estimator).links(
          edges: _store.edges,
          nowMillis: now,
          moving: _movingNow(now),
          offline: _offlineNow(now));

  /// Told when a repeater goes offline or comes back: its code, whether it
  /// is offline now, how much listening it has gone unseen for, and when
  /// it was last seen (arrival millis).
  void Function(String hash,
      {required bool offline,
      required int unseenListenedMs,
      int? lastSeen})? onOffline;

  // The repeaters offline at the last search; null before the first.
  Set<String>? _offline;

  /// The repeaters offline at [now]: this radio has listened
  /// [PathGraphConfig.offlineAfterHours] without seeing them (dm-rules.md,
  /// "Offline repeaters"). None starts, carries or ends a route, their
  /// newest list's included, until it is seen again. Worked out for each
  /// search, as [_movingNow] is.
  Set<String> _offlineNow(int now) {
    final listened = _store.listening.at(now);
    final limit = (config.offlineAfterHours * 60 * 60 * 1000).round();
    int unseen(NodeState n) => listened - (n.seenListened ?? listened);
    final offline = {
      for (final MapEntry(key: hash, value: n) in _store.nodes.entries)
        if (unseen(n) >= limit) hash,
    };
    final before = _offline;
    _offline = offline;
    final told = onOffline;
    if (before != null && told != null) {
      for (final (hash, now) in [
        for (final h in offline.difference(before)) (h, true),
        // One the clean-up or a clear deleted did not come back.
        for (final h in before.difference(offline))
          if (_store.nodes.containsKey(h)) (h, false),
      ]) {
        final n = _store.nodes[hash];
        told(hash,
            offline: now,
            unseenListenedMs: n == null ? 0 : unseen(n),
            lastSeen: n?.lastHeard);
      }
    }
    return offline;
  }

  /// [c] sits on a moving repeater and was last refreshed longer ago than
  /// [PathGraphConfig.mobileFreshMinutes]: by its last proof when
  /// [byProof] (my end stays proven-only), else by its last sighting. My
  /// own row for one riding with me never goes stale.
  bool _staleMoving(Candidate c, int now, {bool byProof = false}) {
    final node = _store.nodes[c.repeaterHash];
    final status = node == null ? null : movingStatusOf(node, config, now);
    if (status == null || !status.acts) return false;
    if (c.isSelf && status.withMe) return false;
    final at = byProof ? (c.provenAt ?? 0) : c.lastSeen;
    return now - at > _mobileFreshMs;
  }

  /// [rows] less those on a moving repeater gone stale and those on one
  /// offline ([_offlineNow]).
  List<Candidate> _freshRows(List<Candidate> rows, int now) {
    final offline = _offlineNow(now);
    return rows
        .where((c) =>
            !_staleMoving(c, now) && !offline.contains(c.repeaterHash))
        .toList();
  }

  /// Of the repeaters this radio hears [rows], the ones it hears
  /// regularly: at least [_regularShare] of the one it hears most. A way
  /// back from a repeater ends at one of them, never at one caught now
  /// and then at the edge of reception (owner, 2026-12-18: a trace to
  /// AA77 planned "AA77 straight to me" on a -3 dB link heard 4,741
  /// times, while A277 was heard 165,991 times at +12 dB and AA77 -> A277
  /// 11,656 times; it never answered).
  static List<Candidate> _regularlyHeard(List<Candidate> rows) {
    if (rows.isEmpty) return rows;
    final top = rows.map((c) => c.weight).reduce(math.max);
    return [
      for (final c in rows)
        if (c.weight >= top * _regularShare) c,
    ];
  }

  /// [_regularlyHeard]'s share of the most heard repeater.
  static const double _regularShare = 0.1;

  RouteResult _toResult(RouteFound route) => RouteResult(
        _hopsToBytes(route.hops),
        route.estDelivery,
        hopProbabilities: route.hopProbabilities,
        egressProven: route.egressProven,
        ingressProven: route.ingressProven,
      );

  static Candidate _selfTarget(String repeaterHash) =>
      Candidate(repeaterHash.toUpperCase(), 1e9, EvidenceTier.proven,
          proven: true, share: 1);

  Uint8List _hopsToBytes(List<String> hops) {
    final bytes = Uint8List(hops.length * hashWidthBytes);
    for (var i = 0; i < hops.length; i++) {
      for (var b = 0; b < hashWidthBytes; b++) {
        bytes[i * hashWidthBytes + b] =
            int.parse(hops[i].substring(b * 2, b * 2 + 2), radix: 16);
      }
    }
    return bytes;
  }

  /// Up to [count] routes a message tries after its best one, in the
  /// chooser's order ([findRoutes]).
  List<RouteResult> findAlternatives(String contactPubkey, {int count = 3}) =>
      findRoutes(contactPubkey, count: count).alternatives;

  /// Alternatives with a repeater itself as the destination.
  List<RouteResult> findAlternativesToRepeater(String repeaterHash,
          {int count = 3}) =>
      _alternatives((_) => [_selfTarget(repeaterHash)], count);

  List<RouteResult> _alternatives(
      List<Candidate> Function(int now) ingressFor, int count) {
    final now = _arrivalMillis;
    final self = _evidence.self;
    if (self == null) return const [];
    return _divergentRoutes(
      egress: [..._starts(self, now).groups.expand((group) => group)],
      ingress: ingressFor(now),
      count: count,
      now: now,
    );
  }

  List<RouteResult> _divergentRoutes({
    required List<Candidate> egress,
    required List<Candidate> ingress,
    required int count,
    required int now,
  }) {
    if (egress.isEmpty || ingress.isEmpty) return const [];
    egress = List.of(egress);
    ingress = List.of(ingress);

    final finder = PathFinder(estimator.config, estimator);
    final adjacency = _links(now);
    final penalties = <(String, String), double>{};
    final results = <RouteResult>[];
    final seen = <String>{};
    for (var i = 0; i < count * 2 && results.length < count; i++) {
      final route = finder.search(
        egress: egress,
        ingress: ingress,
        edges: _store.edges,
        nowMillis: now,
        penalties: penalties,
        adjacency: adjacency,
      );
      if (route == null) break;
      final key = route.hops.join('>');
      if (seen.add(key)) results.add(_toResult(route));
      if (route.hops.length == 1) {
        // A one-hop route has no edge to penalise: the next search would
        // find it again. Take the hop off whichever end has others.
        final hop = route.hops.single;
        bool drop(List<Candidate> end) =>
            end.length > 1 &&
            (end..removeWhere((c) => c.repeaterHash == hop)).isNotEmpty;
        if (!drop(ingress) && !drop(egress)) break;
        continue;
      }
      for (var h = 0; h < route.hops.length - 1; h++) {
        final k = (route.hops[h], route.hops[h + 1]);
        penalties[k] = (penalties[k] ?? 0) + 1.4; // ≈ ×4 in probability
      }
    }
    return results;
  }

  /// The confidence the router prices a route's first or last repeater at
  /// (UI/debug): an outgoing repeater of mine at the share of its record, a
  /// contact's at the level their newest list gave it, else at its share
  /// ([PathFinder.confidence]).
  double doorstepConfidence(Candidate c) =>
      PathFinder(estimator.config, estimator).confidence(c);

  /// The outgoing repeaters of the connected radio (UI/debug): the one in
  /// use, then the rest of [startOrder], then the others, best share
  /// first, of equal shares the first to prove itself first (the rule's
  /// order): how often it is heard orders none (dm-rules.md, "Who else may
  /// start a route"). With [heardSince], only those heard or proved since
  /// then, and the ones that may start a route.
  List<Candidate> egressCandidates({int? heardSince}) {
    final self = _evidence.self;
    if (self == null) return const [];
    final now = _arrivalMillis;
    final starts = _starts(self, now);
    final inUse = _evidence.inUseOf(self);
    final rank = <String, int>{};
    for (final hash in [
      if (inUse != null) inUse,
      for (final group in starts.groups)
        for (final c in group) c.repeaterHash,
      ..._startRule(now).order(inUse, _evidence.rowsOf(self), before: true),
    ]) {
      rank.putIfAbsent(hash, () => rank.length);
    }
    return [
      for (final c in starts.mine)
        // Its last sighting is when it was last heard or proved.
        if (heardSince == null ||
            rank.containsKey(c.repeaterHash) ||
            c.lastSeen >= heardSince)
          c
    ]..sort((a, b) {
        final ra = rank[a.repeaterHash] ?? rank.length;
        final rb = rank[b.repeaterHash] ?? rank.length;
        if (ra != rb) return ra.compareTo(rb);
        final s = b.share.compareTo(a.share);
        return s != 0 ? s : a.repeaterHash.compareTo(b.repeaterHash);
      });
  }

  /// The repeaters this radio hears best where it is now, the best first,
  /// [max] at most: what a MeshTrax DM or ACK tells the other phone, the
  /// end of every route to this radio, which only it knows (owner,
  /// 2026-12-01; dm-rules.md, "What each packet carries"). It hears one now
  /// when it heard it in the last [PathGraphConfig.hearsBestMinutes] and,
  /// once any repeater was heard in the last
  /// [PathGraphConfig.heardNowMinutes], rule 2's test of where this radio
  /// is, only when it heard that one in those minutes too. One whose level,
  /// in whole dB as the packet carries it, is no better than
  /// [PathGraphConfig.snrZeroQualityDb] (-17.6 reads -18), which the other
  /// phone rates useless, is left off. Hearing alone decides: the repeaters that hear
  /// this radio go in no packet.
  List<Candidate> hearsBest(int max) {
    final now = _arrivalMillis;
    final since = now - (config.hearsBestMinutes * 60 * 1000).round();
    final lately = now - (config.heardNowMinutes * 60 * 1000).round();
    final recent = [
      // However faded its proof: this list is of hearing alone (review,
      // 2026-12-12: AA77, heard at +12 dB, was left off it).
      for (final c in egressCandidates(heardSince: since))
        if (c.repeaterHash != directHash &&
            c.heard &&
            // However lately proved: a proof since does not make an old
            // hearing new.
            (c.lastHeardAt ?? -1) >= since)
          c,
    ];
    // Simulator, 2026-12-18: after Bob stopped hearing C8E6, every ACK of
    // his named it first at its last +12 dB for 11 minutes, and every route
    // to him ended where he could not hear it.
    final anyLately = recent.any((c) => c.lastHeardAt! >= lately);
    return ([
      for (final c in recent)
        if ((!anyLately || c.lastHeardAt! >= lately) &&
            // As the list carries it, in whole dB.
            (c.downlinkSnr == null ||
                c.downlinkSnr!.round() > config.snrZeroQualityDb))
          c,
    ]..sort((a, b) => (b.downlinkSnr ?? -99).compareTo(a.downlinkSnr ?? -99)))
        .take(max)
        .toList();
  }

  /// Contacts that have at least one ingress entry — i.e. targets
  /// `findPath` can actually reason about (UI/debug).
  List<String> contactsWithIngress() {
    return _evidence.entries.keys
        .map((k) => k.$1)
        .where((owner) => !EvidenceStore.isOwnRows(owner))
        .toSet()
        .toList();
  }

  /// A contact's repeaters (UI/debug): their end in use, then the others,
  /// best share first, of equal shares in the order they are tried
  /// ([_endOrder]): how often they were heard orders none.
  List<Candidate> ingressCandidates(String contactPubkey) {
    contactPubkey = contactPubkey.toLowerCase();
    final order = _endOrder(contactPubkey);
    int rank(Candidate c) {
      final i = order.indexOf(c.repeaterHash);
      return i < 0 ? order.length : i;
    }

    return _evidence.candidatesFor(contactPubkey, isSelf: false)
      ..sort((a, b) {
        if (a.inUse != b.inUse) return a.inUse ? -1 : 1;
        final s = b.share.compareTo(a.share);
        if (s != 0) return s;
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : a.repeaterHash.compareTo(b.repeaterHash);
      });
  }

  /// Staleness sweep: forget idle unconfirmed hearsay past the policy's
  /// age gate, drop stale position tags (row survives, coordinate goes),
  /// and enforce the growth caps. Infrastructure — attempt-counted or
  /// traced edges — is never aged out by idleness. Cheap; run on
  /// connect and daily. The report is for the UI: silent deletion of a
  /// user's learned map would be the wrong kind of surprise.
  RetentionReport sweepStale(
      {RetentionPolicy policy = const RetentionPolicy()}) {
    final report = Retention(_store, _evidence, _estimator, _places)
        .sweep(_arrivalMillis, policy);
    if (!report.isEmpty) _scheduleFlush();
    return report;
  }

  /// The privacy escape hatch ("Clear learned data"): wipes everything
  /// this radio learned — nodes, edges, counters, contact ingress,
  /// position tags. The graph relearns from the next packet. Flushes
  /// immediately.
  Future<void> clearLearnedData() async {
    Retention(_store, _evidence, _estimator, _places).clearLearnedData();
    _startSettledAt.clear();
    _clearWayBack();
    _observationsApplied = 0;
    _droppedNarrow = 0;
    _linksHeld = 0;
    _heldLinks.clear();
    await flush();
  }

  static String _isoFromMillis(int millis) =>
      DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true)
          .toIso8601String();

  /// This radio's observations as a meshtrax-graph-v2 document, ready to
  /// hand to another collector.
  ///
  /// **Repeater topology only.** The export carries directed links
  /// between forwarding nodes and the public advert metadata of the
  /// nodes those links touch — nothing else. Contact ingress lists are
  /// never exported (they are a position-tagged log of who I talked to
  /// and where I stood), nor is the contact mirror, nor my own identity
  /// or doorstep. A node appears only if a link references it, so the
  /// document cannot name a node I merely heard about.
  ///
  /// Everything in the graph was observed by this radio, so every edge
  /// with evidence is exported. Nothing is ever imported back: the graph
  /// learns only from the air, and a session checkpoint is the backup.
  Map<String, dynamic> exportGraph({
    String? regionHint,
    String collector = 'meshtrax',
  }) {
    final links = <Map<String, dynamic>>[];
    final referenced = <String>{};

    for (final entry in _store.edges.entries) {
      final e = entry.value;
      if (!_estimator.hasEvidence(e)) continue;
      final (from, to) = entry.key;
      referenced
        ..add(from)
        ..add(to);
      links.add({
        'source': from,
        'target': to,
        'observations': e.obsCount,
        if (e.measuredSnr != null) 'measured_snr': e.measuredSnr,
        'trace_confirmed': e.measuredSnr != null,
        if (e.n > 0) 'delivered': e.s,
        if (e.n > 0) 'attempts': e.n,
        if (e.lastObserved != null)
          'last_observed': _isoFromMillis(e.lastObserved!),
        if (e.firstObserved != null)
          'first_observed': _isoFromMillis(e.firstObserved!),
      });
    }

    final nodes = <Map<String, dynamic>>[];
    final offline = _offlineNow(_arrivalMillis);
    final listened = _store.listening.at(_arrivalMillis);
    for (final hash in referenced.toList()..sort()) {
      final n = _store.nodes[hash];
      final seen = n?.seenListened;
      nodes.add({
        'id': hash,
        if (n?.pubkey != null) 'pubkey': n!.pubkey,
        if (n?.name != null) 'name': n!.name,
        if (n?.role != null) 'role': n!.role,
        if (n?.lat != null) 'lat': n!.lat,
        if (n?.lon != null) 'lon': n!.lon,
        if (n?.lastHeard != null) 'last_heard': _isoFromMillis(n!.lastHeard!),
        if (offline.contains(hash)) 'offline': true,
        if (seen != null)
          'unseen_listening_h':
              ((listened - seen) / Duration.millisecondsPerHour * 10).round() /
                  10,
      });
    }

    return {
      'format': 'meshtrax-graph-v2',
      'directed': true,
      'multigraph': false,
      'graph': {
        'generated_at': _isoFromMillis(_arrivalMillis),
        'collector': collector,
        if (mesh != null) 'mesh': mesh!.toJson(),
        if (regionHint != null) 'region_hint': regionHint,
        'hash_width': hashWidthBytes,
      },
      'nodes': nodes,
      'links': links,
    };
  }

  static const _sessionFormat = 'meshtrax-path-graph-session-v1';

  /// A complete private checkpoint of everything the module holds.
  ///
  /// This is NOT [exportGraph]. Export is the shareable file and
  /// withholds contact ingress, the contact mirror, my identity and my
  /// doorstep by design. A session carries all of it, plus the in-memory
  /// hub counters, so a restore lands exactly where the save left off.
  /// It is the backup of what this radio learned. Keep it local —
  /// sharing one hands over a position-tagged log of who this radio
  /// talks to.
  ///
  /// Timestamps are raw arrival millis, not wire times: a session is a
  /// machine checkpoint, and converting them would only lose precision.
  ///
  /// Ordinary restarts do not need this — state persists in the
  /// database. It exists to checkpoint before an experiment and roll
  /// back after one.
  /// [includePlaces]: also the areas this radio has been heard in (the
  /// user is asked first; they are a coarse history of where it went).
  Map<String, dynamic> saveSession({bool includePlaces = false}) {
    return {
      'format': _sessionFormat,
      'private': true,
      _trafficFadedKey: true,
      'saved_at': _isoFromMillis(_arrivalMillis),
      'hash_width': hashWidthBytes,
      if (mesh != null) 'mesh': mesh!.toJson(),
      'self': {'pubkey': _selfPubkey, 'stride': _selfStride},
      _listenedMsKey: _store.listening.ms,
      _listeningDaysKey: _listeningDaysJson,
      'counters': {
        'observations_applied': _observationsApplied,
        'dropped_narrow': _droppedNarrow,
        'links_held': _linksHeld,
      },
      if (includePlaces && _places.rows.isNotEmpty) 'places': _places.toJson(),
      'nodes': [
        for (final e in _store.nodes.entries)
          {
            'hash': e.key,
            'source': e.value.source.name,
            if (e.value.name != null) 'name': e.value.name,
            if (e.value.role != null) 'role': e.value.role,
            if (e.value.lat != null) 'lat': e.value.lat,
            if (e.value.lon != null) 'lon': e.value.lon,
            if (e.value.lastHeard != null) 'last_heard': e.value.lastHeard,
            if (e.value.pubkey != null) 'pubkey': e.value.pubkey,
            if (e.value.movedAt != null) 'moved_at': e.value.movedAt,
            if (e.value.movingOverride != null)
              'moving_override': e.value.movingOverride!.name,
            if (e.value.autoMovingAt != null)
              'auto_moving_at': e.value.autoMovingAt,
            if (e.value.autoRidesWithMeAt != null)
              'auto_rides_with_me_at': e.value.autoRidesWithMeAt,
            if (e.value.seenListened != null)
              'seen_listened': e.value.seenListened,
          }
      ],
      'edges': [
        for (final e in _store.edges.entries)
          {
            'from': e.key.$1,
            'to': e.key.$2,
            'source': e.value.source,
            's': e.value.s,
            'n': e.value.n,
            'fail_weight': e.value.failWeight,
            if (e.value.lastFailed != null) 'last_failed': e.value.lastFailed,
            'traffic_weight': e.value.trafficWeight,
            'obs_count': e.value.obsCount,
            if (e.value.lastObserved != null)
              'last_observed': e.value.lastObserved,
            if (e.value.measuredSnr != null)
              'measured_snr': e.value.measuredSnr,
            if (e.value.firstObserved != null)
              'first_observed': e.value.firstObserved,
          }
      ],
      'ingress': [
        for (final e in _evidence.entries.entries)
          {
            'owner': e.key.$1,
            'repeater': e.key.$2,
            'weight': e.value.weight,
            'last_seen': e.value.lastSeen,
            'tier': e.value.tier.name,
            if (e.value.provenAt != null) 'proven_at': e.value.provenAt,
            if (e.value.uplinkSnr != null) 'uplink_snr': e.value.uplinkSnr,
            if (e.value.downlinkSnr != null)
              'downlink_snr': e.value.downlinkSnr,
            'final_count': e.value.finalCount,
            'penultimate_count': e.value.penultimateCount,
            'proven_count': e.value.provenCount,
            if (e.value.lastHeardAt != null)
              'last_heard_at': e.value.lastHeardAt,
            if (e.value.failedSinceProof != 0)
              'failed_since_proof': e.value.failedSinceProof,
            if (e.value.carried != 0) 'carried': e.value.carried,
            if (e.value.notHeard != 0) 'not_heard': e.value.notHeard,
            if (e.value.showings != 0) 'showings': e.value.showings,
            if (e.value.shownAt != null) 'shown_at': e.value.shownAt,
            if (!e.value.fromBefore) 'in_use': e.value.inUse,
            if (e.value.filed != 0) 'filed': e.value.filed,
            if (e.value.listRank != null) 'list_rank': e.value.listRank,
          }
      ],
      'contacts': [
        for (final e in _evidence.knownContacts.entries)
          {
            'pubkey': e.key,
            'name': e.value.name,
            'last_refreshed': e.value.lastRefreshed,
          }
      ],
    };
  }

  /// Restores a [saveSession] checkpoint, **replacing** everything the
  /// module currently holds — memory and database both. Throws
  /// [FormatException] on anything else.
  Future<void> loadSession(Map<String, dynamic> document) async {
    if (document['format'] != _sessionFormat) {
      throw FormatException(
          'not a $_sessionFormat document (got ${document['format']})');
    }
    // Checkpoints from before the stamp existed were all width-2.
    final docWidth = (document['hash_width'] as num?)?.toInt() ?? 2;
    if (docWidth != hashWidthBytes) {
      throw FormatException(
          'checkpoint was saved at hash width $docWidth, this graph runs '
          'at $hashWidthBytes — widths cannot mix');
    }
    // Checkpoints from before meshes were stamped carry no mesh and are
    // taken on trust; a stamped one must match, since the same codes name
    // other repeaters on another preset.
    final docMesh = MeshId.fromJson(document['mesh']);
    if (docMesh != null && mesh != null && docMesh != mesh) {
      throw FormatException(
          'backup is from another mesh ($docMesh); this graph is for $mesh');
    }
    // Parse everything before touching anything: one bad row must not
    // leave the graph wiped and the restore failed.
    final nodes = <String, NodeState>{};
    final edges = <(String, String), EdgeState>{};
    final ingress = <(String, String), IngressEntry>{};
    final contacts = <String, ({String name, int lastRefreshed})>{};
    final Map<(String, String, String), PlaceRow> places;
    final List<(int, int)> listeningDays;
    final int? listenedMs;
    final DateTime? savedAt;
    final String? selfPubkey;
    final int selfStride;
    final int observationsApplied;
    final int droppedNarrow;
    final int linksHeld;
    try {
      for (final raw in (document['nodes'] as List?) ?? const []) {
        final n = raw as Map;
        // Checkpoints from before imports were removed may carry
        // 'imported' nodes; they are plain observed nodes now.
        nodes[n['hash'] as String] = NodeState(
          source: n['source'] == 'advert' ? NodeSource.advert : NodeSource.observed,
          name: n['name'] as String?,
          role: n['role'] as String?,
          lat: (n['lat'] as num?)?.toDouble(),
          lon: (n['lon'] as num?)?.toDouble(),
          lastHeard: (n['last_heard'] as num?)?.toInt(),
          pubkey: n['pubkey'] as String?,
          movedAt: (n['moved_at'] as num?)?.toInt(),
          movingOverride: MovingOverride.values
              .where((v) => v.name == n['moving_override'])
              .firstOrNull,
          autoMovingAt: (n['auto_moving_at'] as num?)?.toInt(),
          autoRidesWithMeAt: (n['auto_rides_with_me_at'] as num?)?.toInt(),
          seenListened: (n['seen_listened'] as num?)?.toInt(),
        );
      }
      for (final raw in (document['edges'] as List?) ?? const []) {
        final e = raw as Map;
        final s = (e['s'] as num?)?.toInt() ?? 0;
        final n = (e['n'] as num?)?.toInt() ?? 0;
        // A checkpoint from before failures faded: the v13 migration's
        // rule, its failures start fading from the last sighting.
        final legacy = !e.containsKey('fail_weight');
        edges[(e['from'] as String, e['to'] as String)] =
            EdgeState(
                source: e['source'] as String? ?? 'observed',
                firstObserved: (e['first_observed'] as num?)?.toInt())
              ..s = s
              ..n = n
              ..failWeight = legacy
                  ? (n - s).toDouble()
                  : (e['fail_weight'] as num).toDouble()
              ..lastFailed = legacy && n > s
                  ? (e['last_observed'] as num?)?.toInt()
                  : (e['last_failed'] as num?)?.toInt()
              ..trafficWeight = (e['traffic_weight'] as num?)?.toDouble() ?? 0
              ..obsCount = (e['obs_count'] as num?)?.toInt() ?? 0
              ..lastObserved = (e['last_observed'] as num?)?.toInt()
              ..measuredSnr = (e['measured_snr'] as num?)?.toDouble();
        // A checkpoint from before sightings faded as they were added.
        if (document[_trafficFadedKey] != true) {
          edges[(e['from'] as String, e['to'] as String)]!
              .fadeLifetimeCount(config.trafficHalfLifeHours);
        }
      }
      for (final raw in (document['ingress'] as List?) ?? const []) {
        final i = raw as Map;
        ingress[(i['owner'] as String, i['repeater'] as String)] =
            IngressEntry(
          weight: (i['weight'] as num).toDouble(),
          lastSeen: (i['last_seen'] as num).toInt(),
          tier: EvidenceTier.values.byName(i['tier'] as String),
        )
              ..provenAt = (i['proven_at'] as num?)?.toInt()
              ..uplinkSnr = (i['uplink_snr'] as num?)?.toDouble()
              ..downlinkSnr = (i['downlink_snr'] as num?)?.toDouble()
              ..finalCount = (i['final_count'] as num?)?.toInt() ?? 0
              ..penultimateCount = (i['penultimate_count'] as num?)?.toInt() ?? 0
              // A checkpoint from before the count: a proven row was proven
              // at least once.
              ..provenCount = (i['proven_count'] as num?)?.toInt() ??
                  (i['proven_at'] == null ? 0 : 1)
              ..lastHeardAt = (i['last_heard_at'] as num?)?.toInt()
              ..failedSinceProof =
                  (i['failed_since_proof'] as num?)?.toInt() ?? 0
              ..carried = (i['carried'] as num?)?.toDouble() ?? 0
              ..notHeard = (i['not_heard'] as num?)?.toDouble() ?? 0
              ..showings = (i['showings'] as num?)?.toInt() ?? 0
              ..shownAt = (i['shown_at'] as num?)?.toInt()
              ..inUse = i['in_use'] == true
              // A checkpoint from before the record: read as at the update.
              ..fromBefore = !i.containsKey('in_use')
              ..filed = (i['filed'] as num?)?.toInt() ?? 0
              ..listRank = (i['list_rank'] as num?)?.toInt();
      }
      for (final raw in (document['contacts'] as List?) ?? const []) {
        final c = raw as Map;
        contacts[c['pubkey'] as String] = (
          name: c['name'] as String,
          lastRefreshed: (c['last_refreshed'] as num).toInt(),
        );
      }
      places = PlaceStore.parse(document['places']);
      listenedMs = (document[_listenedMsKey] as num?)?.toInt();
      listeningDays = _listeningDaysOf(document[_listeningDaysKey]);
      savedAt = DateTime.tryParse(document['saved_at'] as String? ?? '');
      final self = (document['self'] as Map?) ?? const {};
      selfPubkey = self['pubkey'] as String?;
      selfStride = (self['stride'] as num?)?.toInt() ?? 2;
      final counters = (document['counters'] as Map?) ?? const {};
      observationsApplied =
          (counters['observations_applied'] as num?)?.toInt() ?? 0;
      droppedNarrow = (counters['dropped_narrow'] as num?)?.toInt() ??
          (counters['dropped_1byte'] as num?)?.toInt() ??
          0;
      linksHeld = (counters['links_held'] as num?)?.toInt() ?? 0;
    } on TypeError catch (e) {
      throw FormatException('bad row in checkpoint: $e');
    } on ArgumentError catch (e) {
      throw FormatException('bad row in checkpoint: $e');
    }

    _flushTimer?.cancel();
    _flushTimer = null;
    await _store.clear();
    await _evidence.clear();
    _knownSince = null;
    _strangerNovelty.clear();
    _riderNovelty.clear();
    _vetoToldAt.clear();
    _heldLinks.clear();
    _store.nodes.addAll(nodes);
    _store.edges.addAll(edges);
    _evidence.restore(ingress, contacts);
    // One saved without the listening clock is read as at the update, as
    // last fed when it was saved (else when it last heard a repeater): the
    // time since is no listening.
    if (listenedMs case final ms?) {
      _store.listening
        ..ms = ms
        ..dirty = true;
      _setListeningDays(listeningDays);
    } else {
      final lastHeard = nodes.values
          .map((n) => n.lastHeard)
          .nonNulls
          .fold<int?>(null, (a, b) => a == null || b > a ? b : a);
      _seedListening(
          savedAt?.millisecondsSinceEpoch ?? lastHeard ?? _arrivalMillis);
    }
    _offline = null;

    // The live radio's identity wins: a checkpoint from another radio,
    // or saved at another stride, must not become it. Without a radio
    // (bench, offline) the checkpoint's is all there is.
    if (selfPubkey != null && _selfPubkey == null) {
      setRadioIdentity(selfPubkey, selfStride);
    }
    _observationsApplied = observationsApplied;
    _droppedNarrow = droppedNarrow;
    _linksHeld = linksHeld;
    // A checkpoint saved without its areas restores none: the file is
    // the whole of what the graph then knows.
    _places.replaceAll(places);

    _store.markAllDirty();
    _evidence.markAllDirty();
    _store.normalizeKeys();
    _evidence.normalizeKeys();
    if (_selfPubkey case final radio?) _evidence.adoptOwnRows(radio);
    _startSettledAt.clear();
    _clearWayBack();
    await flush();
  }

  /// The way to this contact, by these rules, the first that applies
  /// (dm-rules.md, section 1):
  /// 1. direct: they were heard with no repeater between us lately
  ///    ([PathGraphConfig.directFreshMinutes]) and no send that way has
  ///    failed since;
  /// 2. flood, for a contact whose own radio answers, when the way back it
  ///    stored ends where this radio no longer is ([_wayBackLeftBehind]);
  /// 3. the graph's route from a repeater that may start one, the first of
  ///    the chooser's order ([_ladder]);
  /// 4. flood.
  ///
  /// [oneChance]: a standard DM only their radio opens, from its last
  /// repeater's copy: no route is left off for passing an end of theirs,
  /// and none goes by another of them for a second chance (dm-rules.md,
  /// "Two chances").
  PathResult findPath(String contactPubkey, {bool oneChance = false}) =>
      findRoutes(contactPubkey, count: 0, oneChance: oneChance).best;

  /// [findPath], and up to [count] routes a message tries after it, in the
  /// chooser's order ([_ladder]), at one instant over one link map.
  /// [oneChanceFor]: whether a route of that many bytes makes a standard DM
  /// too long for their phone to open on its way, so it has one chance:
  /// decided for each route (dm-rules.md, "Two chances"). [oneChance]: one
  /// chance on every route.
  /// Building the map from every edge is most of what a search costs, and
  /// the stored-route keeper asks for both, for every recent contact, once
  /// a minute (phone profile 2026-11-05: 250–300 ms a pass, mostly maps).
  ({PathResult best, List<RouteResult> alternatives}) findRoutes(
      String contactPubkey,
      {int count = 3,
      bool oneChance = false,
      bool Function(int routeBytes)? oneChanceFor}) {
    final key = contactPubkey.toLowerCase();
    final now = _arrivalMillis;
    final self = _evidence.self;
    final rows = _ingressCandidates(key);
    final ends = rows == null ? null : _ends(key, rows, _offlineNow(now));
    final starts = self == null ? null : _starts(self, now);
    // Rules 1 and 2, and what leaves rule 3 nothing to search.
    final PathResult? before;
    if (_evidence.hasFreshDirect(key, now)) {
      // Rule 1. Their packet arriving with no hops is the same symmetric
      // evidence as a delivered empty-path send.
      before = const PathResult.direct();
    } else if (self == null) {
      before = const PathResult.flood(FloodReason.noEvidence);
    } else if (_wayBackLeftBehind(self, key, now)) {
      before = const PathResult.flood(FloodReason.wayBackLeftBehind);
    } else if (rows == null) {
      before = const PathResult.flood(FloodReason.noEvidence);
    } else if (starts!.groups.isEmpty) {
      before = PathResult.flood(starts.gate);
    } else if (ends!.isEmpty) {
      // Rows of theirs, and none may end a route ([_ends]).
      before = const PathResult.flood(FloodReason.noProvenEndpoint);
    } else {
      before = null;
    }
    // Rule 3, and the routes a message tries after the best.
    final routes =
        rows == null || starts == null || (before != null && count == 0)
            ? const <RouteResult>[]
            : _ladder(key, rows, ends!, starts.groups, now,
                    oneChanceFor:
                        oneChance ? (_) => true : oneChanceFor ?? (_) => false)
                .take(before == null ? count + 1 : count)
                .map(_toResult)
                .toList();
    // Rule 4.
    final best = before ??
        routes.firstOrNull ??
        const PathResult.flood(FloodReason.noCorridor);
    return (
      best: best,
      alternatives: [
        for (final r in routes)
          if (!identical(r, best)) r
      ].take(count).toList(),
    );
  }

  /// The routes to [key] in the order a message tries them (dm-rules.md,
  /// section 1, and section 2, "The ladder"): each group of starts in turn
  /// ([_starts]) to every end of theirs in the order the ends are tried
  /// ([_ends]), before the next group. Among the equal shares of a group
  /// the end decides, then the route: to each end, every start's route,
  /// the best first; then, from each start whose first end it is, another
  /// way to it ([_otherWay]), the best rated first, before any route to a
  /// worse end. On a route that leaves the packet short enough
  /// ([oneChanceFor] false for its bytes) their phone opens it from any
  /// repeater on the route it hears: the route may go by another end on
  /// their list ([_twoChances]), never past that fit, and a route that
  /// stops at an end of theirs lying on such a route tried before it from
  /// the same start, to a better end, is not tried: that one keeps it
  /// (owner, 2026-12-15: "leaving the last repeater off the list doesn't
  /// really accomplish anything"). [rows] are their repeaters, [ends]
  /// those that may end a route.
  Iterable<RouteFound> _ladder(String key, List<Candidate> rows,
      List<Candidate> ends, List<List<Candidate>> starts, int now,
      {required bool Function(int routeBytes) oneChanceFor}) sync* {
    bool twoChances(List<String> hops) =>
        !oneChanceFor(hops.length * hashWidthBytes);
    final finder = PathFinder(estimator.config, estimator);
    late final adjacency = _links(now);
    late final tiers = [
      for (final end in ends) [end]
    ];
    for (final group in starts) {
      // The group's best route to each end: one search.
      final firsts = finder.searchEach(
          egress: group,
          tiers: tiers,
          edges: _store.edges,
          nowMillis: now,
          adjacency: adjacency);
      // The routes tried from each start.
      final tried = <String, List<List<String>>>{};
      for (final (i, end) in ends.indexed) {
        // The starts of the group not yet searched to this end.
        final left = [...group];
        final others = <RouteFound>[];
        for (var found = firsts[i];
            found != null;
            found = left.isEmpty
                ? null
                : finder.search(
                    egress: left,
                    ingress: [end],
                    edges: _store.edges,
                    nowMillis: now,
                    adjacency: adjacency)) {
          final from = found.hops.first;
          final start = [
            for (final c in group)
              if (c.repeaterHash == from) c
          ];
          left.removeWhere((c) => c.repeaterHash == from);
          final mine = tried.putIfAbsent(from, () => []);
          if (mine.any((r) =>
              twoChances(r) &&
              r.sublist(0, r.length - 1).contains(end.repeaterHash))) {
            continue;
          }
          final longer = twoChances(found.hops)
              ? _twoChances(key, finder, found, start, rows, adjacency, now)
              : found;
          final route = twoChances(longer.hops) ? longer : found;
          yield route;
          mine.add(route.hops);
          if (mine.length > 1) continue;
          if (_otherWay(finder, start, end, route, adjacency, now)
              case final other?) {
            others.add(other);
          }
        }
        final byRating = [...others.indexed]..sort((a, b) {
            final r = b.$2.estDelivery.compareTo(a.$2.estDelivery);
            return r != 0 ? r : a.$1.compareTo(b.$1);
          });
        for (final (_, other) in byRating) {
          yield other;
          tried[other.hops.first]!.add(other.hops);
        }
      }
    }
  }

  /// The best rated route from [route]'s start to [end], its end, other
  /// than [route]: the best of the searches with one of its links barred,
  /// each in turn (Yen, 1971). The ladder's next try after a route to the
  /// end they hear best, before a route to a worse end (dm-rules.md,
  /// section 2, "The ladder"). Null when there is none, as for a route of
  /// one repeater.
  RouteFound? _otherWay(PathFinder finder, List<Candidate> start,
      Candidate end, RouteFound route, Map<String, List<Step>> adjacency,
      int now) {
    final hops = route.hops;
    RouteFound? best;
    for (var i = 0; i + 1 < hops.length; i++) {
      final other = finder.search(
        egress: start,
        ingress: [end],
        edges: _store.edges,
        nowMillis: now,
        penalties: {(hops[i], hops[i + 1]): double.infinity},
        adjacency: adjacency,
      );
      if (other != null &&
          (best == null || other.estDelivery > best.estDelivery)) {
        best = other;
      }
    }
    return best;
  }

  /// The radio's side of "I have moved" (owner, 2026-12-01; no position is
  /// asked; dm-rules.md, rule 2). A contact whose own radio answers
  /// (standard firmware, a room) sends its ACK by the way back that radio
  /// stored, which ends at [_reachedBy]. When that repeater has been
  /// neither heard nor proved for [PathGraphConfig.provenStartMinutes]
  /// while others are heard now ([_hearsAnyNow]), the radio is somewhere
  /// else: a route out would reach them and the ACK would not get back, so
  /// a flood goes first and teaches their radio the new way. Not while a
  /// routed packet of theirs reached this radio itself in the last
  /// [PathGraphConfig.wayBackWorksMinutes]: their way back works (owner,
  /// 2026-12-16). Not for a contact whose phone picks the way back itself
  /// ([setPicksOwnWayBack]), and not while nothing is known of their way
  /// back (unknown is not moved).
  bool _wayBackLeftBehind(String self, String contactPubkey, int now) {
    if (_picksOwnWayBack.contains(contactPubkey)) return false;
    final end = _reachedBy[contactPubkey];
    if (end == null || !_hearsAnyNow(self, now)) return false;
    final worked = _wayBackWorkedAt[contactPubkey];
    if (worked != null &&
        now - worked <= config.wayBackWorksMinutes * 60 * 1000) {
      return false;
    }
    final row = _evidence.entries[(self, end)];
    return row == null || _silent(row, now);
  }

  /// Whether this radio hears repeaters now, for rule 2: any repeater,
  /// proved or not, heard in the last [PathGraphConfig.heardNowMinutes]:
  /// hearing one says where this radio is (final review, 2026-12-12).
  bool _hearsAnyNow(String self, int now) {
    final since = now - (config.heardNowMinutes * 60 * 1000).round();
    return _evidence
        .rowsOf(self)
        .values
        .any((e) => (e.lastHeardAt ?? 0) >= since);
  }

  /// Hop count of their latest PATH reply's route while it is live, else
  /// null: the freshest distance to them the graph knows.
  int? liveRouteHops(String contactPubkey) {
    final live = _liveRoutes[contactPubkey.toLowerCase()];
    if (live == null) return null;
    if (_arrivalMillis - live.at > config.liveRouteMinutes * 60 * 1000) {
      return null;
    }
    return live.hops.length;
  }

  PathGraphCounters get counters => PathGraphCounters(
        observationsApplied: _observationsApplied,
        droppedNarrow: _droppedNarrow,
        linksHeld: _linksHeld,
      );
}

/// Which repeaters heard a contact's own last packets first.
class _OwnPackets {
  /// Their last few packets that carried an id, oldest first, each with the
  /// repeaters that heard one of its copies first: a copy of any of them is
  /// no new packet.
  final Map<String, Set<String>> _byId = {};
  static const int _remembered = 8;

  /// The repeaters that heard a copy of their latest packet first, in the
  /// order heard.
  Set<String> latest = {};

  /// Their end in use as their latest packet found it, the packets of
  /// theirs it had missed then, and whether that packet was routed; null
  /// once a showing of another kind closed that packet's moment.
  ({String? end, int missed, bool routed})? found;

  /// A copy of a packet of theirs, [id] (or a [copy] of their latest),
  /// that [hash] heard first: whether it is a new packet, whether [hash]
  /// shows for it, once a packet, and whether it is their latest.
  ({bool packet, bool shows, bool latest}) heard(String hash,
      {String? id, bool copy = false}) {
    final known = copy ? latest : _byId[id];
    if (known != null) {
      return (
        packet: false,
        shows: known.add(hash),
        latest: identical(known, latest),
      );
    }
    latest = {hash};
    if (id != null) {
      _byId[id] = latest;
      if (_byId.length > _remembered) _byId.remove(_byId.keys.first);
    }
    return (packet: true, shows: true, latest: true);
  }
}

/// The start in use ([PathGraph.startState]): its code, null with none;
/// whether it is in doubt; whether it is silent.
typedef StartState = ({String? inUse, bool inDoubt, bool silent});

/// What a try does before it goes from where it starts ([PathGraph.tryStart];
/// dm-rules.md, "Doubt", and section 2, "A Discover before a try").
enum TryStart {
  /// A repeater proved it hears this radio there now: the try goes.
  proved(asks: false, waits: false),

  /// No repeater is in use, or the one in use is silent: the try asks
  /// first; with no answer it goes on what the answers gave, or floods
  /// (rule 4).
  noStart(asks: true, waits: false),

  /// The one in use is in doubt and not silent: the try asks first; with
  /// no answer the one in use keeps the start, and the message waits.
  inUseInDoubt(asks: true, waits: true),

  /// The try's first repeater, behind the one in use, is in doubt: the try
  /// asks first; with no answer the message waits for that repeater's
  /// answer or the one in use's proof.
  backupInDoubt(asks: true, waits: true);

  const TryStart({required this.asks, required this.waits});

  /// It asks which repeaters hear this radio before it goes.
  final bool asks;

  /// With no answer, the message waits.
  final bool waits;
}
