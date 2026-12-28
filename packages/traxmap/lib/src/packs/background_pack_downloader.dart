import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

import 'download_item.dart';
import 'pack_download.dart';
import 'pack_index.dart';
import 'pack_manager.dart';

/// [PackDownloader] built on the background_downloader plugin.
///
/// - **Android:** WorkManager, and on Android 14+ a user-initiated data
///   transfer job (with its required notification), so multi-GB packs run
///   past WorkManager's 9-minute limit and survive the app going to the
///   background. Not Android's DownloadManager.
/// - **iOS and macOS:** background `URLSession`.
/// - **Linux and Windows:** in-process, while the app runs.
///
/// Downloads resume with HTTP range requests (R2 serves them). Each pack
/// lands next to the installed packs as `<id>.pmtiles.download`, then
/// [PackManager.install] checks its SHA-256 and renames it into place, so a
/// truncated or mixed file (e.g. the pack was rebuilt mid-download) is
/// rejected rather than installed.
///
/// The app's own files ([DownloadFile]) land in [files] as `<id>.download`
/// and are checked the same way, then reported
/// [PackDownloadState.downloaded] for the app to install; it calls [finish].
///
/// Call [start] once at app launch; it restores downloads from the previous
/// run and installs any that finished while the app was closed.
class BackgroundPackDownloader implements PackDownloader {
  static const _group = 'packs';
  static const _suffix = '.download';

  /// Why a download failed when the platform would not take it.
  static const startError = 'Could not start the download';

  /// Why a download the app was killed in the middle of failed to go on.
  static const restartError = 'Could not restart the download';

  /// Why a finished download could not be installed: its file is gone.
  static const missingError = 'Downloaded file is missing';

  /// Why a finished download of one of the app's own files ([DownloadFile])
  /// could not be checked.
  static const checkError = 'Could not check the downloaded file';

  /// Why the plugin failed a download: it lost or could not reach the
  /// server, or the server stopped answering.
  static const connectionError = 'No connection to the server';

  /// Why the plugin failed a download: it could not read or write. On
  /// Android and the desktops many network errors end up here too.
  static const fileSystemError = 'Storage or network error';

  /// Why the plugin failed a download: its address is not a valid one.
  static const urlError = 'Invalid download address';

  /// Why the plugin failed a download: it could not go on from where it
  /// stopped (the partial file is gone, or the file on the server changed).
  static const resumeError = 'Could not continue the download where it stopped';

  /// Why the plugin failed a download when it names no kind of failure.
  static const unknownError = 'Unknown error';

  /// Why the plugin ended a download in [status]: a code for
  /// [PackDownload.error], and what the plugin said for [PackDownload.detail].
  /// An HTTP failure keeps only its code: what the plugin says for it is the
  /// server's whole error page. A file the server doesn't have ends as
  /// [TaskStatus.notFound] with no exception (the plugin makes one only for
  /// [TaskStatus.failed]), so it gets the code a failed 404 would have: the
  /// routing services read it as gone from the server.
  @visibleForTesting
  static ({String? error, String? detail}) failureOf(
    TaskStatus status,
    TaskException? e,
  ) => status == TaskStatus.notFound
      ? (error: 'HTTP 404', detail: null)
      : switch (e) {
          null => (error: null, detail: null),
          TaskHttpException(:final httpResponseCode) => (
            error: 'HTTP $httpResponseCode',
            detail: null,
          ),
          TaskConnectionException() => (error: connectionError, detail: '$e'),
          TaskFileSystemException() => (error: fileSystemError, detail: '$e'),
          TaskUrlException() => (error: urlError, detail: '$e'),
          TaskResumeException() => (error: resumeError, detail: '$e'),
          _ => (error: unknownError, detail: '$e'),
        };

