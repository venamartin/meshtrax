import 'evidence.dart';

/// The rule one side's repeater in use follows (dm-rules.md, section 1):
/// this radio's outgoing repeater in use and, applied to their side, a
/// contact's end in use. Another row takes over only at the moment it
/// proves itself (an end: shows) after the one in use last did, with a
/// better share, or while the one in use is in doubt. A miss never hands
/// it on.
class InUse {
  const InUse({required this.at, required this.share, required this.inDoubt});

  /// When a row last proved itself, or showed; null when it never has.
  final int? Function(IngressEntry e) at;
  final double Function(IngressEntry e) share;
  final bool Function(IngressEntry e) inDoubt;

  /// Whether [a] proved itself after [b] last did.
  bool after(IngressEntry a, IngressEntry b) =>
      at(a) != null && (at(b) == null || _filedOrder(a, b) > 0);

  /// The order [a] and [b], both proved, last proved themselves in: the
  /// order they were filed in, not the clock alone (dm-rules.md, "How
  /// another repeater takes the start"); for a row filed before that order
  /// was kept, the clock.
  int _filedOrder(IngressEntry a, IngressEntry b) {
    if (a.filed > 0 && b.filed > 0) return a.filed.compareTo(b.filed);
    final t = at(a)!.compareTo(at(b)!);
    return t != 0 ? t : a.filed.compareTo(b.filed);
  }

  /// The one in use once the rows of [moment], in the order heard, proved
  /// themselves at one moment (the answers to one Discover call): the best
  /// share among them, the first heard of equal ones, takes it when none is
  /// in use, or when its share is better than the one in use's, which is
  /// counted when it is among them.
  String? take(
      String? inUse, Map<String, IngressEntry> rows, List<String> moment) {
    String? best;
    for (final hash in moment) {
      final e = rows[hash];
      if (e != null && (best == null || share(e) > share(rows[best]!))) {
        best = hash;
      }
    }
    final current = rows[inUse];
    if (best == null || current == null) return best ?? inUse;
    return share(rows[best]!) > share(current) ? best : inUse;
  }

  /// The one in use while it is in doubt: the best share among the rows
  /// that proved themselves since its failures began and are not in doubt
  /// takes it, the first to prove itself of equal ones. A proof from before
  /// says nothing of now (simulator, 2026-12-17: 1000, proved at a meeting,
  /// took the start once A277 was in doubt though it no longer heard her,
  /// and every try was lost). With none, it keeps it, and a try asks first.
  String? settle(String? inUse, Map<String, IngressEntry> rows) {
    final current = rows[inUse];
    if (current == null || !inDoubt(current)) return inUse;
    final since = current.failedSince;
    MapEntry<String, IngressEntry>? best;
    for (final row in rows.entries) {
      final e = row.value;
      if (!after(e, current) || inDoubt(e)) continue;
      if (since != null && (at(e) ?? -1) <= since) continue;
      if (best == null ||
          share(e) > share(best.value) ||
          (share(e) == share(best.value) && after(best.value, e))) {
        best = row;
      }
    }
    return best?.key ?? inUse;
  }

  /// The rows in the order they are tried: the one in use; then those
  /// that proved themselves after it last did, best share first, those in
  /// doubt last; then, with [before], those that did before it, best share
  /// first.
  List<String> order(String? inUse, Map<String, IngressEntry> rows,
      {bool before = false}) {
    final current = rows[inUse];
    if (current == null) return const [];
    // Of equal shares, the first to prove itself first.
    int byShare(
        MapEntry<String, IngressEntry> a, MapEntry<String, IngressEntry> b) {
      final s = share(b.value).compareTo(share(a.value));
      return s != 0 ? s : _filedOrder(a.value, b.value);
    }

    final since = [
      for (final row in rows.entries)
        if (after(row.value, current)) row
    ]..sort((a, b) {
        final da = inDoubt(a.value), db = inDoubt(b.value);
        return da != db ? (da ? 1 : -1) : byShare(a, b);
      });
    final earlier = [
      if (before)
        for (final row in rows.entries)
          if (row.value != current &&
              at(row.value) != null &&
              !after(row.value, current))
            row
    ]..sort(byShare);
    return [
      inUse!,
      for (final row in since) row.key,
      for (final row in earlier) row.key,
    ];
  }
}
