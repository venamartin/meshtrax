import 'package:traxshare/traxshare.dart' show TrailPoint, simplify;

import 'import.dart' show TrexDraftWaypoint;
import 'line.dart';

/// A waypoint while a Trex is edited: where it is, not yet placed against
/// the line.
class TrexEditWaypoint {
  const TrexEditWaypoint(
    this.position, {
    this.name = '',
    this.note = '',
    this.symbol = '',
  });

  final TrailPoint position;
  final String name;
  final String note;
  final String symbol;

  TrexEditWaypoint copyWith({
    TrailPoint? position,
    String? name,
    String? note,
    String? symbol,
  }) => TrexEditWaypoint(
    position ?? this.position,
    name: name ?? this.name,
    note: note ?? this.note,
    symbol: symbol ?? this.symbol,
  );
}

/// A point of the line by its segment and its place in it.
typedef TrexPointRef = ({int segment, int index});

/// One state of an edit: the line and the waypoints.
class TrexEditState {
  const TrexEditState(this.line, this.waypoints);

  final TrexLine line;
  final List<TrexEditWaypoint> waypoints;
}

/// A Trex being edited (docs/technical/trex-plan.md, "The editor"): its
/// line and waypoints, every change undoable. A change that would leave a
/// segment of fewer than two points is refused (returns false).
class TrexEditor {
  TrexEditor(TrexLine line, List<TrexEditWaypoint> waypoints)
    : _states = [TrexEditState(line, List.unmodifiable(waypoints))];

  final List<TrexEditState> _states;
  var _at = 0;

  TrexEditState get state => _states[_at];
  TrexLine get line => state.line;
  List<TrexEditWaypoint> get waypoints => state.waypoints;

  bool get canUndo => _at > 0;
  bool get canRedo => _at < _states.length - 1;

  /// Anything changed since it was opened.
  bool get changed => _at > 0;

  void undo() {
    if (canUndo) _at--;
  }

  void redo() {
    if (canRedo) _at++;
  }

  void _push(TrexLine line, [List<TrexEditWaypoint>? waypoints]) {
    _states
      ..removeRange(_at + 1, _states.length)
      ..add(
        TrexEditState(line, List.unmodifiable(waypoints ?? this.waypoints)),
      );
    _at++;
  }

  List<List<TrailPoint>> _segments() => [
    for (final s in line.segments) List.of(s),
  ];

  /// Each segment's edge flags, to change beside [_segments].
  List<List<bool>> _flags() => [
    for (var s = 0; s < line.segments.length; s++) List.of(line.straightOf(s)),
  ];

  /// The points that get a handle: the line thinned to [toleranceM], so a
  /// long line stays usable, and always each segment's ends.
  List<TrexPointRef> handles({double toleranceM = 20}) {
    final out = <TrexPointRef>[];
    for (var s = 0; s < line.segments.length; s++) {
      final seg = line.segments[s];
      final kept = simplify(seg, toleranceM);
      var k = 0;
      for (var i = 0; i < seg.length && k < kept.length; i++) {
        if (seg[i] == kept[k]) {
          out.add((segment: s, index: i));
          k++;
        }
      }
    }
    return out;
  }

  TrailPoint pointOf(TrexPointRef r) => line.segments[r.segment][r.index];

  /// Metres along the line to the point [r] (gaps left out), counted
  /// along its segments rather than by nearness, so a line that crosses
  /// itself gives the right one.
  double alongOf(TrexPointRef r) {
    var along = 0.0;
    for (var s = 0; s <= r.segment; s++) {
      final seg = line.segments[s];
      final to = s == r.segment ? r.index : seg.length - 1;
      for (var i = 1; i <= to; i++) {
        along += distanceM(seg[i - 1], seg[i]);
      }
    }
    return along;
  }

  void movePoint(TrexPointRef r, TrailPoint to) {
    final segs = _segments();
    segs[r.segment][r.index] = to;
    _push(TrexLine(segs, straight: line.straight));
  }

  /// A new point on the line where it passes nearest [p], moved to [p].
  /// Returns the new point.
  TrexPointRef insertPoint(TrailPoint p) {
    final segs = _segments();
    var bestS = 0, bestI = 1;
    var bestOff = double.infinity;
    for (var s = 0; s < segs.length; s++) {
      for (var i = 1; i < segs[s].length; i++) {
        final piece = TrexLine([
          [segs[s][i - 1], segs[s][i]],
        ]);
        final off = piece.nearest(p).offM;
        if (off < bestOff) {
          bestOff = off;
          bestS = s;
          bestI = i;
        }
      }
    }
    segs[bestS].insert(bestI, p);
    // Both halves of the edge stay as it was.
    final flags = _flags();
    flags[bestS].insert(bestI - 1, flags[bestS][bestI - 1]);
    _push(TrexLine(segs, straight: flags));
    return (segment: bestS, index: bestI);
  }

  bool deletePoint(TrexPointRef r) {
    final segs = _segments();
    if (segs[r.segment].length <= 2) return false;
    segs[r.segment].removeAt(r.index);
    // The two edges at the point become one, straight if either was: it
    // no longer follows the path between them.
    final f = _flags()[r.segment];
    final flags = _flags();
    if (r.index == 0) {
      flags[r.segment].removeAt(0);
    } else if (r.index == f.length) {
      flags[r.segment].removeLast();
    } else {
      flags[r.segment].replaceRange(r.index - 1, r.index + 1, [
        f[r.index - 1] || f[r.index],
      ]);
    }
    _push(TrexLine(segs, straight: flags));
    return true;
  }

