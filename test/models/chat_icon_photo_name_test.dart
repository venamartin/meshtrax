import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/chat_icon.dart';
import 'package:meshtrax/services/chat_icon_photos.dart';

void main() {
  // Review, 2026-12-22: a chat icon's photo is a file name in its folder.
  test('a photo name that is a path is not a chat icon', () {
    for (final name in ['../../meshtrax.sqlite', 'a/b.png', r'a\b.png', '..']) {
      expect(ChatIcon.fromJson({'photo': name}), isNull, reason: name);
    }
    expect(ChatIcon.fromJson({'photo': '1766440000000000.png'})?.photo,
        '1766440000000000.png');
  });

  test('only a file in the folder is ever deleted', () async {
    final root = Directory.systemTemp.createTempSync('chat_icons');
    addTearDown(() => root.deleteSync(recursive: true));
    final outside = File('${root.path}/keep.sqlite')..writeAsStringSync('x');
    ChatIconPhotos.dir = Directory('${root.path}/chat_icons')..createSync();
    addTearDown(() => ChatIconPhotos.dir = null);

    await ChatIconPhotos.delete('../keep.sqlite');
    expect(outside.existsSync(), isTrue);
  });
}
