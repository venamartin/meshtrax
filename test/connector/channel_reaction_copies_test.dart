import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/reaction_helper.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/channel_message_store.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/utils/app_logger.dart';
import 'package:pointycastle/export.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Connector extends MeshCoreConnector {
  final frames = <Uint8List>[];
  bool connected = true;

  @override
  bool get isConnected => connected;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async => frames.add(data);
}

final _psk = Uint8List.fromList(List.generate(16, (i) => 0x30 + i));

/// A hashtag channel, keyed by its name.
Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(Uint8List.fromList(List.filled(32, 0x77)));
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(
    (ByteData(8)
          ..setUint32(0, 910525, Endian.little)
          ..setUint32(4, 62500, Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([7, 5]);
  w.add(utf8.encode('GWQ'));
  return w.toBytes();
}

Uint8List _channelInfo({int index = 1, String name = '#trip', Uint8List? psk}) =>
    Uint8List.fromList([
      respCodeChannelInfo,
      ...buildSetChannelFrame(index, name, psk ?? _psk).sublist(1),
    ]);

/// The radio's log of a flood copy one repeater passed on, sealed with the
/// channel key as the firmware seals it.
Uint8List _heardCopy(
  int secs,
  String sender,
  String text, {
  Uint8List? psk,
  int repeater = 0xAB,
}) {
  final key = psk ?? _psk;
  final plain = BytesBuilder()
    ..add((ByteData(4)..setUint32(0, secs, Endian.little)).buffer.asUint8List())
    ..addByte(0)
    ..add(utf8.encode('$sender: $text'))
    ..addByte(0);
  final bytes = plain.toBytes();
  final padded = Uint8List((bytes.length + 15) ~/ 16 * 16)
    ..setRange(0, bytes.length, bytes);
  final cipher = ECBBlockCipher(AESEngine())..init(true, KeyParameter(key));
  final sealed = Uint8List(padded.length);
  for (var i = 0; i < padded.length; i += 16) {
    cipher.processBlock(padded, i, sealed, i);
  }
  final key32 = Uint8List(32)..setRange(0, 16, key);
  final mac = crypto.Hmac(crypto.sha256, key32).convert(sealed).bytes;
  return Uint8List.fromList([
    pushCodeLogRxData, 0x14, 0xA0,
    (0x05 << 2) | 0x01, // group text, flood
    1, repeater, // one hop
    crypto.sha256.convert(key).bytes[0],
    mac[0], mac[1],
    ...sealed,
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late Channel channel;
  late int now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    final settings = AppSettingsService();
    await settings.loadSettings();
    c = _Connector()
      ..initialize(
        retryService: MessageRetryService(),
        appSettingsService: settings,
      );
    c.handleFrameForTest(_selfInfo());
    await pumpEventQueue(times: 200);
    c.handleFrameForTest(_channelInfo());
    await pumpEventQueue(times: 200);
    c.markChannelsVerifiedForTest();
    channel = c.channels.single;
    now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  });

  tearDown(() => c.dispose());

  // Review, 2026-12-22: each copy of a MeshCore One reaction to a post this
  // phone never heard searched the channel again before it was merged.
  test('later copies of a reaction that matched nothing are not searched '
      'again', () async {
    final searches = <String>[];
    AppLogger.tap = (level, tag, message) {
      if (message.startsWith('Parked reaction')) searches.add(message);
    };
    addTearDown(() => AppLogger.tap = null);
    const reaction = '@[Ann]👍\n7Z9K2M4Q';
    for (final repeater in [0xAB, 0xAC, 0xAD]) {
      c.handleFrameForTest(
        _heardCopy(now - 10, 'Bob', reaction, repeater: repeater),
      );
      await pumpEventQueue(times: 400);
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));

    expect(searches, hasLength(1));
    expect(await c.loadChannelMessagesFor(channel), hasLength(1));
  });

  // Review, 2026-12-22: every reaction handled was remembered for the whole
  // session. A repeat of an older one is searched again, and counts once.
  test('the reactions remembered as handled are the last 64', () async {
    for (var i = 0; i < 70; i++) {
      final hash = i.toRadixString(16).padLeft(4, '0');
      c.handleFrameForTest(_heardCopy(now - 10, 'Bob', 'r:$hash:00'));
      await pumpEventQueue(times: 100);
    }
    expect(c.reactionsRememberedForTest, 64);
  });

  // Review, 2026-12-22: a reaction hashed against the sender's retry of a
  // post was parked; the retry then merged into the post, and later copies
  // of the reaction were no longer searched.
  test("a reaction to a post's retry lands when the retry is heard", () async {
    c.handleFrameForTest(_heardCopy(now - 60, 'Ann', 'Pine cones are free'));
    await pumpEventQueue(times: 400);
    final retrySecs = now - 30;
    final hash =
        ReactionHelper.computeMeshCoreOneHash('Pine cones are free', retrySecs);
    c.handleFrameForTest(_heardCopy(now - 20, 'Bob', '@[Ann]👍\n$hash'));
    await pumpEventQueue(times: 400);

    c.handleFrameForTest(
      _heardCopy(retrySecs, 'Ann', 'Pine cones are free', repeater: 0xAC),
    );
    await pumpEventQueue(times: 400);
    c.handleFrameForTest(
      _heardCopy(now - 20, 'Bob', '@[Ann]👍\n$hash', repeater: 0xAD),
    );
    await pumpEventQueue(times: 400);
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final rows = await c.loadChannelMessagesFor(channel);
    expect(rows.map((m) => m.text), ['Pine cones are free']);
    expect(rows.single.reactions, {'👍': 1});
  });

  // A voice note's reaction hash is of its sender and id, and the id comes
  // round again after 256 transfers.
  group('a reaction parked for a voice note', () {
    const prefix = 0x1234;
    const id = 77;
    final hash = ReactionHelper.computeTransferHash('voice', prefix, id);

    Future<void> noteComes() async {
      await c.ingestPhotoMessage(
        channelIndex: channel.index,
        senderName: 'Ann',
        text: '🎙 0:02 4d',
        isOutgoing: false,
        packetHash: 'voice:$prefix:$id:${DateTime.now().millisecondsSinceEpoch}',
        notify: false,
      );
      await pumpEventQueue(times: 400);
    }

    test('lands on the note when it is filed', () async {
      c.handleFrameForTest(_heardCopy(now - 10, 'Bob', '@[Ann]🍻\n$hash'));
      await pumpEventQueue(times: 400);
      await noteComes();

      final rows = await c.loadChannelMessagesFor(channel);
      expect(rows.map((m) => m.text), ['🎙 0:02 4d']);
      expect(rows.single.reactions, {'🍻': 1});
    });

    ChannelMessageStore store() =>
        ChannelMessageStore()..setPublicKeyHex = '77' * 32;

    /// Ann's note with this sender and id, as filed here at [at].
    Future<ChannelMessage> noteFiled(DateTime at) async {
      final note = ChannelMessage(
        senderName: 'Ann',
        text: '🎙 0:02 4d',
        timestamp: at,
        isOutgoing: false,
        channelIndex: channel.index,
        packetHash: 'voice:$prefix:$id:${at.millisecondsSinceEpoch}',
      );
      await store().insertIfNew(channel.idKey, note);
      return note;
    }

    Future<Map<String, int>> reactionsOnTheNote() async {
      final rows = await c.loadChannelMessagesFor(channel);
      expect(rows, hasLength(2), reason: 'the reaction stays its own line');
      return rows.singleWhere((m) => m.text.startsWith('🎙')).reactions;
    }

    test('weeks ago is not taken for a new note with the same sender and id',
        () async {
      await store().insertIfNew(
        channel.idKey,
        ChannelMessage(
          senderName: 'Bob',
          text: '@[Ann]🍻\n$hash',
          timestamp: DateTime.now().subtract(const Duration(days: 20)),
          isOutgoing: false,
          channelIndex: channel.index,
        ),
      );
      await noteComes();
      expect(await reactionsOnTheNote(), isEmpty);
    });

    // Second review, 2026-12-24: the pass over history picks its rows by the
    // reaction's wire time, its sender's clock, and matched them whatever
    // the time between them here.
    test('weeks ago by a radio whose clock ran 20 days fast is not taken for '
        'a new note', () async {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await store().insertIfNew(
        channel.idKey,
        ChannelMessage(
          senderName: 'Bob',
          text: '@[Ann]🍻\n$hash',
          timestamp: DateTime.now().subtract(const Duration(days: 20)),
          isOutgoing: false,
          channelIndex: channel.index,
          messageId: '${nowMs}_bob_fast',
        ),
      );
      await noteComes();
      expect(await reactionsOnTheNote(), isEmpty);
    });

    test('by a radio whose clock runs 20 days behind is not taken for a note '
        'of 20 days ago', () async {
      const days20 = Duration(days: 20);
      await noteFiled(DateTime.now().subtract(days20));
      c.handleFrameForTest(
        _heardCopy(now - days20.inSeconds, 'Bob', '@[Ann]🍻\n$hash'),
      );
      await pumpEventQueue(times: 400);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(await reactionsOnTheNote(), isEmpty);
    });

    // Second review, 2026-12-24: my own tap names the row tapped, whatever
    // its age; the window is for reactions that name a note by its hash.
    test('my own reaction shows on a note older than the window', () async {
      final note = await noteFiled(
        DateTime.now().subtract(const Duration(days: 3)),
      );
      await c.sendChannelMessage(
        channel,
        MeshCoreConnector.channelReactionText(note, '👍'),
      );
      await pumpEventQueue(times: 400);

      final rows = await c.loadChannelMessagesFor(channel);
      expect(rows.single.reactions, {'👍': 1});
    });
  });
}
