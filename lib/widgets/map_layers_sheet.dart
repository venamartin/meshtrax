import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';

import '../l10n/l10n.dart';
import '../screens/offline_maps_screen.dart';
import '../screens/trex_screen.dart';
import '../services/app_settings_service.dart';
import '../services/map_packs_service.dart';
import '../services/poi_service.dart';
import 'app_map.dart';
import 'map_legend_sheet.dart';

/// Opens the map layers sheet, laid out like Google Maps': which map, its
/// details (contours, hill shading, dark, downloaded areas) and any [extra]
/// section a screen adds (the Node Map's node types). Buttons by its close
/// button open the [legend], [onMoreFilters] and Offline maps.
///
/// [extra] builds inside the sheet, so it rebuilds as settings change.
/// [places]: the map draws Points of interest, so it offers their switch.
Future<void> showMapLayersSheet(
  BuildContext context, {
  WidgetBuilder? extra,
  VoidCallback? onMoreFilters,
  bool legend = false,
  MeshLegendCounts Function()? legendCounts,
  bool places = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => MapLayersSheet(
    extra: extra,
    onMoreFilters: onMoreFilters,
    legend: legend,
    legendCounts: legendCounts,
    places: places,
  ),
);

class MapLayersSheet extends StatelessWidget {
  final WidgetBuilder? extra;
  final VoidCallback? onMoreFilters;

  /// The map has a legend to offer: always with [legendCounts] (the mesh's
  /// symbols), otherwise only on maps with symbols to explain.
  final bool legend;
  final MeshLegendCounts Function()? legendCounts;
  final bool places;

  const MapLayersSheet({
    super.key,
    this.extra,
    this.onMoreFilters,
    this.legend = false,
    this.legendCounts,
    this.places = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maps = context.watch<MapPacksService>();
    final settingsService = context.watch<AppSettingsService>();
    final settings = settingsService.settings;
    final current = MapType.parse(settings.mapType) ?? MapType.osm;
    final dark = settings.mapTheme == 'dark';
    final downloadedAreas = settings.mapDownloadedAreas;
    final hasPlaces =
        context.watch<PoiService?>()?.installedRegions.isNotEmpty ?? false;
    final showLegend =
        legend &&
        (legendCounts != null ||
            mapShowsCharts(settings, maps) ||
            mapShowsParkIcons(settings, maps));

    void openOfflineMaps(OfflineMapsTab tab) => Navigator.of(context)
      ..pop()
      ..push(
        MaterialPageRoute<void>(
          builder: (_) => OfflineMapsScreen(initialTab: tab),
        ),
      );

    // This sheet closes first, as for More filters.
    void openLegend() {
      final navigator = Navigator.of(context);
      final counts = legendCounts?.call();
      navigator.pop();
      showMapLegend(navigator.context, counts: counts);
    }

    Widget mapTile(MapType type, String picture, String label) {
      final available = maps.hasMap(type);
      return MapLayerTile(
        picture: _picture(picture),
        label: label,
        note: available ? null : l10n.mapLayers_notDownloaded,
        selected: available && type == current,
        enabled: available,
        onTap: available
            ? () => settingsService.setMapType(type.name)
            : () => openOfflineMaps(
                type == MapType.charts
                    ? OfflineMapsTab.charts
                    : OfflineMapsTab.maps,
              ),
      );
    }

    // A detail with nothing downloaded anywhere is dimmed, like a map type,
    // and opens Offline maps; its setting is kept for when it is downloaded.
    Widget detailTile(
      String picture,
      String label, {
      required bool on,
      required bool available,
      required ValueChanged<bool> set,
    }) => MapLayerTile(
      picture: _picture(picture),
      label: label,
      note: available ? null : l10n.mapLayers_notDownloaded,
      selected: available && on,
      enabled: available,
      onTap: available
          ? () => set(!on)
          : () => openOfflineMaps(OfflineMapsTab.maps),
    );

    final badge = maps.badgeCount;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MapLayerSection(
              title: l10n.mapLayers_mapType,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showLegend)
                    IconButton(
                      icon: const Icon(Icons.info_outline),
                      tooltip: l10n.map_legend,
                      onPressed: openLegend,
                    ),
                  if (onMoreFilters case final onMoreFilters?)
                    IconButton(
                      icon: const Icon(Icons.filter_list),
                      tooltip: l10n.mapLayers_moreFilters,
                      onPressed: () {
                        Navigator.pop(context);
                        onMoreFilters();
                      },
                    ),
                  // Downloads under way and updates are on the Downloaded tab.
                  IconButton(
                    icon: Badge(
                      isLabelVisible: badge > 0,
                      label: Text('$badge'),
                      child: const Icon(Icons.download_for_offline_outlined),
                    ),
                    tooltip: l10n.offlineMaps_title,
                    onPressed: () => openOfflineMaps(
                      badge > 0
                          ? OfflineMapsTab.downloaded
                          : OfflineMapsTab.maps,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: l10n.common_close,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              children: [
                mapTile(MapType.osm, 'standard', l10n.mapLayers_standard),
                mapTile(MapType.usgs, 'usgs', l10n.mapLayers_usgs),
                mapTile(MapType.charts, 'charts', l10n.mapLayers_charts),
              ],
            ),
            const Divider(height: 16),
            MapLayerSection(
              title: l10n.mapLayers_details,
              children: [
                detailTile(
                  'contours',
                  l10n.mapLayers_contours,
                  on: settings.mapContours,
                  available: maps.hasKind(PackKind.contours),
                  set: settingsService.setMapContours,
                ),
                detailTile(
                  'hill_shading',
                  l10n.mapLayers_hillShading,
                  on: settings.mapHillShading,
                  available: maps.hasKind(PackKind.terrain),
                  set: settingsService.setMapHillShading,
                ),
                detailTile(
                  'parks',
                  l10n.mapLayers_parks,
                  on: settings.mapParks,
                  available: maps.hasKind(PackKind.osm),
                  set: settingsService.setMapParks,
                ),
                if (places)
                  detailTile(
                    'places',
                    l10n.mapLayers_places,
                    on: settings.mapPlaces,
                    available: hasPlaces,
                    set: settingsService.setMapPlaces,
                  ),
                MapLayerTile(
                  picture: _picture('dark'),
                  label: l10n.mapLayers_dark,
                  selected: dark,
                  onTap: () => settingsService.setMapTheme(
                    dark ? 'light' : 'dark',
                  ),
                ),
                MapLayerTile(
                  picture: const _DownloadedAreasPicture(),
                  label: l10n.mapLayers_downloadedAreas,
                  selected: downloadedAreas,
                  onTap: () =>
                      settingsService.setMapDownloadedAreas(!downloadedAreas),
                ),
              ],
            ),
            const Divider(height: 16),
            MapLayerSection(
              title: l10n.mapLayers_trex,
              trailing: TextButton(
                onPressed: () => Navigator.of(context)
                  ..pop()
                  ..push(
                    MaterialPageRoute<void>(builder: (_) => const TrexScreen()),
                  ),
                child: Text(l10n.mapLayers_allTrex),
              ),
              children: [
                MapLayerTile(
                  picture: const _TrexPicture(),
                  label: l10n.mapLayers_trex,
                  selected: settings.mapTrex,
                  onTap: () => settingsService.setMapTrex(!settings.mapTrex),
                ),
              ],
            ),
            if (extra case final extra?) ...[
              const Divider(height: 16),
              extra(context),
            ],
          ],
        ),
      ),
    );
  }

  static Widget _picture(String name) =>
      Image.asset('assets/map_layers/$name.webp', fit: BoxFit.cover);
}

