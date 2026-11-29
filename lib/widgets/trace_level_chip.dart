import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traxmap/latlong2.dart';
import 'package:traxmap/traxmap.dart' hide LatLng, LatLngBounds;

import 'path_trace_timeline.dart';
import 'signal_ui.dart';

/// How well one link of an answered trace was heard, on the map beside the
/// radio that heard it (owner, 2026-11-29: "add the signal strength on the
/// map on the lines between the repeaters. If visible and the zoom is
/// correct"). A readout, flat and outlined: four bars in the colour the
/// trace sheet grades it with, and the decibels.
class TraceLevelChip extends StatelessWidget {
  final double level;
  final int tier;

  const TraceLevelChip({super.key, required this.level, required this.tier});

  /// The room it takes on the map.
  static const size = Size(76, 24);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = signalUiForStrengthTier(tier).color;
    final lit = 4 - tier.clamp(0, 4);
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          child: FittedBox(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 4; i++)
                  Container(
                    width: 3,
                    height: 4.0 + i * 2.5,
                    margin: const EdgeInsetsDirectional.only(end: 1.5),
                    decoration: BoxDecoration(
                      color: i < lit
                          ? color
                          : scheme.onSurfaceVariant.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                const SizedBox(width: 4),
                Text(
                  pathTraceDb(level),
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 12,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The room a repeater's badge takes at each end of a link.
const _endSize = Size.square(36);

/// The chips of an answered trace, at package zoom [zoom]. [levels] are in
/// the answer's order: one for each link of [out] (this radio, then the
/// repeaters out), then one for each link of [back] (the repeater it turned
/// at, the repeaters back, this radio). A point is null where that radio
/// has no place. Each chip sits a third of the way along its link from the
/// radio that heard it, and only where it clears both ends and the chips
/// before it: with the map zoomed out, none.
List<MapMarker> traceLevelMarkers({
  required List<double> levels,
  required List<LatLng?> out,
  required List<LatLng?> back,
  required double zoom,
  required int? spreadingFactor,
}) {
  final links = [
    for (var i = 0; i + 1 < out.length; i++) (out[i], out[i + 1]),
    for (var i = 0; i + 1 < back.length; i++) (back[i], back[i + 1]),
  ];
  if (links.length != levels.length) return const [];
  final camera = MapCamera(center: const LatLng(0, 0).toOvm(), zoom: zoom);
  Offset px(LatLng p) => camera.project(p.toOvm());
  final taken = <Rect>[];
  final chips = <MapMarker>[];
  for (var i = 0; i < links.length; i++) {
    final (from, to) = links[i];
    if (from == null || to == null) continue;
    final heard = px(to);
    final at = heard + (px(from) - heard) / 3;
    final box = Rect.fromCenter(
      center: at,
      width: TraceLevelChip.size.width,
      height: TraceLevelChip.size.height,
    );
    final ends = [
      for (final end in [heard, px(from)])
        Rect.fromCenter(
          center: end,
          width: _endSize.width,
          height: _endSize.height,
        ),
    ];
    if ([...ends, ...taken].any(box.overlaps)) continue;
    taken.add(box);
    chips.add(
      MapMarker(
        id: 'trace-level:$i',
        position: camera.unproject(at),
        size: TraceLevelChip.size,
        interactive: false,
        child: TraceLevelChip(
          level: levels[i],
          tier: pathTraceLevelTier(levels[i], spreadingFactor),
        ),
      ),
    );
  }
  return chips;
}
