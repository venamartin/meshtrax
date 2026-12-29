import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:traxmap/traxmap.dart'
    show DownloadFile, PackDownload, PackDownloadState;
import 'package:traxpix_litert/traxpix_litert.dart' show ImageCodecFile;

import '../l10n/app_localizations.dart';
import '../services/map_packs_service.dart';
import '../utils/app_logger.dart';
import '../utils/work_queue.dart';

/// A model's files (the photo model's, the voice model's), downloaded
/// through the map downloader as routing and places are: in the background
/// where the platform allows, queued again at launch, on Wi-Fi only if the
/// user chose that, and each file checked against its SHA-256 before it's
/// handed over. This moves each file into [dir] and tells the downloader
/// with `finish()`.
class ModelDownloads extends ChangeNotifier {
  ModelDownloads(
    this.maps,
    this.dir, {
    required this.modelKind,
    required this.modelFiles,
    required this.modelLicences,
    required this.tag,
    required this.fileName,
    required this.licenceName,
  }) {
    maps.downloader.updates.listen(_onDownload);
    for (final d in maps.downloader.downloads) {
      _onDownload(d);
    }
  }

  final MapPacksService maps;
  final Directory dir;

  /// The [DownloadFile.kind] of its files.
  final String modelKind;

  /// The model's files.
  final List<ImageCodecFile> modelFiles;

  /// The NOTICE and licences served beside the model, which its licences
  /// require to go with it; kept in [licencesDir].
  final List<ImageCodecFile> modelLicences;

  /// Its tag in the log ("Photos").
  final String tag;

  /// File [index] of [count], and licence [index] of [count], as the
  /// downloads list names them.
  final String Function(AppLocalizations l10n, int index, int count) fileName;
  final String Function(AppLocalizations l10n, int index, int count)
  licenceName;

  /// Bytes of all its files.
  int get modelBytes => modelFiles.fold(0, (sum, f) => sum + f.bytes);

  /// Waits for the installs queued so far.
  @visibleForTesting
  Future<void> get idle => _work.idle;

  late final _work = WorkQueue(tag);

  String _idOf(ImageCodecFile f) => '$modelKind-${f.sha256.substring(0, 16)}';

  File _fileOf(String name) => File('${dir.path}/$name');

  /// Where the licence texts are kept.
  Directory get licencesDir => Directory('${dir.path}/licences');

  File _licenceOf(String name) => File('${licencesDir.path}/$name');

  bool _has(ImageCodecFile f) {
    final file = _fileOf(f.name);
    return file.existsSync() && file.lengthSync() == f.bytes;
  }

  bool _hasLicence(ImageCodecFile f) {
    final file = _licenceOf(f.name);
    return file.existsSync() && file.lengthSync() == f.bytes;
  }

  /// Whether the model itself is here.
  bool get installed => modelFiles.every(_has);

  /// Whether the NOTICE and licence texts are here too.
  bool get licencesInstalled => modelLicences.every(_hasLicence);

  /// This model's downloads still under way.
  List<PackDownload> get active => [
    for (final d in maps.downloader.downloads)
      if (d.file?.kind == modelKind && !d.state.isFinal) d,
  ];

  /// The last download of this model that failed, if it hasn't been retried.
  PackDownload? get failed {
    for (final d in maps.downloader.downloads) {
      if (d.file?.kind == modelKind && d.state == PackDownloadState.failed) {
        return d;
      }
    }
    return null;
  }

  /// Bytes on the device, and received so far.
  int get bytesDone {
    final downloading = {for (final d in active) d.file!.payload['name']: d};
    var done = 0;
    for (final f in modelFiles) {
      final d = downloading[f.name];
      if (d != null) {
        done += d.bytesDone;
      } else if (_has(f)) {
        done += f.bytes;
      }
    }
    return done;
  }

