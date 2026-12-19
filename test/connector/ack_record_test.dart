import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_dm.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';

// DM rules, section 3, "Not heard passed on", and section 1, an outgoing
// repeater's record: a routed ACK of mine heard passed on counts as carried
// in its first repeater's record; listened for, with neither copy heard
// passed on, as not heard passing it on; a copy heard in the 30 seconds
// after its watch takes that back. Each packet counts once, and only when
// this radio could listen for its pass-on; a pass-on heard anyway still
// proves. The ACK goes on B's stored route back to A, BEEF,AD77,A277: links
// of the owner's real mesh. The keys are the simulation keys of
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
const sentAt = 1795046400;
// B's stored route back to A.
final routeBack = _hex('BEEFAD77A277');

/// A's DM to B, as its payload.
Uint8List _dm() {
  final text = MeshTraxDmText.pack('Are you at the trailhead yet?');
  return MeshTraxPacket.seal(
    secret,
    toByte: bPub[0],
    fromByte: aPub[0],
    dataType: dataTypeMeshTraxDm,
    blob: frameDirect(
      DirectMessage(
        number: 7,
        time: sentAt,
        packing: text.packing,
        text: text.bytes,
      ).encode(),
      senderSortsAbove: false,
    ),
  );
}

/// [payload] as a flood that has passed [path], heard at +12 dB.
Uint8List _flooded(Uint8List payload, String path) => Uint8List.fromList([
  pushCodeLogRxData,
  0x30,
  0xEC,
  (payloadTypeGRPDATA << 2) | 0x01,
  0x40 | (path.length ~/ 4),
  ..._hex(path),
  ...payload,
]);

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

/// BEEF passing on the routed ACK [first] (as handed to the radio): AD77
/// and A277 still to go.
Uint8List _passedOnByBeef(Uint8List first) => Uint8List.fromList([
  pushCodeLogRxData,
  0x30,
  0xEC,
  first[2],
  0x42,
  ...routeBack.sublist(2),
  ...first.sublist(4 + routeBack.length),
]);

String _hexOf(PathSelection route) => route.useFlood
    ? 'flood'
    : PathHelper.formatPathHex(route.pathBytes, stride: route.hashSize);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;

  /// Pathfinder told: a pass-on heard (and whether it counts in the record),
  /// and an ACK listened for that neither copy was heard passing on.
  late List<(String, bool?)> passedOn;
  late List<String> notPassedOn;

  Future<void> connect() async {
    c = _Connector()
      ..meshTraxFloodAnswerWaitMs = 0
      ..meshTraxPassOnWaitMs = 0
      ..meshTraxAckEchoWaitMs = 500;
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

  Future<List<Uint8List>> rawPackets(int count) async {
    for (var i = 0; i < 100 && c.rawPackets.length < count; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return c.rawPackets;
  }

  test('AR-1: a routed ACK listened for, neither copy heard passed on: '
      'not heard, told once, after the second copy\'s watch', () async {
    await connect();
    // The DM came through BEEF, the first repeater of the way back: it is
    // heard here, so its pass-on can be listened for.
    c.handleFrameForTest(_flooded(_dm(), 'BEEF'));
    await rawPackets(1);
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2), reason: 'once more, as a new packet');
    expect(notPassedOn, isEmpty, reason: 'the second copy is still watched');
    await Future<void>.delayed(const Duration(seconds: 4));

    expect(notPassedOn, ['BEEF,AD77,A277']);
    expect(passedOn, isEmpty);
  });

  test('AR-2: a copy heard 4 seconds after the watch, inside the 30, counts '
      'as carried', () async {
    await connect();
    c.handleFrameForTest(_flooded(_dm(), 'BEEF'));
    final first = (await rawPackets(1)).single;
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2));
    await Future<void>.delayed(const Duration(seconds: 4));
    c.handleFrameForTest(_passedOnByBeef(first));

    expect(passedOn, [
      ('BEEF,AD77,A277', true),
    ], reason: 'Pathfinder pairs it with the not heard it was told');
  });

  test('AR-3: a first repeater not heard here is not listened for: its '
      'silence says nothing', () async {
    await connect();
    // The DM came through A277: BEEF has not been heard here.
    c.handleFrameForTest(_flooded(_dm(), 'A277'));
    await rawPackets(1);
    await Future<void>.delayed(const Duration(seconds: 7));

    expect(c.rawPackets, hasLength(1));
    expect(notPassedOn, isEmpty);
  });

  test('AR-3b: a first repeater not heard here, heard passing it on all the '
      'same: proved, outside the record', () async {
    await connect();
    c.handleFrameForTest(_flooded(_dm(), 'A277'));
    final first = (await rawPackets(1)).single;
    c.handleFrameForTest(_passedOnByBeef(first));

    expect(passedOn, [('BEEF,AD77,A277', false)]);
  });

  test('AR-4: a flooded ACK nobody was heard passing on holds nothing '
      'against any repeater', () async {
    await connect();
    // Pathfinder has no route to A: a flooded DM is answered by flood.
    c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
    c.handleFrameForTest(_flooded(_dm(), 'BEEF'));
    final first = (await rawPackets(1)).single;
    expect(first[2] & 0x03, 0x01, reason: 'by flood');
    await Future<void>.delayed(const Duration(seconds: 4));

    expect(notPassedOn, isEmpty);
    expect(passedOn, isEmpty);
  });

  // Owner, 2026-12-18: no packet twice. The second copy is a new packet,
  // the same ACK marked a copy; its pass-on is known for this ACK's too.
  test('AR-5: both copies of one ACK, two packets, heard passed on: carried '
      'once, and the second copy only proves', () async {
    await connect();
    c.handleFrameForTest(_flooded(_dm(), 'BEEF'));
    final first = (await rawPackets(1)).single;
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2));
    final second = c.rawPackets[1];
    expect(second, isNot(first), reason: 'a new packet');
    c.handleFrameForTest(_passedOnByBeef(first));
    c.handleFrameForTest(_passedOnByBeef(second));

    expect(passedOn, [('BEEF,AD77,A277', true), ('BEEF,AD77,A277', false)]);
  });

  test('AR-5b: only the second copy heard passed on: carried, once',
      () async {
    await connect();
    c.handleFrameForTest(_flooded(_dm(), 'BEEF'));
    await rawPackets(1);
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2));
    c.handleFrameForTest(_passedOnByBeef(c.rawPackets[1]));
    await Future<void>.delayed(const Duration(seconds: 4));

    expect(passedOn, [('BEEF,AD77,A277', true)]);
    expect(notPassedOn, isEmpty, reason: 'its pass-on ended the watch');
  });
}
