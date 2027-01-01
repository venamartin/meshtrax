import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
import 'package:latlong2/latlong.dart' as ll;

import '../packs/geo.dart';
import '../view/camera.dart';
import '../view/map_controller.dart';
import '../view/overlays.dart';
import '../packs/attribution.dart';
import 'composite_pmtiles_provider.dart';
import 'gap_fill_provider.dart';
import 'map_memory_on_hide.dart';
import 'sprite_sheets.dart';

/// Renders a resolved style with flutter_map + flutter_map_vector_tiles.
///
/// Chosen for now because it runs on every platform including Linux desktop.
/// The Phase 2 measurements on phones still decide whether it stays.
///
/// All zooms in and out of this widget are package zooms (MapLibre
/// convention); [_FlutterMapRendererState._zoomOffset] is the only place
/// they meet flutter_map's.
class FlutterMapRenderer extends StatefulWidget {
  /// A style already resolved by `StyleRegistry`: vector sources point at
  /// `pmtiles://file:///…` URLs, and `sprite`, if any, at a sheet in the
  /// asset bundle (`asset:sprites/light`, see `bundledSprites`).
  final Map<String, Object?> style;
  final MapCamera? initialCamera;
  final MapFit? initialFit;
  final double minZoom;
  final double maxZoom;
  final List<MapOverlay> overlays;
  final MapLabelStyle labelStyle;
  final List<Widget> extraLayers;

  /// Style sources whose tiles count as "the map is covered here".
  final Set<String> coverageSources;

  /// Style sources drawn only where [coverageSources] have no tile (see
  /// [GapFillProvider]).
  final Set<String> fillSources;

  /// Reports, once the camera settles, whether [coverageSources] have a tile
  /// at the view centre. Called only when the answer changes.
  final ValueChanged<bool>? onCoverageChanged;

  final OfflineMapController? controller;
  final ValueChanged<MapCamera>? onCameraChanged;
  final ValueChanged<LatLng>? onTap;

  /// A long-press, or a right-click with a mouse.
  final ValueChanged<LatLng>? onLongPress;

  /// A drag of the map starts: one finger or the mouse, not a pinch, a
  /// double-tap or the wheel, which zoom.
  final VoidCallback? onDrag;

  /// Device pixels per logical pixel for tile bitmaps; null = auto.
  ///
  /// flutter_map_vector_tiles draws each tile once into a bitmap at a whole
  /// zoom level and stretches it up to 2x until the next level, which looks
  /// soft just below each whole zoom. Drawing the bitmaps denser than the
  /// screen keeps lines sharp; the auto value is twice the screen density,
  /// capped at 4. Costs memory and raster time in proportion to its square.
  final double? tileResolution;

  /// Shown in place of a map that failed to load; nothing without it. The
  /// app gives the words, in its own language.
  final Widget Function(BuildContext context, Object error)? errorBuilder;

  const FlutterMapRenderer({
    super.key,
    required this.style,
    this.initialCamera,
    this.initialFit,
    this.minZoom = 0,
    this.maxZoom = 18,
    this.overlays = const [],
    this.labelStyle = const MapLabelStyle(),
    this.extraLayers = const [],
    this.coverageSources = const {},
    this.fillSources = const {},
    this.onCoverageChanged,
    this.controller,
    this.onCameraChanged,
    this.onTap,
    this.onLongPress,
    this.onDrag,
    this.tileResolution,
    this.errorBuilder,
  });

  /// The tile bitmap density used for a screen of [devicePixelRatio].
  static double effectiveTileResolution(
    double devicePixelRatio,
    double? requested,
  ) =>
      requested ??
      math.max(devicePixelRatio, math.min(devicePixelRatio * 2, 4));

  /// The theme id, which keys the renderer's tile cache: the style's name
  /// and its layers. A units switch keeps the name but swaps twin layers,
  /// so the name alone kept serving tiles drawn in the old units.
  static String themeIdOf(Map<String, Object?> style) =>
      '${style['name']}#${jsonEncode(style['layers']).hashCode}';

  @override
  State<FlutterMapRenderer> createState() => _FlutterMapRendererState();
}

