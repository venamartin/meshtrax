import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/passing_copy.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// DM rules, section 3 (owner, 2026-12-16): every ACK this radio sends is
// listened for, the radio's own ACK of a standard DM or room post and the
// app's second ACK of one included. A routed ACK heard passed on counts as
// carried in its first repeater's record; listened for and not heard, as not
// heard. The radio's own ACK goes on the route the radio stores to them, so
// its first repeater is that route's first. A flooded ACK is listened for
// any repeater's copy: heard, it proves that repeater as any echo of a flood
// does, and stays out of the record (Change 1). It is only learned from: the
// radio's own ACK is never sent again. A standard DM or room post they send
// again counts for nothing.
//
// The keys and packets are the firmware's own, as in second_ack_test. The
// routes are links of the owner's real mesh (Pathfinder's file of it): the
// radio's stored route back to A is BEEF,AD77,A277; Pathfinder's other is
// 5B98,A277; F5EE is one of this radio's outgoing repeaters.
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
// The secret A and B share.
final secret = _hex(
  '6AE94F988F1088625142CA4FC203441B0FCB04CFAB09C1519DE71CA518911707',
);

/// A's DM "hello B": BEEF's copy, the one the radio opens itself.
final dmLastCopy = _hex('0A40E7C33A54219B42238925027937BB7F0A51F893E3');

/// The same DM by flood: A277 heard A, AD77 passed it on.
final dmFlood = Uint8List.fromList([
  0x09,
  0x42,
  0xA2,
  0x77,
  0xAD,
  0x77,
  ...dmLastCopy.sublist(2),
]);

/// A's room post: BEEF's copy.
final roomLastCopy = _hex(
  '0A40E7C3BAF83AF36DB76A1C352D65DAD2E4D40135C72967AF4E0916A707DDA7F31DC5FA8F49',
);

/// One DM of A's sent twice (attempts 0 and 1), each BEEF's copy.
final sentFirst = _hex(
  '0A40E7C393761A4A07DC0918917FCB35FAED48C03AC74A7423DA8746EFCDAD090FFF9B5C3935',
);
final sentAgain = _hex(
  '0A40E7C3107AD378CE640B4D4963FBCC6609D301A6EF4A7423DA8746EFCDAD090FFF9B5C3935',
);

final stored = _hex('BEEFAD77A277');
final pf1 = PathSelection(
  pathBytes: stored,
  hopCount: 3,
  hashSize: 2,
  useFlood: false,
);
final pf2 = PathSelection(
  pathBytes: _hex('5B98A277'),
  hopCount: 2,
  hashSize: 2,
  useFlood: false,
);

class _Connector extends MeshCoreConnector {
  final sent = <Uint8List>[];

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    // MeshTrax's own packets (group data) have their own tests.
    if (data.length > 2 &&
        data[0] == cmdSendRawPacket &&
        (data[2] >> 2) & 0x0F == payloadTypeGRPDATA) {
      return;
    }
    sent.add(data);
  }

  @override
  Future<Uint8List?> exportPrivateKey() async => bPrivateExport;

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async => null;

  /// The ACKs the app handed the radio to send.
  List<Uint8List> get acks =>
      sent.where((f) => f.isNotEmpty && f[0] == cmdSendRawPacket).toList();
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
  f[81] = 1;
  return f;
}

/// Contact A as the radio holds it, with the stored route back.
Uint8List _contactFrame(int type) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(aPub);
  w.addByte(type);
  w.addByte(0);
  w.addByte(0x43);
  w.add(Uint8List(maxPathSize)..setRange(0, stored.length, stored));
  w.add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _rxLog(List<int> packet) =>
    Uint8List.fromList([pushCodeLogRxData, 0x30, 0xEC, ...packet]);

/// The ACK the radio sends for the message in [packet] (as logged): for a
/// DM its hash and attempt byte, then a random byte of the radio's own; for
/// a room post its 4-byte hash.
Uint8List _radiosAck(Uint8List packet) {
  final hops = PathHelper.pathLenHops(packet[1]);
  final copy = PassingCopyOpener(privateKey: bPrivateExport, selfKey: bPub)
      .openAny(
        flood: packet[0] & 0x03 == 0x01,
        pathLenRaw: packet[1],
        pathBytes: packet.sublist(2, 2 + hops * 2),
        payload: packet.sublist(2 + hops * 2),
        contactKeys: [aPub],
      )!;
  if (copy.ack.length <= 4) return Uint8List.fromList(copy.ack);
  return Uint8List.fromList([...copy.ack.sublist(0, 5), 0x5A]);
}

/// BEEF passing on the radio's own ACK [ack] on the stored route: AD77 and
/// A277 still to go.
Uint8List _radiosAckPassedOnByBeef(Uint8List ack) =>
    _rxLog([(payloadTypeACK << 2) | 0x02, 0x42, ...stored.sublist(2), ...ack]);

