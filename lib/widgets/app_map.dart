import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';

import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../screens/offline_maps_screen.dart';
import '../services/app_settings_service.dart';
import '../services/map_packs_service.dart';
import '../services/routing_service.dart';
import '../services/water_routing_service.dart';
import '../utils/app_logger.dart';
import '../utils/format_bytes.dart';
import 'charts_notice_dialog.dart';

/// The map every MeshTrax map screen draws, with the credits the data's
/// licences require. Charts open the "Not for navigation" dialog once a run
/// (not from [compact] maps).
///
/// Everything drawn works without signal: downloaded maps and, where none
/// is downloaded, the base map bundled with the app, down to towns and
/// major roads. Past the base map's detail the map stops zooming in and
/// offers a "Download a region for detail" card. Unless the user turns it
/// off, a teal outline marks the downloaded areas of the map that's showing.
///
/// The map, contours and light/dark come from the user's settings unless a
/// screen overrides them. See docs/technical/offline-maps-roadmap.md, "App
/// architecture".
class AppMap extends StatefulWidget {
  /// Where no region is downloaded, the map stops zooming in here: the
  /// base map's detail ends (about 25 km across a phone; Martin).
  static const baseMapZoom = 10.0;

  final List<MapOverlay> overlays;
  final OfflineMapController? controller;
  final MapCamera? initialCamera;
  final MapFit? initialFit;
  final double minZoom;
  final double maxZoom;
  final ValueChanged<LatLng>? onTap;
  final ValueChanged<LatLng>? onLongPress;
  final ValueChanged<MapCamera>? onCameraChanged;

  /// A drag of the map starts (not a zoom).
  final VoidCallback? onDrag;

  /// Overrides the map chosen in settings.
  final MapType? mapType;

  /// Overrides the contours setting.
  final bool? contours;

  /// The screen draws its own place icons here (Points of interest): the
  /// map drops its icons for the same kinds and keeps their names.
  final bool appPlaces;

  /// A small map (e.g. in a dialog): no "Download a region" card, and where
  /// nothing is downloaded it opens no closer than the base map's detail.
  final bool compact;

  /// A drawing's frame: the camera stays exactly where it's put, past the
  /// base map's detail too, so the drawing lines up with the map.
  final bool exact;

  /// Takes the credits the data's licences require, for the caller to show
  /// (a drawing keeps them off its frame). Without it the map shows them.
  final ValueChanged<List<String>>? onCreditsChanged;

  /// Width of the screen's map buttons at the right edge: the offline card
  /// sits beside them rather than above.
  final double controlsWidth;

  /// Width of the screen's map buttons at the left edge: the credits and
  /// the offline card sit beside them.
  final double leftControlsWidth;

  /// How much of the map's bottom a sheet covers: the credits and the
  /// offline card stay above it.
  final ValueListenable<double>? coveredBottom;

  /// The downloaded areas' outline.
  static const areaColor = Color(0xFF00897B);

  const AppMap({
    super.key,
    this.overlays = const [],
    this.controller,
    this.initialCamera,
    this.initialFit,
    // About a continent on a phone, as far out as the world map is drawn
    // (Martin).
    this.minZoom = 2,
    this.maxZoom = 17,
    this.onTap,
    this.onLongPress,
    this.onCameraChanged,
    this.onDrag,
    this.mapType,
    this.contours,
    this.appPlaces = false,
    this.compact = false,
    this.exact = false,
    this.onCreditsChanged,
    this.controlsWidth = 0,
    this.leftControlsWidth = 0,
    this.coveredBottom,
  });

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  /// Whether installed packs cover the view centre; null until known.
  bool? _covered;

  /// The zoom cap while [_covered] is false: the base map's detail, or the
  /// zoom the view had when it left the downloaded regions, so panning off
  /// one never zooms the map out.
  double _uncoveredMaxZoom = AppMap.baseMapZoom;
  double _zoom = 0;
  MapStyleState? _style;

  /// The load failure already in the log.
  Object? _loggedError;

  /// Whether the camera has settled at the zoom cap, where the "Download a
  /// region" card explains why the map stops zooming in.
  bool _atZoomStop = false;

  /// The downloadable region at the view centre, once the camera settles.
  String? _regionPath;

  /// The NOAA chart areas at the view centre, once the camera settles.
  List<ChartArea> _chartsHere = const [];
  Timer? _settle;

  /// The downloaded areas' outlines plus the screen's overlays, kept while
  /// their inputs don't change so the map doesn't rebuild its layers.
  var _overlays = const <MapOverlay>[];
  Object? _overlaysKey;

  @override
  void dispose() {
    _settle?.cancel();
    super.dispose();
  }

