import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';

// Review, 2026-12-17: a list of tries arrived (a MeshTrax ACK's
// tries_arrived, a DM's got_tries) has a bit for each of tries 0 to 31. The
// receiver sets none for a try of 32 or more. A receiver before this one
// masked the number to 32 bits, so the sender reads bit n as naming its try
// n only when no try n + 32k of that message went too; otherwise the bit
// names nothing. The keys are the simulation keys of
// passing_copy_connector_test.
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

  /// The MeshTrax ACKs handed to the radio.
  List<DirectAck> get acks => [
    for (final f in frames)
      if (f.length > 4 &&
          f[0] == cmdSendRawPacket &&
          (f[2] >> 2) & 0x0F == payloadTypeGRPDATA)
        if (MeshTraxPacket.open(
              secret,
              f.sublist(4 + (f[3] & 0x3F) * ((f[3] >> 6) + 1)),
            )
            case final o? when o.dataType == dataTypeMeshTraxAck)
          DirectAck.decode(unframeDirect(o.blob)!.message)!,
  ];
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

Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(bPub);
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
  w.add(utf8.encode('B'));
  return w.toBytes();
}

Uint8List _contactFrame() {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(aPub);
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0xFF);
  w.add(Uint8List(maxPathSize));
  w.add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

/// Try [tryNumber] of A's MeshTrax DM 41, flooded through A277.
Uint8List _dmFromA(int tryNumber) => Uint8List.fromList([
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
    dataType: dataTypeMeshTraxDm,
    blob: frameDirect(
      DirectMessage(
        number: 41,
        tryNumber: tryNumber,
        time: 1796170000,
        packing: textPlain,
        text: Uint8List.fromList(utf8.encode('from A')),
      ).encode(),
      senderSortsAbove: false,
      version: directVersion1,
    ),
  ),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the sender reads a bit', () {
    test('as its try n when no try n + 32k went', () {
      expect(MeshCoreConnector.bitNamesTry(1, {0, 1, 2}), isTrue);
      expect(MeshCoreConnector.bitNamesTry(0, {0}), isTrue);
    });

    test('as naming nothing when a try n + 32k went too', () {
      expect(MeshCoreConnector.bitNamesTry(1, {1, 33}), isFalse);
      expect(MeshCoreConnector.bitNamesTry(0, {0, 64}), isFalse);
      expect(MeshCoreConnector.bitNamesTry(5, {1, 37}), isFalse);
    });

    test('a try of 32 or more is named by no bit', () {
      expect(MeshCoreConnector.bitNamesTry(33, {33}), isFalse);
    });
  });

  group('the receiver', () {
    late _Connector c;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      PrefsManager.reset();
      await PrefsManager.initialize();
      AppDatabase.useInMemoryForTesting();
      c = _Connector()..meshTraxFloodAnswerWaitMs = 0;
      c.handleFrameForTest(_deviceInfo());
      c.handleFrameForTest(_selfInfo());
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await c.getContacts();
      c.handleFrameForTest(
        Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]),
      );
      c.handleFrameForTest(_contactFrame());
      c.handleFrameForTest(
        Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
      );
      await c.preparePassingCopiesForTest();
    });

    tearDown(() => c.dispose());

    Future<void> acks(int count) async {
      for (var i = 0; i < 60 && c.acks.length < count; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }

    test(
      'sets no bit for a try of 33: its ACK names the try by itself',
      () async {
        c.handleFrameForTest(_dmFromA(33));
        await acks(1);

        expect(c.acks.single.tryNumber, 33);
        expect(c.acks.single.triesArrived, 0, reason: 'not bit 1');
      },
    );

    test('try 1, then try 33: the ACK of 33 lists try 1 only', () async {
      c.handleFrameForTest(_dmFromA(1));
      await acks(1);
      c.handleFrameForTest(_dmFromA(33));
      await acks(2);

      expect(c.acks.map((a) => a.tryNumber), [1, 33]);
      expect(c.acks.last.triesArrived, 1 << 1);
    });
  });
}
