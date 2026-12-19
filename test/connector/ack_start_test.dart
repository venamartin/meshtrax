import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_dm.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';

// DM rules, section 3, "They send it again": the ACK of the try before did
// not reach them, so the next ACK takes the first way again, once, while its
// first repeater may still start a route (section 1: the one in use, or
// proved it hears this radio after the one in use last did, and not
// silent). The repeaters are the owner's real mesh (Pathfinder's file of
// it): this radio's outgoing repeaters 1000 (heard here at -5 dB) and A277
// (+11 dB), and AA77, which both reach and which A hears. The keys are the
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
final secret = _hex(
  '6AE94F988F1088625142CA4FC203441B0FCB04CFAB09C1519DE71CA518911707',
);
const sentAt = 1795046400;
// B's stored route back to A.
final routeBack = _hex('BEEFAD77A277');

/// A's DM to B, try [tryNumber], routed on a route of six repeaters carried
/// as its ends only, so it says no way back.
Uint8List _dm(int tryNumber) {
  final text = MeshTraxDmText.pack('Are you at the trailhead yet?');
  return MeshTraxPacket.seal(
    secret,
    toByte: bPub[0],
    fromByte: aPub[0],
    dataType: dataTypeMeshTraxDm,
    blob: frameDirect(
      DirectMessage(
        number: 7,
        tryNumber: tryNumber,
        time: sentAt,
        route: _hex('AA77A277AD77BEEF'),
        routeHops: 6,
        packing: text.packing,
        text: text.bytes,
      ).encode(),
      senderSortsAbove: false,
    ),
  );
}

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
    sent.add(data);
  }

  @override
  Future<Uint8List?> exportPrivateKey() async => bPrivateExport;

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async => null;

  List<Uint8List> get rawPackets =>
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
  f[81] = 1; // 2-byte path hashes
  return f;
}

Uint8List _contactFrame() {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(aPub);
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0x43);
  w.add(Uint8List(maxPathSize)..setRange(0, routeBack.length, routeBack));
  w.add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

/// [payload] routed, with no repeater ahead, heard at +12 dB.
Uint8List _routed(Uint8List payload) => Uint8List.fromList([
  pushCodeLogRxData,
  0x30,
  0xEC,
  (payloadTypeGRPDATA << 2) | 0x02,
  0x40,
  ...payload,
]);

PathSelection _way(String hex, double est) => PathSelection(
  pathBytes: _hex(hex),
  hopCount: hex.length ~/ 4,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: est,
);

/// How the raw-send frame [frame] goes: its route as hex, or 'flood'.
String _wayOf(Uint8List frame) {
  if (frame[2] & 0x03 != 0x02) return 'flood';
  final hops = frame[3] & 0x3F;
  return frame
      .sublist(4, 4 + hops * 2)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join()
      .toUpperCase();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;

  Future<void> connect() async {
    c = _Connector()
      ..meshTraxFloodAnswerWaitMs = 0
      ..meshTraxPassOnWaitMs = 0;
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
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  tearDown(() => c.dispose());

  Future<List<Uint8List>> rawPackets(int count) async {
    for (var i = 0; i < 100 && c.rawPackets.length < count; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return c.rawPackets;
  }

  /// Try 0's ACK goes on Pathfinder's best, 1000,AA77; then they send the
  /// DM again, with Pathfinder's routes now [then] and a route allowed to
  /// start at a repeater when [mayStart] says so. Gives how try 1's ACK
  /// goes.
  Future<String> sentAgain(
    List<PathSelection> then,
    bool Function(String repeater) mayStart,
  ) async {
    await connect();
    var routes = [_way('1000AA77', 0.9), _way('A277AA77', 0.6)];
    c.graphRouteCandidates = (_, {oneChanceFor}) => routes;
    c.graphStartsRoutesNow = (_) => true;
    c.handleFrameForTest(_routed(_dm(0)));
    expect(_wayOf((await rawPackets(1)).single), '1000AA77');
    routes = then;
    c.graphStartsRoutesNow = mayStart;
    c.handleFrameForTest(_routed(_dm(1)));
    return _wayOf((await rawPackets(2))[1]);
  }

  test(
    'AS-1: they send it again, and 1000 may no longer start a route: the '
    "ACK takes the chooser's next way, A277,AA77, not 1000,AA77 again",
    () async {
      // A277 proved it hears this radio after 1000 last did, and took the
      // start: Pathfinder no longer starts a route at 1000.
      expect(
        await sentAgain([_way('A277AA77', 0.6)], (h) => h != '1000'),
        'A277AA77',
      );
    },
  );

  test('AS-2: they send it again, and 1000 may still start a route: the '
      'first way gets its second go', () async {
    expect(
      await sentAgain([
        _way('1000AA77', 0.9),
        _way('A277AA77', 0.6),
      ], (_) => true),
      '1000AA77',
    );
  });
}
