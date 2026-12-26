import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../utils/work_queue.dart';

/// Packet bodies kept by chat row, one file each in [name] under the app's
/// support folder (or [folder]): each body as its length in one byte (0 for a
/// lost packet), then its bytes. A TREX's and a voice note's are kept so
/// (`TrexShareStore`, `VoiceStore`).
class BodyFiles {
  BodyFiles(this.name, {Future<Directory> Function()? folder})
    : _folder = folder ?? (() async => getApplicationSupportDirectory());

  final String name;
  final Future<Directory> Function() _folder;

  /// Reads, writes and deletes in turn: a later one never lands before one
  /// made first, and none overlaps another. On Windows a file open for
  /// reading can't be replaced or deleted.
  final WorkQueue _changes = WorkQueue('Body files');

  /// The file of chat row [id].
  Future<File> file(String id) async {
    final dir = Directory('${(await _folder()).path}/$name');
    await dir.create(recursive: true);
    return File('${dir.path}/${id.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_')}');
  }

  /// Keeps the [bodies] of chat row [id], a lost one null. In turn with
  /// reads, so a read never meets it part way (CI, 2026-12-24: a note read
  /// as empty while its rest was written in); written beside the file and
  /// then put in its place, so an app stopped part way leaves the last
  /// whole write.
  Future<void> write(String id, List<Uint8List?> bodies) {
    final b = BytesBuilder();
    for (final body in bodies) {
      b
        ..addByte(body?.length ?? 0)
        ..add(body ?? const []);
    }
    final bytes = b.toBytes();
    return _changes.add(() async {
      final f = await file(id);
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsBytes(bytes, flush: true);
      await tmp.rename(f.path);
    });
  }

  /// The bodies of chat row [id], a lost one null; null when they aren't
  /// here (or went meanwhile).
  Future<List<Uint8List?>?> read(String id) async {
    Uint8List? raw;
    await _changes.add(() async {
      try {
        raw = await (await file(id)).readAsBytes();
      } on FileSystemException {
        raw = null;
      }
    });
    final bytes = raw;
    if (bytes == null) return null;
    final bodies = <Uint8List?>[];
    for (var o = 0; o < bytes.length;) {
      final n = bytes[o++];
      if (o + n > bytes.length) break;
      bodies.add(n == 0 ? null : Uint8List.sublistView(bytes, o, o + n));
      o += n;
    }
    return bodies;
  }

  /// Deletes chat row [id]'s file, and what a write stopped part way left
  /// beside it.
  Future<void> delete(String id) => _changes.add(() async {
    final f = await file(id);
    for (final each in [f, File('${f.path}.tmp')]) {
      if (await each.exists()) await each.delete();
    }
  });
}
