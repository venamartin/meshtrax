import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/storage/app_data_dir.dart';

// Desktop data lives in the app's support folder; on phones and macOS in
// the app's documents folder. What an earlier version kept in Documents
// moves once, and only after its copy is checked.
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

  /// What an earlier version wrote into Documents, and a file of the
  /// user's own beside it.
  Future<void> oldData() async {
    await database(at(documents, 'meshtrax.sqlite'), 'old');
    await database(at(documents, 'path_graph_abc.sqlite'), 'graph');
    at(documents, 'photo_packets.json').writeAsStringSync('{}');
    Directory('${documents.path}/photos/reports').createSync(recursive: true);
    at(documents, 'photos/p1.aeic').writeAsBytesSync([1, 2, 3]);
    at(documents, 'photos/p1.json').writeAsStringSync('{}');
    at(documents, 'photos/reports/r1.json').writeAsStringSync('{}');
    Directory('${documents.path}/ft8/licences').createSync(recursive: true);
    at(documents, 'ft8/model.bin').writeAsBytesSync([4, 5]);
    at(documents, 'ft8/licences/NOTICE').writeAsStringSync('n');
    at(documents, 'photos/holiday.jpg').writeAsBytesSync([9]);
    at(documents, 'letter.odt').writeAsBytesSync([8]);
  }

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
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => call.method == 'getApplicationSupportDirectory'
                ? support.path
                : documents.path,
          );
      await database(at(documents, 'meshtrax.sqlite'), 'old');
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      expect((await AppDataDir.get()).path, documents.path);
      expect(at(documents, 'meshtrax.sqlite').existsSync(), isTrue);
      expect(support.listSync(), isEmpty);
    },
  );

  test('on Linux the folder is the support folder, the old data moved into '
      'it', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => call.method == 'getApplicationSupportDirectory'
              ? support.path
              : documents.path,
        );
    await database(at(documents, 'meshtrax.sqlite'), 'old');
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;

    expect((await AppDataDir.get()).path, support.path);
    expect(await rowIn(at(support, 'meshtrax.sqlite')), 'old');
    expect(at(documents, 'meshtrax.sqlite').existsSync(), isFalse);
  });

  test('old data in Documents moves to the support folder', () async {
    await oldData();

    expect(await AppDataDir.moveFrom(documents, support), isTrue);

    expect(await rowIn(at(support, 'meshtrax.sqlite')), 'old');
    expect(await rowIn(at(support, 'path_graph_abc.sqlite')), 'graph');
    for (final name in [
      'photo_packets.json',
      'photos/p1.aeic',
      'photos/p1.json',
      'photos/reports/r1.json',
      'ft8/model.bin',
      'ft8/licences/NOTICE',
    ]) {
      expect(at(support, name).existsSync(), isTrue, reason: name);
      expect(at(documents, name).existsSync(), isFalse, reason: name);
    }
    expect(at(support, 'meshtrax-moving.sqlite').existsSync(), isFalse);
    expect(at(documents, 'meshtrax.sqlite').existsSync(), isFalse);
    expect(Directory('${documents.path}/ft8').existsSync(), isFalse);
    // The user's own files stay where they are.
    expect(at(documents, 'photos/holiday.jpg').existsSync(), isTrue);
    expect(at(documents, 'letter.odt').existsSync(), isTrue);
    expect(at(support, 'photos/holiday.jpg').existsSync(), isFalse);
  });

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
    expect(at(documents, 'ft8/model.bin').existsSync(), isTrue);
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
}

class _User implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) =>
      Future.value();
}
