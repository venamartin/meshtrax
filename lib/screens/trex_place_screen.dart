import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxtrex/traxtrex.dart' show TrailPoint;

import '../l10n/l10n.dart';
import '../models/trex.dart';
import '../services/app_settings_service.dart';
import '../widgets/app_map.dart';
import '../widgets/map_controls.dart';
import '../widgets/map_layers_sheet.dart';
import '../widgets/trex_sheet.dart' show trexWaypointIcon;

/// Where a Trex photo was taken, picked on a map of the Trex and its
/// waypoints: tap, then Place here. Pops with the point, from [from] when
/// moving one.
class TrexPlaceScreen extends StatefulWidget {
  const TrexPlaceScreen({super.key, required this.trex, this.from});

  final Trex trex;
  final TrailPoint? from;

  @override
  State<TrexPlaceScreen> createState() => _TrexPlaceScreenState();
}

class _TrexPlaceScreenState extends State<TrexPlaceScreen> {
  final _controller = OfflineMapController();
  late TrailPoint? _at = widget.from;

  LatLng _latLng(TrailPoint p) => LatLng(p.lat, p.lon);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = context.watch<AppSettingsService>().settings;
    final edge = settings.mapTheme == 'dark'
        ? const Color(0xE6000000)
        : const Color(0xE6FFFFFF);
    final t = widget.trex;
    final b = t.bounds;
    final colour = Color(t.colour);
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(t.name)),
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
            onTap: (p) =>
                setState(() => _at = (lat: p.latitude, lon: p.longitude)),
            overlays: [
              for (var s = 0; s < t.line.segments.length; s++)
                MapLine(
                  id: 'place-edge:$s',
                  points: [for (final p in t.line.segments[s]) _latLng(p)],
                  color: edge,
                  width: 9,
                ),
              for (final (i, run) in t.line.runs.indexed)
                MapLine(
                  id: 'place-line:$i',
                  points: [for (final p in run.points) _latLng(p)],
                  color: colour,
                  width: 5,
                  pattern: run.straight
                      ? MapLinePattern.dashed
                      : MapLinePattern.solid,
                ),
              for (final (i, w) in t.waypoints.indexed)
                MapMarker(
                  id: 'place-waypoint:$i',
                  position: _latLng(w.position),
                  size: const Size(24, 24),
                  label: w.name.isEmpty ? null : w.name,
                  labelMinZoom: 13,
                  interactive: false,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colour,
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
              if (_at case final at?)
                MapMarker(
                  id: 'place-photo',
                  position: _latLng(at),
                  size: const Size(36, 36),
                  anchor: Alignment.bottomCenter,
                  interactive: false,
                  child: Icon(
                    Icons.location_on,
                    size: 36,
                    color: theme.colorScheme.primary,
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
                        l10n.trex_placePickHint,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      onPressed: _at == null
                          ? null
                          : () => Navigator.pop(context, _at),
                      child: Text(l10n.trex_placeHereButton),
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
