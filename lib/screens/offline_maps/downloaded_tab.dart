import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';

import '../../helpers/date_time_helper.dart';
import '../../l10n/l10n.dart';
import '../../services/map_packs_service.dart';
import '../../services/map_storage.dart';
import '../../services/poi_service.dart';
import '../../services/routing_service.dart';
import '../../services/water_routing_service.dart';
import '../../utils/format_bytes.dart';
import 'offline_maps_ui.dart';

/// What's on the device: storage used, updates, downloads in progress,
/// installed regions and stray pack files (roadmap screen S3c).
class DownloadedTab extends StatelessWidget {
  final ValueChanged<String> onOpenRegion;
  final VoidCallback onFindMaps;

  const DownloadedTab({
    super.key,
    required this.onOpenRegion,
    required this.onFindMaps,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maps = context.watch<MapPacksService>();
    final routing = context.watch<RoutingService?>();
    final poi = context.watch<PoiService?>();
    final water = context.watch<WaterRoutingService?>();
    final active = maps.activeDownloads;
    final updates = maps.updates;

    // Installed packs by region; packs the catalogue doesn't know are "other".
    final byRegion = <String, List<Pack>>{};
    final other = <Pack>[];
    for (final pack in maps.installed) {
      final region = pack.region;
      if (region != null &&
          (maps.regions?[region] != null ||
              maps.packsForRegion(region).isNotEmpty ||
              maps.chartAreas?.byPackRegion(region) != null)) {
        (byRegion[region] ??= []).add(pack);
      } else {
        other.add(pack);
      }
    }
    // Routing and points of interest count with their region's maps, and
    // water routing with its chart area's charts.
    for (final path in {
      ...?routing?.installedRegions,
      ...?poi?.installedRegions,
      ...?water?.installedRegions,
    }) {
      byRegion[path] ??= [];
    }
    final storage =
        maps.installedBytes +
        (routing?.totalBytes ?? 0) +
        (poi?.totalBytes ?? 0) +
        (water?.totalBytes ?? 0);
    // Chart areas get their own section. Only paths holding nothing but
    // charts and their water routing: a card's Delete removes everything on
    // its path.
    bool chartsOnly(String path) =>
        (byRegion[path]!.isNotEmpty || (water?.isInstalled(path) ?? false)) &&
        byRegion[path]!.every((p) => p.kind == PackKind.charts);
    int byName(String a, String b) => _regionName(
      maps,
      a,
    ).toLowerCase().compareTo(_regionName(maps, b).toLowerCase());
    final regionPaths = [
      for (final path in byRegion.keys)
        if (!chartsOnly(path)) path,
    ]..sort(byName);
    // An area chart_areas.geojson doesn't know goes by its pack's name,
    // "Rhode Island (NOAA charts)", as its download row does.
    String chartName(String path) =>
        maps.chartAreas?.byPackRegion(path)?.name ??
        byRegion[path]!.firstOrNull?.name ??
        path;
    final chartPaths =
        [
          for (final path in byRegion.keys)
            if (chartsOnly(path)) path,
        ]..sort(
          (a, b) =>
              chartName(a).toLowerCase().compareTo(chartName(b).toLowerCase()),
        );

    final children = <Widget>[
      if (byRegion.isEmpty && other.isEmpty && active.isEmpty)
        _Empty(onFindMaps: onFindMaps)
      else ...[
        Text(
          MapStorage.instance?.onCard ?? false
              ? l10n.offlineMaps_storageUsedCard(formatBytes(storage))
              : l10n.offlineMaps_storageUsed(formatBytes(storage)),
          style: theme.textTheme.titleMedium,
        ),
        if (updates.isNotEmpty) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(l10n.offlineMaps_updates(updates.length))),
              FilledButton.tonal(
                onPressed: maps.updateAll,
                child: Text(
                  l10n.offlineMaps_updateAll(
                    formatBytes(updates.fold(0, (sum, e) => sum + e.bytes)),
                  ),
                ),
              ),
            ],
          ),
        ],
        if (active.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionLabel(l10n.offlineMaps_downloading),
          Card.outlined(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, d) in active.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  _DownloadRow(download: d),
                ],
              ],
            ),
          ),
        ],
        if (regionPaths.isNotEmpty) ...[
          const SizedBox(height: 12),
          _Rows([
            for (final path in regionPaths)
              _RegionRow(
                path: path,
                packs: byRegion[path]!,
                name: _regionName(maps, path),
                deleteName: _regionName(maps, path),
                onOpen: maps.regions?[path] == null
                    ? null
                    : () => onOpenRegion(path),
              ),
          ]),
        ],
        if (chartPaths.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionLabel(l10n.offlineMaps_kindCharts),
          _Rows([
            for (final path in chartPaths)
              _RegionRow(
                path: path,
                packs: byRegion[path]!,
                name: chartName(path),
                deleteName: switch (maps.chartAreas?.byPackRegion(path)) {
                  final area? => l10n.offlineMaps_chartsName(area.name),
                  null => chartName(path),
                },
              ),
          ]),
        ],
        if (other.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionLabel(l10n.offlineMaps_otherFiles),
          Card.outlined(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final pack in other)
                  ListTile(
                    title: Text(pack.name),
                    subtitle: Text(installedLabel(l10n, pack)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(formatBytes(maps.sizeOf(pack)), style: sizeStyle),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: l10n.common_delete,
                          // A pack from a drive or a sideload may not come
                          // back from the server: asked first.
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(
                                  l10n.offlineMaps_deleteTitle(pack.name),
                                ),
                                content: Text(
                                  l10n.offlineMaps_deleteOtherBody(
                                    formatBytes(maps.sizeOf(pack)),
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(l10n.common_cancel),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text(l10n.common_delete),
                                  ),
                                ],
                              ),
                            );
                            if (ok == true) await maps.deletePack(pack);
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(padding: const EdgeInsets.all(16), children: children),
      ),
    );
  }
}

