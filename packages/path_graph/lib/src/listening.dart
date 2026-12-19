import 'dart:math' as math;

/// How long this radio has listened, counted only while it hears other
/// repeaters: up to [afterPacketMs] after each packet heard over a repeater
/// (dm-rules.md, "Offline repeaters"). With the app off, the radio off, out
/// of range or on another mesh, nothing is heard and it stands still.
class Listening {
  Listening(this.afterPacketMs);

  final int afterPacketMs;

  /// The listening counted so far, in ms; saved with the graph.
  int ms = 0;

  /// Whether [ms] or [days] changed since they were saved.
  bool dirty = false;

  /// One mark a day of the listening so far: (when, listening then), oldest
  /// first; saved with the graph. They say how long a row has gone unseen
  /// while this radio listened ([unseenSince]).
  final List<(int, int)> days = [];

  static const _dayMs = 24 * 60 * 60 * 1000;
  static const _keptDays = 2000;

  // The last packet heard over a repeater. Memory only: the time across a
  // restart counts for nothing.
  int? _lastPacketAt;

  /// A packet came over a repeater at [arrival].
  void packet(int arrival) {
    final last = _lastPacketAt;
    if (last != null && arrival > last) {
      ms += (arrival - last).clamp(0, afterPacketMs);
      dirty = true;
    }
    if (last == null || arrival > last) _lastPacketAt = arrival;
    if (days.isEmpty || arrival - days.last.$1 >= _dayMs) {
      days.add((arrival, ms));
      if (days.length > _keptDays) days.removeAt(0);
      dirty = true;
    }
  }

  /// The latest moment before which everything had [span] of listening
  /// since, at [now]: a row last seen before it has gone unseen that long
  /// while this radio listened. Time before the first mark counts as
  /// listening, as at the update.
  int unseenSince(int now, int span) {
    final target = at(now) - span;
    for (var i = days.length - 1; i >= 0; i--) {
      final (mark, listened) = days[i];
      if (listened > target) continue;
      // Listening grows no faster than the clock.
      final next = i + 1 < days.length ? days[i + 1].$1 : now;
      return math.min(next, mark + (target - listened));
    }
    final (first, listened) = days.isEmpty ? (now, at(now)) : days.first;
    return first - (listened - target);
  }

  /// The listening at [now]: [ms], and up to [afterPacketMs] since the last
  /// packet.
  int at(int now) {
    final last = _lastPacketAt;
    return last == null ? ms : ms + (now - last).clamp(0, afterPacketMs);
  }
}
