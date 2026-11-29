import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// What the connector records for later (v12): the companion that answered,
// and the clears and deletes a user asks for. A retry's delete is not one.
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

final _psk = Uint8List.fromList(List.generate(16, (i) => 0x40 + i));

Uint8List _selfInfo(String name) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(Uint8List.fromList(List.filled(32, 0x77)));
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(
    (ByteData(8)
          ..setUint32(0, 920000, Endian.little)
          ..setUint32(4, 62500, Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([7, 5]);
  w.add(utf8.encode(name));
  return w.toBytes();
}

Uint8List _channelInfo() => Uint8List.fromList([
  respCodeChannelInfo,
  ...buildSetChannelFrame(1, 'Trip', _psk).sublist(1),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;

  Future<List<Map<String, Object?>>> rowsOf(String table) async => [
    for (final r in await AppDatabase.instance
        .customSelect('SELECT * FROM $table ORDER BY id')
        .get())
      r.data,
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector();
    c.handleFrameForTest(_selfInfo('Base'));
    await pumpEventQueue(times: 200);
    c.handleFrameForTest(_channelInfo());
    await pumpEventQueue(times: 200);
    c.markChannelsVerifiedForTest();
  });

  test('the companion that answered is recorded, and a rename too',
      () async {
    var rows = await AppDatabase.instance
        .customSelect('SELECT * FROM companion_rows')
        .get();
    expect(rows.single.read<String>('scope'), '7777777777');
    expect(rows.single.read<String>('node_name'), 'Base');
    expect(rows.single.read<String>('transport'), 'ble');

    c.handleFrameForTest(_selfInfo('Base 2'));
    await pumpEventQueue(times: 200);
    rows = await AppDatabase.instance
        .customSelect('SELECT * FROM companion_rows')
        .get();
    expect(rows.single.read<String>('node_name'), 'Base 2');
  });

  test('a channel message the user deletes is recorded', () async {
    final message = ChannelMessage(
      senderName: 'Alex',
      text: 'oops',
      timestamp: DateTime(2026, 11, 20, 12),
      isOutgoing: false,
      status: ChannelMessageStatus.sent,
      channelIndex: 1,
    );
    await c.deleteChannelMessage(message);
    await pumpEventQueue(times: 50);
    final deleted = await rowsOf('message_delete_rows');
    expect(deleted.single['kind'], 'channel');
    expect(deleted.single['message_id'], message.messageId);
    expect(deleted.single['node_scope'], '7777777777');
  });

  test('clearing a channel\'s older messages records the cutoff', () async {
    final before = DateTime.now()
        .subtract(const Duration(days: 7))
        .microsecondsSinceEpoch;
    c.clearMessagesForChannel(1, olderThan: const Duration(days: 7));
    await pumpEventQueue(times: 50);
    final clears = await rowsOf('conversation_clear_rows');
    expect(clears.map((r) => r['action']), ['older_than']);
    expect(clears.first['before_us'] as int, greaterThanOrEqualTo(before));
    expect(clears.first['kind'], 'channel');
  });

  test('a direct message is recorded only when the user deletes it',
      () async {
    Message dm(String text) => Message(
      senderKey: Uint8List.fromList(List.filled(32, 0x22)),
      text: text,
      timestamp: DateTime(2026, 11, 20, 12),
      isOutgoing: true,
    );
    await c.deleteMessage(dm('retried'));
    await c.deleteMessage(dm('unwanted'), byUser: true);
    await pumpEventQueue(times: 50);
    final deleted = await rowsOf('message_delete_rows');
    expect(deleted, hasLength(1));
    expect(deleted.single['kind'], 'contact');
  });
}
