import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:traxpix_litert/traxpix_litert.dart'
    show kImageCodecFiles, kImageCodecLicences;

import '../utils/app_logger.dart';

/// The folder the app keeps its own data in: the messages database, photos,
/// the Pathfinder graphs, the photo model and the packets it keeps. On
/// Windows and Linux that is the app's support folder, as Documents there is
/// the user's own folder. On phones and macOS it is the app's documents
/// folder, which belongs to the app alone.
abstract final class AppDataDir {
  static const database = 'meshtrax.sqlite';

  /// The database copy while it is checked, before it takes its name.
  static const _staged = 'meshtrax-moving.sqlite';

  /// The originals a move copied, with their sizes and times, until they
  /// are deleted. Written before the copy takes the database's name.
  static const _record = 'meshtrax-moved.json';

  /// Held by the running copy of the app for as long as it runs.
  static const _runLock = 'meshtrax-run.lock';

  /// Held while a start decides where the data is, and moves it.
  static const _startLock = 'meshtrax-start.lock';

  static const _logs = ['-wal', '-shm', '-journal'];

  static Future<bool>? _moved;

  /// The run locks this process holds, let go when it ends.
  static final _held = <RandomAccessFile>[];

  /// The folder. On Windows and Linux the first call of a run settles where
  /// the data is ([settle]); if a move fails, the data stays in Documents
  /// for this run, and the next run tries again.
  static Future<Directory> get() async {
    final documents = await getApplicationDocumentsDirectory();
    if (!usesSupportFolder(defaultTargetPlatform)) return documents;
    final support = await getApplicationSupportDirectory();
    final moved = await (_moved ??= settle(documents, support));
    return moved ? support : documents;
  }

  static bool usesSupportFolder(TargetPlatform platform) =>
      platform == TargetPlatform.windows || platform == TargetPlatform.linux;

  /// Where the data is this run: true for [support]. One start at a time
  /// decides. The first copy of the app to run takes the run lock, keeps
  /// it, and moves the data ([moveFrom]). A copy started beside it leaves
  /// the files where they are and uses the folder with the database.
  @visibleForTesting
  static Future<bool> settle(Directory documents, Directory support) async {
    RandomAccessFile? start;
    try {
      await support.create(recursive: true);
      start = await File(_into(support, _startLock))
          .open(mode: FileMode.append);
      await start.lock(FileLock.blockingExclusive);
      if (!await _takeRunLock(support)) {
        appLogger.info('Another copy of the app is running', tag: 'Storage');
        return _hasDatabase(support) || !_hasDatabase(documents);
      }
      return await moveFrom(documents, support);
    } catch (e) {
      appLogger.error('Data stays where it is: $e', tag: 'Storage');
      return _hasDatabase(support) || !_hasDatabase(documents);
    } finally {
      await start?.close();
    }
  }

  static Future<bool> _takeRunLock(Directory support) async {
    final file = await File(_into(support, _runLock))
        .open(mode: FileMode.append);
    try {
      await file.lock(FileLock.exclusive);
    } on FileSystemException {
      await file.close();
      return false;
    }
    _held.add(file);
    return true;
  }

  static bool _hasDatabase(Directory dir) =>
      File(_into(dir, database)).existsSync();

  static String _into(Directory dir, String name) =>
      '${dir.path}${Platform.pathSeparator}'
      '${name.replaceAll('/', Platform.pathSeparator)}';

  /// Moves the app's files from [documents] to [support] when [documents]
  /// has the messages database and [support] has none. Everything is
  /// copied, the database copy is opened and checked, and only then are the
  /// originals deleted; any that can't be are deleted on a later run. True
  /// when the data is in [support], or there was none to move; false when a
  /// step failed: the copies are removed and the originals stay. With a
  /// database in both and no move unfinished, [support]'s is used and
  /// [documents] is left as it is.
  @visibleForTesting
  static Future<bool> moveFrom(Directory documents, Directory support) async {
    if (documents.absolute.path == support.absolute.path) return true;
    final target = File(_into(support, database));
    if (target.existsSync()) {
      _deleteOriginals(documents, support);
      return true;
    }
    if (!_hasDatabase(documents)) return true;
    final staged = File(_into(support, _staged));
    final record = File(_into(support, _record));
    // What a move that stopped part way can leave.
    final copies = [
      record,
      for (final log in _logs) File('${target.path}$log'),
      staged,
      for (final log in _logs) File('${staged.path}$log'),
    ];
    try {
      _delete(copies);
      final names = _ours(documents);
      if (!names.contains(database)) return true;
      final originals = <String, List<int>>{};
      for (final name in names) {
        final from = File(_into(documents, name));
        final to = File(
          name.startsWith(database)
              ? staged.path + name.substring(database.length)
              : _into(support, name),
        );
        await to.parent.create(recursive: true);
        copies.add(to);
        await from.copy(to.path);
        final stat = from.statSync();
        if (await to.length() != stat.size) {
          throw FileSystemException('copy is short', to.path);
        }
        originals[name] = [stat.size, stat.modified.millisecondsSinceEpoch];
      }
      await _check(staged);
      record.writeAsStringSync(
        jsonEncode({'from': documents.path, 'files': originals}),
      );
      for (final log in _logs) {
        final left = File('${staged.path}$log');
        if (left.existsSync()) await left.rename('${target.path}$log');
      }
      await staged.rename(target.path);
    } catch (e) {
      appLogger.error(
        'Data stays in ${documents.path}: moving it failed: $e',
        tag: 'Storage',
      );
      _delete(copies);
      return false;
    }
    appLogger.info('Moved the app data to ${support.path}', tag: 'Storage');
    _deleteOriginals(documents, support);
    return true;
  }

