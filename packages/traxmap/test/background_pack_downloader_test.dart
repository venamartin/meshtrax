import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traxmap/traxmap.dart';

void main() {
  const failureOf = BackgroundPackDownloader.failureOf;
  ({String? error, String? detail}) failed(TaskException e) =>
      failureOf(TaskStatus.failed, e);

  test('a failure the plugin reports is named by its kind', () {
    expect(failed(TaskConnectionException('Connection timed out')), (
      error: BackgroundPackDownloader.connectionError,
      detail: 'TaskConnectionException: Connection timed out',
    ));
    const full =
        "FileSystemException: Cannot open file, path = '/maps/x.download' "
        '(OS Error: No space left on device, errno = 28)';
    expect(failed(TaskFileSystemException(full)), (
      error: BackgroundPackDownloader.fileSystemError,
      detail: 'TaskFileSystemException: $full',
    ));
    expect(
      failed(TaskUrlException('Invalid url')).error,
      BackgroundPackDownloader.urlError,
    );
    expect(
      failed(TaskResumeException('Temp file not found')).error,
      BackgroundPackDownloader.resumeError,
    );
    expect(failed(TaskException('None')), (
      error: BackgroundPackDownloader.unknownError,
      detail: 'TaskException: None',
    ));
  });

  test('an HTTP failure keeps its status code, without the error page', () {
    expect(failed(TaskHttpException('<html>Range Not Satisfiable', 416)), (
      error: 'HTTP 416',
      detail: null,
    ));
    expect(failureOf(TaskStatus.canceled, null), (error: null, detail: null));
  });

  // The plugin makes an exception only for a failed download: a 404 ends as
  // notFound with none, on every platform (background_downloader 9.6.6).
  test('a file the server does not have is HTTP 404, which the routing '
      'services read as gone from the server', () {
    expect(failureOf(TaskStatus.notFound, null), (
      error: 'HTTP 404',
      detail: null,
    ));
  });

  test('a download that will not install is named by what it is', () {
    const installFailureOf = BackgroundPackDownloader.installFailureOf;
    final pack = PackIndexEntry(
      id: 'ri-osm',
      name: 'Rhode Island',
      kind: PackKind.osm,
      bbox: LatLngBounds.fromList([-72, 41, -71, 42]),
      bytes: 1,
      sha256: 'cd',
      buildDate: DateTime.utc(2026, 11, 6),
      schemaVersion: 1,
      url: Uri.parse('https://maps.example/ri.pmtiles'),
    );
    final file = DownloadFile(
      id: 'routing-test_a',
      name: 'A',
      url: Uri.parse('https://maps.example/routing/b1/test/a.tar.gz'),
      bytes: 1,
      sha256: 'ab',
      kind: 'routing',
    );
    const unreadable = FileSystemException('Cannot open file', '/x.download');
    expect(installFailureOf(unreadable, pack), PackManager.installError);
    expect(
      installFailureOf(unreadable, file),
      BackgroundPackDownloader.checkError,
    );
    const mismatch = PackException(PackManager.checksumError);
    expect(installFailureOf(mismatch, pack), PackManager.checksumError);
    expect(installFailureOf(mismatch, file), PackManager.checksumError);
  });
}
