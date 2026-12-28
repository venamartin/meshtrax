import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traxmap/traxmap.dart';

void main() {
  const failureOf = BackgroundPackDownloader.failureOf;

  test('a failure the plugin reports is named by its kind', () {
    expect(failureOf(TaskConnectionException('Connection timed out')), (
      error: BackgroundPackDownloader.connectionError,
      detail: 'TaskConnectionException: Connection timed out',
    ));
    const full =
        "FileSystemException: Cannot open file, path = '/maps/x.download' "
        '(OS Error: No space left on device, errno = 28)';
    expect(failureOf(TaskFileSystemException(full)), (
      error: BackgroundPackDownloader.fileSystemError,
      detail: 'TaskFileSystemException: $full',
    ));
    expect(
      failureOf(TaskUrlException('Invalid url')).error,
      BackgroundPackDownloader.urlError,
    );
    expect(
      failureOf(TaskResumeException('Temp file not found')).error,
      BackgroundPackDownloader.resumeError,
    );
    expect(failureOf(TaskException('None')), (
      error: BackgroundPackDownloader.unknownError,
      detail: 'TaskException: None',
    ));
  });

  test('an HTTP failure keeps its status code, without the error page', () {
    expect(failureOf(TaskHttpException('<html>Range Not Satisfiable', 416)), (
      error: 'HTTP 416',
      detail: null,
    ));
    expect(failureOf(null), (error: null, detail: null));
  });
}