class _FlutterMapRendererState extends State<FlutterMapRenderer>
    implements OfflineMapDelegate {
  // flutter_map zooms use 256px tiles; MapCamera and the styles use
  // MapLibre's 512px convention, one level lower for the same view.
  static const double _zoomOffset = 1;

  final _map = fm.MapController();
  bool _ready = false;

  vt.TileProviders? _providers;
  var _loads = 0;
  var _local = <String, CompositePmTilesProvider>{};
  Widget? _vectorLayer; // kept so parent rebuilds don't rebuild it
  Object? _error;

  TileCoverage _coverage = const TileCoverage([]);
  bool? _covered;
  Timer? _coverageTimer;

  final _lineHits = fm.LayerHitNotifier<MapOverlay>(null);
  final _polygonHits = fm.LayerHitNotifier<MapOverlay>(null);
  late _Overlays _overlays = _Overlays.from(widget.overlays);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(FlutterMapRenderer old) {
    super.didUpdateWidget(old);
    // The fill sources' providers are built around the coverage sources.
    if (!identical(old.style, widget.style) ||
        !setEquals(old.fillSources, widget.fillSources) ||
        !setEquals(old.coverageSources, widget.coverageSources)) {
      _load();
    }
    if (!identical(old.overlays, widget.overlays)) {
      _overlays = _Overlays.from(widget.overlays);
    }
    if (!identical(old.controller, widget.controller)) {
      old.controller?.detach(this);
      if (_ready) widget.controller?.attach(this);
    }
  }

  Future<void> _load() async {
    final load = ++_loads;
    final style = widget.style;
    final providers = <String, CompositePmTilesProvider>{};
    try {
      final sources = (style['sources'] as Map<String, Object?>?) ?? {};
      for (final MapEntry(:key, :value) in sources.entries) {
        final source = value as Map<String, Object?>;
        final urls = sourceUrls(source);
        if (source['type'] != 'vector' || urls.isEmpty) continue;
        final files = [
          for (final url in urls)
            if (url.startsWith('pmtiles://'))
              File(Uri.parse(url.substring('pmtiles://'.length)).toFilePath())
            else
              throw UnsupportedError('Source "$key" is not a local pack: $url'),
        ];
        providers[key] = await CompositePmTilesProvider.open(files);
      }
      final masks = [
        for (final source in widget.coverageSources)
          if (!widget.fillSources.contains(source)) ?providers[source],
      ];
      final served = <String, vt.VectorTileProvider>{
        for (final MapEntry(:key, :value) in providers.entries)
          key: widget.fillSources.contains(key)
              ? GapFillProvider(value, masks: masks)
              : value,
      };
      final theme = vt.ThemeReader(
        logger: kDebugMode ? const vt.Logger.console() : const vt.Logger.noop(),
      ).read(style, id: FlutterMapRenderer.themeIdOf(style));
      final sprites = await loadSpriteSheet(style['sprite']);
      if (!mounted || load != _loads) {
        vt.TileProviders(served).dispose();
        return;
      }
      _providers?.dispose();
      final tileProviders = vt.TileProviders(served);
      setState(() {
        _providers = tileProviders;
        _local = providers;
        _vectorLayer = MapMemoryOnHide(
          child: vt.VectorTileLayer(
            theme: theme,
            tileProviders: tileProviders,
            sprites: sprites,
          ),
        );
        _error = null;
      });
      _updateCoverage();
    } catch (e) {
      vt.TileProviders(providers).dispose();
      // A newer load has the map now: this one's failure (a pack it opened
      // was replaced meanwhile) says nothing about it.
      if (mounted && load == _loads) setState(() => _error = e);
    }
  }

  void _updateCoverage() {
    _coverage = TileCoverage([
      for (final source in widget.coverageSources) ?_local[source],
    ]);
    _scheduleCoverage();
  }

  /// Checks coverage once the camera has been still for a moment.
  void _scheduleCoverage() {
    if (widget.onCoverageChanged == null) return;
    _coverageTimer?.cancel();
    _coverageTimer = Timer(const Duration(milliseconds: 250), _checkCoverage);
  }

  Future<void> _checkCoverage() async {
    if (!_ready || !mounted) return;
    // flutter_map_vector_tiles draws a pack from the whole flutter_map zoom
    // that equals its lowest zoom (one level early, stretched); a tile one
    // level finer than that display level matches what it draws.
    final display = _map.camera.zoom.floor();
    final tile = _tileAt(camera.center, display + 1);
    final coverage = _coverage;
    final covered = await coverage.covers(tile.z, tile.x, tile.y);
    // The style loaded again meanwhile: this answer came from the packs it
    // closed.
    if (!mounted || !identical(coverage, _coverage) || covered == _covered) {
      return;
    }
    _covered = covered;
    widget.onCoverageChanged?.call(covered);
  }

  static vt.TileKey _tileAt(LatLng p, int z) {
    final n = 1 << z;
    final lat = p.latitude.clamp(-85.0511, 85.0511) * math.pi / 180;
    final x = ((p.longitude + 180) / 360 * n).floor().clamp(0, n - 1);
    final y =
        ((1 - math.log(math.tan(lat) + 1 / math.cos(lat)) / math.pi) / 2 * n)
            .floor()
            .clamp(0, n - 1);
    return vt.TileKey(z, x, y);
  }

  @override
  void dispose() {
    _coverageTimer?.cancel();
    widget.controller?.detach(this);
    _map.dispose();
    _providers?.dispose();
    _lineHits.dispose();
    _polygonHits.dispose();
    super.dispose();
  }

  // --- OfflineMapDelegate -------------------------------------------------

  @override
  MapCamera get camera => MapCamera(
    center: _ovm(_map.camera.center),
    zoom: _map.camera.zoom - _zoomOffset,
  );

  @override
  LatLngBounds get visibleBounds {
    final b = _map.camera.visibleBounds;
    return LatLngBounds(
      south: b.south,
      west: b.west,
      north: b.north,
      east: b.east,
    );
  }

  @override
  void move(LatLng center, double? zoom) => _map.move(
    _ll(center),
    zoom == null ? _map.camera.zoom : zoom + _zoomOffset,
  );

  @override
  Offset toScreen(LatLng point) => _map.camera.latLngToScreenOffset(_ll(point));

  @override
  void fit(MapFit fit) {
    if (fit.isSinglePoint) {
      // A fit without extent would zoom to the limit; clamp it instead, with
      // the point in the middle of what the padding leaves. No further in
      // than the map goes, or the shift would be for a zoom it doesn't get.
      final zoom =
          math.min(fit.maxZoom ?? widget.maxZoom, widget.maxZoom) + _zoomOffset;
      final p = fit.padding;
      final shift = Offset((p.left - p.right) / 2, (p.top - p.bottom) / 2);
      final camera = _map.camera;
      _map.move(
        camera.unprojectAtZoom(
          camera.projectAtZoom(_ll(fit.coordinates.first), zoom) - shift,
          zoom,
        ),
        zoom,
      );
    } else {
      _map.fitCamera(_cameraFit(fit));
    }
  }

  fm.CameraFit _cameraFit(MapFit fit) => fm.CameraFit.coordinates(
    coordinates: [for (final p in fit.coordinates) _ll(p)],
    padding: fit.padding,
    maxZoom: fit.maxZoom == null ? null : fit.maxZoom! + _zoomOffset,
    minZoom: fit.minZoom == null ? 0 : fit.minZoom! + _zoomOffset,
  );

  void _onMapReady() {
    _ready = true;
    widget.controller?.attach(this);
    _scheduleCoverage();
    // Report the starting camera too (apps derive label visibility etc. from
    // it); after the frame, as listeners usually call setState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onCameraChanged?.call(camera);
    });
  }

  // --- Gestures -------------------------------------------------------------

  void _handleTap(fm.TapPosition _, ll.LatLng p) => widget.onTap?.call(_ovm(p));

  void _handleLongPress(fm.TapPosition _, ll.LatLng p) =>
      widget.onLongPress?.call(_ovm(p));

  void _handleMapEvent(fm.MapEvent event) {
    if (event.source == fm.MapEventSource.dragStart) widget.onDrag?.call();
  }

  void _handlePosition(fm.MapCamera c, bool _) {
    widget.onCameraChanged?.call(
      MapCamera(center: _ovm(c.center), zoom: c.zoom - _zoomOffset),
    );
    if (_ready) widget.controller?.cameraChanged();
    _scheduleCoverage();
  }

  /// Wraps an interactive line/polygon layer: a tap or long-press (or
  /// right-click) on an overlay goes to its handler; if it has none for that
  /// gesture, the map's handler gets it instead, so overlays never swallow
  /// map gestures.
  Widget _interactive(fm.LayerHitNotifier<MapOverlay> hits, Widget layer) {
    void longPress() {
      final hit = hits.value;
      final o = hit?.hitValues.firstOrNull;
      if (o?.onLongPress != null) {
        o!.onLongPress!();
      } else if (hit != null) {
        widget.onLongPress?.call(_ovm(hit.coordinate));
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.deferToChild,
      onTap: () {
        final hit = hits.value;
        final o = hit?.hitValues.firstOrNull;
        if (o?.onTap != null) {
          o!.onTap!();
        } else if (hit != null) {
          widget.onTap?.call(_ovm(hit.coordinate));
        }
      },
      onLongPress: longPress,
      onSecondaryTap: longPress,
      child: layer,
    );
  }

  // --- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      return widget.errorBuilder?.call(context, error) ?? const SizedBox();
    }
    final vectorLayer = _vectorLayer;
    if (vectorLayer == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final fit = widget.initialFit;
    final camera =
        widget.initialCamera ?? const MapCamera(center: LatLng(20, 0), zoom: 1);
    final singlePointFit = fit != null && fit.isSinglePoint;
    final o = _overlays;
    return fm.FlutterMap(
      mapController: _map,
      options: fm.MapOptions(
        initialCenter: _ll(
          singlePointFit ? fit.coordinates.first : camera.center,
        ),
        initialZoom:
            (singlePointFit ? (fit.maxZoom ?? widget.maxZoom) : camera.zoom) +
            _zoomOffset,
        initialCameraFit: fit != null && !singlePointFit
            ? _cameraFit(fit)
            : null,
        minZoom: widget.minZoom + _zoomOffset,
        maxZoom: widget.maxZoom + _zoomOffset,
        interactionOptions: const fm.InteractionOptions(
          flags: fm.InteractiveFlag.all & ~fm.InteractiveFlag.rotate,
        ),
        onMapReady: _onMapReady,
        onTap: _handleTap,
        onLongPress: _handleLongPress,
        onSecondaryTap: _handleLongPress,
        onPositionChanged: _handlePosition,
        onMapEvent: _handleMapEvent,
      ),
      children: [
        // The tile layer reads the screen density from MediaQuery to size
        // its bitmaps; give it the (higher) tile resolution instead.
        Builder(
          builder: (context) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                devicePixelRatio: FlutterMapRenderer.effectiveTileResolution(
                  media.devicePixelRatio,
                  widget.tileResolution,
                ),
              ),
              child: vectorLayer,
            );
          },
        ),
        // Holes cut by the fill rule. flutter_map's default off the web
        // subtracts each hole's path from the polygon's on every frame: over
        // the radio reach's shade that took 10 to 47 ms a frame on a PC, and
        // made zooming sluggish. No overlay's holes overlap, so the even-odd
        // rule draws the same.
        if (o.passivePolygons.isNotEmpty)
          fm.PolygonLayer(
            polygons: o.passivePolygons,
            painterFillMethod: fm.PolygonPainterFillMethod.evenOdd,
          ),
        if (o.activePolygons.isNotEmpty)
          _interactive(
            _polygonHits,
            fm.PolygonLayer<MapOverlay>(
              hitNotifier: _polygonHits,
              polygons: o.activePolygons,
              painterFillMethod: fm.PolygonPainterFillMethod.evenOdd,
            ),
          ),
        if (o.passiveLines.isNotEmpty)
          fm.PolylineLayer(polylines: o.passiveLines),
        if (o.activeLines.isNotEmpty)
          _interactive(
            _lineHits,
            fm.PolylineLayer<MapOverlay>(
              hitNotifier: _lineHits,
              polylines: o.activeLines,
            ),
          ),
        if (o.markers.isNotEmpty) fm.MarkerLayer(markers: o.markers),
        if (o.labelled.isNotEmpty)
          _MarkerLabelLayer(markers: o.labelled, style: widget.labelStyle),
        ...widget.extraLayers,
      ],
    );
  }

  static ll.LatLng _ll(LatLng p) => ll.LatLng(p.latitude, p.longitude);
  static LatLng _ovm(ll.LatLng p) => LatLng(p.latitude, p.longitude);
}

