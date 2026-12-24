import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/channel_packet.dart';
import 'package:meshtrax/helpers/region_helper.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/region_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The radio has no region per channel: the region it holds goes on every
// flood it sends, its own ACKs too. So a channel send in a region is
// set, send, clear, with nothing else written in between.
class _Connector extends MeshCoreConnector {
  bool connected = true;
  Completer<void>? gate;
  final written = <Uint8List>[];

  @override
  bool get isConnected => connected;

  @override
  Future<void> writeToTransport(Uint8List data) async {
    final hold = gate;
    if (hold != null) await hold.future;
    written.add(data);
  }

  /// The region frames and channel sends, in the order written.
  List<Uint8List> get regionAndChannel => written
      .where((f) => f[0] == cmdSetFloodScopeKey || f[0] == cmdSendChannelTxtMsg)
      .toList();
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

Uint8List _deviceInfo(int verCode) {
  final f = Uint8List(82);
  f[0] = respCodeDeviceInfo;
  f[1] = verCode;
  // 0 slots reported: keeps the counts, so no resync.
  f.setRange(60, 67, utf8.encode('v1.18.0'));
  return f;
}

Uint8List _channelInfo() => Uint8List.fromList([
      respCodeChannelInfo,
      ...buildSetChannelFrame(1, '#test', _psk).sublist(1),
    ]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late RegionService regions;
  late Channel channel;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    final settings = AppSettingsService();
    await settings.loadSettings();
    regions = RegionService();
    await regions.load();
    c = _Connector()
      ..initialize(
        retryService: MessageRetryService(),
        appSettingsService: settings,
      )
      ..regionService = regions;
    c.handleFrameForTest(_selfInfo());
    await pumpEventQueue(times: 200);
    c.handleFrameForTest(_channelInfo());
    await pumpEventQueue(times: 200);
    c.markChannelsVerifiedForTest();
    channel = c.channels.single;
    c.handleFrameForTest(_deviceInfo(14));
    await pumpEventQueue(times: 200);
    // What the app asks on connect: the radio's key (not given), then the
    // second-ACK setting. Unanswered, they time out a few seconds later, in
    // the middle of a test's own frames.
    c.handleFrameForTest([respCodeDisabled]);
    await pumpEventQueue(times: 200);
    c.handleFrameForTest([respCodeOk]);
    await pumpEventQueue(times: 200);
    c.written.clear();
  });

  tearDown(() => c.connected = false);

  Future<void> send() async {
    await c.sendChannelMessage(channel, 'Pine cones are free');
    await pumpEventQueue(times: 200);
  }

  List<int> codes() => [for (final f in c.regionAndChannel) f[0]];

  test('a channel with a region: set, send, clear', () async {
    await regions.setChannelRegion(channel.idKey, 'sf');
    await send();
    final frames = c.regionAndChannel;
    expect(frames, hasLength(3));
    expect(frames[0], [cmdSetFloodScopeKey, 0, ...RegionHelper.keyFor('sf')]);
    expect(frames[1][0], cmdSendChannelTxtMsg);
    expect(frames[2], [cmdSetFloodScopeKey, 0]);
  });

  test("the region frames' OKs don't settle the message", () async {
    await regions.setChannelRegion(channel.idKey, 'sf');
    await send();
    expect(c.pendingGenericAckIdsForTest, hasLength(3));
    final messageId = c.pendingGenericAckIdsForTest[1];
    expect(messageId, isNotNull);
    c.handleFrameForTest([respCodeOk]);
    expect(c.pendingGenericAckIdsForTest, [messageId, null]);
    c.handleFrameForTest([respCodeOk]);
    c.handleFrameForTest([respCodeOk]);
    expect(c.pendingGenericAckIdsForTest, isEmpty);
  });

  test('no region: the channel send alone, as before', () async {
    await send();
    expect(codes(), [cmdSendChannelTxtMsg]);
  });

  test('everywhere: sends with no region on firmware 12+', () async {
    await regions.setChannelRegion(channel.idKey, RegionHelper.everywhere);
    await send();
    final frames = c.regionAndChannel;
    expect(frames.first, [cmdSetFloodScopeKey, 1]);
    expect(frames.last, [cmdSetFloodScopeKey, 0]);
  });

  test('everywhere does nothing on firmware 11', () async {
    c.handleFrameForTest(_deviceInfo(11));
    await regions.setChannelRegion(channel.idKey, RegionHelper.everywhere);
    await send();
    expect(codes(), [cmdSendChannelTxtMsg]);
  });

  test('firmware older than 8 gets no region frames', () async {
    c.handleFrameForTest(_deviceInfo(7));
    await regions.setChannelRegion(channel.idKey, 'sf');
    await send();
    expect(codes(), [cmdSendChannelTxtMsg]);
  });

  test('another frame waits until the region is cleared', () async {
    await regions.setChannelRegion(channel.idKey, 'sf');
    c.gate = Completer<void>();
    final inRegion = c.sendFrame(
      buildSendChannelTextMsgFrame(channel.index, 'hi'),
      expectsGenericAck: true,
    );
    await pumpEventQueue();
    final dm = c.sendFrame(Uint8List.fromList([cmdSendTxtMsg, 1, 2, 3]));
    await pumpEventQueue();
    c.gate!.complete();
    c.gate = null;
    await Future.wait([inRegion, dm]);
    final order = [
      for (final f in c.written)
        if (f[0] == cmdSetFloodScopeKey ||
            f[0] == cmdSendChannelTxtMsg ||
            f[0] == cmdSendTxtMsg)
          f.length == 2 ? 'clear' : '${f[0]}',
    ];
    expect(order, [
      '$cmdSetFloodScopeKey',
      '$cmdSendChannelTxtMsg',
      'clear',
      '$cmdSendTxtMsg',
    ]);
  });

  test('a frame sent outside a region send is written at once', () async {
    final before = c.written.length;
    unawaited(c.sendFrame(Uint8List.fromList([cmdSendTxtMsg, 1])));
    expect(c.pendingGenericAckIdsForTest, isEmpty);
    await pumpEventQueue();
    expect(c.written.length, before + 1);
  });

  group('channel data (CMD_SEND_CHANNEL_DATA)', () {
    // [62][channel][path len, 0xFF = flood][path...][type x2][payload]
    Uint8List data({int pathLen = 0xFF, List<int> path = const []}) =>
        Uint8List.fromList([
          cmdSendChannelData, channel.index, pathLen, ...path,
          0x1C, 0xAE, 1, 2, 3, //
        ]);

    List<Uint8List> sent() => [
          for (final f in c.written)
            if (f[0] == cmdSetFloodScopeKey || f[0] == cmdSendChannelData) f,
        ];

    test('a flood in a region: set, send, clear, like a text', () async {
      await regions.setChannelRegion(channel.idKey, 'sf');
      await c.sendFrame(data(), expectsGenericAck: true);
      final frames = sent();
      expect(frames, hasLength(3));
      expect(frames[0], [cmdSetFloodScopeKey, 0, ...RegionHelper.keyFor('sf')]);
      expect(frames[1], data());
      expect(frames[2], [cmdSetFloodScopeKey, 0]);
    });

    test('sent on a path it goes direct, so no region', () async {
      await regions.setChannelRegion(channel.idKey, 'sf');
      final routed = data(pathLen: 1, path: [0xA2]);
      await c.sendFrame(routed, expectsGenericAck: true);
      expect(sent(), [routed]);
    });

    // MESHTRAX PI, 2026-11-22: a sender waiting on its reply took the
    // region frame's OK, so a refused send counted as sent.
    test("a sender waiting on its reply gets the data frame's own", () async {
      await regions.setChannelRegion(channel.idKey, 'sf');
      final reply = c.sendAndWaitForReplyForTest(data());
      await pumpEventQueue();
      expect(sent(), hasLength(3), reason: 'set, send, clear');
      c.handleFrameForTest([respCodeOk]); // the region set
      c.handleFrameForTest([respCodeErr, 3]); // the data frame: refused
      c.handleFrameForTest([respCodeOk]); // the clear
      expect((await reply)![0], respCodeErr);
      expect(c.pendingGenericAckIdsForTest, isEmpty);
    });

    test('no reply: the waiter ends at its timeout with nothing', () async {
      await regions.setChannelRegion(channel.idKey, 'sf');
      final reply = c.sendAndWaitForReplyForTest(
        data(),
        timeout: const Duration(milliseconds: 100),
      );
      expect(await reply, isNull);
      // The replies come late: each still finds its own entry, none throws.
      c.handleFrameForTest([respCodeOk]);
      c.handleFrameForTest([respCodeErr, 3]);
      c.handleFrameForTest([respCodeOk]);
      expect(c.pendingGenericAckIdsForTest, isEmpty);
    });

    test('with no region, the first reply is its own as before', () async {
      final reply = c.sendAndWaitForReplyForTest(data());
      await pumpEventQueue();
      c.handleFrameForTest([respCodeErr, 3]);
      expect((await reply)![0], respCodeErr);
    });

    test('Nearby only: the same frame with an empty path, zero hop',
        () async {
      await regions.setChannelRegion(channel.idKey, RegionHelper.nearbyOnly);
      await c.sendFrame(data(), expectsGenericAck: true);
      final frame = sent().single;
      expect(frame[2], 0, reason: 'path length 0: the radio sends it DIRECT');
      expect(frame.sublist(3), data().sublist(3));
      c.handleFrameForTest([respCodeOk]);
      expect(c.pendingGenericAckIdsForTest, isEmpty);
    });
  });

  group('Nearby only', () {
    final repeatWait = MeshCoreConnector.channelRepeatWait;
    setUp(() => MeshCoreConnector.channelRepeatWait =
        const Duration(milliseconds: 200));
    tearDown(() => MeshCoreConnector.channelRepeatWait = repeatWait);

    List<Uint8List> raw() =>
        c.written.where((f) => f[0] == cmdSendRawPacket).toList();

    test('goes out zero-hop as a packet the app built, no region frames',
        () async {
      await regions.setChannelRegion(channel.idKey, RegionHelper.nearbyOnly);
      await send();
      expect(codes(), isEmpty, reason: 'no channel frame, no region frame');
      final frame = raw().single;
      expect(frame[1], 0, reason: 'priority of a routed packet');
      expect(frame[2], (0x05 << 2) | 0x02, reason: 'group text, DIRECT');
      expect(frame[3], 0, reason: 'empty path: zero hop');
    });

    test("the radio's OK settles it as Sent, and nothing is retried",
        () async {
      await regions.setChannelRegion(channel.idKey, RegionHelper.nearbyOnly);
      await send();
      expect(c.pendingGenericAckIdsForTest, hasLength(1));
      c.handleFrameForTest([respCodeOk]);
      await pumpEventQueue(times: 200);
      expect(c.pendingGenericAckIdsForTest, isEmpty);
      final row = (await c.loadChannelMessagesFor(channel)).single;
      expect(row.status, ChannelMessageStatus.sent);

      await Future<void>.delayed(const Duration(milliseconds: 400));
      await pumpEventQueue(times: 200);
      expect(raw(), hasLength(1), reason: 'no repeat heard is expected');
    });

    test('takes 5 bytes less than a normal channel message', () async {
      expect(c.channelMessageMaxBytes(channel), 155);
      await regions.setChannelRegion(channel.idKey, RegionHelper.nearbyOnly);
      expect(c.channelMessageMaxBytes(channel), 150);
      c.handleFrameForTest(_deviceInfo(12));
      expect(c.channelMessageMaxBytes(channel), 155,
          reason: 'older firmware floods it as a normal message');
    });

    test('the longest text goes; one byte more fails at once, unwritten',
        () async {
      await regions.setChannelRegion(channel.idKey, RegionHelper.nearbyOnly);
      await c.sendChannelMessage(channel, 'x' * 150);
      await pumpEventQueue(times: 200);
      expect(raw().single.length, 167);

      c.written.clear();
      c.handleFrameForTest([respCodeOk]);
      await pumpEventQueue(times: 200);
      await c.sendChannelMessage(channel, 'y' * 151);
      await pumpEventQueue(times: 200);
      expect(raw(), isEmpty, reason: 'the radio would drop 183 bytes');
      expect(c.pendingGenericAckIdsForTest, isEmpty);
      final rows = await c.loadChannelMessagesFor(channel);
      final over = rows.singleWhere((m) => m.text.startsWith('y'));
      expect(over.status, ChannelMessageStatus.failed,
          reason: 'failed now, not after 30 s');
    });

    test('firmware older than 13 sends it as a normal channel message',
        () async {
      c.handleFrameForTest(_deviceInfo(12));
      await regions.setChannelRegion(channel.idKey, RegionHelper.nearbyOnly);
      await send();
      expect(raw(), isEmpty);
      expect(codes(), [cmdSendChannelTxtMsg]);
    });
  });

  test('the observer check hears which region a send went out in', () async {
    final regionsSeen = <String?>[];
    c.onChannelSendStamped = (s) => regionsSeen.add(s.region);
    await regions.setChannelRegion(channel.idKey, 'sf');
    await send();
    await regions.setChannelRegion(channel.idKey, RegionHelper.everywhere);
    await send();
    await regions.setChannelRegion(channel.idKey, null);
    await send();
    await regions.setChannelRegion(channel.idKey, RegionHelper.nearbyOnly);
    await send();
    expect(regionsSeen, ['sf', null, null],
        reason: 'Nearby only is not checked at all');
  });

  group('the region a message came in', () {
    /// Bob's channel text as the radio logs it, flooded in [region].
    Uint8List heardIn(String region, String text) {
      final payload = ChannelPacket.zeroHopText(
        channelKey: _psk,
        senderName: 'Bob',
        text: Uint8List.fromList(utf8.encode(text)),
        timestampSecs: 1795306877,
      ).sublist(2);
      final code = RegionHelper.transportCode(
        RegionHelper.keyFor(region),
        0x05,
        payload,
      );
      return Uint8List.fromList([
        pushCodeLogRxData, 40, 0xA0,
        0x05 << 2, // group text, TRANSPORT_FLOOD
        code & 0xFF, code >> 8, 0, 0,
        1, 0xA2, // one hop
        ...payload,
      ]);
    }

    test('a region the app knows is named', () async {
      await regions.add('sf');
      c.handleFrameForTest(heardIn('sf', 'Trail is clear'));
      await pumpEventQueue(times: 200);
      final row = (await c.loadChannelMessagesFor(channel)).single;
      expect(row.region, 'sf');
      expect(row.regionCode, isNotNull);
    });

    test('an unknown one keeps its code only', () async {
      c.handleFrameForTest(heardIn('elsewhere', 'Trail is clear'));
      await pumpEventQueue(times: 200);
      final row = (await c.loadChannelMessagesFor(channel)).single;
      expect(row.region, isNull);
      expect(row.regionCode, isNotNull);
    });

    test('a name nearby repeaters said they carry is known too', () async {
      await regions.saveReport('00' * 32, ['*', 'marin']);
      c.handleFrameForTest(heardIn('marin', 'Trail is clear'));
      await pumpEventQueue(times: 200);
      expect((await c.loadChannelMessagesFor(channel)).single.region, 'marin');
    });
  });

  group('a region left on the radio is cleared on connect', () {
    Future<List<Uint8List>> clears() async {
      unawaited(c.clearLeftoverRegionForTest());
      await pumpEventQueue();
      return c.written.where((f) => f[0] == cmdSetFloodScopeKey).toList();
    }

    test('even after the channel went back to no region', () async {
      await regions.setChannelRegion(channel.idKey, 'test-a');
      await regions.setChannelRegion(channel.idKey, null);
      expect(await clears(), [
        [cmdSetFloodScopeKey, 0],
      ]);
    });

    test('not when the app never used regions', () async {
      expect(await clears(), isEmpty);
    });
  });

  test('the radio default region is read once and can be set', () async {
    unawaited(c.loadRadioDefaultRegion());
    await pumpEventQueue();
    expect(
      c.written.where((f) => f[0] == cmdGetDefaultFloodScope),
      hasLength(1),
    );
    final key = RegionHelper.keyFor('bayarea');
    c.handleFrameForTest([
      respCodeDefaultFloodScope,
      ...utf8.encode('bayarea'),
      ...List.filled(31 - 7, 0),
      ...key,
    ]);
    await pumpEventQueue();
    expect(c.radioDefaultRegion, 'bayarea');
    expect(c.radioDefaultRegionKnown, isTrue);

    final saving = c.setRadioDefaultRegion(null);
    await pumpEventQueue();
    expect(c.written.last, [cmdSetDefaultFloodScope]);
    c.handleFrameForTest([respCodeOk]);
    expect(await saving, isTrue);
    expect(c.radioDefaultRegion, isNull);
    expect(c.radioDefaultRegionKnown, isTrue);
  });
}
