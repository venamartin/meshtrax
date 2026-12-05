import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';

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
  Timer? _saveCamera;
  bool? _trexPhotos;
  TrexStore? _trexStore;

  @override
  void initState() {
    super.initState();
    _trexStore = context.read<TrexStore?>()?..addListener(_onTrexShow);
  }

  @override
  void dispose() {
    _trexStore?.removeListener(_onTrexShow);
    _saveCamera?.cancel();
    super.dispose();
  }

  /// The Trex list's Show on map: once its screen is gone, the Trex's
  /// sheet over the map.
  void _onTrexShow() {
    final id = _trexStore?.takeShow();
    if (id == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final t = _trexStore?.byId(id);
      if (t != null && mounted) _openTrex(t);
    });
  }

  /// A Trex's sheet, the whole Trex in view above it.
  void _openTrex(Trex t) {
    final b = t.bounds;
    final height = MediaQuery.sizeOf(context).height;
    _controller.fitPoints([
      LatLng(b.minLat, b.minLon),
      LatLng(b.maxLat, b.maxLon),
    ], padding: EdgeInsets.fromLTRB(40, 40, 40, 40 + height * 0.5));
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
          child: TrexSheet(
            trexId: t.id,
            onWaypoint: (p, sheetHeight) => _controller.fitPoints(
              [LatLng(p.lat, p.lon)],
              padding: EdgeInsets.only(bottom: sheetHeight),
              maxZoom: max(_controller.camera?.zoom ?? 14, 14),
            ),
          ),
        ),
      ),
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
    if (photos != _trexPhotos) setState(() => _trexPhotos = photos);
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
