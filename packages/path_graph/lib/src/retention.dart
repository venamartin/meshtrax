import 'estimator.dart';
import 'evidence.dart';
import 'graph_store.dart';
import 'place_store.dart';

/// Retention knobs. Set [maxAgeDays] to null for a permanent map.
class RetentionPolicy {
  const RetentionPolicy({
    this.maxAgeDays = 30,
    this.placeDays = 30,
    this.maxNodes = 5000,
    this.maxEdges = 20000,
  });

  /// Idle hearsay older than this is forgotten. Null disables the age
  /// pass entirely (caps still apply).
  final int? maxAgeDays;

  /// Days an area keeps remembering which repeaters heard me there.
  final int placeDays;


  final int maxNodes;
  final int maxEdges;
}

/// What one sweep removed. Surfaced in the UI — silently deleting a
/// user's learned map would be the wrong kind of surprise.
class RetentionReport {
  const RetentionReport({
    this.edgesAged = 0,
    this.nodesAged = 0,
    this.ingressAged = 0,
    this.edgesEvicted = 0,
    this.nodesEvicted = 0,
    this.placesAged = 0,
  });

  final int edgesAged;
  final int nodesAged;
  final int ingressAged;
  final int edgesEvicted;
  final int nodesEvicted;
  final int placesAged;

  int get totalRemoved =>
      edgesAged + nodesAged + ingressAged + edgesEvicted + nodesEvicted +
      placesAged;

  bool get isEmpty => totalRemoved == 0;
}

/// Staleness sweep and growth caps.
///
/// A link unseen for [RetentionPolicy.maxAgeDays] is deleted whole, one
/// once delivered on or traced too: a repeater that died stays dead, and a
/// trace or a delivery weeks before kept AD77's links in routes for 27
/// days (dm-rules.md, "The numbers" and "Offline repeaters"). A link only
/// ever failed on ages from its failure. The growth caps evict the links
/// delivered on or traced last. Rows of outgoing repeaters and of a
/// contact's ends age out the same way.
class Retention {
  const Retention(this._store, this._evidence, this._estimator, this._places);

  final GraphStore _store;
  final EvidenceStore _evidence;
  final Estimator _estimator;
  final PlaceStore _places;

  static const _dayMillis = 24 * 60 * 60 * 1000;

  static bool _edgeProtected(EdgeState e) => e.s > 0 || e.measuredSnr != null;

  RetentionReport sweep(int nowMillis, RetentionPolicy policy) {
    var edgesAged = 0, nodesAged = 0, ingressAged = 0;

    final maxAgeDays = policy.maxAgeDays;
    if (maxAgeDays != null) {
      // Counted in listening, as offline is: away, or with the app off,
      // nothing ages (dm-rules.md, "The numbers").
      final cutoff =
          _store.listening.unseenSince(nowMillis, maxAgeDays * _dayMillis);

      for (final key in _store.edges.keys.toList()) {
        final e = _store.edges[key]!;
        // A link only ever failed on has no sighting: its failure is the
        // clock, so the suspicion lives its 30 days like other hearsay.
        if ((e.lastObserved ?? e.lastFailed ?? 0) >= cutoff) continue;
        _store.removeEdge(key.$1, key.$2);
        edgesAged++;
      }

      for (final key in _evidence.entries.keys.toList()) {
        if (_evidence.entries[key]!.lastSeen >= cutoff) continue;
        _evidence.removeEntry(key);
        ingressAged++;
      }

      final referenced = _referencedNodes();
      for (final hash in _store.nodes.keys.toList()) {
        final n = _store.nodes[hash]!;
        // A repeater known from its advert ages out too; only the user's
        // word on whether it moves keeps it.
        if (n.movingOverride != null) continue;
        if (referenced.contains(hash)) continue;
        if ((n.lastHeard ?? 0) >= cutoff) continue;
        _store.removeNode(hash);
        nodesAged++;
      }
    }

    final placesAged =
        _places.sweep(nowMillis ~/ _dayMillis, policy.placeDays);

    return RetentionReport(
      placesAged: placesAged,
      edgesAged: edgesAged,
      nodesAged: nodesAged,
      ingressAged: ingressAged,
      edgesEvicted: _capEdges(nowMillis, policy.maxEdges),
      nodesEvicted: _capNodes(policy.maxNodes),
    );
  }

  Set<String> _referencedNodes() {
    final referenced = <String>{};
    for (final key in _store.edges.keys) {
      referenced
        ..add(key.$1)
        ..add(key.$2);
    }
    return referenced;
  }

  /// Backstop when the age pass cannot keep up. Unconfirmed hearsay goes
  /// first, lightest traffic first; attempt-counted and traced rows are
  /// evicted last, and only because a hard cap has to be hard.
  int _capEdges(int nowMillis, int maxEdges) {
    final over = _store.edges.length - maxEdges;
    if (over <= 0) return 0;

    final ranked = _store.edges.entries.toList()
      ..sort((a, b) {
        final pa = _edgeProtected(a.value), pb = _edgeProtected(b.value);
        if (pa != pb) return pa ? 1 : -1;
        return _estimator
            .decayedTraffic(a.value, nowMillis)
            .compareTo(_estimator.decayedTraffic(b.value, nowMillis));
      });

    for (var i = 0; i < over; i++) {
      _store.removeEdge(ranked[i].key.$1, ranked[i].key.$2);
    }
    return over;
  }

  int _capNodes(int maxNodes) {
    final over = _store.nodes.length - maxNodes;
    if (over <= 0) return 0;

    final referenced = _referencedNodes();
    // Loose nameless codes go first, linked ones next; a repeater that
    // adverted goes last, however long it has been quiet (field
    // 2026-10-22: a named repeater left while nameless codes stayed).
    int tier(String hash, NodeState n) => n.source != NodeSource.observed
        ? 2
        : referenced.contains(hash)
            ? 1
            : 0;

    final ranked = _store.nodes.entries.toList()
      ..sort((a, b) {
        final ta = tier(a.key, a.value), tb = tier(b.key, b.value);
        if (ta != tb) return ta - tb;
        return (a.value.lastHeard ?? 0).compareTo(b.value.lastHeard ?? 0);
      });

    for (var i = 0; i < over; i++) {
      _store.removeNode(ranked[i].key);
    }
    return over;
  }

  /// The privacy escape hatch: wipe everything this radio learned. The
  /// graph is only ever what the air taught it, so this is a clean
  /// slate — it relearns from the next packet.
  void clearLearnedData() {
    for (final key in _store.edges.keys.toList()) {
      _store.removeEdge(key.$1, key.$2);
    }
    for (final hash in _store.nodes.keys.toList()) {
      _store.removeNode(hash);
    }
    for (final key in _evidence.entries.keys.toList()) {
      _evidence.removeEntry(key);
    }
    _places.clear();
  }
}