  /// Cuts off the line before [alongM] metres along it, and with it the
  /// waypoints nearer the part cut off.
  bool trimStart(double alongM) {
    final (before, after) = _cut(alongM);
    if (after.isEmpty) return false;
    _push(after, _nearer(after, before));
    return true;
  }

  /// Cuts off the line after [alongM] metres along it, and with it the
  /// waypoints nearer the part cut off.
  bool trimEnd(double alongM) {
    final (before, after) = _cut(alongM);
    if (before.isEmpty) return false;
    _push(before, _nearer(before, after));
    return true;
  }

  /// The waypoints no nearer [other] than [kept].
  List<TrexEditWaypoint> _nearer(TrexLine kept, TrexLine other) => [
    for (final w in waypoints)
      if (kept.nearest(w.position).offM <= other.nearest(w.position).offM) w,
  ];

  /// Whether [state] is the one shown or one before it: a change made,
  /// and not undone.
  bool reached(TrexEditState state) {
    final i = _states.indexOf(state);
    return i >= 0 && i <= _at;
  }

  /// Splits the line at [alongM]: this editor keeps the first part and
  /// the waypoints nearer it, and the second part and its waypoints are
  /// returned for a Trex of their own. Null when either part would be
  /// empty.
  TrexEditState? splitAt(double alongM) {
    final (before, after) = _cut(alongM);
    if (before.isEmpty || after.isEmpty) return null;
    final mine = _nearer(before, after);
    final theirs = [
      for (final w in waypoints)
        if (!mine.contains(w)) w,
    ];
    _push(before, mine);
    return TrexEditState(after, theirs);
  }

  /// Adds [other] after this line's end, turned round when its end is the
  /// nearer, joined by a straight stretch or, with [gap], left apart as a
  /// segment of its own.
  void join(
    TrexLine other,
    List<TrexEditWaypoint> otherWaypoints, {
    bool gap = false,
  }) {
    final end = line.end;
    final turn = distanceM(end, other.end) < distanceM(end, other.start);
    final next = turn ? other.reversed() : other;
    final segs = _segments();
    final flags = _flags();
    final nextFlags = [
      for (var s = 0; s < next.segments.length; s++) next.straightOf(s),
    ];
    if (gap) {
      segs.addAll([for (final s in next.segments) List.of(s)]);
      flags.addAll(nextFlags);
    } else {
      segs.last.addAll(next.segments.first);
      segs.addAll([for (final s in next.segments.skip(1)) List.of(s)]);
      flags.last.addAll([true, ...nextFlags.first]);
      flags.addAll(nextFlags.skip(1));
    }
    _push(TrexLine(segs, straight: flags), [...waypoints, ...otherWaypoints]);
  }

  void addWaypoint(TrexEditWaypoint w) => _push(line, [...waypoints, w]);

  void updateWaypoint(int i, TrexEditWaypoint w) =>
      _push(line, [...waypoints]..[i] = w);

  void deleteWaypoint(int i) => _push(line, [...waypoints]..removeAt(i));

  /// The line before and after [alongM] metres along it, split exactly
  /// there; a cut within a centimetre of a point or a segment's end is
  /// made at it, and segments wholly on one side stay whole.
  (TrexLine, TrexLine) _cut(double alongM) {
    const eps = 0.01;
    final before = <List<TrailPoint>>[], after = <List<TrailPoint>>[];
    final beforeFlags = <List<bool>>[], afterFlags = <List<bool>>[];
    var start = 0.0;
    for (var k = 0; k < line.segments.length; k++) {
      final s = line.segments[k], f = line.straightOf(k);
      final d = <double>[0];
      for (var i = 1; i < s.length; i++) {
        d.add(d.last + distanceM(s[i - 1], s[i]));
      }
      final x = alongM - start;
      if (x >= d.last - eps) {
        before.add(s);
        beforeFlags.add(f);
      } else if (x <= eps) {
        after.add(s);
        afterFlags.add(f);
      } else {
        var i = 0;
        while (d[i + 1] <= x) {
          i++;
        }
        if (x - d[i] < eps) {
          before.add(s.sublist(0, i + 1));
          beforeFlags.add(f.sublist(0, i));
          after.add(s.sublist(i));
          afterFlags.add(f.sublist(i));
        } else if (d[i + 1] - x < eps) {
          before.add(s.sublist(0, i + 2));
          beforeFlags.add(f.sublist(0, i + 1));
          after.add(s.sublist(i + 1));
          afterFlags.add(f.sublist(i + 1));
        } else {
          final cut = TrexLine([
            [s[i], s[i + 1]],
          ]).pointAt(x - d[i]);
          before.add([...s.sublist(0, i + 1), cut]);
          beforeFlags.add(f.sublist(0, i + 1));
          after.add([cut, ...s.sublist(i + 1)]);
          afterFlags.add(f.sublist(i));
        }
      }
      start += d.last;
    }
    return (
      TrexLine(before, straight: beforeFlags),
      TrexLine(after, straight: afterFlags),
    );
  }
}

/// [waypoints] placed against [line], in order along it.
List<TrexDraftWaypoint> placeWaypoints(
  TrexLine line,
  List<TrexEditWaypoint> waypoints,
) => [
  for (final w in waypoints)
    if (line.nearest(w.position) case final spot)
      TrexDraftWaypoint(
        position: w.position,
        alongM: spot.alongM,
        offM: spot.offM,
        name: w.name,
        note: w.note,
        symbol: w.symbol,
      ),
]..sort((a, b) => a.alongM.compareTo(b.alongM));
