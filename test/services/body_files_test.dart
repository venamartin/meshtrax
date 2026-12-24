import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/body_files.dart';

// CI, 2026-12-24: a voice note read while its rest was written in came back
// empty. A write truncated the file first, so a read in between got nothing.
void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('body-files'));
  tearDown(() => dir.deleteSync(recursive: true));

  Uint8List body(int seed) =>
      Uint8List.fromList(List.generate(200, (i) => (i + seed) & 0xFF));

  test('a read while the rest is written in gets a whole write', () async {
    final files = BodyFiles('notes', folder: () async => dir);
    // Big enough that a read lands while it is being written.
    final first = [for (var i = 0; i < 3000; i++) i.isEven ? body(i) : null];
    final whole = [for (var i = 0; i < 3000; i++) body(i)];
    await files.write('n1', first);

    final writes = <Future<void>>[];
    for (var i = 0; i < 40; i++) {
      writes.add(files.write('n1', i.isEven ? whole : first));
      final got = await files.read('n1');
      expect(got?.length, 3000, reason: 'read $i: a whole write');
    }
    await Future.wait(writes);
    expect(await files.read('n1'), first, reason: 'the last write is kept');
  });

  test('a delete right after a write leaves nothing', () async {
    // The write's folder comes late, so the delete would look first.
    var calls = 0;
    final files = BodyFiles(
      'notes',
      folder: () async {
        if (calls++ == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        return dir;
      },
    );
    unawaited(files.write('n2', [body(1)]));
    await files.delete('n2');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(await files.read('n2'), isNull);
  });

  test('a delete also clears what a write stopped part way left', () async {
    final files = BodyFiles('notes', folder: () async => dir);
    await files.write('n3', [body(1)]);
    final left = File('${(await files.file('n3')).path}.tmp')
      ..writeAsBytesSync([1, 2, 3]);
    await files.delete('n3');
    expect(left.existsSync(), isFalse);
    expect(await files.read('n3'), isNull);
  });
}