/// flutter_map versions of the app's overlays, rebuilt only when the
/// overlay list changes. Overlays without handlers go in passive layers,
/// which take no part in hit testing.
class _Overlays {
  final passivePolygons = <fm.Polygon<Object>>[];
  final activePolygons = <fm.Polygon<MapOverlay>>[];
  final passiveLines = <fm.Polyline<Object>>[];
  final activeLines = <fm.Polyline<MapOverlay>>[];
  final markers = <fm.Marker>[];
  final labelled = <MapMarker>[];

  _Overlays.from(List<MapOverlay> overlays) {
    for (final o in overlays) {
      switch (o) {
        case MapPolygon():
          final points = [for (final p in o.points) _pt(p)];
          final holes = [
            for (final hole in o.holes) [for (final p in hole) _pt(p)],
          ];
          if (o.hasHandlers) {
            activePolygons.add(
              fm.Polygon<MapOverlay>(
                points: points,
                holePointsList: holes,
                color: o.fillColor,
                borderColor: o.strokeColor,
                borderStrokeWidth: o.strokeWidth,
                hitValue: o,
              ),
            );
          } else {
            passivePolygons.add(
              fm.Polygon<Object>(
                points: points,
                holePointsList: holes,
                color: o.fillColor,
                borderColor: o.strokeColor,
                borderStrokeWidth: o.strokeWidth,
              ),
            );
          }
        case MapLine():
          final points = [for (final p in o.points) _pt(p)];
          final pattern = switch (o.pattern) {
            MapLinePattern.solid => const fm.StrokePattern.solid(),
            MapLinePattern.dashed => fm.StrokePattern.dashed(
              segments: [o.width * 3, o.width * 2],
            ),
            MapLinePattern.dotted => const fm.StrokePattern.dotted(),
          };
          if (o.hasHandlers) {
            activeLines.add(
              fm.Polyline<MapOverlay>(
                points: points,
                color: o.color,
                strokeWidth: o.width,
                pattern: pattern,
                hitValue: o,
              ),
            );
          } else {
            passiveLines.add(
              fm.Polyline<Object>(
                points: points,
                color: o.color,
                strokeWidth: o.width,
                pattern: pattern,
              ),
            );
          }
        case MapMarker():
          markers.add(_marker(o));
          if (o.label != null) labelled.add(o);
      }
    }
  }

