import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Packet bodies kept by chat row, one file each in [name] under the app's
/// support folder (or [folder]): each body as its length in one byte (0 for a
/// lost packet), then its bytes. A TREX's and a voice note's are kept so
/// (`TrexShareStore`, `VoiceStore`).
class BodyFiles {
  BodyFiles(this.name, {Future<Directory> Function()? folder})
    : _folder = folder ?? (() async => getApplicationSupportDirectory());

  final String name;
  final Future<Directory> Function() _folder;

  /// The file of chat row [id].
  Future<File> file(String id) async {
    final dir = Directory('${(await _folder()).path}/$name');
    await dir.create(recursive: true);
    return File('${dir.path}/${id.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_')}');
  }

  /// Keeps the [bodies] of chat row [id], a lost one null.
  Future<void> write(String id, List<Uint8List?> bodies) async {
    final b = BytesBuilder();
    for (final body in bodies) {
      b
        ..addByte(body?.length ?? 0)
        ..add(body ?? const []);
    }
    await (await file(id)).writeAsBytes(b.toBytes(), flush: true);
  }

  /// The bodies of chat row [id], a lost one null; null when they aren't
  /// here (or went meanwhile).
  Future<List<Uint8List?>?> read(String id) async {
    final Uint8List bytes;
    try {
      bytes = await (await file(id)).readAsBytes();
    } on FileSystemException {
      return null;
    }
    final bodies = <Uint8List?>[];
    for (var o = 0; o < bytes.length;) {
      final n = bytes[o++];
      if (o + n > bytes.length) break;
      bodies.add(n == 0 ? null : Uint8List.sublistView(bytes, o, o + n));
      o += n;
    }
    return bodies;
  }

  Future<void> delete(String id) async {
    final f = await file(id);
    if (await f.exists()) await f.delete();
  }
}
