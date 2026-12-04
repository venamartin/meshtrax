import 'package:traxtrex/traxtrex.dart';

/// Where a Trex came from.
enum TrexSource { gpx, trax, built, found, radio }

/// The colours Trex are drawn in, given in turn. Each stands out on the
/// light, dark and topo maps, and none is the blue of water, the red of SOS
/// or a TRAX track's colour.
const trexColours = [
  0xFFE65100, // deep orange
  0xFF8E24AA, // purple
  0xFFD81B60, // pink
  0xFF00897B, // teal
  0xFF6D4C41, // brown
  0xFF827717, // olive
];

/// A waypoint of a Trex, placed against its line.
class TrexWaypoint {
  const TrexWaypoint({
    required this.position,
    required this.alongM,
    required this.offM,
    this.name = '',
    this.note = '',
    this.symbol = '',
  });

  final TrailPoint position;
  final double alongM;
  final double offM;
  final String name;
  final String note;

  /// The GPX file's `sym`.
  final String symbol;
}

/// A line to follow: Trax are the tracks behind people, Trex the routes
/// they follow (docs/technical/trex-plan.md).
class Trex {
  const Trex({
    required this.id,
    required this.name,
    required this.colour,
    required this.source,
    required this.line,
    required this.createdAt,
    this.notes = '',
    this.sourceText = '',
    this.straight = false,
    this.heights,
    this.climbM,
    this.descentM,
    this.highestM,
    this.lowestM,
    this.heightsUnknownM,
    this.heightsAtLeast = false,
    this.heightsFrom = '',
    this.waypoints = const [],
  });

  final String id;
  final String name;
  final String notes;
  final int colour;
  final TrexSource source;
  final String sourceText;

  /// Its points are joined by straight stretches (a GPX route).
  final bool straight;
  final TrexLine line;
  final DateTime createdAt;

  /// Null until worked out from the contours packs.
  final TrexHeights? heights;
  final double? climbM;
  final double? descentM;
  final double? highestM;
  final double? lowestM;

  /// Metres of line no installed contours pack covers.
  final double? heightsUnknownM;

  /// The climb may be more than given.
  final bool heightsAtLeast;

  /// The contours packs the heights came from.
  final String heightsFrom;

  /// In order along the line.
  final List<TrexWaypoint> waypoints;

  double get lengthM => line.lengthM;
  TrexBounds get bounds => line.bounds;

  /// Metres from [p] to the nearest point of the line.
  double distanceTo(TrailPoint p) => line.nearest(p).offM;
}
