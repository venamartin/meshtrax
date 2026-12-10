import 'package:traxshare/traxshare.dart' show TrailPoint;

import 'line.dart';

/// What a stretch was asked to be: the point it was to reach, and how the
/// app was to find the way there (the app's own value; null for straight).
/// With it the last stretch can be found again another way.
typedef TrexAsk = ({TrailPoint to, Object? how});

/// One stretch of a Trex being built, from a stop to the next: the way a
/// router found along paths, or a straight line.
class TrexStretch {
  const TrexStretch(this.points, {required this.straight, this.asked});

  /// A straight stretch from [from] to [to].
  TrexStretch.straight(TrailPoint from, TrailPoint to, {this.asked})
    : points = [from, to],
      straight = true;

  final List<TrailPoint> points;
  final bool straight;
  final TrexAsk? asked;

  double get lengthM => TrexLine([points]).lengthM;

  /// The same way back. It was asked for as part of a whole way back, not
  /// as a stretch of its own, so it carries no [asked]: there is no one
  /// stretch to find again.
  TrexStretch reversed() =>
      TrexStretch(points.reversed.toList(), straight: straight);
}

/// One state of a build.
class TrexBuildState {
  const TrexBuildState(this.stops, this.stretches);

  final List<TrailPoint> stops;

  /// One fewer than [stops]: stretch i runs from stop i to stop i + 1.
  final List<TrexStretch> stretches;
}

/// A Trex being built stop by stop (docs/technical/trex-plan.md, R4), every
/// step undoable. How each stretch is found is the app's: this only keeps
/// them.
class TrexBuild {
  final _states = <TrexBuildState>[const TrexBuildState([], [])];
  var _at = 0;

  TrexBuildState get state => _states[_at];
  List<TrailPoint> get stops => state.stops;
  List<TrexStretch> get stretches => state.stretches;

  bool get canUndo => _at > 0;
  bool get canRedo => _at < _states.length - 1;
  bool get isEmpty => stops.isEmpty;

  /// The line so far: one segment, every stretch end to end, the straight
  /// ones marked.
  TrexLine get line {
    if (stretches.isEmpty) return TrexLine(const []);
    final points = <TrailPoint>[...stretches.first.points];
    final flags = List.filled(
      stretches.first.points.length - 1,
      stretches.first.straight,
      growable: true,
    );
    for (final s in stretches.skip(1)) {
      final joined = s.points.first == points.last;
      // A router's way that starts short of the last stop: the step to it
      // is straight.
      if (!joined) flags.add(true);
      points.addAll(joined ? s.points.skip(1) : s.points);
      flags.addAll(List.filled(s.points.length - 1, s.straight));
    }
    return TrexLine([points], straight: [flags]);
  }

  double get lengthM => stretches.fold(0.0, (m, s) => m + s.lengthM);

  /// Metres of straight stretches: off paths.
  double get offPathsM =>
      stretches.fold(0.0, (m, s) => m + (s.straight ? s.lengthM : 0));

  /// Every stretch is straight.
  bool get allStraight =>
      stretches.isNotEmpty && stretches.every((s) => s.straight);

  void undo() {
    if (canUndo) _at--;
  }

  void redo() {
    if (canRedo) _at++;
  }

  void _push(List<TrailPoint> stops, List<TrexStretch> stretches) {
    _states
      ..removeRange(_at + 1, _states.length)
      ..add(
        TrexBuildState(List.unmodifiable(stops), List.unmodifiable(stretches)),
      );
    _at++;
  }

  /// The first stop.
  void start(TrailPoint p) => _push([p], const []);

  /// The next stop, reached by [stretch]; it ends where the stretch ends
  /// (a router can stop short of the point tapped), and the first one
  /// starts where its stretch starts, so the start is on the line too.
  void add(TrexStretch stretch) => _push(
    [
      if (stretches.isEmpty) stretch.points.first else ...stops,
      stretch.points.last,
    ],
    [...stretches, stretch],
  );

  /// The last stop is the first: the Trex has come back by Back to start
  /// or the same way. Neither helper adds more until a stop leads away
  /// again.
  bool get isBack => stops.length > 1 && stops.last == stops.first;

  bool get canGoBackToStart => stops.length > 2 && !isBack;

  bool get canReturnSameWay => stretches.isNotEmpty && !isBack;

  /// The last stretch found again another way. Its stop moves to where
  /// [stretch] ends, as [add] puts it; a Trex that is back stays on its
  /// start.
  void replaceLast(TrexStretch stretch) {
    if (stretches.isEmpty) return;
    final only = stretches.length == 1;
    _push(
      [
        if (only) stretch.points.first else ...stops.take(stops.length - 1),
        !only && isBack ? stops.first : stretch.points.last,
      ],
      [...stretches.take(stretches.length - 1), stretch],
    );
  }

  /// Back to the first stop by [stretch]: a loop. The last stop is the
  /// first even where the way stops short of it.
  void backToStart(TrexStretch stretch) {
    if (!canGoBackToStart) return;
    _push([...stops, stops.first], [...stretches, stretch]);
  }

  /// The same way back to the first stop, every stretch since the Trex
  /// last left it turned round.
  void returnSameWay() {
    if (!canReturnSameWay) return;
    final left = stops.lastIndexOf(stops.first, stops.length - 2);
    _push(
      [...stops, ...stops.sublist(left, stops.length - 1).reversed],
      [
        ...stretches,
        for (final s in stretches.sublist(left).reversed) s.reversed(),
      ],
    );
  }
}
