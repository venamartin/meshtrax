import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/chat_icon.dart';

/// Photos chosen as chat icons: small square PNGs in the app's own folder,
/// named in `ChatIcon.photo`. Never sent anywhere.
class ChatIconPhotos {
  static Directory? _dir;

  static Future<void> initialize() async {
    _dir = Directory(
      '${(await getApplicationSupportDirectory()).path}/chat_icons',
    );
  }

  @visibleForTesting
  static set dir(Directory? dir) => _dir = dir;

  /// The photo [name] names in the folder; null for a name that isn't a
  /// bare file name ([ChatIcon.isPhotoName]), or before [initialize].
  static File? file(String name) => _dir == null || !ChatIcon.isPhotoName(name)
      ? null
      : File('${_dir!.path}/$name');

  static Future<String> save(Uint8List png) async {
    final dir = _dir!;
    await dir.create(recursive: true);
    final name = '${DateTime.now().microsecondsSinceEpoch}.png';
    await File('${dir.path}/$name').writeAsBytes(png);
    return name;
  }

  static Future<void> delete(String name) async {
    try {
      await file(name)?.delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}
