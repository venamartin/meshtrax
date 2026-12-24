import 'dart:math' as math;

import 'estimator.dart';
import 'evidence.dart';
import 'graph_store.dart';

class RouteFound {
  const RouteFound(this.hops, this.estDelivery, this.hopProbabilities,
      {required this.egressProven, required this.ingressProven});

  /// Repeater hash hex per hop, first hop = my doorstep.
  final List<String> hops;
  final double estDelivery;

  /// Calibrated p of each between-hop link, hops[i]→hops[i+1].
  final List<double> hopProbabilities;

  /// Whether each end of the route was proven in the sending direction.
  final bool egressProven;
  final bool ingressProven;
}

/// One usable step out of a repeater: where to, the link's key, its cost.
typedef Step = (String to, (String, String) key, double cost);

/// Multi-source/multi-target Dijkstra over the bidirectional-usable
/// subgraph. Candidates enter through virtual edges costed by their
/// confidence; a loud dead-end loses to a quieter candidate with a
/// real route.
class PathFinder {
  const PathFinder(this.config, this.estimator);

  final PathGraphConfig config;
  final Estimator estimator;

  /// How a route's first or last repeater is rated: one of my own outgoing
  /// repeaters by the share of its record, never by how loud it is heard
  /// (dm-rules.md, "Who else may start a route"); a contact's repeater by
  /// the level their newest list gave it, and by its share of their
  /// showings when their list does not name it ("Where a route may end").
  /// No clock decides either: how long ago a contact was last heard lowers
  /// nothing ("What decides nothing"). A level at
  /// [PathGraphConfig.snrZeroQualityDb] or below rates 0, and no route
  /// ends there: Pathfinder rates it useless, and a phone leaves such a
  /// repeater off its list (section 4, "What each packet carries").
  double confidence(Candidate c) {
    final level = c.listed ? c.uplinkSnr : null;
    return level == null ? c.share : estimator.snrQuality(level);
  }

  /// Doorstep cost: strength dominates corridor length
  /// ([PathGraphConfig.doorstepWeight]).
  double _doorstepCost(double confidence) =>
      config.doorstepWeight * -math.log(confidence);

  /// The usable links, each with its cost, by the repeater it leaves. A
  /// link heard in one direction is a link in both (owner, 2026-11-28: "A
  /// to B heard many times we have to presume B to A. If we find it fails,
  /// then it loses weight"): it is rated by the direction it is heard best
  /// in, and a send that fails over it is held against the direction it
  /// went ([Estimator.calibratedP], [Estimator.presumedP]). This replaces
  /// the rule of 2026-10-13, that a route is a chain of links each
  /// observed the way the packet will go.
  /// Quality is priced per link and per doorstep. A link touching a
  /// [moving] repeater counts only while fresh
  /// ([PathGraphConfig.mobileFreshMinutes]); one touching an [offline]
  /// repeater does not count (dm-rules.md, "Offline repeaters").
  ///
  /// Built once for a run of searches at one instant (the alternatives);
  /// each search adds its own penalties.
  Map<String, List<Step>> links({
    required Map<(String, String), EdgeState> edges,
    required int nowMillis,
    Set<String> moving = const {},
    Set<String> offline = const {},
  }) {
    final freshMs = (config.mobileFreshMinutes * 60 * 1000).round();
    final adjacency = <String, List<Step>>{};
    for (final entry in edges.entries) {
      final (from, to) = entry.key;
      if (offline.contains(from) || offline.contains(to)) continue;
      final reverse = edges[(to, from)];
      // A link touching a moving repeater counts only while one of its
      // directions is fresh.
      final heardAt = math.max(
          entry.value.lastObserved ?? 0, reverse?.lastObserved ?? 0);
      if ((moving.contains(from) || moving.contains(to)) &&
          nowMillis - heardAt > freshMs) {
        continue;
      }
      if (estimator.usable(entry.value, nowMillis, reverse: reverse)) {
        (adjacency[from] ??= []).add((
          to,
          entry.key,
          estimator.edgeCost(entry.value, nowMillis, reverse: reverse),
        ));
      }
      // The same link the other way, of which nothing is on record:
      // presumed.
      if (reverse == null &&
          estimator.hasEvidence(entry.value) &&
          estimator.presumedP(entry.value, nowMillis) >= config.pThreshold) {
        (adjacency[to] ??= []).add((
          from,
          (to, from),
          estimator.presumedCost(entry.value, nowMillis),
        ));
      }
    }
    return adjacency;
  }

