import 'dart:io';

import 'package:traxmap/traxmap.dart' show PackDownloadState, PackDownloader;

import '../utils/app_logger.dart';

/// Gives up each update of [kind] bundles to a build older than the
/// catalogue's ([current]) that can no longer come whole. Returns the
/// builds given up ([dropped]), which must not install, and the regions to
/// download at [current] instead.
///
/// This keeps the installed regions. A new build replaces the installed one
/// ([installed]) in one step, keeping only the regions it is given, so it
/// must bring every region asked for at it ([expected]), or after a
/// restart, when that is gone, every installed one. An older build can't
/// when one of those has no bundle of it held, being checked, on its way,
/// or failed for a reason a retry may get past: the region's download holds
/// another build or none, was canceled, or found the file gone from the
/// server, and new downloads are only asked for at [current]. So none of it
/// installs: its held bundles are deleted, those on their way canceled, and
/// [expected] forgets it. An older build that can still come whole installs
/// as before.
///
/// After a restart nothing says what [current] must bring either, so every
/// installed region is asked for again before a bundle of it installs.
Future<({Set<String> dropped, Set<String> regions})> dropOlderBuild(
  PackDownloader downloader,
  String kind, {
  required String? installed,
  required Set<String> installedRegions,
  required String? current,
  required Map<String, Set<String>> expected,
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
  for (final build in {
    ...expected.keys,
    for (final d in downloads)
      if (d.file!.payload['build'] case final String build) build,
  }) {
    if (build != installed &&
        build.compareTo(current) < 0 &&
        !(expected[build] ?? installedRegions).every((r) => coming(r, build))) {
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
      // Being checked: it is held next, and deleted then.
      case PackDownloadState.verifying:
        regions.add(region);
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
  return (dropped: dropped, regions: regions);
}
