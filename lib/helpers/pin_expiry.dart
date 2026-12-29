/// When a place's pin leaves the map: by its `expires=`, or, when it has
/// none and the user asked for it, by the Last Seen filter. Kept apart from
/// the map so the rules can be tested on their own.
abstract final class PinExpiry {
  /// Whether a place's pin is off the map at [now]. One with an `expires=`
  /// ([expires]) leaves when that passes, whatever the Last Seen filter
  /// says. One without leaves when its time is before [cutoff] (null: all
  /// time, or pins not filtered): its `at=` ([at]) when it has one, else
  /// when it arrived ([sentAt]).
  static bool offMap({
    DateTime? expires,
    DateTime? at,
    required DateTime sentAt,
    required DateTime now,
    DateTime? cutoff,
  }) {
    if (expires != null) return !now.isBefore(expires);
    return cutoff != null && (at ?? sentAt).isBefore(cutoff);
  }

  /// The longest wait before checking again: a web timer past ~24.8 days
  /// fires at once.
  static const maxWait = Duration(days: 1);

  /// How long the map waits to redraw for the next of [expiries] still
  /// ahead of [now] (a second past it, at most [maxWait]); null when none
  /// is ahead.
  static Duration? nextRedraw(Iterable<DateTime?> expiries, DateTime now) {
    DateTime? next;
    for (final at in expiries) {
      if (at == null || !at.isAfter(now)) continue;
      if (next == null || at.isBefore(next)) next = at;
    }
    if (next == null) return null;
    final wait = next.difference(now) + const Duration(seconds: 1);
    return wait > maxWait ? maxWait : wait;
  }
}
