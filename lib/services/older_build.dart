import 'dart:io';

import 'package:traxmap/traxmap.dart'
    show DownloadItem, PackDownload, PackDownloadState, PackDownloader;

import '../utils/app_logger.dart';

/// Gives up each update of [kind] bundles to a build older than the
/// catalogue's ([current]) that can no longer come whole. Returns the
/// builds given up ([dropped]), which must not install, and the regions to
/// download at [current] instead.
///
/// This keeps the installed regions. A new build replaces the installed one
/// ([installed]) in one step, keeping only the regions it is given, so it
/// must bring every region asked for at it ([expected]), or, when that is
/// gone (after a restart, or once the build was given up), every installed
/// one. An older build can't when one of those has no bundle of it held,
/// being checked, on its way, or failed for a reason a retry may get past:
/// the region's download holds another build or none, was canceled, or
/// found the file gone from the server, and new downloads are only asked
/// for at [current]. Nor can it once any region has a download of a newer
/// build that was not canceled. So none of it installs: its held bundles
/// are deleted, those on their way canceled, and [expected] forgets it. An
/// older build that can still come whole installs as before.
///
/// After a restart nothing says what [current] must bring either, so every
/// installed region is asked for again before a bundle of it installs.
///
/// A region the user removed ([removed]) is never asked for again here,
/// though a download of it may still be on its way, or its removal may
/// still wait behind an install.
Future<({Set<String> dropped, Set<String> regions})> dropOlderBuild(
  PackDownloader downloader,
  String kind, {
  required String? installed,
  required Set<String> installedRegions,
  required String? current,
  required Map<String, Set<String>> expected,
  required Set<String> removed,
}) async {
  final dropped = <String>{};
  final regions = <String>{};
  if (current == null) return (dropped: dropped, regions: regions);
  final downloads = [
    for (final d in downloader.downloads)
      if (d.file?.kind == kind) d,
  ];
  bool coming(String region, String build) => downloads.any(
    (d) =>
        d.file!.region == region &&
        d.file!.payload['build'] == build &&
        switch (d.state) {
          PackDownloadState.installed || PackDownloadState.canceled => false,
          PackDownloadState.failed => d.error != 'HTTP 404',
          _ => true,
        },
  );
  // A region with a download of a newer build that was not canceled (held,
  // on its way, failed or installed) has left [build] for good, installed
  // or not. This keeps a build given up for a region that is not installed
  // (a first download, or a new region in an update) from looking whole
  // again, so a bundle of it still being checked doesn't install on its
  // own, and keeps an older build from installing over a newer one. A
  // catalogue read alone starts no newer download, so an update that comes
  // whole still installs.
  bool overtaken(String build) => downloads.any(
    (d) =>
        d.state != PackDownloadState.canceled &&
        switch (d.file!.payload['build']) {
          final String newer => newer.compareTo(build) > 0,
          _ => false,
        },
  );
  for (final build in {
    ...expected.keys,
    for (final d in downloads)
      if (d.file!.payload['build'] case final String build) build,
  }) {
    if (build != installed &&
        build.compareTo(current) < 0 &&
        (overtaken(build) ||
            !(expected[build] ?? installedRegions).every(
              (r) => coming(r, build),
            ))) {
      dropped.add(build);
      regions.addAll(expected.remove(build) ?? const {});
    }
  }
  for (final d in downloads) {
    final file = d.file!;
    if (!dropped.contains(file.payload['build'])) continue;
    final region = file.region!;
    switch (d.state) {
      case PackDownloadState.installed:
        break;
      // Stopped earlier: its region comes at [current] if asked for there.
      case PackDownloadState.canceled || PackDownloadState.failed:
        if (expected[current]?.contains(region) ?? false) regions.add(region);
      // Held or on its way. One being checked can't be canceled: it is held
      // next, and deleted then, as the newer downloads asked for meanwhile
      // still give its build up.
      default:
        regions.add(region);
        appLogger.info(
          '${d.id}: build ${file.payload['build']} dropped for $current',
          tag: 'Routing',
        );
        // Finished even when its file can't be deleted.
        if (d.state == PackDownloadState.downloaded) {
          try {
            final held = File(d.path!);
            if (held.existsSync()) held.deleteSync();
          } on FileSystemException catch (e) {
            appLogger.warn('${d.id}: $e', tag: 'Routing');
          }
        }
        try {
          if (d.state == PackDownloadState.downloaded) {
            await downloader.finish(d.id);
          } else {
            await downloader.cancel(d.id);
          }
        } on Object catch (e) {
          appLogger.warn('${d.id}: $e', tag: 'Routing');
        }
    }
  }
  if (current != installed &&
      !expected.containsKey(current) &&
      downloader.downloads.any(
        (d) =>
            d.file?.kind == kind &&
            d.file!.payload['build'] == current &&
            d.state == PackDownloadState.downloaded,
      )) {
    regions.addAll(installedRegions);
  }
  return (dropped: dropped, regions: regions.difference(removed));
}

/// Forgets [region] in what each build must bring ([expected]) as soon as
/// it is removed, so no build waits for it.
void forgetRegion(Map<String, Set<String>> expected, String region) {
  for (final regions in expected.values) {
    regions.remove(region);
  }
}

/// Whether [failed] is still its region's download, so a retry from the
/// catalogue may replace it: one the user canceled or started again while
/// the catalogue was read stays as it is.
bool stillFailed(PackDownloader downloader, PackDownload failed) =>
    downloader.downloads.any(
      (d) =>
          d.id == failed.id &&
          d.state == PackDownloadState.failed &&
          d.item.url == failed.item.url,
    );

/// Cancels each of [items] whose region was [removed] while the downloader
/// started them. Starting waits on the platform, and a region's delete
/// cancels only the downloads it finds, so one started after it would bring
/// the region back with its build.
Future<void> cancelRemoved(
  PackDownloader downloader,
  List<DownloadItem> items,
  Set<String> removed,
) async {
  for (final item in items) {
    if (removed.contains(item.region) &&
        downloader.downloads.any((d) => d.id == item.id && !d.state.isFinal)) {
      await downloader.cancel(item.id);
    }
  }
}
