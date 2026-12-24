import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/dtp_kept.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const folders = MethodChannel('plugins.flutter.io/path_provider');
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('dtp_kept');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(folders, (call) async => dir.path);
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(folders, null);
    DtpKept.forgetForTest();
    dir.deleteSync(recursive: true);
  });

  // Review, 2026-12-22: saves wrote the file in place and could overlap, so
  // an app stopped part way, or two saves at once, left a file that didn't
  // read, and every kept transfer was lost.
  test('saves one after another, each whole, and the last is what loads',
      () async {
    final kept = await DtpKept.load('kept_test.json');
    final saves = [
      for (var id = 1; id <= 5; id++)
        kept.save(
          'radio',
          received: [
            {'id': id, 'payload': 'x' * 20000},
          ],
          sent: const [],
          nextId: id,
        ),
    ];
    await Future.wait(saves);

    final again = await DtpKept.load('kept_test.json');
    expect(again.nextId('radio'), 5);
    expect(again.received('radio').single['id'], 5);
    expect(File('${dir.path}/kept_test.json.tmp').existsSync(), isFalse);
  });

  test("a save cut off part way leaves the last whole one", () async {
    final kept = await DtpKept.load('kept_test.json');
    await kept.save('radio', received: const [], sent: const [], nextId: 7);
    // What an app stopped mid-write leaves beside it.
    File('${dir.path}/kept_test.json.tmp').writeAsStringSync('{"radios": {');

    final again = await DtpKept.load('kept_test.json');
    expect(again.nextId('radio'), 7);
  });
}