/// The radio's own ACK of a flooded DM: its path back to A (the way the DM
/// came, A277,AD77) with the ACK inside, sealed for A, as a flood that
/// [repeater] passed on first.
Uint8List _radiosFloodAckPassedOnBy(String repeater, Uint8List ack) => _rxLog([
  (payloadTypePATH << 2) | 0x01,
  0x41,
  ..._hex(repeater),
  aPub[0],
  bPub[0],
  ...PassingCopyOpener.encryptThenMac(secret, [
    0x42, 0xA2, 0x77, 0xAD, 0x77, //
    payloadTypeACK, ...ack.sublist(0, 4),
  ]),
]);

/// The app's ACK frame [frame] (as handed to the radio) on a route of
/// [hops] repeaters, as its first repeater passes it on. A MULTIPART ACK
/// goes on as the plain ACK inside it (MeshCore Mesh.cpp
/// forwardMultipartDirect), unless [asSent]: a repeater set to send an
/// extra ACK sends a MULTIPART like it first.
Uint8List _passedOnByFirst(Uint8List frame, int hops, {bool asSent = false}) {
  final payload = frame.sublist(4 + hops * 2);
  final plain = !asSent && (frame[2] >> 2) & 0x0F == payloadTypeMULTIPART;
  return _rxLog([
    plain ? (payloadTypeACK << 2) | (frame[2] & 0x03) : frame[2],
    0x40 | (hops - 1),
    ...frame.sublist(6, 4 + hops * 2),
    ...plain ? payload.sublist(1) : payload,
  ]);
}

