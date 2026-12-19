import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/passing_copy.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/storage_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:path_graph/path_graph.dart' show PathGraph;
import 'package:shared_preferences/shared_preferences.dart';

// A room server answers a posted message with a plain ACK, never a PATH, so
// a post delivered by flood teaches the radio no route. The connector then
// sends one login (by flood, since there is no route), which the room does
// answer with a PATH return. The login only goes out when nothing else is
// in flight, since its RESP_CODE_SENT would otherwise be taken for a
// message's.
class _Connector extends MeshCoreConnector {
  final frames = <Uint8List>[];
  // Reply to CMD_GET_CONTACT_BY_KEY with this frame, when set.
  Uint8List? contactSnapshot;

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    frames.add(data);
    switch (data[0]) {
      case cmdRemoveContact:
      case cmdAddUpdateContact:
        scheduleMicrotask(
          () => handleFrameForTest(Uint8List.fromList([respCodeOk])),
        );
      case cmdGetContactByKey:
        final snapshot = contactSnapshot;
        if (snapshot != null) {
          scheduleMicrotask(() => handleFrameForTest(snapshot));
        }
    }
  }

  List<Uint8List> ofKind(int code) =>
      frames.where((f) => f[0] == code).toList();
}

Uint8List _contactFrame(
  Uint8List pubKey,
  String name, {
  int type = advTypeRoom,
  int pathLen = 0xFF,
  List<int> path = const [],
}) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(pubKey);
  w.addByte(type);
  w.addByte(0);
  w.addByte(pathLen);
  final pathBytes = Uint8List(maxPathSize);
  pathBytes.setRange(0, path.length, path);
  w.add(pathBytes);
  final nameBytes = Uint8List(maxNameSize);
  nameBytes.setRange(0, name.length, name.codeUnits);
  w.add(nameBytes);
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _u32(int v) =>
    Uint8List.fromList([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);

Uint8List _sent(int ackHash) =>
    Uint8List.fromList([respCodeSent, 1, ..._u32(ackHash), ..._u32(0)]);

Uint8List _confirmed(int ackHash) =>
    Uint8List.fromList([pushCodeSendConfirmed, ..._u32(ackHash), ..._u32(2500)]);

Future<void> settle() async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

// RR-1's room and radio: the firmware's own keys and room post, as in
// passing_copy_connector_test. The way is the owner's real mesh: the room
// posts on A277, AD77, BEEF, and my posts go BEEF, AD77, A277.
Uint8List _hexBytes(String s) => Uint8List.fromList([
      for (var i = 0; i < s.length; i += 2)
        int.parse(s.substring(i, i + 2), radix: 16),
    ]);

final _roomPub = _hexBytes(
    'C36D3E093B444308FFFFB22761C81E6083FAE25E13ACB21E58101A3A315D688F');
final _mePub = _hexBytes(
    'E7A1BD85D5BBFAED3993642E929D8147370FA489F3D7E6DFB3A482332E01ACE3');
final _mePrivate = _hexBytes(
  'B858735F5199592E891F93AF8A0BF28D09863C220B4A5D49F38A84D7D776576B'
  '9DC78FB0C1780A36F11825D1D1D4459BFAE1C107EA24B10C997317C716C7A8F5',
);

/// The room's post, heard as AD77 passes it on: BEEF still to go.
final _postFromAd77 = _hexBytes(
  '0A41BEEFE7C3BAF83AF36DB76A1C352D65DAD2E4D40135C72967AF4E0916A707DDA7F31DC5FA8F49',
);

/// The same post as BEEF passes it on: the copy that reaches this radio.
final _postLastCopy =
    Uint8List.fromList([0x0A, 0x40, ..._postFromAd77.sublist(4)]);

final _routeToRoom = _hexBytes('BEEFAD77A277');

/// A connector with the radio's key read, so it opens passing copies.
class _PathfinderConnector extends MeshCoreConnector {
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
    switch (data[0]) {
      case cmdRemoveContact:
      case cmdAddUpdateContact:
      case cmdResetPath:
        scheduleMicrotask(
          () => handleFrameForTest(Uint8List.fromList([respCodeOk])),
        );
    }
  }

  @override
  Future<Uint8List?> exportPrivateKey() async => _mePrivate;

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async => null;
}

