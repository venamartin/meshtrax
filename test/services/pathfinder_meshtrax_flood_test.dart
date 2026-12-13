import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';
import 'package:drift/native.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:path_graph/path_graph.dart' show RouteResult;

// Audit, 2026-11-28: a flooded MeshTrax DM that was delivered taught
// Pathfinder nothing. The radio sends no path reply for one, and the path
// its ACK names was kept for a radio event that never comes; the echo of
// the flood went to the retry ladder only. So a doorstep shut by failures
// stayed shut after a flood got through (the fixes of 2026-09-25, 10-14,
// 10-16 and 10-17, lost for MeshTrax contacts). The keys are the
// simulation keys of passing_copy_connector_test.
Uint8List _hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2) int.parse(s.substring(i, i + 2), radix: 16),
]);

final aPub = _hex('C36D3E093B444308FFFFB22761C81E6083FAE25E13ACB21E58101A3A315D688F');
final bPub = _hex('E7A1BD85D5BBFAED3993642E929D8147370FA489F3D7E6DFB3A482332E01ACE3');
final bPrivateExport = _hex(
  'B858735F5199592E891F93AF8A0BF28D09863C220B4A5D49F38A84D7D776576B'
  '9DC78FB0C1780A36F11825D1D1D4459BFAE1C107EA24B10C997317C716C7A8F5',
);
final secret =
    _hex('6AE94F988F1088625142CA4FC203441B0FCB04CFAB09C1519DE71CA518911707');
// B's stored route to A.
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

  /// MeshTrax's own packets handed to the radio.
  List<Uint8List> get ours => frames
      .where((f) =>
          f.length > 2 &&
          f[0] == cmdSendRawPacket &&
          (f[2] >> 2) & 0x0F == payloadTypeGRPDATA)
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

Uint8List _contactFrame({bool route = true}) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(aPub);
  w.addByte(advTypeChat);
  w.addByte(0);
  if (route) {
    w.addByte(0x43); // 3 hops, 2 bytes each
    w.add(Uint8List(maxPathSize)..setRange(0, routeToA.length, routeToA));
  } else {
    w.addByte(0xFF);
    w.add(Uint8List(maxPathSize));
  }
  w.add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _rxLog(List<int> packet) =>
    Uint8List.fromList([pushCodeLogRxData, 0x30, 0xEC, ...packet]);