  /// Deletes the originals the record names, each only while it is as it
  /// was when copied. What can't be deleted stays in the record for the
  /// next run.
  static void _deleteOriginals(Directory documents, Directory support) {
    final record = File(_into(support, _record));
    if (!record.existsSync()) return;
    try {
      final json = jsonDecode(record.readAsStringSync()) as Map;
      final left = <String, Object?>{};
      if (json['from'] == documents.path) {
        final files = (json['files'] as Map).cast<String, List>();
        for (final MapEntry(:key, :value) in files.entries) {
          final file = File(_into(documents, key));
          if (!file.existsSync()) continue;
          final stat = file.statSync();
          if (stat.size != value[0] ||
              stat.modified.millisecondsSinceEpoch != value[1]) {
            continue;
          }
          try {
            file.deleteSync();
          } catch (_) {
            left[key] = value;
          }
        }
        // Only the folders that held a moved file, deepest first: an empty
        // folder of the user's own stays.
        final folders = {
          for (final key in files.keys)
            for (
              var i = key.lastIndexOf('/');
              i > 0;
              i = key.lastIndexOf('/', i - 1)
            )
              key.substring(0, i),
        }.toList()..sort((a, b) => b.length.compareTo(a.length));
        for (final folder in folders) {
          _removeIfEmpty(Directory(_into(documents, folder)));
        }
      }
      if (left.isEmpty) {
        record.deleteSync();
      } else {
        appLogger.warn(
          '${left.length} old files in ${documents.path} could not be '
          'deleted; the next run tries again',
          tag: 'Storage',
        );
        record.writeAsStringSync(
          jsonEncode({'from': documents.path, 'files': left}),
        );
      }
    } catch (e) {
      appLogger.warn('Could not delete the old files: $e', tag: 'Storage');
    }
  }

  static final _topFile = RegExp(
    r'^(meshtrax|path_graph(_m\d+_\d+_\d+_\d+(_g\d+)?)?)\.sqlite'
    r'(-wal|-shm|-journal)?$'
    r'|^(photo|trex|voice)_packets\.json$',
  );

  static final _photoFile = RegExp(r'^photos/(reports/)?([^/]+)\.(aeic|json)$');

  static final _modelFiles = {
    for (final f in kImageCodecFiles) ...{
      'ft8/${f.name}',
      'ft8/xnnpack/${f.name}.xnnpack_cache',
    },
    for (final f in kImageCodecLicences) 'ft8/licences/${f.name}',
  };

  /// The app's own folders in Documents, by their exact names, and which
  /// files in each are the app's. A name has '/' between folders.
  static final Map<String, bool Function(String name, File file)> _folders = {
    'photos': (name, file) {
      final m = _photoFile.firstMatch(name);
      if (m == null) return false;
      final report = m.group(1) != null;
      if (m.group(3) == 'aeic') return !report;
      // A photo's record names it by its message id, a report by its id.
      return _jsonField(file, report ? 'id' : 'messageId') == m.group(2);
    },
    'ft8': (name, file) => _modelFiles.contains(name),
    'remote-bench': (name, file) =>
        RegExp(r'^remote-bench/\d{4}-\d{2}-\d{2}\.jsonl$').hasMatch(name),
  };

  /// [key] in the JSON object in [file], or null.
  static Object? _jsonField(File file, String key) {
    try {
      final json = jsonDecode(file.readAsStringSync());
      return json is Map ? json[key] : null;
    } catch (_) {
      return null;
    }
  }

  /// The app's files in [documents], by their names inside it with '/'
  /// between folders. Names are matched exactly, case and all, as the app
  /// writes them: Documents holds the user's own files too, and on Windows
  /// a folder asked for as "photos" can be the user's "Photos".
  static List<String> _ours(Directory documents) {
    final root = documents.path.length + 1;
    String nameOf(FileSystemEntity e) =>
        e.path.substring(root).replaceAll(Platform.pathSeparator, '/');
    final names = <String>[];
    for (final entry in documents.listSync()) {
      final name = nameOf(entry);
      if (entry is File && _topFile.hasMatch(name)) names.add(name);
      final isOurs = _folders[name];
      if (entry is! Directory || isOurs == null) continue;
      for (final file in entry.listSync(recursive: true).whereType<File>()) {
        if (isOurs(nameOf(file), file)) names.add(nameOf(file));
      }
    }
    return names;
  }

  static void _delete(List<File> files) {
    for (final file in files) {
      try {
        if (file.existsSync()) file.deleteSync();
      } catch (_) {}
    }
  }

  static void _removeIfEmpty(Directory dir) {
    try {
      if (dir.existsSync() && dir.listSync().isEmpty) dir.deleteSync();
    } catch (_) {}
  }

  /// Throws unless [file] opens as a sound SQLite database. Its log is
  /// written into it, so the file stands alone.
  static Future<void> _check(File file) async {
    if (!file.existsSync()) throw FileSystemException('no copy', file.path);
    final db = NativeDatabase(file, enableMigrations: false);
    try {
      await db.ensureOpen(const _Reader());
      final rows = await db.runSelect('PRAGMA quick_check', const []);
      final answer = rows.firstOrNull?.values.firstOrNull;
      if (answer != 'ok') throw StateError('quick_check: $answer');
      await db.runSelect('PRAGMA wal_checkpoint(TRUNCATE)', const []);
    } finally {
      await db.close();
    }
  }
}

/// Opens a database without changing it.
class _Reader implements QueryExecutorUser {
  const _Reader();

  @override
  int get schemaVersion => 0;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) =>
      Future.value();
}
