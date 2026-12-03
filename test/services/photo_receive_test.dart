import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/photo_mesh.dart';
import 'package:meshtrax/services/photo_reassembler.dart';
import 'package:meshtrax/services/photo_store.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxpix/traxpix.dart';

ImageReassemblyFailure failure({
  int got = 2,
  int total = 4,
  bool parity = true,
  ImageReassemblyFailureReason reason = ImageReassemblyFailureReason.expired,
}) => ImageReassemblyFailure(
  key: const ImageStreamKey(senderPrefix: 0xa1b2, imgId: 0x3a, channelIndex: 1),
  total: total,
  receivedDataChunks: got,
  hadParity: parity,
  firstSeen: DateTime(2026, 11, 20, 12),
  expiredAt: DateTime(2026, 11, 20, 12, 1),
  reason: reason,
);

final en = lookupAppLocalizations(const Locale('en'));
final de = lookupAppLocalizations(const Locale('de'));

ChannelMessage message(String text, String? packetHash) => ChannelMessage(
  senderName: 'Alex',
  text: text,
  timestamp: DateTime(2026, 11, 20, 12),
  isOutgoing: false,
  status: ChannelMessageStatus.sent,
  channelIndex: 1,
  packetHash: packetHash,
);

Contact node(String name, List<int> keyStart) => Contact(
  publicKey: Uint8List.fromList([...keyStart, ...List.filled(30, 0)]),
  name: name,
  type: 1,
  pathLength: 0,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 1),
);