  /// [adjacency] from [links] at the same [nowMillis], [moving] and
  /// [offline], or null to build it here.
  RouteFound? search({
    required List<Candidate> egress,
    required List<Candidate> ingress,
    required Map<(String, String), EdgeState> edges,
    required int nowMillis,
    Map<(String, String), double> penalties = const {},
    Set<String> moving = const {},
    Set<String> offline = const {},
    Map<String, List<Step>>? adjacency,
  }) =>
      searchEach(
              egress: egress,
              tiers: [ingress],
              edges: edges,
              nowMillis: nowMillis,
              penalties: penalties,
              moving: moving,
              offline: offline,
              adjacency: adjacency)
          .single;

  /// For each of [tiers], the best route from [egress] to one of its
  /// candidates, null when it reaches none: one search for them all, as
  /// where a search from the same start goes does not depend on where it
  /// ends.
  List<RouteFound?> searchEach({
    required List<Candidate> egress,
    required List<List<Candidate>> tiers,
    required Map<(String, String), EdgeState> edges,
    required int nowMillis,
    Map<(String, String), double> penalties = const {},
    Set<String> moving = const {},
    Set<String> offline = const {},
    Map<String, List<Step>>? adjacency,
  }) {
    final sources = egress.where((c) => c.repeaterHash != directHash).toList();
    final targetsOf = [
      for (final tier in tiers)
        tier.where((c) => c.repeaterHash != directHash).toList()
    ];
    if (sources.isEmpty || targetsOf.every((t) => t.isEmpty)) {
      return [for (final _ in tiers) null];
    }

    adjacency ??= links(
        edges: edges, nowMillis: nowMillis, moving: moving, offline: offline);

    const virtualSource = '<SRC>';
    final dist = <String, double>{};
    final hopsTo = <String, int>{virtualSource: 0};
    final prev = <String, String>{};
    // Each node settled, in the order settled.
    final settled = <String, int>{};
    // Next to settle: the cheapest, and of equal costs the one reached
    // first — so a tie always goes the same way.
    final reachedAt = <String, int>{};
    final queue = _Queue();
    void reach(String node, double cost) {
      dist[node] = cost;
      queue.add(
          cost, reachedAt.putIfAbsent(node, () => reachedAt.length), node);
    }

    reach(virtualSource, 0);
    // Seed: virtual source → each egress candidate.
    for (final s in sources) {
      final cost = _doorstepCost(confidence(s));
      if (cost < (dist[s.repeaterHash] ?? double.infinity)) {
        reach(s.repeaterHash, cost);
        hopsTo[s.repeaterHash] = 1;
        prev[s.repeaterHash] = virtualSource;
      }
    }

    // Once every target is settled, nothing later changes a route to one.
    final unsettled = {
      for (final targets in targetsOf)
        for (final t in targets) t.repeaterHash
    };
    while (queue.isNotEmpty && unsettled.isNotEmpty) {
      final (cost, u) = queue.removeFirst();
      // A node is queued again each time it gets cheaper; only its
      // cheapest entry counts.
      if (settled.containsKey(u) || cost != dist[u]) continue;
      settled[u] = settled.length;
      unsettled.remove(u);

      for (final (v, key, base) in adjacency[u] ?? const <Step>[]) {
        if (settled.containsKey(v)) continue;
        final hops = hopsTo[u]! + 1;
        if (hops > config.maxHops) continue;
        final nd = dist[u]! + (base + (penalties[key] ?? 0));
        if (nd < (dist[v] ?? double.infinity)) {
          reach(v, nd);
          hopsTo[v] = hops;
          prev[v] = u;
        }
      }
    }

    // A route closes at a target through its virtual edge: the cheapest,
    // and of equal costs the one settled first. None closes at a target
    // rated 0 ([confidence]).
    RouteFound? toOneOf(List<Candidate> targets) {
      final targetCost = {
        for (final t in targets) t.repeaterHash: _doorstepCost(confidence(t)),
      };
      String? bestTarget;
      var bestTotal = double.infinity;
      for (final MapEntry(key: hash, value: tCost) in targetCost.entries) {
        final order = settled[hash];
        if (order == null) continue;
        final total = dist[hash]! + tCost;
        if (total.isInfinite) continue;
        if (total < bestTotal ||
            (total == bestTotal && order < settled[bestTarget]!)) {
          bestTotal = total;
          bestTarget = hash;
        }
      }
      if (bestTarget == null) return null;
      final hops = <String>[];
      String? cur = bestTarget;
      while (cur != null && cur != virtualSource) {
        hops.insert(0, cur);
        cur = prev[cur];
      }
      return score(hops,
          egress: sources,
          ingress: targets,
          edges: edges,
          nowMillis: nowMillis);
    }

    return [for (final targets in targetsOf) toOneOf(targets)];
  }