  void _onCameraChanged(MapCamera camera) {
    _zoom = camera.zoom;
    widget.onCameraChanged?.call(camera);
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      final maps = context.read<MapPacksService>();
      final path = maps.regions?.regionAt(camera.center)?.path;
      final charts = maps.chartAreas?.areasAt(camera.center) ?? const [];
      final atZoomStop = camera.zoom >= _uncoveredMaxZoom - 0.5;
      if (path != _regionPath ||
          !listEquals(charts, _chartsHere) ||
          atZoomStop != _atZoomStop) {
        setState(() {
          _regionPath = path;
          _chartsHere = charts;
          _atZoomStop = atZoomStop;
        });
      }
    });
  }

  List<MapOverlay> _withAreas(
    MapPacksService maps, {
    required MapType type,
    required bool outline,
  }) {
    final key = (
      widget.overlays,
      type,
      outline,
      maps.installed,
      maps.regions,
      maps.chartAreas,
    );
    if (key != _overlaysKey) {
      _overlaysKey = key;
      _overlays = [
        if (outline)
          for (final MapEntry(key: path, value: polygons)
              in maps.downloadedAreas(type).entries)
            for (final (i, polygon) in polygons.indexed)
              if (polygon.isNotEmpty)
                MapPolygon(
                  id: 'downloaded-area:$path:$i',
                  points: polygon.first,
                  holes: polygon.sublist(1),
                  fillColor: Colors.transparent,
                  strokeColor: AppMap.areaColor,
                  strokeWidth: 3,
                ),
        ...widget.overlays,
      ];
    }
    return _overlays;
  }

  @override
  Widget build(BuildContext context) {
    final maps = context.watch<MapPacksService>();
    final settings = context.select<AppSettingsService, AppSettings>(
      (s) => s.settings,
    );
    final type =
        widget.mapType ?? MapType.parse(settings.mapType) ?? MapType.osm;
    final dark = settings.mapTheme == 'dark';
    final styleId = maps.styleId(type, dark: dark);
    if (styleId == null) return const SizedBox.expand();

    // A small map close in where nothing is downloaded would show a single
    // stretched colour: it opens where the base map's detail ends instead,
    // with the town around its pin.
    final initialCamera = switch (widget.initialCamera) {
      final c?
          when widget.compact &&
              !widget.exact &&
              c.zoom > AppMap.baseMapZoom &&
              !maps.downloadedAt(type, c.center) =>
        c.copyWith(zoom: AppMap.baseMapZoom),
      final c => c,
    };

    final style = _style;
    final routingCredits = context.select<RoutingService?, List<String>?>(
      (r) => r?.credits,
    );
    final routingNotices = context.select<RoutingService?, List<String>?>(
      (r) => r?.notices,
    );
    final waterCredits = context.select<WaterRoutingService?, List<String>?>(
      (w) => w?.credits,
    );
    final credits = [
      ...creditsIn([
        ...?style?.credits,
        // Routes draw on any map while routing data is installed, and
        // trips on the water on the charts.
        ...?routingCredits,
        if (type == MapType.charts) ...?waterCredits,
        // The hints' park lists color the street map's parks.
        if (type == MapType.osm && settings.mapParks)
          ...?maps.hints?.parkCredits,
      ]),
      ...noticesIn([...?style?.notices, ...?routingNotices]),
    ];
    // Charts say at any zoom that none is drawn here; the street and topo
    // maps have the base map until it stops zooming in.
    final showCard =
        !widget.compact &&
        _covered == false &&
        (type == MapType.charts || _atZoomStop);

    return Stack(
      children: [
        OfflineMapView(
          styleId: styleId,
          styleRegistry: maps.styles,
          packs: maps.mapPacks(
            contours: widget.contours ?? settings.mapContours,
            hillShading: settings.mapHillShading,
          ),
          units: settings.unitSystem == UnitSystem.imperial
              ? Units.imperial
              : Units.metric,
          controller: widget.controller,
          initialCamera: initialCamera,
          initialFit: widget.initialFit,
          minZoom: widget.minZoom,
          maxZoom: _covered == false && !widget.exact
              ? math.min(widget.maxZoom, _uncoveredMaxZoom)
              : widget.maxZoom,
          overlays: _withAreas(
            maps,
            type: type,
            outline: !widget.compact && settings.mapDownloadedAreas,
          ),
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onDrag: widget.onDrag,
          onCameraChanged: _onCameraChanged,
          appPlaces: widget.appPlaces,
          errorBuilder: (context, error) {
            if (!identical(error, _loggedError)) {
              _loggedError = error;
              appLogger.warn('Map failed to load: $error', tag: 'Maps');
            }
            return Center(child: Text(context.l10n.map_failedToLoad));
          },
          hiddenGroups: {if (!settings.mapParks) 'parks'},
          lists: maps.hints?.styleLists ?? const {},
          onCoverageChanged: (covered) => setState(() {
            _covered = covered;
            if (!covered) {
              _uncoveredMaxZoom = math.max(AppMap.baseMapZoom, _zoom);
              _atZoomStop = _zoom >= _uncoveredMaxZoom - 0.5;
            }
          }),
          onStyleLoaded: (s) {
            setState(() => _style = s);
            widget.onCreditsChanged?.call([...s.credits, ...s.notices]);
            // Mini maps draw charts too, but the notice is for the map
            // screens, not a pop-up over a chat or a dialog.
            if (s.disclaimer != null && !widget.compact) {
              unawaited(showChartsNoticeIfNeeded(context));
            }
          },
        ),
        if (showCard)
          _AboveSheet(
            covered: widget.coveredBottom,
            builder: (covered) => Positioned(
              left: widget.leftControlsWidth > 0 ? widget.leftControlsWidth : 8,
              // Beside the screen's map buttons and above the credits chip,
              // or clear of the screen's floating action button.
              right: widget.controlsWidth > 0 ? widget.controlsWidth : 8,
              bottom: (widget.controlsWidth > 0 ? 40 : 88) + covered,
              child: Center(
                child: type == MapType.charts
                    ? _NoCharts(areas: _chartsHere)
                    : _NoOfflineMap(regionPath: _regionPath),
              ),
            ),
          ),
        if (credits.isNotEmpty && widget.onCreditsChanged == null)
          _AboveSheet(
            covered: widget.coveredBottom,
            builder: (covered) => Positioned(
              left: widget.leftControlsWidth > 0 ? widget.leftControlsWidth : 8,
              bottom: 8 + covered,
              child: AttributionChip(credits: credits, dark: dark),
            ),
          ),
      ],
    );
  }
}