String _hexOf(PathSelection route) => route.useFlood
    ? 'flood'
    : PathHelper.formatPathHex(route.pathBytes, stride: route.hashSize);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late List<(String, bool?)> passedOn;
  late List<String> notPassedOn;

  Future<void> connect({int type = advTypeChat}) async {
    final settings = AppSettingsService();
    await settings.setPathGraphEnabled(true);
    c = _Connector()
      ..initialize(
        retryService: MessageRetryService(),
        appSettingsService: settings,
      );
    c.graphRouteCandidates = (_, {oneChanceFor}) => [pf1, pf2];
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
    passedOn = [];
    notPassedOn = [];
    // No default for [counts]: the connector says it every time.
    c.onOwnCopyPassedOn = (contact, route, {bool? counts, number, tryNumber}) =>
        passedOn.add((_hexOf(route), counts));
    c.onAckNotPassedOn = (contact, route) => notPassedOn.add(_hexOf(route));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  tearDown(() => c.dispose());

  /// A flood [repeater] passed on: this radio hears it, so its pass-on of
  /// a packet of mine can be listened for.
  void heard(String repeater) => c.handleFrameForTest(
    _rxLog([
      (payloadTypeGRPDATA << 2) | 0x01,
      0x41,
      ..._hex(repeater),
      ...List.filled(24, 0x07),
    ]),
  );

  Future<List<Uint8List>> acks(int count) async {
    for (var i = 0; i < 60 && c.acks.length < count; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return c.acks;
  }

  group("the radio's own ACK of a standard DM", () {
    test('RAP-1: heard passed on by BEEF, the first repeater of the route '
        'the radio stores: carried in BEEF\'s record', () async {
      await connect();
      heard('BEEF');
      c.handleFrameForTest(_rxLog(dmLastCopy));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      c.handleFrameForTest(_radiosAckPassedOnByBeef(_radiosAck(dmLastCopy)));

      expect(passedOn, [('BEEF,AD77,A277', true)]);
      expect(notPassedOn, isEmpty);
    });

    test('RAP-2: listened for and not heard: not heard, and the app never '
        'sends it again', () async {
      await connect();
      heard('BEEF');
      c.handleFrameForTest(_rxLog(dmLastCopy));
      await Future<void>.delayed(const Duration(seconds: 8));

      // The radio's ACK; then the MeshTrax ACK this phone sends back for the
      // standard DM, which goes the chooser's way too, BEEF,AD77,A277, and
      // is listened for as every ACK is (section 4, "Its way").
      expect(notPassedOn, ['BEEF,AD77,A277', 'BEEF,AD77,A277']);
      expect(passedOn, isEmpty);
      expect(
        c.acks.where((f) => f[2] == (payloadTypeACK << 2) | 0x02),
        isEmpty,
        reason: "the radio's own ACK is only learned from",
      );
    });

    test('RAP-3: BEEF not heard here lately: not listened for, its silence '
        'says nothing', () async {
      await connect();
      c.handleFrameForTest(_rxLog(dmLastCopy));
      await Future<void>.delayed(const Duration(seconds: 8));

      expect(notPassedOn, isEmpty);
    });

    test('RAP-3b: BEEF not heard here lately, heard passing it on all the '
        'same: proved, outside the record', () async {
      await connect();
      c.handleFrameForTest(_rxLog(dmLastCopy));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      c.handleFrameForTest(_radiosAckPassedOnByBeef(_radiosAck(dmLastCopy)));

      expect(passedOn, [('BEEF,AD77,A277', false)]);
    });

    test('RAP-5: a DM that came by flood: the radio\'s ACK floods, and F5EE '
        'heard passing it on is proved, outside the record', () async {
      await connect();
      final echoes = <String>[];
      c.onOwnAckEcho = (ack, path, stride) =>
          echoes.add(PathHelper.formatPathHex(path, stride: stride));
      c.handleFrameForTest(_rxLog(dmFlood));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      c.handleFrameForTest(
        _radiosFloodAckPassedOnBy('F5EE', _radiosAck(dmFlood)),
      );

      // One hook for every flooded ACK copy of mine (review, 2026-12-17):
      // it proves F5EE without taking it for heard.
      expect(echoes, ['F5EE'], reason: 'an echo of a flood proves F5EE');
      expect(passedOn, isEmpty, reason: 'and stays out of the record');
      expect(notPassedOn, isEmpty);
    });

    test('RAP-5b: a DM that came by flood, its ACK heard passed on by '
        'nobody: nothing held against any repeater', () async {
      await connect();
      c.handleFrameForTest(_rxLog(dmFlood));
      await Future<void>.delayed(const Duration(seconds: 8));

      expect(notPassedOn, isEmpty);
    });

    test('RAP-7: they send it again: that says nothing of the ACK before; '
        'the ACK of the new packet is listened for as its own', () async {
      await connect();
      var lost = 0;
      c.onMeshTraxAckLost = (
        contact,
        route, {
        required number,
        required tryNumber,
      }) => lost++;
      heard('BEEF');
      c.handleFrameForTest(_rxLog(sentFirst));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      c.handleFrameForTest(_radiosAckPassedOnByBeef(_radiosAck(sentFirst)));
      c.handleFrameForTest(_rxLog(sentAgain));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      c.handleFrameForTest(_radiosAckPassedOnByBeef(_radiosAck(sentAgain)));
      await Future<void>.delayed(const Duration(seconds: 2));

      expect(passedOn, [('BEEF,AD77,A277', true), ('BEEF,AD77,A277', true)]);
      expect(notPassedOn, isEmpty);
      expect(lost, 0);
    });
  });

  group("the radio's own ACK of a room post", () {
    test('RAP-4: heard passed on by BEEF: carried in BEEF\'s record', () async {
      await connect(type: advTypeRoom);
      heard('BEEF');
      c.handleFrameForTest(_rxLog(roomLastCopy));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      c.handleFrameForTest(_radiosAckPassedOnByBeef(_radiosAck(roomLastCopy)));

      expect(passedOn, [('BEEF,AD77,A277', true)]);
    });

    test('RAP-4b: listened for and not heard: not heard', () async {
      await connect(type: advTypeRoom);
      heard('BEEF');
      c.handleFrameForTest(_rxLog(roomLastCopy));
      await Future<void>.delayed(const Duration(seconds: 8));

      expect(notPassedOn, ['BEEF,AD77,A277']);
    });
  });

  group("the app's second ACK of a standard DM", () {
    // Owner, 2026-12-18: no packet twice. A standard ACK cannot be made a
    // new packet, so it goes once.
    test('RAP-6: 5B98 heard here and not heard passing it on: sent once, '
        'then not heard', () async {
      await connect();
      heard('5B98');
      c.handleFrameForTest(_rxLog(dmLastCopy));
      final first = (await acks(1)).single;
      expect(_hexOf(pf2), '5B98,A277');
      expect(first.sublist(4, 8), pf2.pathBytes, reason: 'on 5B98,A277');
      await Future<void>.delayed(const Duration(seconds: 8));

      expect(c.acks, [first],
          reason: 'a standard ACK sent again would be the same bytes');
      expect(notPassedOn, ['5B98,A277']);
    });

    test('RAP-6b: heard passed on by 5B98, as a repeater set to send an extra '
        'ACK passes it on: carried in 5B98\'s record', () async {
      await connect();
      heard('5B98');
      c.handleFrameForTest(_rxLog(dmLastCopy));
      final first = (await acks(1)).single;
      c.handleFrameForTest(_passedOnByFirst(first, 2, asSent: true));

      expect(passedOn, [('5B98,A277', true)]);
    });

    // Simulator, 2026-12-17: A277 passed Ann's MULTIPART second ACK on
    // 0.9 s after it went, as the plain ACK inside it; the app took that
    // for no pass-on, sent it once more for nothing, and held "not heard"
    // against A277.
    test('RAP-6c: heard passed on by 5B98 as the plain ACK inside it: '
        'carried in 5B98\'s record, and not sent again', () async {
      await connect();
      heard('5B98');
      c.handleFrameForTest(_rxLog(dmLastCopy));
      final first = (await acks(1)).single;
      expect((first[2] >> 2) & 0x0F, payloadTypeMULTIPART);
      c.handleFrameForTest(_passedOnByFirst(first, 2));
      await Future<void>.delayed(const Duration(seconds: 8));

      expect(passedOn, [('5B98,A277', true)]);
      expect(c.acks, [first], reason: 'its pass-on was heard');
      expect(notPassedOn, isEmpty);
    });
  });
}