/// Two Trex lines, one followed (wider, with an edge) and one not.
class _TrexPicture extends StatelessWidget {
  const _TrexPicture();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFF2EFE9),
    child: CustomPaint(painter: _TrexPicturePainter()),
  );
}

class _TrexPicturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Path wiggle(double y, double amp) {
      final step = size.width / 8;
      final path = Path()..moveTo(0, y);
      for (var k = 1; k <= 8; k++) {
        path.lineTo(k * step, y + (k.isEven ? amp : -amp));
      }
      return path;
    }

    Paint line(Color c, double w) => Paint()
      ..color = c
      ..strokeWidth = w
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      wiggle(size.height * 0.3, size.height * 0.08),
      line(const Color(0x998E24AA), size.width * 0.04),
    );
    final followed = wiggle(size.height * 0.65, -size.height * 0.1);
    canvas
      ..drawPath(followed, line(Colors.white, size.width * 0.11))
      ..drawPath(followed, line(const Color(0xFFE65100), size.width * 0.06));
  }

  @override
  bool shouldRepaint(_TrexPicturePainter oldDelegate) => false;
}

/// A wide view of the standard map with a downloaded area outlined on it,
/// the way [AppMap] draws one.
class _DownloadedAreasPicture extends StatelessWidget {
  const _DownloadedAreasPicture();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      MapLayersSheet._picture('downloaded_areas'),
      const CustomPaint(painter: _AreaPainter()),
    ],
  );
}