  /// Why a finished download of [item] could not be installed or handed
  /// over, for [PackDownload.error]: a [PackException]'s code, else one for
  /// what [item] is. [e] itself goes to [PackDownload.detail].
  @visibleForTesting
  static String installFailureOf(Object e, DownloadItem item) =>
      e is PackException
      ? e.message
      : item is PackIndexEntry
      ? PackManager.installError
      : checkError;

  /// Whether a download in [scope] is queued, running, paused or finished
  /// but not yet installed: each writes to the folder it was queued with,
  /// so the app's folders must not move under it. Failed and cancelled ones
  /// start again from scratch, in the folders of the day.
  static Future<bool> busy({String scope = 'traxmap'}) async {
    final records = await FileDownloader.scoped(
      scope,
    ).database.allRecords(group: _group);
    return records.any(
      (r) => switch (r.status) {
        TaskStatus.failed || TaskStatus.canceled || TaskStatus.notFound =>
          false,
        _ => true,
      },
    );
  }

  final PackManager manager;

  /// Where the app's own files wait until it installs them: beside the
  /// packs folder unless given.
  final Directory files;

  final FileDownloader _downloader;
  final _updates = StreamController<PackDownload>.broadcast();
  final _latest = <String, PackDownload>{};
  final _installing = <String>{};
  StreamSubscription<TaskUpdate>? _subscription;

  /// [scope] isolates traxmap's tasks from the app's own background_downloader
  /// use. Notifications start with English titles; see
  /// [configureNotifications]. A test gives its own [plugin].
  BackgroundPackDownloader(
    this.manager, {
    String scope = 'traxmap',
    Directory? files,
    @visibleForTesting FileDownloader? plugin,
  }) : files =
           files ?? Directory(p.join(manager.root.parent.path, 'downloads')),
       _downloader = plugin ?? FileDownloader.scoped(scope) {
    configureNotifications();
  }

  /// Titles the system notifications (Android 14+ requires one for long
  /// downloads). Pass translated text once the app knows its locale; the
  /// body shows the pack name.
  void configureNotifications({
    String running = 'Downloading map',
    String paused = 'Map download paused',
    String failed = 'Map download failed',
  }) {
    _downloader.configureNotificationForGroup(
      _group,
      running: TaskNotification(running, '{displayName}  {progress}'),
      paused: TaskNotification(paused, '{displayName}'),
      error: TaskNotification(failed, '{displayName}'),
      progressBar: true,
    );
  }

  /// Holds downloads until the device is on Wi-Fi, or lets them use any
  /// network. Applies to running downloads too. Phones only; desktops
  /// ignore it.
  Future<void> setRequiresWiFi(bool required) => _downloader.requireWiFi(
    required ? RequireWiFi.forAllTasks : RequireWiFi.asSetByTask,
  );

  @override
  Stream<PackDownload> get updates => _updates.stream;

  @override
  List<PackDownload> get downloads => List.unmodifiable(_latest.values);

  /// Restores downloads from the previous run. Call once, before [start]ing
  /// downloads; listen to [updates] first to see the restored ones.
  Future<void> restore() async {
    _subscription ??= _downloader.updates.listen(_onUpdate);
    // A scoped downloader's start() only tracks its default group, so track
    // ours explicitly, or nothing is recorded and killed downloads are lost.
    await _downloader.trackTasksInGroup(_group);
    await _downloader.start(
      autoCleanDatabase: true,
      doRescheduleKilledTasks: false, // done below, not on a timer
    );
    for (final record in await _downloader.database.allRecords()) {
      final item = _itemOf(record.task);
      if (item == null) continue;
      if (record.status == TaskStatus.complete) {
        // Finished while the app was closed, but not installed yet.
        unawaited(_install(record.task, item));
      } else {
        final progress = record.progress;
        final (:error, :detail) = failureOf(record.status, record.exception);
        _emit(
          PackDownload(
            item,
            _stateOf(record.status),
            progress: progress >= 0 && progress <= 1 ? progress : null,
            error: error,
            detail: detail,
          ),
        );
      }
    }
    // Downloads the app was killed in the middle of: queue them again. They
    // continue from the partial file where the platform kept one.
    final (rescheduled, failed) = await _downloader.rescheduleKilledTasks();
    for (final task in failed) {
      final item = _itemOf(task);
      if (item != null) {
        _emit(
          PackDownload(item, PackDownloadState.failed, error: restartError),
        );
      }
    }
    restoredCount = rescheduled.length;
  }

