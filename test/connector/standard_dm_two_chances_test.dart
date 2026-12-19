import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';

// DM rules, section 1, "Two chances": their phone opens a standard DM on its
// way too, while their MeshTrax runs. So a standard DM has two chances only
// when they are known to run MeshTrax, have not been found with their
// MeshTrax off, the DM with its route fits in the 173 bytes their radio
// hands their phone (decided for each route), and their key does not start
// with the same byte as this radio's. Otherwise only their radio opens it,
// from its last repeater's copy: one chance, and its delivery shows that
// repeater is theirs (where a route may end). A MeshTrax DM's delivery
// shows no end: their phone opens any copy it hears.
//
// B's stored route to A is BEEF,AD77,A277 (links of the owner's real mesh);
// a route of four repeaters is 8 bytes. The keys are the simulation keys of
// passing_copy_connector_test; the other contacts' keys are made up.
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
final secret = _hex(
  '6AE94F988F1088625142CA4FC203441B0FCB04CFAB09C1519DE71CA518911707',
);

/// On MeshTrax, but found with their MeshTrax off.
final nPub = Uint8List.fromList(List.generate(32, (i) => 0x3C + i));

/// On MeshTrax, with a key that starts with this radio's byte, E7.
final ePub = Uint8List.fromList([0xE7, ...List.generate(31, (i) => 0x51 + i)]);

/// Not known to run MeshTrax.
final zPub = Uint8List.fromList(List.generate(32, (i) => 0x6A + i));

// B's stored route to each contact.
final routeToA = _hex('BEEFAD77A277');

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

  @override
  Future<Uint8List?> exportPrivateKey() async => bPrivateExport;

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async => null;

  List<Uint8List> get firmwareDms =>
      frames.where((f) => f[0] == cmdSendTxtMsg).toList();

  List<Uint8List> get ours => frames
      .where(
        (f) =>
            f.length > 2 &&
            f[0] == cmdSendRawPacket &&
            (f[2] >> 2) & 0x0F == payloadTypeGRPDATA,
      )
      .toList();
}

Uint8List _u32(int v) =>
    (ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List();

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

Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(bPub);
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(_u32(910525));
  w.add(_u32(62500));
  w.add([7, 5]);
  w.add(utf8.encode('B'));
  return w.toBytes();
}

