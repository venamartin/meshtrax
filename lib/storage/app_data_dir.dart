import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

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

  static Future<bool>? _moved;

  /// The folder. On Windows and Linux the first call of a run moves what an
  /// earlier version kept in Documents ([moveFrom]); if that fails, the data
  /// stays in Documents for this run, and the next run tries again.
  static Future<Directory> get() async {
    final documents = await getApplicationDocumentsDirectory();
    if (!usesSupportFolder(defaultTargetPlatform)) return documents;
    final support = await getApplicationSupportDirectory();
    final moved = await (_moved ??= moveFrom(documents, support));
    return moved ? support : documents;
  }

  static bool usesSupportFolder(TargetPlatform platform) =>
      platform == TargetPlatform.windows || platform == TargetPlatform.linux;

  /// Moves the app's files from [documents] to [support] when [documents]
  /// has the messages database and [support] has none. Everything is
  /// copied, the database copy is opened and checked, and only then are the
  /// originals deleted. True when the data is in [support], or there was
  /// none to move; false when a step failed: the copies are removed and the
  /// originals stay. With a database in both, [support]'s is used and
  /// [documents] is left as it is.
  @visibleForTesting
  static Future<bool> moveFrom(Directory documents, Directory support) async {
    if (documents.absolute.path == support.absolute.path) return true;
    final sep = Platform.pathSeparator;
    String into(Directory dir, String name) =>
        '${dir.path}$sep${name.replaceAll('/', sep)}';
    final target = File(into(support, database));
    if (target.existsSync() || !File(into(documents, database)).existsSync()) {
      return true;
    }
    const logs = ['-wal', '-shm', '-journal'];
    // A log with no database beside it is left from a move that failed.
    final copies = [for (final log in logs) File('${target.path}$log')];
    var names = const <String>[];
    try {
      _delete(copies);
      names = _ours(documents);
      final staged = File(into(support, _staged));
      for (final name in names) {
        final from = File(into(documents, name));
        final to = File(
          name.startsWith(database)
              ? staged.path + name.substring(database.length)
              : into(support, name),
        );
        await to.parent.create(recursive: true);
        copies.add(to);
        await from.copy(to.path);
        if (await to.length() != await from.length()) {
          throw FileSystemException('copy is short', to.path);
        }
      }
      for (final log in logs) {
        copies.add(File('${staged.path}$log'));
      }
      await _check(staged);
      for (final log in logs) {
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
    for (final name in names) {
      try {
        File(into(documents, name)).deleteSync();
      } catch (e) {
        appLogger.warn('Could not delete the old $name: $e', tag: 'Storage');
      }
    }
    for (final folder in _folders) {
      _removeIfEmpty(Directory(into(documents, folder)));
    }
    appLogger.info('Moved the app data to ${support.path}', tag: 'Storage');
    return true;
  }

  static const _folders = ['photos', 'ft8', 'remote-bench'];

  static final _topFile = RegExp(
    r'^(meshtrax|path_graph[\w.-]*)\.sqlite(-wal|-shm|-journal)?$'
    r'|^(photo|trex|voice)_packets\.json$',
  );
  static final _photoFile = RegExp(r'^photos/(reports/)?[^/]+\.(aeic|json)$');

  /// The app's files in [documents], by their names inside it with '/'
  /// between folders. Only names the app writes are taken: Documents on
  /// Linux and Windows holds the user's own files too.
  static List<String> _ours(Directory documents) {
    final root = documents.path.length + 1;
    String nameOf(FileSystemEntity e) =>
        e.path.substring(root).replaceAll(Platform.pathSeparator, '/');
    final names = [
      for (final e in documents.listSync().whereType<File>())
        if (_topFile.hasMatch(nameOf(e))) nameOf(e),
    ];
    for (final folder in _folders) {
      final dir = Directory(
        '${documents.path}${Platform.pathSeparator}$folder',
      );
      if (!dir.existsSync()) continue;
      for (final e in dir.listSync(recursive: true).whereType<File>()) {
        final name = nameOf(e);
        if (folder != 'photos' || _photoFile.hasMatch(name)) names.add(name);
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

  /// Deletes [dir] and the folders in it that hold no files.
  static void _removeIfEmpty(Directory dir) {
    try {
      if (!dir.existsSync()) return;
      for (final sub in dir.listSync().whereType<Directory>()) {
        _removeIfEmpty(sub);
      }
      if (dir.listSync().isEmpty) dir.deleteSync();
    } catch (_) {}
  }

  /// Throws unless [file] opens as a sound SQLite database. Its log is
  /// written into it, so the file stands alone.
  static Future<void> _check(File file) async {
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
