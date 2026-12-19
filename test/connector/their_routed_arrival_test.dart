import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/passing_copy.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/services/path_graph/frame_adapter.dart'
    show payloadFingerprint;
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// DM rules, rule 2: their way back works while a routed DM or room post of
// theirs has reached this radio itself (the copy from its last repeater) in
// the last 10 minutes (owner, 2026-12-16). The connector tells Pathfinder
// each such arrival, once a packet, with an id that is the same for every
// copy of one packet. The keys and packets are the firmware's own, as in
// passing_copy_connector_test; the route is the owner's real mesh: A sends
// on A277, AD77, BEEF, and BEEF's copy is the one that reaches this radio.
Uint8List _hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

final aPub = _hex(
  'C36D3E093B444308FFFFB22761C81E6083FAE25E13ACB21E58101A3A315D688F',
);
final bPub = _hex(
  'E7A1BD85D5BBFAED3993642E929D8147370FA489F3D7E6DFB3A482332E01ACE3',
);
final bPrivateExport = _hex(
  'B858735F5199592E891F93AF8A0BF28D09863C220B4A5D49F38A84D7D776576B'
  '9DC78FB0C1780A36F11825D1D1D4459BFAE1C107EA24B10C997317C716C7A8F5',
);

/// A's DM "hello B", heard as AD77 passes it on: BEEF still to go.
final dmFromAd77 = _hex('0A41BEEFE7C33A54219B42238925027937BB7F0A51F893E3');

/// The same DM as BEEF passes it on: the copy the radio opens itself.
final dmLastCopy = Uint8List.fromList([0x0A, 0x40, ...dmFromAd77.sublist(4)]);

/// The same DM by flood, heard first by A277.
final dmFlooded = Uint8List.fromList([
  0x09,
  0x41,
  0xA2,
  0x77,
  ...dmFromAd77.sublist(4),
]);

/// A's room post, heard as AD77 passes it on, and BEEF's copy of it.
final roomFromAd77 = _hex(
  '0A41BEEFE7C3BAF83AF36DB76A1C352D65DAD2E4D40135C72967AF4E0916A707DDA7F31DC5FA8F49',
);
final roomLastCopy = Uint8List.fromList([
  0x0A,
  0x40,
  ...roomFromAd77.sublist(4),
]);

/// One DM of A's sent twice (attempts 0 and 1), each BEEF's copy: a try
/// sent again is a new packet.
final resentFirst = _hex(
  '0A40E7C393761A4A07DC0918917FCB35FAED48C03AC74A7423DA8746EFCDAD090FFF9B5C3935',
);
final resentSecond = _hex(
  '0A40E7C3107AD378CE640B4D4963FBCC6609D301A6EF4A7423DA8746EFCDAD090FFF9B5C3935',
);

// B's stored route back to A.
final routeBack = _hex('BEEFAD77A277');

