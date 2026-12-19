import '../../models/contact.dart';
import '../../models/path_selection.dart';
import 'radio_route_keeper.dart';

/// What a packet of mine held as failed was.
enum HeldKind {
  /// A DM try told failed at its timeout.
  failedTry,

  /// An ACK of mine taken for lost: they sent their DM again.
  lostAck,

  /// A routed ACK of mine listened for, with neither copy heard passed on.
  ackNotHeard,
}

/// A packet of mine held as failed until news of it comes: its late ACK,
/// their next DM naming it, or its pass-on heard late (dm-rules.md, section
/// 2, "A timed-out try is told at once": Pathfinder holds each failure by
/// itself).
class HeldTry {
  HeldTry(this.kind, this.at, {this.id, this.hopsHeard});

  final HeldKind kind;

  /// When it was told.
  final DateTime at;

  /// "number:try": the DM it was a try of (mine) or answered (theirs, for
  /// an ACK), and the try. Null when the news did not name it.
  final String? id;

  /// How many hops of a try's route were heard passing it on, as it was
  /// told (0: its first repeater was listened for and not heard; null:
  /// nobody could be listened for).
  int? hopsHeard;

  /// A try their next DM left out: held against the links of its route
  /// nobody was heard carrying it.
  bool notArrived = false;
}

/// Packets of mine held as failed, by contact and route, each by itself.
class HeldTries {
  final Map<String, List<HeldTry>> _byRoute = {};

  // When a try last started on each route: a pass-on that names no try
  // and comes after that is the new try's, not a held one's.
  final Map<String, DateTime> _startedAt = {};

  static const _perRoute = 16;
  static const _routes = 64;

  static String key(Contact contact, PathSelection route) =>
      '${contact.publicKeyHex}|${RadioRouteKeeper.routeKey(route)}';

  static String? id(int? number, int? tryNumber) =>
      number == null || tryNumber == null ? null : '$number:$tryNumber';

  void hold(String key, HeldTry held) {
    final list = (_byRoute[key] ??= [])..add(held);
    // The oldest go first: one never taken back is let go (final review,
    // 2026-12-12).
    if (list.length > _perRoute) list.removeAt(0);
    while (_byRoute.length > _routes) {
      _byRoute.remove(_byRoute.keys.first);
    }
  }

  /// A try started on the route [key] at [at].
  void started(String key, DateTime at) {
    _startedAt[key] = at;
    while (_startedAt.length > _routes) {
      _startedAt.remove(_startedAt.keys.first);
    }
  }

  /// The one of [kinds] held on [key] that news naming [id] is about: the
  /// one held under that id. Never another in its place (owner,
  /// 2026-12-16: "never takes back the oldest failure in its place"): news
  /// naming no try, or a packet held under no id (an ACK of mine not heard
  /// passed on, until the connector names it), is about the one held only
  /// when it is the only one. Null when none is.
  HeldTry? find(String key, Set<HeldKind> kinds, {String? id}) {
    final held = [
      for (final h in _byRoute[key] ?? const <HeldTry>[])
        if (kinds.contains(h.kind)) h,
    ];
    if (id != null) {
      if (held.where((h) => h.id == id).firstOrNull case final named?) {
        return named;
      }
      return held.length == 1 && held.single.id == null ? held.single : null;
    }
    return held.length == 1 ? held.single : null;
  }

  /// [find]'s, taken out.
  HeldTry? take(String key, Set<HeldKind> kinds, {String? id}) {
    final got = find(key, kinds, id: id);
    if (got != null) remove(key, got);
    return got;
  }

  /// The packet counted as not heard passed on that a pass-on on [key]
  /// heard now, late, is a copy of: the one held under [id], and none
  /// other (review, 2026-12-17: a named try's pass-on took back an ACK's
  /// "not heard"); a pass-on that names none, the newest held since a try
  /// last started on that route, of those held under no id. Null: the
  /// pass-on is of a packet that was not held.
  HeldTry? notHeardPassedOn(String key, {String? id}) {
    bool silent(HeldTry h) =>
        h.kind == HeldKind.ackNotHeard ||
        (h.kind == HeldKind.failedTry && h.hopsHeard == 0);
    final held = (_byRoute[key] ?? const <HeldTry>[]).where(silent);
    if (id != null) return held.where((h) => h.id == id).firstOrNull;
    final since = _startedAt[key];
    return held
        .where((h) => h.id == null && (since == null || !h.at.isBefore(since)))
        .lastOrNull;
  }

  /// How many failures are held on [key]: tries and lost ACKs.
  int failures(String key) => (_byRoute[key] ?? const <HeldTry>[])
      .where((h) => h.kind != HeldKind.ackNotHeard)
      .length;

  void remove(String key, HeldTry held) {
    final list = _byRoute[key];
    if (list == null) return;
    list.remove(held);
    if (list.isEmpty) _byRoute.remove(key);
  }
}
