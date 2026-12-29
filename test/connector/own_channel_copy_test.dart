import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:pointycastle/export.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Martin sent to Public and his own message came back unread (2026-11-07). A
// repeater's copy of a send reaches the app as anyone else's message would,
// and only a guess by text and name tied it to the sent row: a copy whose
// text differed from the row's was stored as a second message, counted
// unread.
class _Connector extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}
}

final _psk = Uint8List.fromList(List.generate(16, (i) => 0x30 + i));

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
  w.add(utf8.encode('Gus'));
  return w.toBytes();
}

// RESP_CODE_CHANNEL_INFO has the same layout as CMD_SET_CHANNEL.
Uint8List _channelInfo() => Uint8List.fromList([
      respCodeChannelInfo,
      ...buildSetChannelFrame(1, '#test', _psk).sublist(1),
    ]);

/// The radio's log of a flood copy a repeater passed on: a group text sealed
/// with the channel key as the firmware seals it. [route]: its path length
/// byte and path, one hop through repeater AB unless given.
Uint8List _heardCopy(
  int secs,
  String sender,
  String text, {
  List<int> route = const [1, 0xAB],
}) {
  final plain = BytesBuilder()
    ..add((ByteData(4)..setUint32(0, secs, Endian.little)).buffer.asUint8List())
    ..addByte(0)
    ..add(utf8.encode('$sender: $text'))
    ..addByte(0);
  final bytes = plain.toBytes();
  final padded = Uint8List((bytes.length + 15) ~/ 16 * 16)
    ..setRange(0, bytes.length, bytes);
  final cipher = ECBBlockCipher(AESEngine())..init(true, KeyParameter(_psk));
  final sealed = Uint8List(padded.length);
  for (var i = 0; i < padded.length; i += 16) {
    cipher.processBlock(padded, i, sealed, i);
  }
  final key32 = Uint8List(32)..setRange(0, 16, _psk);
  final mac = crypto.Hmac(crypto.sha256, key32).convert(sealed).bytes;
  return Uint8List.fromList([
    pushCodeLogRxData, 0x14, 0xA0, // SNR, RSSI
    (0x05 << 2) | 0x01, // group text, flood
    ...route,
    crypto.sha256.convert(_psk).bytes[0],
    mac[0], mac[1],
    ...sealed,
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late Channel channel;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector();
    c.handleFrameForTest(_selfInfo());
    await pumpEventQueue(times: 200);
    c.handleFrameForTest(_channelInfo());
    await pumpEventQueue(times: 200);
    c.markChannelsVerifiedForTest();
    channel = c.channels.single;
  });

  /// Sends [wire] and has the radio hear a repeater pass it on.
  Future<List<ChannelMessage>> sendAndHearCopy(
    String wire, {
    ChannelMessage? replyTo,
  }) async {
    await c.sendChannelMessage(channel, wire, replyTarget: replyTo);
    await pumpEventQueue(times: 200);
    final sent = (await c.loadChannelMessagesFor(channel)).single;
    c.handleFrameForTest(_heardCopy(sent.sentWireSecs.last, 'Gus', wire));
    await pumpEventQueue(times: 200);
    return c.loadChannelMessagesFor(channel);
  }

  Future<int> unread() => c.watchChannelUnreadCounts().first.then(
        (counts) => counts[channel.idKey] ?? 0,
      );

  test('a copy of my message merges into it and is never unread', () async {
    final rows = await sendAndHearCopy('Good morning.');

    expect(rows, hasLength(1));
    expect(rows.single.isOutgoing, isTrue);
    expect(rows.single.repeatCount, 1);
    expect(rows.single.status, ChannelMessageStatus.delivered);
    expect(await unread(), 0);
    expect(await c.oldestUnreadChannelMessage(channel, 1), isNull,
        reason: 'no NEW MESSAGES line on my own message');
  });

  test('a reply sent as a bare mention: its copy is still mine', () async {
    // Too long for the quote snippet, a reply goes out as "@[Name]\n<body>"
    // and the row keeps the body alone, so the texts never matched.
    final target = ChannelMessage(
      senderName: 'Ann',
      text: 'Are you coming?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
      isOutgoing: false,
      channelIndex: 1,
    );
    final rows = await sendAndHearCopy(
      '@[Ann]\nOn my way',
      replyTo: target,
    );

    expect(rows, hasLength(1), reason: 'no second copy of my reply');
    expect(rows.single.text, 'On my way');
    expect(rows.single.repeatCount, 1);
    expect(await unread(), 0);
  });

  // What Martin saw on the Chats row: a post written just before his send
  // reached the radio after it, so in the order the chat shows it stands
  // above his message, and the row previewed his own message beside its
  // badge.
  test('an earlier-stamped post after my send is the unread one', () async {
    await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);
    final sent = (await c.loadChannelMessagesFor(channel)).single;
    c.handleFrameForTest(
      _heardCopy(sent.sentWireSecs.last - 3, 'Ann', 'Morning all'),
    );
    await pumpEventQueue(times: 200);

    final shown = await c.loadChannelMessagesFor(channel);
    expect(shown.map((m) => m.text), ['Morning all', 'Good morning.'],
        reason: 'written first, so it stands above mine');
    expect(await unread(), 1);
    expect(c.latestChannelMessage(channel)?.text, 'Good morning.');
    expect(c.newestUnreadChannelMessage(channel)?.text, 'Morning all');
  });

  test('a namesake on another radio is not me', () async {
    await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);
    final sent = (await c.loadChannelMessagesFor(channel)).single;
    c.handleFrameForTest(_heardCopy(sent.sentWireSecs.last + 90, 'Gus', 'Hi'));
    await pumpEventQueue(times: 200);

    final rows = await c.loadChannelMessagesFor(channel);
    expect(rows, hasLength(2));
    expect(await unread(), 1);
  });

  // Martin sent a message nobody repeated, then sent the same text again
  // (2026-11-25). The second send counted as a repeat of the first: the
  // first showed ✓✓ with no path, and the second had no message of its own.
  test('the same text sent twice is two messages, neither heard', () async {
    await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);
    await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);

    final rows = await c.loadChannelMessagesFor(channel);
    expect(rows, hasLength(2));
    for (final row in rows) {
      expect(row.isOutgoing, isTrue);
      expect(row.repeatCount, 0);
      expect(row.status, isNot(ChannelMessageStatus.delivered));
    }
  });

  test('a copy of my second send lands on the second message', () async {
    await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);
    final secondId = await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);
    final second = (await c.loadChannelMessagesFor(channel))
        .singleWhere((m) => m.messageId == secondId);
    c.handleFrameForTest(
      _heardCopy(second.sentWireSecs.last, 'Gus', 'Good morning.'),
    );
    await pumpEventQueue(times: 200);

    final rows = await c.loadChannelMessagesFor(channel);
    final heard = rows.singleWhere((m) => m.messageId == secondId);
    expect(heard.repeatCount, 1);
    expect(heard.status, ChannelMessageStatus.delivered);
    expect(heard.pathBytes.toList(), [0xAB]);
    expect(rows.singleWhere((m) => m.messageId != secondId).repeatCount, 0);
  });

  // An SOS repeats from the message its first send filed. A second SOS
  // with the same text within 5 minutes had no message, so it never
  // repeated.
  test('a second send of the same text can be repeated', () async {
    await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);
    final secondId = await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);

    expect(
      await c.repeatChannelMessage(channel, secondId!, 'Good morning.'),
      isTrue,
    );
  });

  test('someone else\'s same text is theirs, not a copy of mine', () async {
    await c.sendChannelMessage(channel, 'Good morning.');
    await pumpEventQueue(times: 200);
    final sent = (await c.loadChannelMessagesFor(channel)).single;
    c.handleFrameForTest(
      _heardCopy(sent.sentWireSecs.last + 60, 'Ann', 'Good morning.'),
    );
    await pumpEventQueue(times: 200);

    final rows = await c.loadChannelMessagesFor(channel);
    expect(rows, hasLength(2));
    final mine = rows.singleWhere((m) => m.isOutgoing);
    expect(mine.repeatCount, 0);
    expect(mine.status, isNot(ChannelMessageStatus.delivered));
    expect(await unread(), 1);
  });

  // Martin's reply showed "via 04,01,68,7B,… (19)" and a second path "04,01",
  // though 0401 is one repeater (2026-12-26). It left in 2-byte codes; a
  // repeater on the way rewrote the path's length as a count of bytes, so
  // the copy heard back said 19 one-byte hops, and the row drew every path
  // it kept in the codes of the one with the most bytes.
  group('a copy whose path a repeater rewrote in narrower codes', () {
    // One hop through 0401, in 2-byte codes.
    const proper = [0x41, 0x04, 0x01];
    // Eight 2-byte codes, then three repeaters that added one byte each,
    // under a length byte that says 19 one-byte hops.
    const rewritten = [
      0x13, 0x04, 0x01, 0x68, 0x7B, 0x66, 0x2F, 0x0B, 0xF3, 0xCC, 0x81, //
      0xE9, 0xF8, 0x1B, 0xE4, 0xE3, 0x20, 0x67, 0xD6, 0x62,
    ];

    Future<ChannelMessage> row() async =>
        (await c.loadChannelMessagesFor(channel)).single;

    /// Sends [text] in 2-byte codes; the stamp its copies carry.
    Future<int> sendWide(String text) async {
      await c.setPathHashMode(1);
      await c.sendChannelMessage(channel, text);
      await pumpEventQueue(times: 200);
      return (await row()).sentWireSecs.last;
    }

    Future<void> hear(int secs, String sender, List<int> route) async {
      c.handleFrameForTest(_heardCopy(secs, sender, 'Lol.', route: route));
      await pumpEventQueue(times: 200);
    }

    test('of my message counts as a repeat, its path is not kept', () async {
      final secs = await sendWide('Lol.');
      await hear(secs, 'Gus', proper);
      await hear(secs, 'Gus', rewritten);

      final mine = await row();
      expect(mine.repeatCount, 2);
      expect(mine.status, ChannelMessageStatus.delivered);
      expect(mine.viaPath, '0401');
      expect(mine.displayPathVariants, ['0401']);
      expect(mine.pathLength, 1);
    });

    test('heard first, leaves my message with no path until a proper copy '
        'comes', () async {
      final secs = await sendWide('Lol.');
      await hear(secs, 'Gus', rewritten);

      var mine = await row();
      expect(mine.repeatCount, 1);
      expect(mine.status, ChannelMessageStatus.delivered);
      expect(mine.viaPath, isEmpty);
      expect(mine.pathLength, isNull);

      await hear(secs, 'Gus', proper);
      mine = await row();
      expect(mine.repeatCount, 2);
      expect(mine.viaPath, '0401');
      expect(mine.displayPathVariants, ['0401']);
    });

    test('of a photo of mine is not kept either', () async {
      await c.setPathHashMode(1);
      final id = (await c.ingestPhotoMessage(
        channelIndex: channel.index,
        senderName: 'Gus',
        text: '📷 Photo #1',
        isOutgoing: true,
        packetHash: 'photo1',
        notify: false,
      ))!;
      await c.recordOwnRepeats(
        id,
        copies: 1,
        paths: [Uint8List.fromList(rewritten.sublist(1))],
        pathHashSize: 1,
        delivered: true,
      );

      var mine = await row();
      expect(mine.repeatCount, 1);
      expect(mine.status, ChannelMessageStatus.delivered);
      expect(mine.viaPath, isEmpty);

      await c.recordOwnRepeats(
        id,
        copies: 2,
        paths: [Uint8List.fromList(proper.sublist(1))],
        pathHashSize: 2,
        delivered: true,
      );
      mine = await row();
      expect(mine.repeatCount, 2);
      expect(mine.viaPath, '0401');
      expect(mine.pathLength, 1);
    });

    test('of someone else\'s message gives way to a proper copy', () async {
      final secs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await hear(secs, 'Ann', rewritten);
      // Nothing to compare it with yet: it shows as it came.
      expect((await row()).pathLength, 19);

      await hear(secs, 'Ann', const [0x42, 0x04, 0x01, 0x68, 0x7B]);
      final hers = await row();
      expect(hers.repeatCount, 1);
      expect(hers.viaPath, '0401,687B');
      expect(hers.displayPathVariants, ['0401,687B']);
      expect(hers.pathLength, 2);
    });

    test('of someone else\'s message is not kept after a proper copy',
        () async {
      final secs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await hear(secs, 'Ann', const [0x42, 0x04, 0x01, 0x68, 0x7B]);
      await hear(secs, 'Ann', rewritten);

      final hers = await row();
      expect(hers.repeatCount, 1);
      expect(hers.viaPath, '0401,687B');
      expect(hers.displayPathVariants, ['0401,687B']);
      expect(hers.pathLength, 2);
    });

    /// The radio's own frame of a message: its path length byte, no path.
    Future<void> frame(int secs, int pathLen) async {
      c.handleFrameForTest(Uint8List.fromList([
        respCodeChannelMsgRecv, 1, pathLen, 0,
        ...(ByteData(4)..setUint32(0, secs, Endian.little))
            .buffer
            .asUint8List(),
        ...utf8.encode('Ann: Lol.'), 0,
      ]));
      await pumpEventQueue(times: 200);
    }

    test('leaves a message heard direct as it was, its frame too', () async {
      final secs = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 20;
      await hear(secs, 'Ann', const [0x40]);
      await frame(secs, 0x40);
      // Her retry, heard only through the repeater that rewrites.
      await hear(secs + 7, 'Ann', rewritten);
      await frame(secs + 7, 0x13);

      final hers = await row();
      expect(hers.heardDirect, isTrue);
      expect(hers.viaPath, isEmpty);
      expect(hers.pathLength, 0);
    });

    test('is not kept on a message read from the radio\'s queue', () async {
      final secs = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 20;
      await frame(secs, 0x42);
      await hear(secs, 'Ann', rewritten);
      await frame(secs + 7, 0x13);

      var hers = await row();
      expect(hers.viaPath, isEmpty);
      expect(hers.pathLength, 2);

      await hear(secs, 'Ann', const [0x42, 0x04, 0x01, 0x68, 0x7B]);
      hers = await row();
      expect(hers.viaPath, '0401,687B');
      expect(hers.pathLength, 2);
    });

    test('gives way to a copy heard direct in wider codes', () async {
      final secs = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 20;
      await hear(secs, 'Ann', rewritten);
      await frame(secs, 0x13);
      await hear(secs + 7, 'Ann', const [0x40]);

      final hers = await row();
      expect(hers.heardDirect, isTrue);
      expect(hers.viaPath, isEmpty);
      expect(hers.pathLength, 0);
    });

    test('a copy whose length byte names no code width changes nothing',
        () async {
      final secs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await hear(secs, 'Ann', const [0x42, 0x04, 0x01, 0x68, 0x7B]);
      await hear(secs, 'Ann', const [0xC0]);
      await hear(secs, 'Ann', const [0x41, 0x04, 0x01]);

      final hers = await row();
      expect(hers.repeatCount, 1);
      expect(hers.viaPath, '0401,687B');
      expect(hers.displayPathVariants, ['0401,687B', '0401']);
    });

    test('is not kept on a message the queue says came direct', () async {
      final secs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      await frame(secs, 0x40);
      await hear(secs, 'Ann', rewritten);

      final hers = await row();
      expect(hers.viaPath, isEmpty);
      expect(hers.pathLength, 0);
    });
  });
}