/// How a region's packs are listed: as in the region detail.
const _kindOrder = [
  PackKind.osm,
  PackKind.contours,
  PackKind.terrain,
  PackKind.base,
  PackKind.charts,
  PackKind.unknown,
];

String _regionName(MapPacksService maps, String path) =>
    maps.regions?[path]?.name ??
    maps.chartAreas?.byPackRegion(path)?.name ??
    path.split('/').last;

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onFindMaps;
  const _Empty({required this.onFindMaps});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            Icons.download_for_offline_outlined,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(l10n.offlineMaps_emptyTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            l10n.offlineMaps_emptyBody,
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onFindMaps,
            child: Text(l10n.offlineMaps_findMaps),
          ),
        ],
      ),
    );
  }
}

/// A download in progress: region and what it is, progress, and controls.
class _DownloadRow extends StatelessWidget {
  final PackDownload download;
  const _DownloadRow({required this.download});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maps = context.read<MapPacksService>();
    final item = download.item;
    final region = item.region;
    // "Massachusetts · NOAA charts", or the item's own name ("… (NOAA
    // charts)") alone when it has no region or its chart area isn't known.
    final title =
        region == null ||
            (item is PackIndexEntry &&
                item.kind == PackKind.charts &&
                maps.chartAreas?.byPackRegion(region) == null)
        ? item.name
        : '${_regionName(maps, region)} · ${itemLabel(l10n, item)}';
    final state = download.state;
    final failed = state == PackDownloadState.failed;
    // Checking the file, or (routing and places) installing it.
    final installing =
        state == PackDownloadState.verifying ||
        state == PackDownloadState.downloaded;
    final status = switch (state) {
      PackDownloadState.queued => l10n.offlineMaps_waiting,
      PackDownloadState.waitingToRetry => l10n.offlineMaps_retrying,
      PackDownloadState.verifying ||
      PackDownloadState.downloaded => l10n.offlineMaps_checking,
      PackDownloadState.failed => l10n.offlineMaps_failed(
        downloadError(l10n, download.error) ?? '',
      ),
      _ => l10n.offlineMaps_bytesProgress(
        formatBytes(download.bytesDone),
        formatBytes(item.bytes),
      ),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: failed
                    ? Text(
                        status,
                        style: TextStyle(color: theme.colorScheme.error),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LinearProgressIndicator(
                            value:
                                state == PackDownloadState.running ||
                                    state == PackDownloadState.paused
                                ? download.progress
                                : null,
                          ),
                          const SizedBox(height: 4),
                          Text(status, style: theme.textTheme.bodySmall),
                        ],
                      ),
              ),
              if (state == PackDownloadState.running)
                IconButton(
                  icon: const Icon(Icons.pause),
                  tooltip: l10n.offlineMaps_pause,
                  onPressed: () => maps.pause(item.id),
                ),
              if (state == PackDownloadState.paused || failed)
                IconButton(
                  icon: Icon(failed ? Icons.refresh : Icons.play_arrow),
                  tooltip: failed ? l10n.common_retry : l10n.offlineMaps_resume,
                  onPressed: () => maps.resume(item.id),
                ),
              if (!installing)
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: failed ? l10n.common_remove : l10n.common_cancel,
                  onPressed: () => maps.cancel(item.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// An installed region or chart area: its packs, size, date, and Update /
/// Delete.
/// Rows in one card, divided, as the downloads in progress are.
class _Rows extends StatelessWidget {
  final List<Widget> rows;
  const _Rows(this.rows);

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: EdgeInsets.zero,
    child: Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(height: 1),
          row,
        ],
      ],
    ),
  );
}

