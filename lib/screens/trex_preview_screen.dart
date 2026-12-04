import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxtrex/traxtrex.dart' hide distanceM;

import '../helpers/geo_format.dart';
import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../widgets/app_map.dart';
import '../widgets/map_controls.dart';
import '../widgets/map_layers_sheet.dart';
import '../widgets/trex_sheet.dart' show trexWaypointIcon;

/// A Trex that came over the radio, on the map before it's saved: its
/// line, its ends and its waypoints, with Save.
class TrexPreviewScreen extends StatefulWidget {
  const TrexPreviewScreen({
    super.key,
    required this.name,
    required this.line,
    required this.waypoints,
    required this.colour,
    this.onSave,
  });

  final String name;
  final TrexLine line;
  final List<TrexEditWaypoint> waypoints;
  final Color colour;

  /// Null once saved.
  final VoidCallback? onSave;

  @override
  State<TrexPreviewScreen> createState() => _TrexPreviewScreenState();
}

class _TrexPreviewScreenState extends State<TrexPreviewScreen> {
  final _controller = OfflineMapController();

  LatLng _at(TrailPoint p) => LatLng(p.lat, p.lon);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = context.watch<AppSettingsService>().settings;
    final edge = settings.mapTheme == 'dark'
        ? const Color(0xE6000000)
        : const Color(0xE6FFFFFF);
    final line = widget.line;
    final b = line.bounds;
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(widget.name)),
      body: Stack(
        children: [
          AppMap(
            controller: _controller,
            controlsWidth: MapControls.width,
            initialCamera: MapCamera(
              center: LatLng(
                (b.minLat + b.maxLat) / 2,
                (b.minLon + b.maxLon) / 2,
              ),
              zoom: 12,
            ),
            initialFit: MapFit.bounds(
              LatLngBounds(
                south: b.minLat,
                west: b.minLon,
                north: b.maxLat,
                east: b.maxLon,
              ),
              padding: const EdgeInsets.fromLTRB(40, 40, 40, 140),
            ),
            overlays: [
              for (var s = 0; s < line.segments.length; s++) ...[
                MapLine(
                  id: 'preview-edge:$s',
                  points: [for (final p in line.segments[s]) _at(p)],
                  color: edge,
                  width: 9,
                ),
              ],
              for (final (i, run) in line.runs.indexed)
                MapLine(
                  id: 'preview-line:$i',
                  points: [for (final p in run.points) _at(p)],
                  color: widget.colour,
                  width: 5,
                  pattern: run.straight
                      ? MapLinePattern.dashed
                      : MapLinePattern.solid,
                ),
              MapMarker(
                id: 'preview-start',
                position: _at(line.start),
                size: const Size(28, 28),
                anchor: const Alignment(-0.4, 0.8),
                interactive: false,
                child: const Icon(
                  Icons.flag,
                  size: 28,
                  color: Color(0xFF2E7D32),
                ),
              ),
              for (var i = 0; i < widget.waypoints.length; i++)
                MapMarker(
                  id: 'preview-waypoint:$i',
                  position: _at(widget.waypoints[i].position),
                  size: const Size(24, 24),
                  interactive: false,
                  label: widget.waypoints[i].name.isEmpty
                      ? null
                      : widget.waypoints[i].name,
                  labelMinZoom: 13,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.colour,
                      shape: BoxShape.circle,
                      border: Border.all(color: edge, width: 2),
                    ),
                    child: Icon(
                      trexWaypointIcon(widget.waypoints[i].symbol),
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16 + MapControls.width,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: Material(
              elevation: 2,
              borderRadius: BorderRadius.circular(12),
              color: theme.colorScheme.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        [
                          GeoFormat.distanceText(
                            line.lengthM,
                            settings.unitSystem,
                          ),
                          if (line.straightM > 0)
                            l10n.trex_offPaths(
                              GeoFormat.distanceText(
                                line.straightM,
                                settings.unitSystem,
                              ),
                            ),
                          if (widget.waypoints.isNotEmpty)
                            l10n.trex_waypointCount(widget.waypoints.length),
                        ].join(' · '),
                        style: theme.textTheme.labelLarge,
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: widget.onSave == null
                          ? null
                          : () {
                              widget.onSave!();
                              Navigator.pop(context);
                            },
                      icon: const Icon(Icons.save_alt, size: 18),
                      label: Text(l10n.common_save),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: MapControls(
        controller: _controller,
        onLayers: () => showMapLayersSheet(context),
      ),
    );
  }
}