/// A MeshTrax ACK from A to B, flooded through A277.
Uint8List _ackFromA({
  int number = 0,
  int tryNumber = 0,
  int? triesArrived,
  List<int>? cameBy,
  int cameByHops = 0,
}) =>
    _rxLog([
  (payloadTypeGRPDATA << 2) | 0x01,
  0x41, 0xA2, 0x77,
  ...MeshTraxPacket.seal(
    secret,
    toByte: bPub[0],
    fromByte: aPub[0],
    dataType: dataTypeMeshTraxAck,
    blob: frameDirect(
      DirectAck(
        number: number,
        tryNumber: tryNumber,
        triesArrived: triesArrived ?? 1 << tryNumber,
        cameBy: cameBy,
        cameByHops: cameByHops,
      ).encode(),
      senderSortsAbove: false,
    ),
  ),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  test('the way a delivered MeshTrax flood took, by its ACK, proves both '
      'doorsteps and leads', () async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    final settings = AppSettingsService();
    await settings.setPathGraphEnabled(true);
    final retry = MessageRetryService();
    addTearDown(retry.dispose);
    final c = _Connector()
      ..initialize(retryService: retry, appSettingsService: settings);
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo());
    final service = PathGraphService();
    await service.start(c, openDatabase: (_) => NativeDatabase.memory());
    addTearDown(service.stop);
    for (var i = 0; i < 100 && service.graph?.selfPubkey == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final graph = service.graph!;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame(route: false));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    final a = c.contacts.single;
    await c.preparePassingCopiesForTest();
    final key = a.publicKeyHex;

    // A is on MeshTrax (their hello, a flood through A277).
    c.handleFrameForTest(_ackFromA());
    await settle();

    // Their hello's way, turned round, would lead: this one is flooded.
    await c.sendMessage(a, 'which way', floodFirst: true);
    for (var i = 0; i < 150 && c.ours.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await settle();
    final frame = c.ours.single;
    expect(frame[1], 1, reason: 'a flood');
    final dm = DirectMessage.decode(
        unframeDirect(MeshTraxPacket.open(secret, frame.sublist(4))!.blob)!
            .message)!;

    // Their ACK: my flood came to them by BEEF then 1000.
    c.handleFrameForTest(
        _ackFromA(number: dm.number, cameBy: _hex('BEEF1000')));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final msg = (await c.loadMessagesFor(a))
        .singleWhere((m) => m.isOutgoing && m.text == 'which way');
    expect(msg.status, MessageStatus.delivered);

    final mine = graph.egressCandidates();
    final theirs = graph.ingressCandidates(key);
    expect(mine.where((x) => x.repeaterHash == 'BEEF' && x.proven), isNotEmpty,
        reason: 'BEEF passed my flood on first: it heard me');
    expect(theirs.where((x) => x.repeaterHash == '1000' && x.proven),
        isNotEmpty,
        reason: '1000 was the last repeater of a flood that reached them');
    expect(graph.findPath(key), isA<RouteResult>(),
        reason: 'BEEF heard me and 1000 reached them: a route between');
  });

  test('the echo of a flooded MeshTrax DM of mine proves the repeater that '
      'passed it on, with no ACK at all', () async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    final settings = AppSettingsService();
    await settings.setPathGraphEnabled(true);
    final retry = MessageRetryService();
    addTearDown(retry.dispose);
    final c = _Connector()
      ..initialize(retryService: retry, appSettingsService: settings);
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo());
    final service = PathGraphService();
    await service.start(c, openDatabase: (_) => NativeDatabase.memory());
    addTearDown(service.stop);
    for (var i = 0; i < 100 && service.graph?.selfPubkey == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final graph = service.graph!;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame(route: false));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    final a = c.contacts.single;
    await c.preparePassingCopiesForTest();
    c.handleFrameForTest(_ackFromA());
    await settle();

    await c.sendMessage(a, 'anyone there', floodFirst: true);
    for (var i = 0; i < 150 && c.ours.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await settle();
    final frame = c.ours.single;
    expect(frame[1], 1, reason: 'a flood');
    expect(graph.egressCandidates().where((x) => x.proven), isEmpty);

    // BEEF passes my flood on, and my radio hears it.
    c.handleFrameForTest(_rxLog([
      (payloadTypeGRPDATA << 2) | 0x01, 0x41, 0xBE, 0xEF, ...frame.sublist(4),
    ]));
    await settle();
    expect(
        graph.egressCandidates().where((x) => x.repeaterHash == 'BEEF' && x.proven),
        isNotEmpty,
        reason: 'BEEF heard me');
  });

  // Review, 2026-11-29: nothing checked that a routed MeshTrax packet
  // reaches Pathfinder as one addressed to its first repeater alone.
  test('a routed MeshTrax packet of theirs leaves their other doorsteps as '
      'they were', () async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    final settings = AppSettingsService();
    await settings.setPathGraphEnabled(true);
    final retry = MessageRetryService();
    addTearDown(retry.dispose);
    final c = _Connector()
      ..initialize(retryService: retry, appSettingsService: settings);
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo());
    final service = PathGraphService();
    await service.start(c, openDatabase: (_) => NativeDatabase.memory());
    addTearDown(service.stop);
    for (var i = 0; i < 100 && service.graph?.selfPubkey == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final graph = service.graph!;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame(route: false));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    final key = c.contacts.single.publicKeyHex;
    await c.preparePassingCopiesForTest();

    // Two floods of theirs, heard first by A277.
    c.handleFrameForTest(_ackFromA(number: 5));
    c.handleFrameForTest(_ackFromA(number: 6));
    await settle();
    double weight(String hash) => graph
        .ingressCandidates(key)
        .firstWhere((x) => x.repeaterHash == hash)
        .weight;
    final before = weight('A277');

    // A routed packet of theirs, at the end of its route C0DE, 1000.
    c.handleFrameForTest(_rxLog([
      (payloadTypeGRPDATA << 2) | 0x02,
      0x40,
      ...MeshTraxPacket.seal(
        secret,
        toByte: bPub[0],
        fromByte: aPub[0],
        dataType: dataTypeMeshTraxAck,
        blob: frameDirect(
          DirectAck(number: 7, route: _hex('C0DE1000')).encode(),
          senderSortsAbove: false,
        ),
      ),
    ]));
    await settle();
    expect(weight('C0DE'), greaterThan(0), reason: 'C0DE heard them');
    expect(weight('A277'), closeTo(before, 1e-6),
        reason: 'A277 was not asked to carry it');
  });
}