/// One downloaded region: its name, size and Delete on the first line, what
/// it holds and when (or that an update is out) on the second.
class _RegionRow extends StatelessWidget {
  final String path;
  final List<Pack> packs;
  final String name;

  /// What the delete dialog calls it, e.g. "Rhode Island NOAA charts".
  final String deleteName;
  final VoidCallback? onOpen;

  const _RegionRow({
    required this.path,
    required this.packs,
    required this.name,
    required this.deleteName,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maps = context.watch<MapPacksService>();
    final routing = context.watch<RoutingService?>();
    final poi = context.watch<PoiService?>();
    final water = context.watch<WaterRoutingService?>();
    final hasRouting = routing?.isInstalled(path) ?? false;
    final hasWater = water?.isInstalled(path) ?? false;
    final poiFiles = [
      for (final w in PoiDownload.values)
        if (poi?.isInstalled(path, w) ?? false) w,
    ];
    final bytes =
        packs.fold(0, (sum, p) => sum + maps.sizeOf(p)) +
        (hasRouting ? routing!.sizeOf(path) : 0) +
        (poi?.sizeOf(path) ?? 0) +
        (hasWater ? water!.sizeOf(path) : 0);
    final updates = [
      for (final e in maps.packsForRegion(path))
        if (maps.statusOf(e) == PackStatus.updateAvailable) e,
    ];
    final routingUpdate = routing?.updateAvailable(path) ?? false;
    final waterUpdate = water?.updateAvailable(path) ?? false;
    final poiUpdates = {
      for (final w in poiFiles)
        if (poi!.updateAvailable(path, w)) w,
    };
    final hasUpdate =
        updates.isNotEmpty ||
        routingUpdate ||
        poiUpdates.isNotEmpty ||
        waterUpdate;
    void update() {
      if (updates.isNotEmpty) maps.download(updates);
      if (routingUpdate) routing!.download({path});
      if (waterUpdate) water!.download({path});
      if (poiUpdates.isNotEmpty) poi!.download(path, poiUpdates);
    }

    final dates = [for (final p in packs) ?maps.installedAt(p)]..sort();
    final details =
        [
              // A chart area's row needs no "NOAA charts": its section says so.
              if (!packs.every((p) => p.kind == PackKind.charts))
                ...(packs.toList()..sort(
                      (a, b) => _kindOrder
                          .indexOf(a.kind)
                          .compareTo(_kindOrder.indexOf(b.kind)),
                    ))
                    .map((p) => installedLabel(l10n, p)),
              if (hasRouting) l10n.offlineMaps_kindRouting,
              if (hasWater) l10n.offlineMaps_kindWaterRouting,
              for (final w in poiFiles)
                switch (w) {
                  PoiDownload.points => l10n.offlineMaps_kindPoi,
                  PoiDownload.addresses => l10n.offlineMaps_kindAddresses,
                },
              if (hasUpdate)
                l10n.offlineMaps_updateAvailable
              else if (dates.isNotEmpty)
                DateFormat.MMMd(DateTimeHelper.localeOf(context))
                    .format(dates.last),
            ]
            // Lines break between items, not inside "Hill shading" or "Oct 24".
            .map((item) => item.replaceAll(' ', '\u00a0'))
            .join(' · ');

    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      title: Text(name),
      subtitle: Text(details),
      onTap: onOpen,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasUpdate)
            TextButton(onPressed: update, child: Text(l10n.offlineMaps_update)),
          Text(formatBytes(bytes), style: sizeStyle),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            color: theme.colorScheme.error,
            tooltip: l10n.common_delete,
            onPressed: () =>
                confirmDeleteRegion(context, maps, path, deleteName),
          ),
        ],
      ),
    );
  }
}