Uint8List _contactFrame(Uint8List key, String name) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(key);
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0x43); // 3 hops, 2 bytes each
  w.add(Uint8List(maxPathSize)..setRange(0, routeToA.length, routeToA));
  w.add(Uint8List(maxNameSize)..setRange(0, name.length, name.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

/// A MeshTrax ACK from A to B of my DM [number], flooded through A277.
Uint8List _ackFromA({int number = 0}) => Uint8List.fromList([
  pushCodeLogRxData,
  0x30,
  0xEC,
  (payloadTypeGRPDATA << 2) | 0x01,
  0x41,
  0xA2,
  0x77,
  ...MeshTraxPacket.seal(
    secret,
    toByte: bPub[0],
    fromByte: aPub[0],
    dataType: dataTypeMeshTraxAck,
    blob: frameDirect(
      DirectAck(number: number, tryNumber: 0, triesArrived: 1).encode(),
      senderSortsAbove: false,
    ),
  ),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final aKey = pubKeyToHex(aPub);
  final nKey = pubKeyToHex(nPub);
  final eKey = pubKeyToHex(ePub);

  late _Connector c;
  late MessageRetryService retry;

  Contact named(String name) => c.contacts.singleWhere((x) => x.name == name);

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 150 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await settle();
  }

  /// A connector as the app starts one, with [prefs] already saved.
  Future<void> start(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    retry = MessageRetryService();
    c = _Connector()..initialize(retryService: retry);
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo());
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 4, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame(aPub, 'A'));
    c.handleFrameForTest(_contactFrame(nPub, 'N'));
    c.handleFrameForTest(_contactFrame(ePub, 'E'));
    c.handleFrameForTest(_contactFrame(zPub, 'Z'));
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    await c.preparePassingCopiesForTest();
  }

  tearDown(() => retry.dispose());

  group('TT-1: standardDmHasTwoChances', () {
    setUp(
      () => start({
        'meshtrax_contacts': [aKey, nKey, eKey],
        'meshtrax_not_answering': [
          '$nKey:${DateTime.now().millisecondsSinceEpoch}',
        ],
      }),
    );

    bool twoChances(String name, int textBytes, {int attempt = 0}) =>
        c.standardDmHasTwoChances(
          named(name),
          textBytes: textBytes,
          routeBytes: 8,
          attempt: attempt,
        );

    test('on MeshTrax, 139 text bytes on a route of 8 bytes: 158 bytes, '
        'inside the 173 their radio hands their phone, two chances', () {
      expect(txtMsgPacketBytes(139, hops: 8), 158);
      expect(twoChances('A', 139), isTrue);
    });

    test('140 text bytes make 174, one over: one chance', () {
      expect(txtMsgPacketBytes(140, hops: 8), 174);
      expect(twoChances('A', 139), isTrue);
      expect(twoChances('A', 140), isFalse);
    });

    test(
      'a fifth try carries two bytes more: 137 still fits, 138 does not',
      () {
        expect(twoChances('A', 137, attempt: 4), isTrue);
        expect(twoChances('A', 138, attempt: 4), isFalse);
      },
    );

    test('a contact not known to run MeshTrax: one chance', () {
      expect(twoChances('A', 20), isTrue);
      expect(twoChances('Z', 20), isFalse);
    });

    test('found with their MeshTrax off: one chance', () {
      expect(twoChances('A', 20), isTrue);
      expect(c.meshTraxNotAnswering(nKey), isTrue);
      expect(twoChances('N', 20), isFalse);
    });

    test('their key starts with this radio\'s byte: their phone leaves the '
        'DM to the radio, one chance', () {
      expect(twoChances('A', 20), isTrue);
      expect(ePub[0], bPub[0]);
      expect(twoChances('E', 20), isFalse);
    });
  });

  group('TT-2: a delivery says whether it shows the end', () {
    /// What each delivery told Pathfinder: whether it shows the end. No
    /// default: the connector says it every time.
    late List<bool?> shown;

    void listen() {
      shown = [];
      c.onSendAttemptResult =
          (
            contact,
            route,
            delivered,
            tripMs,
            hopsHeard, {
            bool? showsEnd,
            number,
            tryNumber,
          }) {
            if (delivered) shown.add(showsEnd);
          };
    }

    /// Sends [text] to A as a standard DM, and their radio's ACK comes.
    Future<void> deliverStandard(String text) async {
      await c.sendMessage(named('A'), text);
      await until(() => c.firmwareDms.isNotEmpty);
      final dm = c.firmwareDms.single;
      final ts = ByteData.sublistView(dm, 3, 7).getUint32(0, Endian.little);
      final code = MessageRetryService.computeExpectedAckHash(
        ts,
        dm[2],
        text,
        bPub,
      );
      // The radio took it, routed, and then its ACK came.
      c.handleFrameForTest(
        Uint8List.fromList([respCodeSent, 0, ..._u32(code), ..._u32(3000)]),
      );
      await settle();
      c.handleFrameForTest(
        Uint8List.fromList([
          pushCodeSendConfirmed,
          ..._u32(code),
          ..._u32(600),
        ]),
      );
      await until(() => shown.isNotEmpty);
    }

    test('a standard DM to a contact not known to run MeshTrax: only their '
        'radio opened it, at its end, so it shows the end', () async {
      await start({});
      listen();
      await deliverStandard('hello');

      expect(shown, [true]);
    });

    test('a MeshTrax DM: their phone opens any copy it hears, so it shows no '
        'end', () async {
      await start({});
      c.handleFrameForTest(_ackFromA());
      listen();
      await c.sendMessage(named('A'), 'hello');
      await until(() => c.ours.isNotEmpty);
      final payload = c.ours.single.sublist(4 + routeToA.length);
      final dm = DirectMessage.decode(
        unframeDirect(MeshTraxPacket.open(secret, payload)!.blob)!.message,
      )!;
      c.handleFrameForTest(_ackFromA(number: dm.number));
      await until(() => shown.isNotEmpty);

      expect(shown, [false]);
    });

    test('a standard DM to a contact on MeshTrax, the user\'s Standard '
        'button on, that fits: two chances, so it shows no end', () async {
      await start({
        'meshtrax_contacts': [aKey],
        'meshtrax_standard_by_user': [aKey],
      });
      listen();
      await deliverStandard('hello');

      expect(shown, [false]);
    });

    test('the same with 158 text bytes, too long on its route for their '
        'phone: one chance, so it shows the end', () async {
      await start({
        'meshtrax_contacts': [aKey],
        'meshtrax_standard_by_user': [aKey],
      });
      listen();
      // Nothing Smaz can shrink.
      final text = List.generate(158, (i) => 'Q7#Z'[i % 4]).join();
      expect(
        txtMsgPacketBytes(158, hops: routeToA.length),
        greaterThan(heardPacketMaxBytes),
      );
      await deliverStandard(text);

      expect(shown, [true]);
    });
  });
}
