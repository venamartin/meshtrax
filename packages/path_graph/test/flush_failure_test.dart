import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_graph/path_graph.dart';
import 'package:test/test.dart';

/// A disk that refuses writes while [failing].
class _Disk extends QueryInterceptor {
  bool failing = false;

  /// The next this many batches fail, whatever [failing] says.
  int failNext = 0;

  @override
  Future<void> runBatched(
      QueryExecutor executor, BatchedStatements statements) async {
    if (failing || failNext > 0) {
      if (failNext > 0) failNext--;
      throw const FileSystemException('disk full');
    }
    return executor.runBatched(statements);
  }
}

// Review, 2026-12-22: a save that failed lost what it held, until the same
// rows changed again.
void main() {
  test('what a failed save held goes with the next one', () async {
    final dir = await Directory.systemTemp.createTemp('pg_flush');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/g.db');
    final disk = _Disk();
    final graph = PathGraph(NativeDatabase(file).interceptWith(disk),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity('ab' 'ab' 'ab', 2);
    graph.ingestNode('A277', name: 'Alpha');
    for (var i = 0; i < 3; i++) {
      graph.observePath(Uint8List.fromList([0xA2, 0x77, 0x13, 0x12]), 2,
          const ObservationOrigin.anonymous(),
          lastHopHeard: false);
    }

    disk.failing = true;
    await expectLater(graph.flush(), throwsA(isA<FileSystemException>()));
    disk.failing = false;
    await graph.dispose();

    final again = PathGraph(NativeDatabase(file),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await again.init();
    expect(again.snapshot().edges.keys, contains(('A277', '1312')));
    expect(again.nodeName('A277'), 'Alpha');
    await again.dispose();
  });

  test('so does what a contact\'s store held, with the graph saved', () async {
    final dir = await Directory.systemTemp.createTemp('pg_flush');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/g.db');
    final disk = _Disk();
    const bob = 'b0' 'b0' 'b0';
    final graph = PathGraph(NativeDatabase(file).interceptWith(disk),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity('ab' 'ab' 'ab', 2);
    graph.ingestNode('A277', name: 'Alpha');
    await graph.flush();

    graph.observeContactHears(bob, 'A277', snr: 5);
    disk.failing = true;
    await expectLater(graph.flush(), throwsA(isA<FileSystemException>()));
    disk.failing = false;
    await graph.dispose();

    final again = PathGraph(NativeDatabase(file),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await again.init();
    again.setRadioIdentity('ab' 'ab' 'ab', 2);
    expect(again.ingressCandidates(bob).single.uplinkSnr, 5);
    await again.dispose();
  });

  test('a save asked for while one runs waits for it, and writes what it '
      'failed to', () async {
    final dir = await Directory.systemTemp.createTemp('pg_flush');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/g.db');
    final disk = _Disk();
    final graph = PathGraph(NativeDatabase(file).interceptWith(disk),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await graph.init();
    graph.setRadioIdentity('ab' 'ab' 'ab', 2);
    graph.ingestNode('A277', name: 'Alpha');
    disk.failNext = 1;
    final first = graph.flush();
    final second = graph.flush();
    await expectLater(first, throwsA(isA<FileSystemException>()));
    await second;
    // So dispose's own save cannot write it.
    disk.failing = true;
    await graph.dispose();

    final again = PathGraph(NativeDatabase(file),
        config: const PathGraphConfig(newCodeConfirmMinutes: 0));
    await again.init();
    expect(again.nodeName('A277'), 'Alpha');
    await again.dispose();
  });
}
