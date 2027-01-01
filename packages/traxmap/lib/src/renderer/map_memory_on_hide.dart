import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
// Not exported. A mounted layer empties these two itself when the app comes
// back (_discardSuspectRasters in 2.11), so emptying them as the app hides
// changes nothing on screen. test/map_memory_on_hide_test.dart fails if the
// layer or these calls stop emptying them.
// ignore: implementation_imports
import 'package:flutter_map_vector_tiles/src/grid/raster_tile_store.dart';
// ignore: implementation_imports
import 'package:flutter_map_vector_tiles/src/grid/tile_result_cache.dart';

/// Wraps the map's tile layer, counting it while it's mounted, and frees map
/// memory when the app is hidden. Inactive alone (the notification shade, a
/// permission dialog, the other half of a split screen) frees nothing.
/// - With a layer mounted, at once: the cached finished tiles and decoded
///   raster tiles. A mounted layer throws those away on the way back in
///   anyway, keeps the tiles it shows until it has redrawn them, and redraws
///   from its decoded tiles, which stay.
/// - With none, everything, once the app has been hidden for
///   [delayWithoutMap]. A map opened after that draws its tiles afresh.
///
/// Flutter's image cache (avatars, photos, GIFs) is left alone.
class MapMemoryOnHide extends StatefulWidget {
  final Widget child;

  const MapMemoryOnHide({super.key, required this.child});

  static const delayWithoutMap = Duration(minutes: 5);

  @override
  State<MapMemoryOnHide> createState() => _MapMemoryOnHideState();
}

var _layers = 0;
Timer? _freeLater;
// Lives as long as the process, so a test that mounts a map and moves the
// lifecycle must end with the app visible.
AppLifecycleListener? _lifecycle;

void _hidden() {
  _freeLater?.cancel();
  if (_layers > 0) {
    TileResultCache.clearAll();
    RasterTileStore.clearMemoryCaches();
    return;
  }
  _freeLater = Timer(MapMemoryOnHide.delayWithoutMap, () {
    // Detached to resumed comes back without onShow, and a forced frame (a
    // rotation) can open a map while the app is hidden.
    final state = WidgetsBinding.instance.lifecycleState;
    final visible =
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.inactive;
    if (!visible && _layers == 0) vt.VectorTileLayer.clearMemoryCache();
  });
}

class _MapMemoryOnHideState extends State<MapMemoryOnHide> {
  @override
  void initState() {
    super.initState();
    _layers++;
    _lifecycle ??= AppLifecycleListener(
      onHide: _hidden,
      onShow: () => _freeLater?.cancel(),
    );
  }

  @override
  void dispose() {
    _layers--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
