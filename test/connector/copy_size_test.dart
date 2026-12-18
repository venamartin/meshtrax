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

// Simulator, 2026-12-17 (QUICKFIX): the radio hands the app a packet it
// heard only when it fits the RX log frame (companion MyMesh.cpp logRxRaw:
// bytes + 3 <= 176). A routed packet's copy from its first repeater is the
// packet less one code (Mesh.cpp removeSelfFromPath). A try whose copy
// would be longer is not listened for: no silence of it says anything, and
// it is not sent again for one. Only a flood carries transport codes
// (MyMesh::sendFloodScoped); a routed packet never does (sendDirect). B's
// stored route to A is BEEF,AD77,A277,AA77 (and 1000 after it, for the
// five-hop case): repeaters of the owner's real mesh. The keys are the
// simulation keys of passing_copy_connector_test.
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
final route4 = _hex('BEEFAD77A277AA77');
final route5 = _hex('BEEFAD77A277AA771000');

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

  @override
  int calculateTimeout({
    required int pathLength,
    int messageBytes = 100,
    Contact? contact,
  }) => 60000;

  List<Uint8List> get firmwareDms =>
      frames.where((f) => f[0] == cmdSendTxtMsg).toList();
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

Uint8List _contactFrame(Uint8List route) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(aPub);
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0x40 | route.length ~/ 2); // 2 bytes a hop
  w.add(Uint8List(maxPathSize)..setRange(0, route.length, route));
  w.add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late MessageRetryService retry;
  final quietMs = MeshCoreConnector.radioQuietMs;

  /// A connector whose radio stores [route] to A, hearing BEEF.
  Future<void> start(Uint8List route) async {
    MeshCoreConnector.radioQuietMs = 0;
    SharedPreferences.setMockInitialValues({});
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
      Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame(route));
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    await c.preparePassingCopiesForTest();
    // A flood BEEF passed on: this radio hears BEEF.
    c.handleFrameForTest(
      Uint8List.fromList([
        pushCodeLogRxData, 0x30, 0xEC, (payloadTypeGRPDATA << 2) | 0x01, //
        0x41, 0xBE, 0xEF, ...List.filled(24, 0x07),
      ]),
    );
  }

  tearDown(() {
    MeshCoreConnector.radioQuietMs = quietMs;
    retry.dispose();
  });

  /// Sends [text] to A, a standard DM the radio takes on its route; then
  /// waits out its first repeater's watch.
  Future<void> sendAndWatch(String text) async {
    await c.sendMessage(c.contacts.single, text);
    for (var i = 0; i < 100 && c.firmwareDms.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final dm = c.firmwareDms.single;
    final ts = ByteData.sublistView(dm, 3, 7).getUint32(0, Endian.little);
    final code = MessageRetryService.computeExpectedAckHash(
      ts,
      dm[2],
      text,
      bPub,
    );
    c.handleFrameForTest(
      Uint8List.fromList([respCodeSent, 0, ..._u32(code), ..._u32(60000)]),
    );
    await Future<void>.delayed(const Duration(seconds: 4));
  }

  final text150 = List.generate(150, (i) => 'Q7#Z'[i % 4]).join();

  test('150 text bytes on a 4-hop route: its first repeater\'s copy is '
      '172 bytes, which the radio hands over, so it is listened for: not '
      'heard, it goes once more', () async {
    await start(route4);
    expect(standardDmPacketBytes(150, attempt: 0, routeBytes: 8) - 2, 172);
    await sendAndWatch(text150);

    expect(c.firmwareDms, hasLength(2));
  });

  test('the same on a 5-hop route: its copy would be 174 bytes, one over, '
      'so it is not listened for', () async {
    await start(route5);
    expect(
      standardDmPacketBytes(150, attempt: 0, routeBytes: 10) - 2,
      heardPacketMaxBytes + 1,
    );
    await sendAndWatch(text150);

    expect(
      c.firmwareDms,
      hasLength(1),
      reason: 'not sent again for a silence nobody could hear',
    );
  });

  test('a short one on the 5-hop route is listened for', () async {
    await start(route5);
    await sendAndWatch('are you there');

    expect(c.firmwareDms, hasLength(2));
  });
}
