import 'package:traxtrex/traxtrex.dart';

/// Where a Trex came from.
enum TrexSource { gpx, trax, built, found, radio }

/// The colours Trex are drawn in, given in turn. Each stands out on the
/// light, dark and topo maps, and none is the blue of water, the red of SOS
/// or the orange of TRAX.
const trexColours = [
  0xFF8E24AA, // purple
  0xFFD81B60, // pink
  0xFF00897B, // teal
  0xFF6D4C41, // brown
  0xFF827717, // olive
  0xFF3949AB, // indigo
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

/// A photo on a Trex, placed against its line. Its picture is the file
/// [file] in the Trex photos folder, which backups leave out: after a
/// restore the row is here and the picture isn't.
class TrexPhoto {
  const TrexPhoto({
    required this.id,
    required this.file,
    required this.position,
    required this.alongM,
    required this.offM,
    required this.createdAt,
    this.caption = '',
  });

  final String id;
  final String file;
  final TrailPoint position;
  final double alongM;
  final double offM;
  final DateTime createdAt;
  final String caption;

  TrexPhoto copyWith({
    String? file,
    String? caption,
    TrailPoint? position,
    double? alongM,
    double? offM,
  }) => TrexPhoto(
    id: id,
    file: file ?? this.file,
    position: position ?? this.position,
    alongM: alongM ?? this.alongM,
    offM: offM ?? this.offM,
    createdAt: createdAt,
    caption: caption ?? this.caption,
  );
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
    this.heights,
    this.climbM,
    this.descentM,
    this.highestM,
    this.lowestM,
    this.heightsUnknownM,
    this.heightsAtLeast = false,
    this.heightsFrom = '',
    this.waypoints = const [],
    this.photos = const [],
    this.coverPhotoId,
  });

  final String id;
  final String name;
  final String notes;
  final int colour;
  final TrexSource source;
  final String sourceText;

  /// Its line, the straight edges (off paths) marked.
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

  /// In order along the line.
  final List<TrexPhoto> photos;

  /// The photo its card shows, by id.
  final String? coverPhotoId;

  TrexPhoto? get cover {
    for (final p in photos) {
      if (p.id == coverPhotoId) return p;
    }
    return null;
  }

  /// What to show of [w]'s note: nothing when it only says its name again,
  /// or what [notes] already say (a file's copyright on every waypoint).
  String noteOf(TrexWaypoint w) {
    final note = w.note.trim();
    final repeats =
        note == w.name ||
        note == notes.trim() ||
        notes.split('\n').any((line) => line.trim() == note);
    return repeats ? '' : note;
  }

  double get lengthM => line.lengthM;
  TrexBounds get bounds => line.bounds;

  /// Metres from [p] to the nearest point of the line.
  double distanceTo(TrailPoint p) => line.nearest(p).offM;
}
