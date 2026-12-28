import 'dart:io';

import 'package:traxmap/traxmap.dart' show PackDownloadState, PackDownloader;

import '../utils/app_logger.dart';

/// Gives up an update of [kind] bundles to a build older than the
/// catalogue's ([current]), and returns its regions, to download at
/// [current].
///
/// This keeps the installed regions: a new build replaces the installed
/// one ([installed]), keeping only the regions it is given, and an older
/// build may never come whole (the server drops its files, and the newer
/// build's downloads take over its download ids). So none of it installs:
/// its held bundles are deleted, those on their way canceled, and
/// [expected] forgets it.
Future<Set<String>> dropOlderBuild(
  PackDownloader downloader,
  String kind, {
  required String? installed,
  required String? current,
  required Map<String, Set<String>> expected,
}) async {
  if (current == null) return {};
  bool older(Object? build) =>
      build is String && build != installed && build.compareTo(current) < 0;
  final regions = <String>{};
  for (final build in expected.keys.where(older).toList()) {
    regions.addAll(expected.remove(build)!);
  }
  for (final d in downloader.downloads) {
    final file = d.file;
    if (file?.kind != kind || !older(file!.payload['build'])) continue;
    final region = file.region!;
    switch (d.state) {
      // Canceled by an earlier call: its region starts at [current] now,
      // if asked for there.
      case PackDownloadState.canceled:
        if (expected[current]?.contains(region) ?? false) regions.add(region);
      case PackDownloadState.installed || PackDownloadState.failed:
        break;
      // Being checked: it is held next, and deleted then.
      case PackDownloadState.verifying:
        regions.add(region);
      default:
        regions.add(region);
        appLogger.info(
          '${d.id}: build ${file.payload['build']} dropped for $current',
          tag: 'Routing',
        );
        try {
          if (d.state == PackDownloadState.downloaded) {
            final held = File(d.path!);
            if (held.existsSync()) held.deleteSync();
            await downloader.finish(d.id);
          } else {
            await downloader.cancel(d.id);
          }
        } on Object catch (e) {
          appLogger.warn('${d.id}: $e', tag: 'Routing');
        }
    }
  }
  return regions;
}