  /// Downloads the files not yet on the device, named in [l10n]'s language.
  /// Failed ones start over. [MapPacksService.download] checks the room for
  /// them and says why when nothing starts.
  Future<void> download(AppLocalizations l10n) async {
    for (final d in maps.downloader.downloads) {
      if (d.file?.kind == modelKind && d.state == PackDownloadState.failed) {
        await maps.cancel(d.id);
      }
    }
    await maps.download([
      for (final (i, f) in modelFiles.indexed)
        if (!_has(f))
          DownloadFile(
            id: _idOf(f),
            name: fileName(l10n, i + 1, modelFiles.length),
            url: Uri.parse(f.url),
            bytes: f.bytes,
            sha256: f.sha256,
            kind: modelKind,
            payload: {'name': f.name},
          ),
      for (final (i, f) in modelLicences.indexed)
        if (!_hasLicence(f))
          DownloadFile(
            id: '$modelKind-licence-${f.sha256.substring(0, 16)}',
            name: licenceName(l10n, i + 1, modelLicences.length),
            url: Uri.parse(f.url),
            bytes: f.bytes,
            sha256: f.sha256,
            kind: modelKind,
            payload: {'name': f.name, 'folder': 'licences'},
          ),
    ]);
    notifyListeners();
  }

  Future<void> cancel() async {
    for (final d in active) {
      await maps.cancel(d.id);
    }
    notifyListeners();
  }

  /// Stops any download and deletes the model and its licence texts.
  Future<void> delete() async {
    await cancel();
    for (final f in modelFiles) {
      final file = _fileOf(f.name);
      if (file.existsSync()) file.deleteSync();
    }
    if (licencesDir.existsSync()) licencesDir.deleteSync(recursive: true);
    final weights = Directory('${dir.path}/xnnpack');
    if (weights.existsSync()) weights.deleteSync(recursive: true);
    notifyListeners();
  }

  void _onDownload(PackDownload d) {
    if (d.file?.kind != modelKind) return;
    _log(d);
    if (d.state == PackDownloadState.downloaded) {
      _work.add(() => _install(d));
    }
    notifyListeners();
  }

  final _logged = <String, PackDownloadState>{};

  /// Each file's state changes, in the app's log.
  void _log(PackDownload d) {
    if (_logged[d.id] == d.state) return;
    _logged[d.id] = d.state;
    appLogger.info(
      '$modelKind ${d.file!.payload['name']}: ${d.state.name}'
      '${d.error == null ? '' : ' (${d.error})'}',
      tag: tag,
    );
  }

  /// Moves a checked file into [dir], kept out of iCloud and Time Machine
  /// backups as the maps are.
  Future<void> _install(PackDownload d) async {
    final name = d.file!.payload['name'] as String;
    final from = File(d.path!);
    final to = d.file!.payload['folder'] == 'licences'
        ? _licenceOf(name)
        : _fileOf(name);
    String? error;
    try {
      if (!from.existsSync()) {
        // Seen twice (at launch and live): the first one moved it.
        if (to.existsSync() && to.lengthSync() == d.item.bytes) {
          await maps.downloader.finish(d.id);
          return;
        }
        throw const FileSystemException('The downloaded file is missing');
      }
      to.parent.createSync(recursive: true);
      await _keepOutOfBackups();
      from.renameSync(to.path);
    } on Object catch (e) {
      appLogger.warn('$modelKind $name install failed: $e', tag: tag);
      error = MapPacksService.fileInstallError;
      try {
        if (from.existsSync()) from.deleteSync();
      } on FileSystemException catch (e) {
        appLogger.warn('$e', tag: tag);
      }
    }
    try {
      await maps.downloader.finish(d.id, error: error);
    } finally {
      notifyListeners();
    }
  }

  /// Apple's storage rules: files that can be downloaded again aren't backed
  /// up. A failure only means they are.
  Future<void> _keepOutOfBackups() async {
    if (defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.macOS) {
      return;
    }
    try {
      await const MethodChannel('meshtrax/storage')
          .invokeMethod<void>('excludeFromBackup', dir.path);
    } on Object catch (e) {
      appLogger.warn('Keeping $modelKind out of backups: $e', tag: tag);
    }
  }
}