  static fm.Marker _marker(MapMarker o) {
    final size = o.effectiveSize;
    final Widget body =
        o.child ??
        Center(
          child: Container(
            width: o.radius * 2,
            height: o.radius * 2,
            decoration: BoxDecoration(
              color: o.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
          ),
        );
    return fm.Marker(
      point: _pt(o.position),
      width: size.width,
      height: size.height,
      // flutter_map aligns the marker box relative to the point; an anchor
      // says which point of the box sits on it, i.e. the opposite.
      alignment: Alignment(-o.anchor.x, -o.anchor.y),
      child: o.receivesGestures
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: o.onTapAt == null ? o.onTap : null,
              onTapUp: switch (o.onTapAt) {
                final at? => (d) => at(d.globalPosition),
                null => null,
              },
              onLongPress: o.onLongPress,
              onSecondaryTap: o.onLongPress,
              child: body,
            )
          : IgnorePointer(child: body),
    );
  }

  static ll.LatLng _pt(LatLng p) => ll.LatLng(p.latitude, p.longitude);
}

/// Marker labels as pills above their markers, shown only from each
/// marker's `labelMinZoom`. Rebuilds with the camera; flutter_map's
/// MarkerLayer culls the off-screen ones.
class _MarkerLabelLayer extends StatelessWidget {
  final List<MapMarker> markers;
  final MapLabelStyle style;

