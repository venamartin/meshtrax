import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxtrex/traxtrex.dart' show TrailPoint;

import '../l10n/l10n.dart';
import '../models/trex.dart';
import '../services/app_settings_service.dart';
import '../services/trex_store.dart';
import '../services/map_packs_service.dart';
import '../services/ui_view_state_service.dart';
import '../widgets/app_map.dart';
import '../widgets/map_controls.dart';
import '../widgets/map_layers_sheet.dart';
import '../widgets/trex_layer.dart';
import '../widgets/trex_photos.dart';
import '../widgets/trex_sheet.dart';

/// The map without a radio, opened from the scanner: downloaded maps and
/// the base map, the layers sheet and, on charts, their legend, but no nodes
/// or radio actions. It opens where the map was last left, else on the
/// latest downloaded map.
class NoRadioMapScreen extends StatefulWidget {
  const NoRadioMapScreen({super.key});

  @override
  State<NoRadioMapScreen> createState() => _NoRadioMapScreenState();
}

class _NoRadioMapScreenState extends State<NoRadioMapScreen> {
  final _controller = OfflineMapController();
  final _mapKey = GlobalKey();
  Timer? _saveCamera;
  bool? _trexPhotos;
  int? _trexZoom;
  TrexStore? _trexStore;
  late final UiViewStateService _uiViewState;

  /// The Trex whose sheet is open, and that sheet.
  String? _openedTrex;
  Object? _trexSheet;

  @override
  void initState() {
    super.initState();
    _trexStore = context.read<TrexStore?>()?..addListener(_onTrexShow);
    _uiViewState = context.read<UiViewStateService>();
  }

  @override
  void dispose() {
    _trexStore?.removeListener(_onTrexShow);
    // Left within a second of the last move: where it was still opens next.
    if (_saveCamera?.isActive ?? false) {
      if (_controller.camera case final camera?) {
        _uiViewState.setMapCamera(camera);
      }
    }
    _saveCamera?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// The Trex list's Show on map: once its screen is gone, the Trex's
  /// sheet over the map.
  void _onTrexShow() {
    final show = _trexStore?.takeShow();
    if (show == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final t = _trexStore?.byId(show.id);
      if (t != null && mounted) _openTrex(t, waypoint: show.waypoint);
    });
  }

  /// A waypoint in view above a sheet that covers [covered] of the map.
  void _showWaypoint(TrailPoint p, double covered) => _controller.fitPoints(
    [LatLng(p.lat, p.lon)],
    padding: EdgeInsets.only(bottom: covered),
    maxZoom: max(_controller.camera?.zoom ?? 14, 14),
  );

  /// A Trex's sheet, the whole Trex in view above it, or its [waypoint].
  /// While the sheet is open, the map draws the Trex with its waypoints.
  void _openTrex(Trex t, {TrailPoint? waypoint}) {
    final b = t.bounds;
    final height = MediaQuery.sizeOf(context).height;
    if (waypoint != null) {
      _showWaypoint(waypoint, height * 0.5);
    } else {
      _controller.fitPoints([
        LatLng(b.minLat, b.minLon),
        LatLng(b.maxLat, b.maxLon),
      ], padding: trexFitAboveSheet(context, _mapKey, height * 0.5));
    }
    final sheet = Object();
    setState(() {
      _trexSheet = sheet;
      _openedTrex = t.id;
    });
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        barrierColor: Colors.transparent,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        // Half the screen at most, the rest scrolling, so the map shows.
        builder: (_) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: height * 0.5 - kMinInteractiveDimension,
          ),
          child: TrexSheet(trexId: t.id, onWaypoint: _showWaypoint),
        ),
      ).whenComplete(() {
        // Unless another Trex's sheet has opened since.
        if (mounted && identical(_trexSheet, sheet)) {
          setState(() => _openedTrex = null);
        }
      }),
    );
  }

  /// A Trex's waypoint's sheet.
  void _openTrexWaypoint(Trex t, TrexWaypoint w) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        barrierColor: Colors.transparent,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (sheetContext) => TrexWaypointSheet(
          trexId: t.id,
          waypoint: w,
          onOpenTrex: () {
            Navigator.pop(sheetContext);
            _openTrex(t);
          },
        ),
      ),
    );
  }

  /// A Trex photo's sheet.
  void _openTrexPhoto(Trex t, TrexPhoto p) {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        barrierColor: Colors.transparent,
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (sheetContext) => TrexPhotoSheet(
          trexId: t.id,
          photoId: p.id,
          onOpenTrex: () {
            Navigator.pop(sheetContext);
            _openTrex(t);
          },
        ),
      ),
    );
  }

  void _onCameraChanged(MapCamera camera) {
    final photos = camera.zoom >= trexPhotoMinZoom;
    final zoom = camera.zoom.round();
    if (photos != _trexPhotos || zoom != _trexZoom) {
      setState(() {
        _trexPhotos = photos;
        _trexZoom = zoom;
      });
    }
    _saveCamera?.cancel();
    _saveCamera = Timer(const Duration(seconds: 1), () {
      if (mounted) context.read<UiViewStateService>().setMapCamera(camera);
    });
  }

  @override
  Widget build(BuildContext context) {
    final last = context.read<UiViewStateService>().mapCamera;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.scanner_map), centerTitle: true),
      body: Stack(
        children: [
          AppMap(
            key: _mapKey,
            controller: _controller,
            controlsWidth: MapControls.width,
            initialCamera:
                last ?? const MapCamera(center: LatLng(20, 0), zoom: 1),
            initialFit: last == null
                ? context.read<MapPacksService>().latestMapFit
                : null,
            onCameraChanged: _onCameraChanged,
            overlays: [
              if (context.watch<TrexStore?>() case final trex?)
                ...trexOverlays(
                  all: trex.all,
                  active: trex.active,
                  opened: _openedTrex == null ? null : trex.byId(_openedTrex!),
                  zoom: _trexZoom?.toDouble() ?? last?.zoom,
                  showAll: context.watch<AppSettingsService>().settings.mapTrex,
                  dark:
                      context.watch<AppSettingsService>().settings.mapTheme ==
                      'dark',
                  onTap: _openTrex,
                  reversed: trex.activeReversed,
                  onWaypoint: _openTrexWaypoint,
                  photo: _trexPhotos ?? (last?.zoom ?? 1) >= trexPhotoMinZoom
                      ? (p) => TrexPhotoImage(p, width: 40)
                      : null,
                  onPhoto: _openTrexPhoto,
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: MapControls(
        controller: _controller,
        onLayers: () => showMapLayersSheet(context, legend: true),
      ),
    );
  }
}