  /// How many interrupted downloads the last [restore] queued again.
  int restoredCount = 0;

  /// Asks for permission to show download notifications, if not granted yet.
  /// Android 14+ needs a visible notification for long downloads (UIDT); call
  /// this when the user starts a download, so the request makes sense to
  /// them. True if notifications may be shown. Desktop always says yes.
  Future<bool> requestNotificationPermission() async {
    const type = PermissionType.notifications;
    final permissions = _downloader.permissions;
    if (await permissions.status(type) == PermissionStatus.granted) return true;
    return await permissions.request(type) == PermissionStatus.granted;
  }

  @override
  Future<void> start(DownloadItem item) async {
    final current = _latest[item.id];
    if (current != null && !current.state.isFinal) return;
    final (base, directory, filename) = await Task.split(
      filePath: await _targetOf(item),
    );
    final task = DownloadTask(
      taskId: item.id,
      url: item.url.toString(),
      baseDirectory: base,
      directory: directory,
      filename: filename,
      group: _group,
      displayName: item.name,
      metaData: jsonEncode(item.toJson()),
      updates: Updates.statusAndProgress,
      retries: 5,
      // UIDT on Android 14+, and pausable (resumes across WorkManager's
      // 9-minute cycles) everywhere.
      transferHints: {TransferHint.userInitiated, TransferHint.largeFile},
      stallTimeout: const Duration(seconds: 60),
    );
    _emit(PackDownload(item, PackDownloadState.queued, progress: 0));
    if (!await _downloader.enqueue(task)) {
      _emit(PackDownload(item, PackDownloadState.failed, error: startError));
    }
  }

  /// Where [item] lands: a pack next to the installed ones, another file in
  /// [files]. Normalised: on Windows the plugin only recognises the app's
  /// folders written with `\`. Given a mixed path it stores a relative one,
  /// which resolves against the working folder, where a Store install can't
  /// write.
  Future<String> _targetOf(DownloadItem item) async {
    final dir = item is PackIndexEntry ? manager.root : files;
    await dir.create(recursive: true);
    final name = item is PackIndexEntry
        ? '${item.id}${PackManager.extension}$_suffix'
        : '${item.id}$_suffix';
    return p.normalize(p.join(dir.path, name));
  }

  @override
  Future<void> pause(String id) async {
    final task = await _downloader.taskForId(id);
    if (task is DownloadTask) await _downloader.pause(task);
  }

  @override
  Future<void> resume(String id) async {
    final task = await _downloader.taskForId(id);
    if (task is DownloadTask) {
      await _downloader.resume(task);
    } else {
      // Not known to the plugin any more (e.g. failed): start over.
      final item = _latest[id]?.item;
      if (item != null) {
        _latest.remove(id);
        await start(item);
      }
    }
  }

  @override
  Future<void> cancel(String id) async {
    final latest = _latest[id];
    if (latest?.state == PackDownloadState.failed) {
      // Nothing is running: drop the plugin's record, or the failure comes
      // back at every launch.
      await _downloader.database.deleteRecordWithId(id);
      // Started again meanwhile: that download keeps its own state.
      if (!identical(_latest[id], latest)) return;
      _emit(PackDownload(latest!.item, PackDownloadState.canceled));
      return;
    }
    await _downloader.cancelTaskWithId(id);
  }

  @override
  Future<void> finish(String id, {String? error}) async {
    final item = _latest[id]?.item;
    if (item == null) return;
    _emit(
      error == null
          ? PackDownload(item, PackDownloadState.installed, progress: 1)
          : PackDownload(item, PackDownloadState.failed, error: error),
    );
    await _downloader.database.deleteRecordWithId(id);
  }