class _AreaPainter extends CustomPainter {
  const _AreaPainter();

  static const _shape = [
    (0.22, 0.14),
    (0.58, 0.14),
    (0.58, 0.46),
    (0.86, 0.74),
    (0.80, 0.88),
    (0.56, 0.88),
    (0.30, 0.62),
    (0.16, 0.34),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addPolygon([
        for (final (x, y) in _shape) Offset(x * size.width, y * size.height),
      ], true);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppMap.areaColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_AreaPainter oldDelegate) => false;
}

/// A titled row of [MapLayerTile]s.
class MapLayerSection extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final List<Widget> children;

  const MapLayerSection({
    super.key,
    required this.title,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?trailing,
        ],
      ),
      const SizedBox(height: 8),
      // Five to a row on a phone: tiles shrink to fit, down to [_minWidth].
      LayoutBuilder(
        builder: (context, box) => _TileWidth(
          width: ((box.maxWidth - 4 * _spacing) / 5).floorToDouble().clamp(
            _minWidth,
            MapLayerTile.width,
          ),
          child: Wrap(spacing: _spacing, runSpacing: 8, children: children),
        ),
      ),
    ],
  );

  static const _spacing = 4.0;
  static const _minWidth = 60.0;
}

/// How wide a [MapLayerSection] makes its tiles.
class _TileWidth extends InheritedWidget {
  final double width;

  const _TileWidth({required this.width, required super.child});

  @override
  bool updateShouldNotify(_TileWidth oldWidget) => width != oldWidget.width;
}

/// A square picture with a caption, outlined when [selected]: one map type
/// or one layer that toggles.
class MapLayerTile extends StatelessWidget {
  final Widget picture;
  final String label;
  final bool selected;
  final bool enabled;

  /// A second, smaller caption line, e.g. "Not downloaded".
  final String? note;
  final VoidCallback onTap;

  const MapLayerTile({
    super.key,
    required this.picture,
    required this.label,
    required this.selected,
    this.enabled = true,
    this.note,
    required this.onTap,
  });

  /// A tile's width outside a [MapLayerSection], and its widest in one.
  static const width = 72.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final width =
        context.dependOnInheritedWidgetOfExactType<_TileWidth>()?.width ??
        MapLayerTile.width;
    final side = width - 12;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: width,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                Container(
                  width: side,
                  height: side,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? scheme.primary : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: enabled
                        ? picture
                        : Opacity(opacity: 0.4, child: picture),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected ? scheme.primary : null,
                  ),
                ),
                if (note case final note?)
                  Text(
                    note,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.outline,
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
