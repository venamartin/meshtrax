import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A room drops a post stamped earlier than the newest time it has had from
// the member, and the firmware stamps a login with the radio's own clock. On
// 2026-12-11 a radio 7 h 36 m ahead of its phone logged in to a room and
// every post it then sent, stamped with the phone's time, went unanswered:
// no ACK, not stored. A post stamped with the radio's clock was ACKed at once.
class _Connector extends MeshCoreConnector {
  final frames = <Uint8List>[];

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    frames.add(data);
  }

  Uint8List get lastDm => frames.lastWhere((f) => f[0] == cmdSendTxtMsg);
}

Uint8List _u32(int v) =>
    (ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List();

Uint8List _selfInfo(Uint8List pubKey) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(pubKey);
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(_u32(910525000));
  w.add(_u32(62500));
  w.add([7, 5]);
  w.add(utf8.encode('Ada'));
  return w.toBytes();
}

Uint8List _contactFrame(Uint8List pubKey, String name, int type) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(pubKey);
  w.addByte(type);
  w.addByte(0);
  w.addByte(0); // direct, no repeater
  w.add(Uint8List(maxPathSize));
  final nameBytes = Uint8List(maxNameSize);
  nameBytes.setRange(0, name.length, name.codeUnits);
  w.add(nameBytes);
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

int _stampOf(Uint8List dm) =>
    ByteData.sublistView(dm, 3, 7).getUint32(0, Endian.little);

int _nowSeconds() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final selfKey = Uint8List.fromList(List.generate(32, (i) => 0x30 + i));
  final roomKey = Uint8List.fromList(List.generate(32, (i) => 0x74 + i));
  final bobKey = Uint8List.fromList(List.generate(32, (i) => 0x5B + i));
  const ahead = Duration(hours: 7, minutes: 36);

  late _Connector c;
  late MessageRetryService retry;
  late Contact room;
  late Contact bob;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  /// The ACK hash the radio reports for a CMD_SEND_TXT_MSG [frame].
  int ackOf(Uint8List frame) => MessageRetryService.computeExpectedAckHash(
    _stampOf(frame),
    frame[2],
    utf8.decode(frame.sublist(13, frame.length - 1)),
    selfKey,
  );

  /// The radio answers the connection's clock check with its clock [skew]
  /// away from the phone's.
  Future<void> radioClock(Duration skew) async {
    final sync = c.syncTime();
    await settle();
    final radioNow = DateTime.now().add(skew).millisecondsSinceEpoch ~/ 1000;
    c.handleFrameForTest([respCodeCurrTime, ..._u32(radioNow)]);
    await sync;
  }

  Future<MessageStatus> status(Contact contact, String text) async =>
      (await c.loadMessagesFor(contact))
          .singleWhere((m) => m.isOutgoing && m.text == text)
          .status;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    retry = MessageRetryService();
    c = _Connector()..initialize(retryService: retry);
    c.handleFrameForTest(_selfInfo(selfKey));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 2, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame(roomKey, 'Room', advTypeRoom));
    c.handleFrameForTest(_contactFrame(bobKey, 'Bob', advTypeChat));
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    room = c.contacts.firstWhere((x) => x.name == 'Room');
    bob = c.contacts.firstWhere((x) => x.name == 'Bob');
  });

  tearDown(() => retry.dispose());

  test('a post to a room goes on the radio\'s clock, and its ACK is '
      'recognised', () async {
    await radioClock(ahead);
    expect(c.deviceClockStuckAhead, isTrue);

    await c.sendMessage(room, 'Room test 1');
    await settle();
    final dm = c.lastDm;
    expect(
      _stampOf(dm) - _nowSeconds(),
      inInclusiveRange(ahead.inSeconds - 2, ahead.inSeconds + 2),
    );

    c.handleFrameForTest([respCodeSent, 0, ..._u32(ackOf(dm)), ..._u32(5000)]);
    c.handleFrameForTest([
      pushCodeSendConfirmed,
      ..._u32(ackOf(dm)),
      ..._u32(500),
    ]);
    await settle();
    expect(await status(room, 'Room test 1'), MessageStatus.delivered);
  });

  test('a DM to a person keeps the phone\'s time', () async {
    await radioClock(ahead);

    await c.sendMessage(bob, 'hello Bob');
    await settle();
    expect(_stampOf(c.lastDm) - _nowSeconds(), inInclusiveRange(-2, 2));
  });

  test('with the radio\'s clock right or behind, a post keeps the phone\'s '
      'time', () async {
    await radioClock(const Duration(minutes: -20));

    await c.sendMessage(room, 'on time');
    await settle();
    expect(_stampOf(c.lastDm) - _nowSeconds(), inInclusiveRange(-2, 2));
  });

  test('with the radio\'s clock not read yet, a post keeps the phone\'s '
      'time', () async {
    await c.sendMessage(room, 'unread clock');
    await settle();
    expect(_stampOf(c.lastDm) - _nowSeconds(), inInclusiveRange(-2, 2));
  });

  group('the fast-clock warning', () {
    test('shows for a radio far ahead, with how far', () async {
      await radioClock(ahead);
      expect(
        c.deviceClockWarning!.inMinutes,
        inInclusiveRange(ahead.inMinutes - 1, ahead.inMinutes),
      );
    });

    test('not for a radio a little ahead, behind, or not read', () async {
      expect(c.deviceClockWarning, isNull);
      await radioClock(const Duration(minutes: 4));
      expect(c.deviceClockWarning, isNull);
      await radioClock(const Duration(minutes: -20));
      expect(c.deviceClockWarning, isNull);
    });

    test('closed, it stays closed this connection and comes back on the '
        'next', () async {
      await radioClock(ahead);
      c.closeDeviceClockWarning();
      expect(c.deviceClockWarning, isNull);
      await radioClock(ahead);
      expect(c.deviceClockWarning, isNotNull);
    });

    test('goes once the clock is right', () async {
      await radioClock(ahead);
      await radioClock(Duration.zero);
      expect(c.deviceClockWarning, isNull);
      expect(c.deviceClockStuckAhead, isFalse);
    });
  });
}