/// Builds [builder] with how much of the map's bottom a sheet covers.
class _AboveSheet extends StatelessWidget {
  final ValueListenable<double>? covered;
  final Widget Function(double covered) builder;

  const _AboveSheet({required this.covered, required this.builder});

  @override
  Widget build(BuildContext context) => covered == null
      ? builder(0)
      : ValueListenableBuilder(
          valueListenable: covered!,
          builder: (context, value, _) => builder(value),
        );
}

/// Where the base map stops zooming in: what to download for detail.
class _NoOfflineMap extends StatelessWidget {
  final String? regionPath;
  const _NoOfflineMap({required this.regionPath});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maps = context.watch<MapPacksService>();
    final region = regionPath == null ? null : maps.regions?[regionPath!];
    final packs = region == null
        ? const <PackIndexEntry>[]
        : maps.defaultSelection(region.path);
    final size = packs.fold(0, (sum, e) => sum + e.bytes);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          title: Text(l10n.map_downloadForDetail),
          subtitle: Text(
            packs.isEmpty
                ? l10n.offlineMaps_title
                : l10n.map_downloadRegion(region!.name, formatBytes(size)),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => OfflineMapsScreen(
                initialRegionPath: packs.isEmpty ? null : region!.path,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// On the Charts map, where no chart is drawn: why, and which chart area
/// to download.
class _NoCharts extends StatelessWidget {
  final List<ChartArea> areas;
  const _NoCharts({required this.areas});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maps = context.watch<MapPacksService>();
    // Downloaded, but nothing drawn: charts start at closer zooms.
    if (areas.any((a) => maps.installedRegions.contains(a.packRegion))) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(l10n.map_zoomInForCharts),
        ),
      );
    }
    final offers = [
      for (final a in areas)
        if (maps.chartPackOf(a.packRegion) case final e?) (a, e),
    ];
    // One of them already on its way: offer no neighbour meanwhile.
    final (
      area,
      entry,
    ) = offers.any((o) => maps.statusOf(o.$2) != PackStatus.available)
        ? (null, null)
        : offers.firstOrNull ?? (null, null);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          title: Text(l10n.map_noCharts),
          subtitle: Text(
            area == null || entry == null
                ? l10n.offlineMaps_title
                : l10n.map_downloadRegion(
                    l10n.offlineMaps_chartsName(area.name),
                    formatBytes(entry.bytes),
                  ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => area == null
                  ? const OfflineMapsScreen(initialTab: OfflineMapsTab.charts)
                  : OfflineMapsScreen(initialChartArea: area.packRegion),
            ),
          ),
        ),
      ),
    );
  }
}