Uint8List _meDeviceInfo() {
  final f = Uint8List(82);
  f[0] = respCodeDeviceInfo;
  f[1] = 14;
  f[2] = 175;
  f[3] = 40;
  f.setRange(60, 67, utf8.encode('v1.18.0'));
  f[81] = 1; // 2-byte path hashes
  return f;
}

Uint8List _meSelfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(_mePub);
  w.add(Uint8List(8));
  w.add([1, 0, 0, 1]);
  w.add((ByteData(8)
        ..setUint32(0, 910525, Endian.little)
        ..setUint32(4, 62500, Endian.little))
      .buffer
      .asUint8List());
  w.add([7, 5]);
  w.add(utf8.encode('B'));
  return w.toBytes();
}

Uint8List _logged(Uint8List packet) =>
    Uint8List.fromList([pushCodeLogRxData, 0x30, 0xEC, ...packet]);

/// The radio handing over the post in [packet] it opened itself.
Uint8List _radiosPost(Uint8List packet) {
  final copy = PassingCopyOpener(privateKey: _mePrivate, selfKey: _mePub)
      .openAny(
    flood: false,
    pathLenRaw: packet[1],
    pathBytes: const [],
    payload: packet.sublist(2),
    contactKeys: [_roomPub],
  )!;
  return Uint8List.fromList([
    respCodeContactMsgRecvV3, 0x30, 0, 0,
    ..._roomPub.sublist(0, 6),
    0xFF,
    txtTypeSigned,
    ..._u32(copy.timestamp),
    ...?copy.authorPrefix,
    ...copy.textBytes,
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final roomKey = Uint8List.fromList(List.generate(32, (i) => 0xA3 + i));
  final chatKey = Uint8List.fromList(List.generate(32, (i) => 0x5B + i));

  late _Connector c;
  var nextHash = 0x1000;

  Contact byName(String n) => c.allContacts.firstWhere((x) => x.name == n);

  /// Sends [text] and plays the radio's part: SENT, then the ACK.
  Future<void> deliverByFlood(Contact contact, String text) async {
    final before = c.ofKind(cmdSendTxtMsg).length;
    await c.sendMessage(contact, text);
    await settle();
    expect(c.ofKind(cmdSendTxtMsg).length, equals(before + 1));
    final hash = nextHash++;
    c.handleFrameForTest(_sent(hash));
    await settle();
    c.handleFrameForTest(_confirmed(hash));
    await settle();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector();
    c.initialize(retryService: MessageRetryService());
    await c.getContacts();
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 2, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame(roomKey, 'ROOM'));
    c.handleFrameForTest(_contactFrame(chatKey, 'ALICE', type: advTypeChat));
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    c.frames.clear();
  });

  test('a flooded post to a room is followed by one login, by flood', () async {
    final room = byName('ROOM');
    expect(room.pathLength, equals(-1));

    await deliverByFlood(room, 'hi room');

    final logins = c.ofKind(cmdSendLogin);
    expect(logins.length, equals(1));
    expect(logins.single.sublist(1, 33), equals(roomKey));
    expect(logins.single.sublist(33), equals([0]),
        reason: 'no remembered password: a blank login, the room knows us');

    // Within the cooldown a second flooded post does not log in again.
    await deliverByFlood(room, 'hi again');
    expect(c.ofKind(cmdSendLogin).length, equals(1));
  });

  test('the remembered password is used when there is one', () async {
    await StorageService().saveRepeaterPassword(
      byName('ROOM').publicKeyHex,
      'hello',
    );
    await deliverByFlood(byName('ROOM'), 'hi');
    final login = c.ofKind(cmdSendLogin).single;
    expect(String.fromCharCodes(login.sublist(33, 38)), equals('hello'));
  });

  test('a chat contact gets no login', () async {
    await deliverByFlood(byName('ALICE'), 'hi alice');
    expect(c.ofKind(cmdSendLogin), isEmpty);
  });

  test('a room on Always flood gets no login', () async {
    await c.setPathOverride(byName('ROOM'), pathLen: -1);
    c.frames.clear();
    await deliverByFlood(byName('ROOM'), 'hi');
    expect(c.ofKind(cmdSendLogin), isEmpty);
  });

  test('nothing is sent while another message is in flight', () async {
    final room = byName('ROOM');
    await c.sendMessage(room, 'first');
    await c.sendMessage(room, 'second');
    await settle();
    expect(c.ofKind(cmdSendTxtMsg).length, equals(1),
        reason: 'one message per contact on the air at a time');

    final first = nextHash++;
    c.handleFrameForTest(_sent(first));
    await settle();
    c.handleFrameForTest(_confirmed(first));
    await settle();
    expect(c.ofKind(cmdSendLogin), isEmpty,
        reason: 'the second message has started');
    expect(c.ofKind(cmdSendTxtMsg).length, equals(2));

    final second = nextHash++;
    c.handleFrameForTest(_sent(second));
    await settle();
    c.handleFrameForTest(_confirmed(second));
    await settle();
    expect(c.ofKind(cmdSendLogin).length, equals(1),
        reason: 'the skipped relearn did not use up the cooldown');
  });

  test('after a move, Pathfinder says so and a login goes first, cooldown or not',
      () async {
    final room = byName('ROOM');
    // A flooded delivery at home: one relearn login, and the cooldown.
    await deliverByFlood(room, 'at home');
    expect(c.ofKind(cmdSendLogin).length, equals(1));
    c.handleFrameForTest(
        Uint8List.fromList([pushCodeLoginFail, 0, ...roomKey.sublist(0, 6)]));
    await settle();

    // Then the move: Pathfinder says the room's way back ends where I was.
    c.graphRoomNeedsRelearn = (_) => true;
    final posting = c.sendMessage(room, 'from the new place');
    await settle();
    expect(c.ofKind(cmdSendLogin).length, equals(2),
        reason: 'a forced relearn is not held by the five-minute cooldown');
    expect(c.ofKind(cmdSendTxtMsg).length, equals(1),
        reason: 'only the earlier post: this one waits for the login');

    // The room answers: the post goes out.
    c.handleFrameForTest(
        Uint8List.fromList([pushCodeLoginSuccess, 0, ...roomKey.sublist(0, 6)]));
    await posting;
    await settle();
    expect(c.ofKind(cmdSendTxtMsg).length, equals(2));
  });

  test('history reload re-adds the room with the radio\'s route', () async {
    final room = byName('ROOM');
    c.contactSnapshot = _contactFrame(
      roomKey,
      'ROOM',
      pathLen: 0x42,
      path: const [0xBE, 0xEF, 0xA2, 0x77],
    );

    expect(await c.resetRoomSyncCursor(room), isTrue);

    final readd = c.ofKind(cmdAddUpdateContact).single;
    expect(readd[35], equals(0x42), reason: 'the radio\'s route, not the cache');
    expect(readd.sublist(36, 40), equals([0xBE, 0xEF, 0xA2, 0x77]));
  });

  // DM rules, rule 2 (owner, 2026-12-16): no routed DM or room post of
  // theirs has reached this radio itself in the last 10 minutes, or their
  // way back works and nothing needs relearning. With Pathfinder itself
  // running, on its own clock.
  group('a room whose routed post reached this radio', () {
    var now = DateTime(2026, 12, 16, 9);
    late _PathfinderConnector p;
    late PathGraph graph;
    late Contact room;

    int logins() => p.frames.where((f) => f[0] == cmdSendLogin).length;

    /// A post of mine went BEEF, AD77, A277 and was delivered: their way
    /// back ends at BEEF, as far as this radio knows. Then 11 minutes with
    /// BEEF neither heard nor proved, and F5EE heard.
    Future<void> movedAway() async {
      now = DateTime(2026, 12, 16, 9);
      final settings = AppSettingsService();
      await settings.setPathGraphEnabled(true);
      p = _PathfinderConnector()
        ..initialize(
          retryService: MessageRetryService(),
          appSettingsService: settings,
        );
      addTearDown(p.dispose);
      p.handleFrameForTest(_meDeviceInfo());
      p.handleFrameForTest(_meSelfInfo());
      final service = PathGraphService();
      await service.start(p,
          database: NativeDatabase.memory(), now: () => now);
      addTearDown(service.stop);
      for (var i = 0; i < 100 && service.graph?.selfPubkey == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      graph = service.graph!;
      // SELF_INFO's load of the empty store would replace the list below.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await p.getContacts();
      p.handleFrameForTest(
        Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]),
      );
      p.handleFrameForTest(
        _contactFrame(_roomPub, 'ROOM', pathLen: 0x43, path: _routeToRoom),
      );
      p.handleFrameForTest(
        Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
      );
      await p.preparePassingCopiesForTest();
      // The radio's queue is read out: from here a post is a live one.
      p.handleFrameForTest(Uint8List.fromList([respCodeNoMoreMessages]));
      room = p.allContacts.firstWhere((x) => x.name == 'ROOM');

      graph.reportSendResult(_routeToRoom, true,
          contactPubkey: room.publicKeyHex, stride: 2);
      now = now.add(const Duration(minutes: 10));
      graph.observeRepeaterHeard('F5EE');
      now = now.add(const Duration(minutes: 1));
      expect(p.graphRoomNeedsRelearn!(room), isTrue,
          reason: 'their way back ends at BEEF, unheard for 11 minutes');
    }

    /// A minute after their post I post: whether a login went first.
    Future<bool> postLoggedIn() async {
      now = now.add(const Duration(minutes: 1));
      graph.observeRepeaterHeard('F5EE');
      final before = logins();
      unawaited(p.sendMessage(room, 'a minute on'));
      await settle();
      return logins() > before;
    }

    test('RR-1: heard on its way, BEEF still to go, then BEEF\'s copy: a '
        'post a minute later goes with no login; 11 minutes after it, the '
        'login comes first', () async {
      await movedAway();
      p.handleFrameForTest(_logged(_postFromAd77));
      for (var i = 0; i < 100; i++) {
        if ((await p.loadMessagesFor(room)).isNotEmpty) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      p.handleFrameForTest(_logged(_postLastCopy));
      p.handleFrameForTest(_radiosPost(_postLastCopy));
      await settle();
      final arrivedAt = now;

      expect(await postLoggedIn(), isFalse,
          reason: 'their way back works: their post reached this radio a '
              'minute ago');
      for (var i = 0; i < 60; i++) {
        if (p.frames.any((f) => f[0] == cmdSendTxtMsg)) break;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect(p.frames.where((f) => f[0] == cmdSendTxtMsg), isNotEmpty,
          reason: 'the post went');

      // 11 minutes after their post, BEEF still unheard and F5EE heard.
      now = arrivedAt.add(const Duration(minutes: 10));
      graph.observeRepeaterHeard('F5EE');
      now = arrivedAt.add(const Duration(minutes: 11));
      expect(p.graphRoomNeedsRelearn!(room), isTrue);
    });

    test('RR-2: only BEEF\'s copy, none heard on its way: a post a minute '
        'later goes with no login', () async {
      await movedAway();
      p.handleFrameForTest(_logged(_postLastCopy));
      p.handleFrameForTest(_radiosPost(_postLastCopy));
      for (var i = 0; i < 100; i++) {
        if ((await p.loadMessagesFor(room)).isNotEmpty) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      await settle();

      expect(await postLoggedIn(), isFalse,
          reason: 'their post reached this radio a minute ago; and a routed '
              'packet whose end this radio did not see leaves nothing known '
              'of their way back (reading Qm)');
    });
  });
}
