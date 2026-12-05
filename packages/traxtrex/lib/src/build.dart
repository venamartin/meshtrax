import 'package:traxshare/traxshare.dart' show TrailPoint;

import 'line.dart';

/// One stretch of a Trex being built, from a stop to the next: the way a
/// router found along paths, or a straight line.
class TrexStretch {
  const TrexStretch(this.points, {required this.straight});

  /// A straight stretch from [from] to [to].
  TrexStretch.straight(TrailPoint from, TrailPoint to)
    : points = [from, to],
      straight = true;

  final List<TrailPoint> points;
  final bool straight;

  double get lengthM => TrexLine([points]).lengthM;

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

  /// Back to the first stop by [stretch]: a loop.
  void backToStart(TrexStretch stretch) => add(stretch);

  /// The same way back to the first stop, every stretch turned round.
  void returnSameWay() {
    if (stretches.isEmpty) return;
    final back = [for (final s in stretches.reversed) s.reversed()];
    _push([...stops, ...stops.reversed.skip(1)], [...stretches, ...back]);
  }
}
