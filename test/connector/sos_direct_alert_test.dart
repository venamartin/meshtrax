import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// An SOS in a direct message alerts like one in a channel: on the SOS
// category, with direct-message notifications switched off.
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

Uint8List _selfInfo(Uint8List pubKey) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(pubKey);
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(
    (ByteData(8)
          ..setUint32(0, 910525000, Endian.little)
          ..setUint32(4, 62500, Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([7, 5]);
  w.add(utf8.encode('Gus'));
  return w.toBytes();
}

Uint8List _contactFrame(
  Uint8List pubKey,
  String name, {
  int type = advTypeChat,
}) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(pubKey);
  w.addByte(type);
  w.addByte(0);
  w.addByte(0xFF);
  w.add(Uint8List(maxPathSize));
  final nameBytes = Uint8List(maxNameSize);
  nameBytes.setRange(0, name.length, name.codeUnits);
  w.add(nameBytes);
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _msgFrame(Uint8List sender, String text, int seconds) {
  final w = BytesBuilder();
  w.add([respCodeContactMsgRecvV3, 0x14, 0, 0]);
  w.add(sender.sublist(0, 6));
  w.addByte(0);
  w.addByte(txtTypePlain);
  w.add(
    (ByteData(4)..setUint32(0, seconds, Endian.little)).buffer.asUint8List(),
  );
  w.add(utf8.encode(text));
  return w.toBytes();
}

/// A post a room server pushes, by the member whose key starts [author].
Uint8List _roomPost(
  Uint8List room,
  List<int> author,
  String text,
  int seconds,
) {
  final w = BytesBuilder();
  w.add([respCodeContactMsgRecvV3, 0x14, 0, 0]);
  w.add(room.sublist(0, 6));
  w.addByte(0);
  w.addByte(txtTypeSigned);
  w.add(
    (ByteData(4)..setUint32(0, seconds, Endian.little)).buffer.asUint8List(),
  );
  w.add(author);
  w.add(utf8.encode(text));
  return w.toBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0xAB + i));
  final annKey = Uint8List.fromList(List.generate(32, (i) => 0x5B + i));
  final shown = <ShownNotification>[];
  late _Connector c;
  late Contact ann;
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    settings = AppSettingsService();
    await settings.loadSettings();
    c = _Connector()
      ..initialize(
        retryService: MessageRetryService(),
        appSettingsService: settings,
      );
    c.handleFrameForTest(_selfInfo(selfKey));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame(annKey, 'Ann'));
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    ann = c.contacts.single;
    shown.clear();
    NotificationService.debugOnShow = shown.add;
  });

  tearDown(() {
    NotificationService.debugOnShow = null;
    c.dispose();
  });

  Future<void> receive(String text, int secs) async {
    final before = (await c.loadMessagesFor(ann)).length;
    c.handleFrameForTest(_msgFrame(annKey, text, secs));
    for (var i = 0; i < 50; i++) {
      if ((await c.loadMessagesFor(ann)).length > before) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }

  test('an SOS in a direct message alerts with DM notifications off', () async {
    await settings.setNotifyOnNewMessage(false);
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await receive('are you there?', now - 20);
    expect(shown, isEmpty);
    await receive('SOS: Lost\n36.460000, -116.870000', now - 10);
    final alert = shown.single;
    expect(alert.channelId, 'meshtrax_sos_morse');
    expect(alert.title, 'SOS from Ann');
    expect(alert.body, 'Lost');
    expect(alert.payload, ann.publicKeyHex);
  });

  test('a second SOS from them within 10 minutes comes quietly', () async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await receive('SOS: Lost\n36.460000, -116.870000', now - 20);
    await receive('SOS: Lost\n36.461000, -116.870000', now - 10);
    expect(shown.map((n) => n.channelId), [
      'meshtrax_sos_morse',
      'meshtrax_sos_morse',
    ]);
    expect(shown.first.silent, isFalse);
    expect(shown.last.title, 'SOS from Ann');
    expect(shown.last.silent, isTrue);
    expect(shown.last.id, shown.first.id, reason: 'it replaces the first');
  });

  test('in a room, members it cannot name each have their own first alarm',
      () async {
    final roomKey = Uint8List.fromList(List.generate(32, (i) => 0xA3 + i));
    await c.getContacts();
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 2, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame(annKey, 'Ann'));
    c.handleFrameForTest(_contactFrame(roomKey, 'Camp', type: advTypeRoom));
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final (i, author) in [
      [0xC1, 0xC2, 0xC3, 0xC4],
      [0xD1, 0xD2, 0xD3, 0xD4],
    ].indexed) {
      c.handleFrameForTest(
        _roomPost(roomKey, author, 'SOS: Lost\n36.46000$i, -116.870000',
            now - 20 + i),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    final alerts = shown.where((n) => n.title == 'SOS from Camp');
    expect(alerts.map((n) => n.silent), [false, false]);
  });

  test('after their cancel, their next SOS sounds', () async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await receive('SOS: Lost\n36.460000, -116.870000', now - 30);
    await receive('SOS cancelled', now - 20);
    await receive('SOS: Stuck\n36.461000, -116.870000', now - 10);
    expect(
      shown.where((n) => n.title == 'SOS from Ann').map((n) => n.silent),
      [false, false],
    );
  });
}
