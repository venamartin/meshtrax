import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A channel's history goes with it only once the radio has said OK to the
// delete: a write that did not land leaves the channel there at the next
// sync.
class _Connector extends MeshCoreConnector {
  /// What the radio answers the delete with; null for no answer.
  List<int>? reply = [respCodeOk];

  /// Whether the link is up.
  bool linked = true;

  final sent = <int>[];

  @override
  bool get isConnected => linked;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data[0]);
    final answer = reply;
    if (data[0] == cmdSetChannel && answer != null) {
      scheduleMicrotask(() => handleFrameForTest(answer));
    }
  }
}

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late Channel channel;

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
    c.handleFrameForTest([
      respCodeChannelInfo,
      ...buildSetChannelFrame(
        1,
        '#trip',
        Uint8List.fromList(List.generate(16, (i) => 0x30 + i)),
      ).sublist(1),
    ]);
    await pumpEventQueue(times: 200);
    c.markChannelsVerifiedForTest();
    channel = c.channels.single;
    await c.ingestPhotoMessage(
      channelIndex: channel.index,
      senderName: 'Ann',
      text: 'Pine cones are free',
      isOutgoing: false,
      packetHash: 'p1',
      notify: false,
    );
    await pumpEventQueue(times: 200);
  });

  tearDown(() => c.dispose());

  test('refused by the radio: it fails, and the history stays', () async {
    c.reply = [respCodeErr, 2];
    await expectLater(c.deleteChannel(channel.index), throwsStateError);
    expect(await c.loadChannelMessagesFor(channel), hasLength(1));
  });

  // The chats screen stays open while the radio is away, and clears the
  // history itself once the delete returns.
  test('with the link down: it fails, and the history stays', () async {
    c.linked = false;
    await expectLater(c.deleteChannel(channel.index), throwsStateError);
    expect(await c.loadChannelMessagesFor(channel), hasLength(1));
  });

  // An OK later than the wait still deleted it.
  test('with no answer: it fails, the history stays, and the channels are '
      'read again', () async {
    c.reply = null;
    c.sent.clear();
    await expectLater(c.deleteChannel(channel.index), throwsStateError);
    expect(await c.loadChannelMessagesFor(channel), hasLength(1));
    expect(c.sent, contains(cmdGetChannel));
  });

  test('with OK from the radio: the history goes', () async {
    await c.deleteChannel(channel.index);
    expect(await c.loadChannelMessagesFor(channel), isEmpty);
  });
}