  /// [hops] priced as a route. est. delivery: doorstep confidence ×
  /// forward-edge p × far-side confidence. Without the candidate terms a
  /// 1-hop route has no edges at all and reads 100% — a repeater merely
  /// HEARD once (inferred, unproven in the sending direction) must not
  /// display certainty the cost function never believed. A link nothing
  /// was heard on in this direction is priced as its other direction is
  /// ([Estimator.presumedP]).
  RouteFound score(
    List<String> hops, {
    required List<Candidate> egress,
    required List<Candidate> ingress,
    required Map<(String, String), EdgeState> edges,
    required int nowMillis,
  }) {
    final source =
        egress.where((s) => s.repeaterHash == hops.first).firstOrNull;
    final target =
        ingress.where((t) => t.repeaterHash == hops.last).firstOrNull;
    var delivery = (source == null ? 1.0 : confidence(source)) *
        (target == null ? 1.0 : confidence(target));
    final hopProbabilities = <double>[];
    for (var i = 0; i < hops.length - 1; i++) {
      final e = edges[(hops[i], hops[i + 1])];
      final reverse = edges[(hops[i + 1], hops[i])];
      final p = e != null
          ? estimator.calibratedP(e, nowMillis, reverse: reverse)
          : reverse != null
              ? estimator.presumedP(reverse, nowMillis)
              : 1.0;
      hopProbabilities.add(p.clamp(0.01, 1.0));
      delivery *= hopProbabilities.last;
    }
    return RouteFound(hops, delivery, hopProbabilities,
        egressProven: source?.proven ?? false,
        ingressProven: target?.proven ?? false);
  }
}

/// A binary min-heap of (cost, reached-at order, node).
class _Queue {
  final _items = <(double, int, String)>[];

  bool get isNotEmpty => _items.isNotEmpty;

  void _swap(int a, int b) {
    final t = _items[a];
    _items[a] = _items[b];
    _items[b] = t;
  }

  static bool _before((double, int, String) a, (double, int, String) b) =>
      a.$1 < b.$1 || (a.$1 == b.$1 && a.$2 < b.$2);

  void add(double cost, int order, String node) {
    _items.add((cost, order, node));
    var i = _items.length - 1;
    while (i > 0) {
      final parent = (i - 1) >> 1;
      if (!_before(_items[i], _items[parent])) break;
      _swap(i, parent);
      i = parent;
    }
  }

  (double, String) removeFirst() {
    final first = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      var i = 0;
      while (true) {
        final left = 2 * i + 1;
        if (left >= _items.length) break;
        final right = left + 1;
        final child =
            right < _items.length && _before(_items[right], _items[left])
                ? right
                : left;
        if (!_before(_items[child], _items[i])) break;
        _swap(i, child);
        i = child;
      }
    }
    return (first.$1, first.$3);
  }
}