class _Connector extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}

  @override
  Future<Uint8List?> exportPrivateKey() async => bPrivateExport;

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async => null;
}

Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(bPub);
  w.add(Uint8List(8));
  w.add([1, 0, 0, 1]);
  w.add(
    (ByteData(8)
          ..setUint32(0, 910525, Endian.little)
          ..setUint32(4, 62500, Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([7, 5]);
  w.add(utf8.encode('B'));
  return w.toBytes();
}

Uint8List _deviceInfo() {
  final f = Uint8List(82);
  f[0] = respCodeDeviceInfo;
  f[1] = 14;
  f[2] = 175;
  f[3] = 40;
  f.setRange(60, 67, utf8.encode('v1.18.0'));
  f[81] = 1; // 2-byte path hashes
  return f;
}

Uint8List _contactFrame(int type) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(aPub);
  w.addByte(type);
  w.addByte(0);
  w.addByte(0x43); // 3 hops, 2 bytes each
  w.add(Uint8List(maxPathSize)..setRange(0, routeBack.length, routeBack));
  w.add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _rxLog(Uint8List packet) =>
    Uint8List.fromList([pushCodeLogRxData, 0x30, 0xEC, ...packet]);

/// What the copy [packet] (as logged) holds, opened with B's key.
PassingCopy _open(Uint8List packet) =>
    PassingCopyOpener(privateKey: bPrivateExport, selfKey: bPub).openAny(
      flood: packet[0] & 0x03 == 0x01,
      pathLenRaw: packet[1],
      pathBytes: packet.sublist(2, 2 + (packet[1] & 0x3F) * 2),
      payload: packet.sublist(2 + (packet[1] & 0x3F) * 2),
      contactKeys: [aPub],
    )!;

/// The radio handing over the message in [packet], as it decoded it, with
/// the frame's path_len byte [pathLen] (0xFF: routed).
Uint8List _radioFrame(Uint8List packet, {int pathLen = 0xFF}) {
  final copy = _open(packet);
  return Uint8List.fromList([
    respCodeContactMsgRecvV3,
    0x30,
    0,
    0,
    ...aPub.sublist(0, 6),
    pathLen,
    copy.isRoomPost ? txtTypeSigned : txtTypePlain,
    ...(ByteData(
      4,
    )..setUint32(0, copy.timestamp, Endian.little)).buffer.asUint8List(),
    ...?copy.authorPrefix,
    ...copy.textBytes,
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late List<(String, String)> arrived;

  Future<void> connect({int type = advTypeChat, bool drained = true}) async {
    c = _Connector();
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo());
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame(type));
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    await c.preparePassingCopiesForTest();
    // The radio's queue is read out: from here a message is a live one.
    if (drained) {
      c.handleFrameForTest(Uint8List.fromList([respCodeNoMoreMessages]));
    }
    arrived = [];
    c.onTheirRoutedArrival = (key, id) => arrived.add((key, id));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  tearDown(() => c.dispose());

  Future<List<Message>> rows({int atLeast = 1}) async {
    var found = <Message>[];
    for (var i = 0; i < 100; i++) {
      found = await c.loadMessagesFor(c.contacts.single);
      if (found.length >= atLeast) return found;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return found;
  }

  /// The radio's own copy of [packet]: logged, then handed over decoded.
  Future<void> radioOpens(Uint8List packet) async {
    c.handleFrameForTest(_rxLog(packet));
    c.handleFrameForTest(_radioFrame(packet));
    await rows();
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }

  test('RA-1: the radio\'s own copy of their routed DM, live, says their way '
      'back works, once', () async {
    await connect();
    await radioOpens(dmLastCopy);

    expect(arrived, hasLength(1));
    expect(arrived.single.$1, pubKeyToHex(aPub));
    expect(arrived.single.$2, isNotEmpty);
  });

  test(
    'RA-2: the radio\'s own copy of a routed room post: the room\'s key',
    () async {
      await connect(type: advTypeRoom);
      await radioOpens(roomLastCopy);

      expect(arrived, hasLength(1));
      expect(arrived.single.$1, pubKeyToHex(aPub));
    },
  );

  test('RA-3: a DM of theirs that came by flood says nothing of their way '
      'back', () async {
    await connect();
    c.handleFrameForTest(_rxLog(dmFlooded));
    c.handleFrameForTest(_radioFrame(dmFlooded, pathLen: 0x41));
    await rows();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(arrived, isEmpty);
  });

  test('RA-4: a message read out of the radio\'s queue, with no copy of it '
      'heard: nothing says it reached this radio now', () async {
    await connect(drained: false);
    c.handleFrameForTest(_radioFrame(dmLastCopy));
    await rows();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(arrived, isEmpty);
  });

  test('RA-5: a copy heard on its way, BEEF still to go, reached BEEF and '
      'not this radio: no arrival', () async {
    await connect();
    final passing = <List<int>>[];
    c.onPassingCopyHeard = (key, hopsLeft, width, snr, payload) =>
        passing.add(hopsLeft);
    c.handleFrameForTest(_rxLog(dmFromAd77));
    await rows();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(passing, [
      [0xBE, 0xEF],
    ]);
    expect(arrived, isEmpty);
  });

  test('RA-6: a copy heard on its way, then BEEF\'s copy reaches this radio: '
      'one arrival, its id the packet\'s fingerprint, as the copy on its way '
      'gives it', () async {
    await connect();
    final passing = <Uint8List>[];
    c.onPassingCopyHeard = (key, hopsLeft, width, snr, payload) =>
        passing.add(payload);
    c.handleFrameForTest(_rxLog(dmFromAd77));
    await rows();
    // The radio's own copy is the same message, dropped as a repeat once
    // its arrival is told.
    await radioOpens(dmLastCopy);

    expect(await rows(), hasLength(1));
    expect(arrived, hasLength(1));
    expect(arrived.single.$1, pubKeyToHex(aPub));
    // Pathfinder files the copy on its way and the arrival under one id
    // (SW-2): the fingerprint of the payload, which every copy of one
    // packet carries.
    expect(passing, hasLength(1));
    expect(
      arrived.single.$2,
      payloadFingerprint(passing.single),
      reason: 'one packet, one id, whichever of its copies came',
    );
    expect(arrived.single.$2, payloadFingerprint(dmLastCopy.sublist(2)));
  });

  test('RA-7: a DM they send again is a new packet: its own arrival, with '
      'another id', () async {
    await connect();
    await radioOpens(resentFirst);
    await radioOpens(resentSecond);

    expect(arrived, hasLength(2));
    expect(arrived[0].$2, isNot(arrived[1].$2));
  });
}