void main() {
  group("a photo sender's name", () {
    // A photo carries only the first 2 bytes of its sender's key.
    test('comes from a node heard advertising but never saved', () {
      expect(
        PhotoMesh.nodeNameFor(
          0xeced,
          saved: [node('Scar 🦁', [0x12, 0x34])],
          heard: [node('GWQ∆🍓', [0xec, 0xed])],
        ),
        'GWQ∆🍓',
      );
    });

    test('prefers a saved contact when both share the prefix', () {
      expect(
        PhotoMesh.nodeNameFor(
          0xeced,
          saved: [node('Saved', [0xec, 0xed, 1])],
          heard: [node('Heard', [0xec, 0xed, 2])],
        ),
        'Saved',
      );
    });

    test('is unknown when no node has the prefix', () {
      expect(
        PhotoMesh.nodeNameFor(
          0xeced,
          saved: [node('Scar 🦁', [0x12, 0x34])],
          heard: const [],
        ),
        isNull,
      );
    });
  });

  group('an incomplete photo in the chat', () {
    test('counts the repair packet only once it came', () {
      expect(
        PhotoMesh.incompleteText(en, failure()),
        '📷 Photo #3a incomplete: 3 of 5 packets',
      );
      expect(
        PhotoMesh.incompleteText(en, failure(got: 1, parity: false)),
        '📷 Photo #3a incomplete: 1 of 4 packets',
      );
    });

    test('says when every packet came in a format for a newer app', () {
      expect(
        PhotoMesh.incompleteText(
          en,
          failure(
            got: 4,
            reason: ImageReassemblyFailureReason.unsupportedFormat,
          ),
        ),
        '📷 Photo #3a needs a newer MeshTrax',
      );
    });

    test('is plain text, not a photo card', () {
      final text = PhotoMesh.incompleteText(en, failure());
      expect(
        PhotoMesh.isPhotoMessage(message(text, 'photo-incomplete:a1b2:58:1')),
        isFalse,
      );
    });
  });

  group('a photo in the chat', () {
    test('is known by its packet hash, in any language', () {
      expect(
        PhotoMesh.isPhotoMessage(message('📷 Foto #3a', 'photo:a1b2:58:1')),
        isTrue,
      );
      expect(
        PhotoMesh.isPhotoMessage(message('📷 Photo #3a', 'photo:own:58:1')),
        isTrue,
      );
      expect(PhotoMesh.isPhotoMessage(message('📷 Photo #3a', null)), isFalse);
      expect(
        PhotoMesh.isPhotoMessage(message('📷 Photo #3a', 'ab12cd')),
        isFalse,
      );
    });

    test('a photo keeps its tag exactly as the sender typed it', () {
      final record = PhotoRecord(
        messageId: 'm1',
        bytes: 400,
        packets: 4,
        outgoing: false,
        tag: 'Road washed out',
      );
      expect(PhotoRecord.fromJson(record.toJson()).tag, 'Road washed out');
      expect(
        PhotoRecord.fromJson(
          PhotoRecord(
            messageId: 'm2',
            bytes: 400,
            packets: 4,
            outgoing: true,
          ).toJson(),
        ).tag,
        isNull,
      );
    });
  });

  group('a photo record', () {
    test('keeps the position exactly as it crossed the radio', () {
      final position = PhotoPosition.at(57.64911, 10.40744, bytes: 4);
      final back = PhotoRecord.fromJson(
        PhotoRecord(
          messageId: 'm1',
          bytes: 400,
          packets: 4,
          outgoing: false,
          tag: 'Camp',
          position: position,
        ).toJson(),
      );
      expect(back.position!.encode(), position.encode());
      expect(back.position!.bytes, 4);
      expect(back.tag, 'Camp');
    });

    test('has no position when none was sent, or in an older record', () {
      final none = PhotoRecord(
        messageId: 'm2',
        bytes: 400,
        packets: 4,
        outgoing: true,
      ).toJson();
      expect(PhotoRecord.fromJson(none).position, isNull);
      expect(PhotoRecord.fromJson(none..remove('position')).position, isNull);
    });
  });

  group('rebuild received photos automatically', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      PrefsManager.reset();
      await PrefsManager.initialize();
    });

    test('is off until turned on, then remembered', () async {
      expect(PhotoStore.instance.rebuildAutomatically, isFalse);
      PhotoStore.instance.rebuildAutomatically = true;
      expect(PhotoStore.instance.rebuildAutomatically, isTrue);
      expect(
        PrefsManager.instance.getBool('photo_rebuild_automatically'),
        isTrue,
      );
      PhotoStore.instance.rebuildAutomatically = false;
    });

    // Martin, 2026-12-03: the waits can be lifted for an emergency, for an
    // hour, and then they are back by themselves.
    test('the waits hold until lifted, then for an hour only', () async {
      final store = PhotoStore.instance;
      expect(store.waitsLifted, isFalse);
      expect(store.waitsLiftedMinutes, isNull);
      store.waitsLifted = true;
      expect(store.waitsLifted, isTrue);
      expect(store.waitsLiftedMinutes, 60);
      final until = store.waitsLiftedUntil()!;
      expect(
        store.waitsLiftedUntil(now: until.subtract(const Duration(minutes: 1))),
        until,
      );
      expect(store.waitsLiftedUntil(now: until), isNull);
      store.waitsLifted = false;
      expect(store.waitsLifted, isFalse);
    });

    test('the old testing switch left on lifts nothing', () async {
      await PrefsManager.instance.setBool('photo_ignore_time_limits', true);
      expect(PhotoStore.instance.waitsLifted, isFalse);
    });
  });

  test(
    'the picture cache drops its oldest pictures first, down to the cap',
    () {
      final dir = Directory.systemTemp.createTempSync('photocache');
      addTearDown(() => dir.deleteSync(recursive: true));
      final start = DateTime(2026, 11, 20, 12);
      for (var i = 0; i < 5; i++) {
        File('${dir.path}/$i.png')
          ..writeAsBytesSync(List.filled(100, 0))
          ..setLastModifiedSync(start.add(Duration(minutes: i)));
      }
      trimPictureCache(dir, cap: 300);
      final left = dir.listSync().map((e) => e.uri.pathSegments.last).toSet();
      expect(left, {'2.png', '3.png', '4.png'});
      trimPictureCache(dir, cap: 300);
      expect(dir.listSync(), hasLength(3));
    },
  );
}
