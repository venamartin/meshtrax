import 'package:latlong2/latlong.dart';

import '../services/path_trace_run.dart';

/// What a map is asked to show, from a chat card, a link, Navigate or the
/// TRAX sheet. A map shows these itself rather than open a second map over
/// it, so Back never goes from one map to another.
sealed class MapFocus {
  const MapFocus();
}

/// A point, pinned with its name: a shared location, an event's place, a
/// coordinate or maps link in a message. An [sos] pin opens Route here and
/// Navigate.
class MapFocusPoint extends MapFocus {
  final LatLng position;
  final String? label;
  final bool sos;

  const MapFocusPoint(this.position, {this.label, this.sos = false});
}

/// The route from your position to [position], as Route here finds it:
/// Navigate on a card.
class MapFocusRoute extends MapFocus {
  final LatLng position;
  final String? label;

  const MapFocusRoute(this.position, {this.label});
}

/// A TRAX group member's card, by key prefix, last known at [place].
class MapFocusMember extends MapFocus {
  final String prefix;
  final LatLng place;

  const MapFocusMember(this.prefix, this.place);
}

/// A path trace answered on another screen (Pathfinder's Show on map), in
/// the Map's trace sheet as it is: nothing is sent.
class MapFocusTrace extends MapFocus {
  final PathTraceAnswer answer;

  /// The repeater it was traced to, by its whole key, when one was chosen:
  /// named for its code before another repeater with the same code.
  final String? chosenKey;

  const MapFocusTrace(this.answer, {this.chosenKey});
}

/// A path trace to be picked by hand (Pathfinder's button for a repeater it
/// knows no route to): the Map's trace sheet with the way the user's to
/// pick, the map on the repeater at [place] when it is known.
class MapFocusPickTrace extends MapFocus {
  final LatLng? place;

  const MapFocusPickTrace({this.place});
}

/// A node's sheet on the map, by its whole key, at its [place]: Show on map
/// from a repeater's long-press menu or its login.
class MapFocusNode extends MapFocus {
  final String key;
  final LatLng place;

  const MapFocusNode(this.key, this.place);
}

/// A Trex's sheet, the whole Trex in view: Show on map in the Trex list.
/// With [waypoint], that waypoint of it in view instead: one tapped there.
class MapFocusTrex extends MapFocus {
  final String id;
  final LatLng? waypoint;

  const MapFocusTrex(this.id, {this.waypoint});
}