  const _MarkerLabelLayer({required this.markers, required this.style});

  @override
  Widget build(BuildContext context) {
    final zoom = fm.MapCamera.of(context).zoom - 1;
    return fm.MarkerLayer(
      markers: [
        for (final m in markers)
          if (m.labelMinZoom == null || zoom >= m.labelMinZoom!)
            fm.Marker(
              point: ll.LatLng(m.position.latitude, m.position.longitude),
              width: m.labelMaxWidth ?? style.maxWidth,
              height: 24,
              alignment: Alignment.topCenter, // label box sits above the point
              child: IgnorePointer(
                child: Transform.translate(
                  // Lift it above the marker: the marker's height above its
                  // anchor point, plus a small gap.
                  offset: Offset(
                    0,
                    -(m.effectiveSize.height * (1 + m.anchor.y) / 2) - 2,
                  ),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: style.background,
                        borderRadius: BorderRadius.circular(style.radius),
                      ),
                      child: Text(
                        m.label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style.textStyle,
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// The web map tiles a map's required packs draw: whether the view is
/// covered ([FlutterMapRenderer.onCoverageChanged]).
class TileCoverage {
  final List<CompositePmTilesProvider> _sources;

  @visibleForTesting
  const TileCoverage(this._sources);

  /// Whether the packs draw tile [z]/[x]/[y] in flutter_map's numbering
  /// (256-pixel tiles, one zoom level above the packs' MapLibre zooms).
  ///
  /// Errs towards false: at the packs' lowest zoom, where the renderer may
  /// or may not draw them yet depending on the exact zoom, it says false.
  Future<bool> covers(int z, int x, int y) async {
    for (final source in _sources) {
      // Below a pack's lowest zoom it draws nothing; above its highest the
      // renderer stretches its top-zoom tiles.
      final zoom = z - 1;
      if (zoom < source.minimumZoom) continue;
      final at = math.min(zoom, source.maximumZoom);
      final shift = z - at;
      final key = vt.TileKey(at, (x % (1 << z)) >> shift, y >> shift);
      if (await source.contains(key)) return true;
    }
    return false;
  }
}