  /// Stops listening. Downloads keep running in the background.
  Future<void> dispose() async {
    await _subscription?.cancel();
    await _updates.close();
  }

  void _onUpdate(TaskUpdate update) {
    final item = _itemOf(update.task);
    if (item == null) return;
    switch (update) {
      case TaskProgressUpdate(:final progress):
        // Negative values signal states; status updates cover those.
        if (progress < 0 || progress > 1) return;
        final state = _latest[item.id]?.state;
        _emit(
          PackDownload(
            item,
            state == null || state == PackDownloadState.queued
                ? PackDownloadState.running
                : state,
            progress: progress,
          ),
        );
      case TaskStatusUpdate(:final status, :final exception):
        if (status == TaskStatus.complete) {
          unawaited(_install(update.task, item));
        } else {
          final (:error, :detail) = failureOf(status, exception);
          _emit(
            PackDownload(
              item,
              _stateOf(status),
              progress: _latest[item.id]?.progress,
              error: error,
              detail: detail,
            ),
          );
        }
    }
  }

  Future<void> _install(Task task, DownloadItem item) async {
    if (!_installing.add(item.id)) return;
    _emit(PackDownload(item, PackDownloadState.verifying, progress: 1));
    final file = File(await task.filePath());
    try {
      if (!await file.exists()) {
        // The plugin can report or record a completion twice (live, then
        // again from its database at the next launch). If the first one
        // installed this build, there's nothing left to do; the app's own
        // file was handed over then.
        final installed = item is PackIndexEntry
            ? (await manager.listInstalled()).any(
                (p) => p.id == item.id && p.isBuild(item.sha256) == true,
              )
            : true;
        if (installed) {
          _emit(PackDownload(item, PackDownloadState.installed, progress: 1));
          await _downloader.database.deleteRecordWithId(task.taskId);
          return;
        }
        throw const PackException(missingError);
      }
      if (item is PackIndexEntry) {
        await manager.install(
          file,
          id: item.id,
          sha256: item.sha256,
          move: true,
        );
        _emit(PackDownload(item, PackDownloadState.installed, progress: 1));
        await _downloader.database.deleteRecordWithId(task.taskId);
      } else {
        // The app installs it, and says so through [finish].
        if (!await PackManager.matchesSha256(file, item.sha256)) {
          throw const PackException(PackManager.checksumError);
        }
        _emit(
          PackDownload(
            item,
            PackDownloadState.downloaded,
            progress: 1,
            path: file.path,
          ),
        );
      }
    } catch (e) {
      if (await file.exists()) await file.delete();
      _emit(
        PackDownload(
          item,
          PackDownloadState.failed,
          error: installFailureOf(e, item),
          detail: '$e',
        ),
      );
    } finally {
      _installing.remove(item.id);
    }
  }

  void _emit(PackDownload download) {
    _latest[download.id] = download;
    if (!_updates.isClosed) _updates.add(download);
  }

  static DownloadItem? _itemOf(Task task) {
    try {
      final json = jsonDecode(task.metaData) as Map<String, Object?>;
      return DownloadFile.isFile(json)
          ? DownloadFile.fromJson(json)
          : PackIndexEntry.fromJson(json);
    } catch (_) {
      return null; // not one of ours
    }
  }

  static PackDownloadState _stateOf(TaskStatus status) => switch (status) {
    TaskStatus.enqueued => PackDownloadState.queued,
    TaskStatus.running => PackDownloadState.running,
    TaskStatus.paused => PackDownloadState.paused,
    TaskStatus.waitingToRetry => PackDownloadState.waitingToRetry,
    TaskStatus.complete => PackDownloadState.verifying,
    TaskStatus.canceled => PackDownloadState.canceled,
    TaskStatus.failed || TaskStatus.notFound => PackDownloadState.failed,
  };
}
