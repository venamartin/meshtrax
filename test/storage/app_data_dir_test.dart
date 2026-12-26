import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/photo_model_downloads.dart';
import 'package:meshtrax/storage/app_data_dir.dart';

// Desktop data lives in the app's support folder; on phones and macOS in
// the app's documents folder. What an earlier version kept in Documents
// moves once, and only after its copy is checked. Only the app's own files
// move, by their exact names.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp, documents, support;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('app-data-dir');
    documents = Directory('${tmp.path}/Documents')..createSync();
    support = Directory('${tmp.path}/support')..createSync();
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    if (Platform.isLinux || Platform.isMacOS) {
      Process.runSync('chmod', ['-R', 'u+w', tmp.path]);
    }
    tmp.deleteSync(recursive: true);
  });

  File at(Directory dir, String name) => File('${dir.path}/$name');

  /// A real database with one row in it, at [file].
  Future<void> database(File file, String row) async {
    final db = NativeDatabase(file);
    await db.ensureOpen(_User());
    await db.runCustom('CREATE TABLE t (v TEXT)');
    await db.runInsert('INSERT INTO t VALUES (?)', [row]);
    await db.close();
  }

  Future<String?> rowIn(File file) async {
    final db = NativeDatabase(file, enableMigrations: false);
    await db.ensureOpen(_User());
    final rows = await db.runSelect('SELECT v FROM t', const []);
    await db.close();
    return rows.firstOrNull?['v'] as String?;
  }

  final model = PhotoModelDownloads.files.first.name;
  final notice = PhotoModelDownloads.licences.first.name;
  const graph = 'path_graph_m910525_250000_11_5.sqlite';

  /// The app's own files, as an earlier version wrote them into Documents.
  const ours = [
    'meshtrax.sqlite',
    graph,
    'photo_packets.json',
    'photos/p1.aeic',
    'photos/p1.json',
    'photos/reports/r1.json',
    'remote-bench/2026-12-01.jsonl',
  ];
  List<String> oursWithModel() => [
    ...ours,
    'ft8/$model',
    'ft8/licences/$notice',
  ];

  /// Files of the user's own in Documents, some in folders named like the
  /// app's, or nearly.
  const theirs = [
    'letter.odt',
    'photos/holiday.jpg',
    'photos/notes.json',
    'Photos/a.json',
    'ft8/notes.txt',
    'remote-bench/notes.txt',
  ];

  Future<void> oldData() async {
    await database(at(documents, 'meshtrax.sqlite'), 'old');
    await database(at(documents, graph), 'graph');
    for (final dir in [
      'photos/reports',
      'Photos',
      'ft8/licences',
      'remote-bench',
    ]) {
      Directory('${documents.path}/$dir').createSync(recursive: true);
    }
    at(documents, 'photo_packets.json').writeAsStringSync('{}');
    at(documents, 'photos/p1.aeic').writeAsBytesSync([1, 2, 3]);
    at(documents, 'photos/p1.json').writeAsStringSync('{"messageId":"p1"}');
    at(documents, 'photos/reports/r1.json').writeAsStringSync('{"id":"r1"}');
    at(documents, 'remote-bench/2026-12-01.jsonl').writeAsStringSync('{}\n');
    at(documents, 'ft8/$model').writeAsBytesSync([4, 5]);
    at(documents, 'ft8/licences/$notice').writeAsStringSync('n');
    at(documents, 'letter.odt').writeAsBytesSync([8]);
    at(documents, 'photos/holiday.jpg').writeAsBytesSync([9]);
    at(documents, 'photos/notes.json').writeAsStringSync('{"a":1}');
    at(documents, 'Photos/a.json').writeAsStringSync('{"messageId":"a"}');
    at(documents, 'ft8/notes.txt').writeAsStringSync('mine');
    at(documents, 'remote-bench/notes.txt').writeAsStringSync('mine');
  }

  void mockFolders() => TestDefaultBinaryMessengerBinding
      .instance
      .defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => call.method == 'getApplicationSupportDirectory'
            ? support.path
            : documents.path,
      );

  test('Windows and Linux keep data in the support folder; the rest in '
      'documents', () {
    for (final platform in TargetPlatform.values) {
      expect(
        AppDataDir.usesSupportFolder(platform),
        platform == TargetPlatform.windows || platform == TargetPlatform.linux,
        reason: '$platform',
      );
    }
  });

  test(
    'on a phone the folder is the documents folder, and nothing moves',
    () async {
      mockFolders();
      await database(at(documents, 'meshtrax.sqlite'), 'old');
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      expect((await AppDataDir.get()).path, documents.path);
      expect(at(documents, 'meshtrax.sqlite').existsSync(), isTrue);
      expect(support.listSync(), isEmpty);
    },
  );

  test('on Linux the folder is the support folder, the old data moved into '
      'it', () async {
    mockFolders();
    await database(at(documents, 'meshtrax.sqlite'), 'old');
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;

    expect((await AppDataDir.get()).path, support.path);
    expect(await rowIn(at(support, 'meshtrax.sqlite')), 'old');
    expect(at(documents, 'meshtrax.sqlite').existsSync(), isFalse);
  });

  test('the app\'s own files move to the support folder; the user\'s stay '
      'put', () async {
    await oldData();

    expect(await AppDataDir.moveFrom(documents, support), isTrue);

    expect(await rowIn(at(support, 'meshtrax.sqlite')), 'old');
    expect(await rowIn(at(support, graph)), 'graph');
    for (final name in oursWithModel()) {
      expect(at(support, name).existsSync(), isTrue, reason: name);
      expect(at(documents, name).existsSync(), isFalse, reason: name);
    }
    for (final name in theirs) {
      expect(at(documents, name).existsSync(), isTrue, reason: name);
      expect(at(support, name).existsSync(), isFalse, reason: name);
    }
    expect(at(support, 'meshtrax-moving.sqlite').existsSync(), isFalse);
    expect(Directory('${documents.path}/ft8/licences').existsSync(), isFalse);
    expect(Directory('${documents.path}/photos/reports').existsSync(), isFalse);
  });

  // Review, 2026-12-22: the cleanup removed every empty folder under the
  // app's folder names, the user's own too.
  test(
    "the user's empty folders stay; only those the move emptied go",
    () async {
      await oldData();
      for (final dir in ['photos/2027 Trip', 'ft8/later', 'remote-bench/x']) {
        Directory('${documents.path}/$dir').createSync(recursive: true);
      }
      at(documents, 'photos/holiday.jpg').deleteSync();
      at(documents, 'photos/notes.json').deleteSync();

      expect(await AppDataDir.moveFrom(documents, support), isTrue);

      for (final dir in ['photos/2027 Trip', 'ft8/later', 'remote-bench/x']) {
        expect(
          Directory('${documents.path}/$dir').existsSync(),
          isTrue,
          reason: dir,
        );
      }
      expect(
        Directory('${documents.path}/photos/reports').existsSync(),
        isFalse,
      );
      expect(Directory('${documents.path}/ft8/licences').existsSync(), isFalse);
    },
  );

  test('with a database in both, the support folder\'s is used and '
      'Documents is left as it is', () async {
    await oldData();
    await database(at(support, 'meshtrax.sqlite'), 'new');

    expect(await AppDataDir.moveFrom(documents, support), isTrue);

    expect(await rowIn(at(support, 'meshtrax.sqlite')), 'new');
    expect(await rowIn(at(documents, 'meshtrax.sqlite')), 'old');
    expect(at(documents, 'photos/p1.aeic').existsSync(), isTrue);
    expect(at(support, 'photos').existsSync(), isFalse);
  });

  test('a copy that does not open keeps everything in Documents', () async {
    await oldData();
    at(documents, 'meshtrax.sqlite').writeAsStringSync('not a database');

    expect(await AppDataDir.moveFrom(documents, support), isFalse);

    expect(
      at(documents, 'meshtrax.sqlite').readAsStringSync(),
      'not a database',
    );
    expect(at(documents, 'photos/p1.aeic').existsSync(), isTrue);
    expect(at(documents, 'ft8/$model').existsSync(), isTrue);
    expect(
      support.listSync(recursive: true).whereType<File>(),
      isEmpty,
      reason: 'the copies are removed',
    );
  });

  test('a support folder that cannot be written keeps everything in '
      'Documents', () async {
    await oldData();
    support.deleteSync();
    File(support.path).writeAsStringSync('a file where the folder goes');

    expect(await AppDataDir.moveFrom(documents, support), isFalse);

    expect(await rowIn(at(documents, 'meshtrax.sqlite')), 'old');
    expect(at(documents, 'photos/p1.aeic').existsSync(), isTrue);
  });

  test(
    'nothing in Documents: nothing moves, the support folder is used',
    () async {
      expect(await AppDataDir.moveFrom(documents, support), isTrue);
      expect(support.listSync(), isEmpty);
    },
  );

  test('a database copy left from an earlier try is not used', () async {
    await oldData();
    // A database whose log still holds a row, its log kept as a move that
    // stopped part way leaves it.
    final other = at(tmp, 'other.sqlite');
    final db = NativeDatabase(
      other,
      setup: (db) => db.execute('PRAGMA journal_mode=WAL'),
    );
    await db.ensureOpen(_User());
    await db.runCustom('CREATE TABLE t (v TEXT)');
    await db.runInsert('INSERT INTO t VALUES (?)', ['left over']);
    File('${other.path}-wal')
        .copySync(at(support, 'meshtrax-moving.sqlite-wal').path);
    File('${other.path}-shm')
        .copySync(at(support, 'meshtrax-moving.sqlite-shm').path);
    await db.close();

    expect(await AppDataDir.moveFrom(documents, support), isTrue);

    expect(await rowIn(at(support, 'meshtrax.sqlite')), 'old');
    expect(at(support, 'meshtrax-moving.sqlite-wal').existsSync(), isFalse);
    expect(at(support, 'meshtrax-moving.sqlite-shm').existsSync(), isFalse);
  });

  test('originals that could not be deleted are deleted on a later run; the '
      'new folder stays in use', () async {
    await oldData();
    Process.runSync('chmod', ['a-w', documents.path]);

    expect(await AppDataDir.moveFrom(documents, support), isTrue);
    expect(at(documents, 'meshtrax.sqlite').existsSync(), isTrue);
    expect(await rowIn(at(support, 'meshtrax.sqlite')), 'old');

    // The new database is in use before the next run.
    final db = NativeDatabase(at(support, 'meshtrax.sqlite'));
    await db.ensureOpen(_User());
    await db.runUpdate('UPDATE t SET v = ?', ['new']);
    await db.close();
    Process.runSync('chmod', ['u+w', documents.path]);

    expect(await AppDataDir.moveFrom(documents, support), isTrue);

    expect(await rowIn(at(support, 'meshtrax.sqlite')), 'new');
    for (final name in oursWithModel()) {
      expect(at(documents, name).existsSync(), isFalse, reason: name);
    }
    for (final name in theirs) {
      expect(at(documents, name).existsSync(), isTrue, reason: name);
    }
  }, skip: Platform.isLinux || Platform.isMacOS ? false : 'needs chmod');

  group('with another copy of the app running', () {
    final skip = _canHoldLocks ? false : 'needs python3 for a second process';

    test(
      'its run lock keeps the data where it is; the next run moves it',
      () async {
        await oldData();
        final release = await _holdLock(at(support, 'meshtrax-run.lock'));

        expect(await AppDataDir.settle(documents, support), isFalse);
        expect(at(documents, 'meshtrax.sqlite').existsSync(), isTrue);
        expect(at(support, 'meshtrax.sqlite').existsSync(), isFalse);

        await release();
        expect(await AppDataDir.settle(documents, support), isTrue);
        expect(await rowIn(at(support, 'meshtrax.sqlite')), 'old');
        expect(at(documents, 'meshtrax.sqlite').existsSync(), isFalse);
      },
      skip: skip,
    );

    test('with the data already moved it uses the support folder', () async {
      await database(at(support, 'meshtrax.sqlite'), 'new');
      final release = await _holdLock(at(support, 'meshtrax-run.lock'));
      addTearDown(release);

      expect(await AppDataDir.settle(documents, support), isTrue);
    }, skip: skip);

    test('a start waits while another start is deciding or moving', () async {
      await oldData();
      final release = await _holdLock(at(support, 'meshtrax-start.lock'));

      var done = false;
      final settled = AppDataDir.settle(
        documents,
        support,
      ).whenComplete(() => done = true);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(done, isFalse);

      await release();
      expect(await settled, isTrue);
      expect(await rowIn(at(support, 'meshtrax.sqlite')), 'old');
    }, skip: skip);
  });
}

/// A second process, like another copy of the app, can be started to hold
/// a lock.
final _canHoldLocks = () {
  if (!Platform.isLinux && !Platform.isMacOS) return false;
  try {
    return Process.runSync('python3', ['--version']).exitCode == 0;
  } on ProcessException {
    return false;
  }
}();

/// Holds [file]'s lock from a second process until the returned function
/// is called.
Future<Future<void> Function()> _holdLock(File file) async {
  final holder = await Process.start('python3', [
    '-c',
    'import fcntl, sys\n'
        'f = open(sys.argv[1], "a")\n'
        'fcntl.lockf(f, fcntl.LOCK_EX)\n'
        'print("locked", flush=True)\n'
        'sys.stdin.read()\n',
    file.path,
  ]);
  final lines = StreamIterator(
    holder.stdout.transform(utf8.decoder).transform(const LineSplitter()),
  );
  expect(await lines.moveNext(), isTrue);
  expect(lines.current, 'locked');
  var released = false;
  return () async {
    if (released) return;
    released = true;
    await holder.stdin.close();
    await holder.exitCode;
    await lines.cancel();
  };
}

class _User implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) =>
      Future.value();
}
