import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxtrex/traxtrex.dart' show TrailPoint;

import '../models/trex.dart';
import 'trex_sheet.dart' show trexWaypointIcon;

/// The zoom from which a map shows the followed Trex's photos.
const trexPhotoMinZoom = 14.0;

final _mapPoints = Expando<List<LatLng>>();

/// The room to leave round a Trex fitted on the map of [mapKey] above a
/// sheet [sheetHeight] tall: the sheet's part of the map below, and
/// margins that shrink where little of the map is left above it, as on a
/// phone held sideways.
EdgeInsets trexFitAboveSheet(
  BuildContext context,
  GlobalKey mapKey,
  double sheetHeight,
) {
  final box = mapKey.currentContext?.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) {
    return EdgeInsets.fromLTRB(40, 40, 40, 40 + sheetHeight);
  }
  final sheetTop = MediaQuery.sizeOf(context).height - sheetHeight;
  final covered = max(
    0.0,
    box.localToGlobal(Offset.zero).dy + box.size.height - sheetTop,
  );
  final margin = ((box.size.height - covered) * 0.15).clamp(8.0, 40.0);
  return EdgeInsets.fromLTRB(margin, margin, margin, margin + covered);
}

/// The Trex on a map (docs/technical/trex-plan.md, "On the map"): every Trex
/// thin and muted when [showAll], and the followed one, [active], drawn
/// either way: wider, with a light edge, arrows for its way, flags at its
/// ends and its waypoints, the other way round when it's followed
/// [reversed]; while the radio is off it, a dotted line to the nearest
/// point ([backTo]). A straight stretch is dashed. Tapping a line calls
/// [onTap]; a waypoint, [onWaypoint] when given. The Trex whose sheet is
/// open, [opened], is drawn either way too, in full colour with its
/// waypoints, so one picked in its sheet shows where it is. The followed Trex's
/// photos show as small pictures ([photo]) that open with [onPhoto]; a map
/// gives [photo] from [trexPhotoMinZoom] in, so they don't hide the line,
/// and its [zoom], so the arrows thin as it zooms out.
List<MapOverlay> trexOverlays({
  required List<Trex> all,
  required Trex? active,
  required bool showAll,
  required bool dark,
  required void Function(Trex trex) onTap,
  Trex? opened,
  double? zoom,
  bool reversed = false,
  ({TrailPoint from, TrailPoint to})? backTo,
  void Function(Trex trex, TrexWaypoint waypoint)? onWaypoint,
  Widget Function(TrexPhoto photo)? photo,
  void Function(Trex trex, TrexPhoto photo)? onPhoto,
}) {
  LatLng at(TrailPoint p) => LatLng(p.lat, p.lon);
  // A line's lists stay the same ones, so each is turned once, not every
  // time the map draws.
  List<LatLng> points(List<TrailPoint> s) =>
      _mapPoints[s] ??= [for (final p in s) at(p)];
  MapLinePattern pattern(bool straight) =>
      straight ? MapLinePattern.dashed : MapLinePattern.solid;

  final edge = dark ? const Color(0xE6000000) : const Color(0xE6FFFFFF);
  List<MapOverlay> waypoints(Trex t) => [
    for (final (i, w) in t.waypoints.indexed)
      MapMarker(
        id: 'trex-waypoint:${t.id}:$i',
        position: at(w.position),
        size: const Size(24, 24),
        label: w.name.isEmpty ? null : w.name,
        labelMinZoom: 13,
        onTap: onWaypoint == null ? () => onTap(t) : () => onWaypoint(t, w),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(t.colour),
            shape: BoxShape.circle,
            border: Border.all(color: edge, width: 2),
          ),
          child: Icon(
            trexWaypointIcon(w.symbol),
            size: 14,
            color: Colors.white,
          ),
        ),
      ),
  ];

  final out = <MapOverlay>[];
  final open = opened?.id == active?.id ? null : opened;
  for (final t in [if (showAll) ...all.where((t) => t.id != open?.id), ?open]) {
    if (t.id == active?.id) continue;
    final runs = t.line.runs;
    for (var i = 0; i < runs.length; i++) {
      out.add(
        MapLine(
          id: 'trex:${t.id}:$i',
          points: points(runs[i].points),
          color: Color(t.colour).withValues(alpha: t == open ? 1 : 0.6),
          width: t == open ? 4 : 3,
          pattern: pattern(runs[i].straight),
          onTap: () => onTap(t),
        ),
      );
    }
  }
  if (open != null) out.addAll(waypoints(open));

  final t = active;
  if (t == null) return out;
  final colour = Color(t.colour);
  for (var i = 0; i < t.line.segments.length; i++) {
    out.add(
      MapLine(
        id: 'trex-edge:$i',
        points: points(t.line.segments[i]),
        color: edge,
        width: 9,
        onTap: () => onTap(t),
      ),
    );
  }
  final runs = t.line.runs;
  for (var i = 0; i < runs.length; i++) {
    out.add(
      MapLine(
        id: 'trex-active:$i',
        points: points(runs[i].points),
        color: colour,
        width: 5,
        pattern: pattern(runs[i].straight),
        onTap: () => onTap(t),
      ),
    );
  }

  // Arrows for its way, evenly along it: 160 px apart at the map's [zoom],
  // so zoomed out they don't run into one chain; 20 at most. Without a
  // zoom, one every 2 km, 3 at least.
  final length = t.lengthM;
  final arrows = zoom == null
      ? (length / 2000).round().clamp(3, 20)
      : (length /
                (160 *
                    78271.517 *
                    cos(t.line.start.lat * pi / 180) /
                    pow(2, zoom)))
            .round()
            .clamp(1, 20);
  for (var k = 0; k < arrows && length > 0; k++) {
    final along = (k + 0.5) * length / arrows;
    final a = t.line.pointAt(along - 15), b = t.line.pointAt(along + 15);
    final angle =
        atan2((b.lon - a.lon) * cos(a.lat * pi / 180), b.lat - a.lat) +
        (reversed ? pi : 0);
    out.add(
      MapMarker(
        id: 'trex-arrow:$k',
        position: at(t.line.pointAt(along)),
        size: const Size(22, 22),
        interactive: false,
        child: Transform.rotate(
          angle: angle,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.navigation, size: 22, color: edge),
              Icon(Icons.navigation, size: 15, color: colour),
            ],
          ),
        ),
      ),
    );
  }

  final (start, finish) = reversed
      ? (t.line.end, t.line.start)
      : (t.line.start, t.line.end);
  if (backTo != null) {
    out.add(
      MapLine(
        id: 'trex-back',
        points: [at(backTo.from), at(backTo.to)],
        color: colour,
        width: 3,
        pattern: MapLinePattern.dotted,
      ),
    );
  }
  out
    ..add(
      MapMarker(
        id: 'trex-start',
        position: at(start),
        size: const Size(28, 28),
        anchor: const Alignment(-0.4, 0.8),
        interactive: false,
        child: const Icon(Icons.flag, size: 28, color: Color(0xFF2E7D32)),
      ),
    )
    ..add(
      MapMarker(
        id: 'trex-finish',
        position: at(finish),
        size: const Size(28, 28),
        anchor: const Alignment(-0.4, 0.8),
        interactive: false,
        child: Icon(
          Icons.sports_score,
          size: 28,
          color: dark ? Colors.white : Colors.black,
        ),
      ),
    );

  if (photo != null) {
    for (final p in t.photos) {
      out.add(
        MapMarker(
          id: 'trex-photo:${p.id}',
          position: at(p.position),
          size: const Size(40, 40),
          onTap: onPhoto == null ? null : () => onPhoto(t, p),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: edge, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: photo(p),
            ),
          ),
        ),
      );
    }
  }

  return out..addAll(waypoints(t));
}
