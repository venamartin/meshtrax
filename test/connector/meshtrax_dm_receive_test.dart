import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_dm.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';
import 'package:traxshare/traxshare.dart';

// MeshTrax's own DM: a packet the other phone built, which the radio knows
// no channel for and only logs. The app opens it from any copy heard, stores
// it like any DM, and answers with MeshTrax's ACK on its own route to the
// sender. Bench, 2026-11-27, 920.000 MHz, through repeater A277: such a
// packet floods and routes, and both radios hand every copy to the app. The
// keys are the simulation keys of passing_copy_connector_test.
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
// A day ago: a claim over 30 days old is taken as a wrong clock and
// shown at its arrival (sanitizeSenderTimestamp).
final sentAt = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 86400;
const said = 'Are you at the trailhead yet?';
// B's stored route back to A.
final routeBack = _hex('BEEFAD77A277');

/// A's DM to B (A's key sorts below B's), as its payload.
Uint8List _dm({
  int number = 7,
  int tryNumber = 0,
  List<int>? route,
  List<int>? hears,
  List<int>? heardBy,
  int ackHeard = 0,
  int routeHops = 0,
  int version = directVersion0,
  bool readsVersion1 = false,
}) {
  final text = MeshTraxDmText.pack(said);
  return MeshTraxPacket.seal(
    secret,
    toByte: bPub[0],
    fromByte: aPub[0],
    dataType: dataTypeMeshTraxDm,
    blob: frameDirect(
      DirectMessage(
        number: number,
        tryNumber: tryNumber,
        time: sentAt,
        route: route,
        hears: hears,
        heardBy: heardBy,
        packing: text.packing,
        text: text.bytes,
        ackHeard: ackHeard,
        routeHops: routeHops,
      ).encode(),
      senderSortsAbove: false,
      version: version,
      readsVersion1: readsVersion1,
    ),
  );
}

/// [payload] as a flood that has passed [path].
Uint8List _flooded(Uint8List payload, String path) => Uint8List.fromList([
  (payloadTypeGRPDATA << 2) | 0x01,
  0x40 | (path.length ~/ 4),
  ..._hex(path),
  ...payload,
]);

class _Connector extends MeshCoreConnector {
  _Connector({this.keyExport = true});

  final bool keyExport;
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
  Future<Uint8List?> exportPrivateKey() async =>
      keyExport ? bPrivateExport : null;

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async => null;

  List<Uint8List> get rawPackets =>
      sent.where((f) => f.isNotEmpty && f[0] == cmdSendRawPacket).toList();
}

Uint8List _selfInfo(Uint8List pubKey) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(pubKey);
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

Uint8List _deviceInfo(int verCode) {
  final f = Uint8List(82);
  f[0] = respCodeDeviceInfo;
  f[1] = verCode;
  f[2] = 175;
  f[3] = 40;
  f.setRange(60, 67, utf8.encode('v1.18.0'));
  f[81] = 1; // 2-byte path hashes
  return f;
}

Uint8List _contactFrame(Uint8List pubKey, String name) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(pubKey);
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0x43); // 3 hops, 2 bytes each
  w.add(Uint8List(maxPathSize)..setRange(0, routeBack.length, routeBack));
  w.add(Uint8List(maxNameSize)..setRange(0, name.length, name.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

// Heard at +12 dB.
Uint8List _rxLog(Uint8List packet, {int snr = 0x30}) =>
    Uint8List.fromList([pushCodeLogRxData, snr & 0xFF, 0xEC, ...packet]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late Contact a;

  Future<void> connect({bool keyExport = true, int verCode = 14}) async {
    c = _Connector(keyExport: keyExport)
      ..meshTraxFloodAnswerWaitMs = 0
      ..meshTraxPassOnWaitMs = 0;
    c.handleFrameForTest(_deviceInfo(verCode));
    c.handleFrameForTest(_selfInfo(bPub));
    // SELF_INFO loads the contact cache, which replaces the list a moment
    // later: contacts fed before that are lost.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame(aPub, 'A'));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    a = c.contacts.single;
    await c.preparePassingCopiesForTest();
    // The radio's queue is read to its end: a DM the app opens is stored as
    // it comes, not after the backlog.
    c.handleFrameForTest(Uint8List.fromList([respCodeNoMoreMessages]));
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
      found = await c.loadMessagesFor(a);
      if (found.length >= atLeast) return found;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return found;
  }

  Future<List<Uint8List>> rawPackets(int count) async {
    for (var i = 0; i < 100 && c.rawPackets.length < count; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return c.rawPackets;
  }

  /// The ACK inside the raw-send frame [frame], which must be routed on the
  /// stored route back.
  DirectAck ackIn(Uint8List frame) {
    expect(frame.sublist(0, 4 + routeBack.length), [
      cmdSendRawPacket, 0, (payloadTypeGRPDATA << 2) | 0x02, 0x43, ...routeBack,
    ]);
    final payload = frame.sublist(4 + routeBack.length);
    expect(payload.sublist(0, 2), [aPub[0], bPub[0]], reason: 'to A, from B');
    final opened = MeshTraxPacket.open(secret, payload)!;
    expect(opened.dataType, dataTypeMeshTraxAck);
    final framed = unframeDirect(opened.blob)!;
    expect(framed.senderSortsAbove, isTrue, reason: "B's key sorts above A's");
    return DirectAck.decode(framed.message)!;
  }

  test('a flooded DM is stored and answered with our ACK on my route to them',
      () async {
    await connect();
    expect(c.runsMeshTrax(a.publicKeyHex), isFalse);
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));

    final m = (await rows()).single;
    expect(m.text, said);
    expect(m.isOutgoing, isFalse);
    expect(m.timestamp.millisecondsSinceEpoch, sentAt * 1000);
    expect(c.runsMeshTrax(a.publicKeyHex), isTrue);

    final ack = ackIn((await rawPackets(1)).single);
    expect(ack.number, 7);
    expect(ack.tryNumber, 0);
    expect(ack.triesArrived, 1);
    expect(ack.cameBy, _hex('A277'), reason: 'the repeaters the flood passed');
    expect(ack.level, 12);
    expect(ack.route, routeBack);
  });

  // Field, 2026-12-01: the ACK of a DM that arrived at once never got
  // back, and the DM was shown delivered 36 s later. Its first repeater is
  // listened for, as a DM's is: not heard passing it on, it goes once more,
  // as a new packet (owner, 2026-12-18: no packet twice).
  test('an ACK its first repeater is not heard passing on goes once more, '
      'as a new packet: the same ACK marked a copy', () async {
    await connect();
    // The DM came through BEEF, the first repeater of the way back: it is
    // heard here.
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'BEEF')));
    final first = (await rawPackets(1)).single;
    final ack = ackIn(first);
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2));
    expect(c.rawPackets[1], isNot(first),
        reason: 'a repeater that received the first drops the same bytes');
    final again = ackIn(c.rawPackets[1]);
    expect(ack.copy, 0);
    expect(again.copy, 1);
    expect((again..copy = 0).encode(), ack.encode(),
        reason: 'the same ACK otherwise');
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2), reason: 'once more, no more');
  });

  test('an ACK heard passed on goes once', () async {
    await connect();
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'BEEF')));
    final first = (await rawPackets(1)).single;
    // BEEF passes it on: AD77 and A277 still to go.
    c.handleFrameForTest(_rxLog(Uint8List.fromList([
      first[2],
      0x42,
      ...routeBack.sublist(2),
      ...first.sublist(4 + routeBack.length),
    ])));
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(1));
  });

  // Field, 2026-12-12: a DM waited 4 minutes for a repeater that hears
  // this radio while its first repeater passed on five of this phone's
  // ACKs; an ACK's pass-on proved nothing.
  test('an ACK heard passed on proves its first repeater hears this radio, '
      'as a DM pass-on does', () async {
    await connect();
    final proved = <String>[];
    c.onOwnCopyPassedOn = (contact, route, {bool? counts, number, tryNumber}) => proved.add(
        PathHelper.formatPathHex(route.pathBytes, stride: route.hashSize));
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'BEEF')));
    final first = (await rawPackets(1)).single;
    expect(proved, isEmpty);
    c.handleFrameForTest(_rxLog(Uint8List.fromList([
      first[2],
      0x42,
      ...routeBack.sublist(2),
      ...first.sublist(4 + routeBack.length),
    ])));
    expect(proved, ['BEEF,AD77,A277']);
  });

  test('the copy sent once more is listened for too, and goes no third time',
      () async {
    await connect();
    final proved = <String>[];
    c.onOwnCopyPassedOn = (contact, route, {bool? counts, number, tryNumber}) => proved.add(
        PathHelper.formatPathHex(route.pathBytes, stride: route.hashSize));
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'BEEF')));
    final first = (await rawPackets(1)).single;
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2));
    c.handleFrameForTest(_rxLog(Uint8List.fromList([
      first[2],
      0x42,
      ...routeBack.sublist(2),
      ...first.sublist(4 + routeBack.length),
    ])));
    expect(proved, ['BEEF,AD77,A277'], reason: 'its pass-on came late');
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2));
  });

  // Final review, 2026-12-12: an ACK's watch was the last word, so a
  // pass-on heard after it (a busy mesh holds a copy for quiet air) proved
  // nothing, and its way was taken for silent.
  test('an ACK passed on after its watch ended still proves its first '
      'repeater', () async {
    await connect();
    final proved = <String>[];
    c.onOwnCopyPassedOn = (contact, route, {bool? counts, number, tryNumber}) => proved.add(
        PathHelper.formatPathHex(route.pathBytes, stride: route.hashSize));
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'BEEF')));
    final first = (await rawPackets(1)).single;
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(2));
    await Future<void>.delayed(const Duration(seconds: 4));
    c.handleFrameForTest(_rxLog(Uint8List.fromList([
      first[2],
      0x42,
      ...routeBack.sublist(2),
      ...first.sublist(4 + routeBack.length),
    ])));
    expect(proved, ['BEEF,AD77,A277']);
  });

  test('an ACK whose first repeater is not heard here goes once: its '
      'silence says nothing', () async {
    await connect();
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
    await rawPackets(1);
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(1));
  });

  // Second review, 2026-12-12: an ACK whose first repeater was not heard
  // lately was not listened for at all, so its pass-on proved nothing.
  test('an ACK whose first repeater is not heard here: heard passing it on '
      'all the same, that repeater is proved', () async {
    await connect();
    final proved = <String>[];
    c.onOwnCopyPassedOn = (contact, route, {bool? counts, number, tryNumber}) => proved.add(
        PathHelper.formatPathHex(route.pathBytes, stride: route.hashSize));
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
    final first = (await rawPackets(1)).single;
    c.handleFrameForTest(_rxLog(Uint8List.fromList([
      first[2],
      0x42,
      ...routeBack.sublist(2),
      ...first.sublist(4 + routeBack.length),
    ])));
    expect(proved, ['BEEF,AD77,A277']);
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(c.rawPackets, hasLength(1));
  });

  test('another copy of the same try: one message, one ACK', () async {
    await connect();
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277BEEF')));
    await rawPackets(1);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(await rows(), hasLength(1));
    expect(c.rawPackets, hasLength(1));
  });

  // Field, 2026-11-28: one MeshTrax DM heard four times had the radio's
  // stored route written three times in two seconds. The radio never
  // ACKs a MeshTrax DM, so the keeper of that route is not told of one.
  test('copies of a MeshTrax DM are not told to the route keeper; a '
      'firmware DM is', () async {
    await connect();
    // The radio's queue is read out: from here a DM is a live one.
    c.handleFrameForTest(Uint8List.fromList([respCodeNoMoreMessages]));
    final told = <String>[];
    c.onContactMessageCopy = (contact, time, type, text, direct) =>
        told.add(text);
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277BEEF')));
    c.handleFrameForTest(_rxLog(_flooded(_dm(tryNumber: 1), 'A277')));
    await rawPackets(2);
    expect(await rows(), hasLength(1));
    expect(told, isEmpty);

    c.handleFrameForTest(Uint8List.fromList([
      respCodeContactMsgRecvV3, 0x30, 0, 0, ...aPub.sublist(0, 6), 0xFF,
      txtTypePlain, 1, 0, 0, 0, ...'the firmware way'.codeUnits,
    ]));
    await rows(atLeast: 2);
    expect(told, ['the firmware way']);
  });

  // Seam walk, 2026-11-28. A standard DM arrives as a frame that says only
  // how many repeaters it passed, and the app looks for its logged packet
  // to learn which. A MeshTrax DM is that packet: it brings its own path,
  // and no logged standard DM is searched or used up for it.
  test('a flooded MeshTrax DM is stored with the path of its own packet, '
      'and is not matched against the standard DMs logged', () async {
    await connect();
    final matched = <int>[];
    c.onContactMessageHeard = (key, pathLen, snr) => matched.add(pathLen);
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277BEEF')));
    final m = (await rows()).single;
    expect(m.pathBytes, _hex('A277BEEF'));
    expect(m.pathHashSize, 2);
    expect(matched, isEmpty);

    // A standard DM is matched as ever.
    c.handleFrameForTest(Uint8List.fromList([
      respCodeContactMsgRecvV3, 0x30, 0, 0, ...aPub.sublist(0, 6), 0x41,
      txtTypePlain, 1, 0, 0, 0, ...'the firmware way'.codeUnits,
    ]));
    await rows(atLeast: 2);
    expect(matched, [0x41]);
  });

  test('the next try of the same message: still one message, its own ACK',
      () async {
    await connect();
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
    await rawPackets(1);
    c.handleFrameForTest(_rxLog(_flooded(_dm(tryNumber: 1), 'A277')));

    final acks = await rawPackets(2);
    expect(acks, hasLength(2));
    final second = ackIn(acks[1]);
    expect(second.tryNumber, 1);
    expect(second.triesArrived, 3, reason: 'tries 0 and 1 have arrived');
    expect(acks[0], isNot(acks[1]),
        reason: 'the same bytes would die at every repeater that carried '
            'the first');
    expect(await rows(), hasLength(1));
  });

  test('a routed copy heard with hops to go is opened, and says how far it '
      'had come', () async {
    await connect();
    final payload = _dm(route: _hex('A277AD77BEEF'));
    // As AD77 passes it on: BEEF still to go.
    c.handleFrameForTest(_rxLog(Uint8List.fromList([
      (payloadTypeGRPDATA << 2) | 0x02, 0x41, 0xBE, 0xEF, ...payload,
    ])));

    expect((await rows()).single.text, said);
    final ack = ackIn((await rawPackets(1)).single);
    expect(ack.cameBy, _hex('A277AD77'));
  });

  test('my own packet, heard as a repeater passes it on, is not from them',
      () async {
    await connect();
    final mine = MeshTraxPacket.seal(
      secret,
      toByte: aPub[0],
      fromByte: bPub[0],
      dataType: dataTypeMeshTraxDm,
      blob: frameDirect(
        DirectMessage(number: 1, time: sentAt, text: utf8.encode('mine'))
            .encode(),
        senderSortsAbove: true,
      ),
    );
    c.handleFrameForTest(_rxLog(_flooded(mine, 'A277')));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(await rows(atLeast: 0), isEmpty);
    expect(c.rawPackets, isEmpty);
  });

  test("their ACK is handed over, and marks them as on MeshTrax", () async {
    await connect();
    final heard = <DirectAck>[];
    c.onMeshTraxAckHeard = (contact, ack) {
      expect(contact.publicKeyHex, a.publicKeyHex);
      heard.add(ack);
    };
    final ack = MeshTraxPacket.seal(
      secret,
      toByte: bPub[0],
      fromByte: aPub[0],
      dataType: dataTypeMeshTraxAck,
      blob: frameDirect(
        DirectAck(number: 3, tryNumber: 2, triesArrived: 4, level: -6).encode(),
        senderSortsAbove: false,
      ),
    );
    c.handleFrameForTest(_rxLog(_flooded(ack, 'BEEF')));
    expect(heard.single.number, 3);
    expect(heard.single.tryNumber, 2);
    expect(heard.single.level, -6);
    expect(c.runsMeshTrax(a.publicKeyHex), isTrue);
    expect(await rows(atLeast: 0), isEmpty);
    expect(c.rawPackets, isEmpty, reason: 'an ACK is not answered');
  });

  test('a later version, or a packing this MeshTrax does not know, is left '
      'unread', () async {
    await connect();
    final later = MeshTraxPacket.seal(secret,
        toByte: bPub[0],
        fromByte: aPub[0],
        dataType: dataTypeMeshTraxDm,
        blob: [0x40, ...DirectMessage(number: 1, text: utf8.encode('x')).encode()]);
    final packed = MeshTraxPacket.seal(secret,
        toByte: bPub[0],
        fromByte: aPub[0],
        dataType: dataTypeMeshTraxDm,
        blob: frameDirect(
            DirectMessage(number: 2, packing: 9, text: [1, 2, 3]).encode(),
            senderSortsAbove: false));
    c.handleFrameForTest(_rxLog(_flooded(later, 'A277')));
    c.handleFrameForTest(_rxLog(_flooded(packed, 'A277')));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(await rows(atLeast: 0), isEmpty);
    expect(c.rawPackets, isEmpty);
  });

  // Owner, 2026-11-28, a contact who has driven from home to Santa Cruz:
  // the route the radio holds leads to where they were. With Pathfinder
  // running the ACK goes Pathfinder's way or by flood, and each further
  // try's ACK takes another way.
  group("with Pathfinder running, the ACK goes Pathfinder's way", () {
    PathSelection way(String hex, double est) => PathSelection(
          pathBytes: _hex(hex),
          hopCount: hex.length ~/ 4,
          hashSize: 2,
          useFlood: false,
          source: RouteSource.graph,
          estDelivery: est,
        );

    /// [payload] routed, with no repeater ahead.
    Uint8List routed(Uint8List payload) => _rxLog(Uint8List.fromList(
        [(payloadTypeGRPDATA << 2) | 0x02, 0x40, ...payload]));

    /// A routed DM whose route is carried as its ends only, so it says no
    /// way back: its ACK goes Pathfinder's way.
    Uint8List routedNoWayBack({int number = 7, int tryNumber = 0}) =>
        routed(_dm(
            number: number,
            tryNumber: tryNumber,
            route: _hex('A277AD7710007777'),
            routeHops: 6));

    /// How the raw-send frame [frame] goes: its route as hex, or 'flood'.
    String wayOf(Uint8List frame) {
      if (frame[2] & 0x03 != 0x02) return 'flood';
      final hops = frame[3] & 0x3F;
      return frame
          .sublist(4, 4 + hops * 2)
          .map((b) => b.toRadixString(16).padLeft(2, '0'))
          .join()
          .toUpperCase();
    }

    test('no route from Pathfinder: a flooded DM is answered by flood, never '
        'the route the radio holds', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      c.handleFrameForTest(_rxLog(_flooded(_dm(), '77771000')));
      final frame = (await rawPackets(1)).single;
      expect(wayOf(frame), 'flood',
          reason: 'the stored route BEEF,AD77,A277 leads to where they were');
      final ack = DirectAck.decode(unframeDirect(
              MeshTraxPacket.open(secret, frame.sublist(4))!.blob)!
          .message)!;
      expect(ack.route, isEmpty);
    });

    // Field, 2026-11-29: he drove across town and his DM came on a route
    // through A377, A477 and A277. Pathfinder's best was still A277 alone,
    // proven all afternoon, and the ACK went there. Owner: "my DM was the
    // new MeshTrax one and it says where I came from." The way it came
    // tells Pathfinder which repeater heard them and which links carry; it
    // never says where the ACK's route starts (owner, 2026-12-12). The ACK
    // keeps no way of its own, and takes Pathfinder's, told the DM's way
    // first.
    test('a routed DM tells Pathfinder the way it came before its ACK takes '
        "Pathfinder's first route", () async {
      await connect();
      Uint8List? theirWay;
      c.onRoutedCopyOpened = (key, path, width, snr, payload,
          {required wholeWay}) => theirWay = path;
      // A Pathfinder that ranks their way, turned round, first (as it may
      // when its first repeater proved it hears this radio): the ACK's
      // route is chosen only after their way is told.
      c.graphRouteCandidates = (_, {oneChanceFor}) => [
            if (theirWay case final w?)
              way(PathHelper.formatPathHex(
                      PathHelper.reverseHops(w, stride: 2),
                      stride: 2)
                  .replaceAll(',', ''), 0.6),
            way('A277', 0.95),
          ];
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02,
        0x40,
        ..._dm(route: _hex('A377A477A277')),
      ])));
      expect(wayOf((await rawPackets(1)).single), 'A277A477A377');
    });

    // Third review, 2026-12-12: the ACK of a DM sent again went the first
    // way once more though its first repeater, heard here, had passed
    // neither copy of the first ACK on: that ACK never left this radio.
    test('the first way is not tried again when its first repeater, heard '
        'here, stayed silent', () async {
      await connect();
      c.graphRouteCandidates =
          (_, {oneChanceFor}) => [way('A277A477A377', 0.6), way('AA77A277', 0.9)];
      // A277 is heard here.
      c.handleFrameForTest(_rxLog(
          _flooded(Uint8List.fromList(List.filled(24, 0x07)), 'A277')));
      Uint8List arrived(int tryNumber) => _rxLog(Uint8List.fromList([
            (payloadTypeGRPDATA << 2) | 0x02,
            0x40,
            ..._dm(tryNumber: tryNumber, route: _hex('A377A477A277')),
          ]));
      c.handleFrameForTest(arrived(0));
      expect(wayOf((await rawPackets(1)).single), 'A277A477A377');
      // Neither copy of that ACK is heard passed on.
      await Future<void>.delayed(const Duration(seconds: 7));
      expect(c.rawPackets, hasLength(2), reason: 'sent once more, no more');
      c.handleFrameForTest(arrived(1));
      await rawPackets(3);
      expect(wayOf(c.rawPackets.last), 'AA77A277');
    });

    // Review, 2026-12-12: of the ACKs one phone sent, the best way's
    // arrived 10 times in 15, the next ways' 1 time in 6; each retry took
    // a new way.
    // They send it again, and Pathfinder ranks another route first.
    Future<String> secondAck(PathSelection nowFirst) async {
      await connect();
      var routes = [way('10007777', 0.9)];
      c.graphRouteCandidates = (_, {oneChanceFor}) => routes;
      c.handleFrameForTest(routedNoWayBack(tryNumber: 0));
      expect(wayOf((await rawPackets(1)).single), '10007777');
      routes = [nowFirst, way('10007777', 0.9)];
      c.handleFrameForTest(routedNoWayBack(tryNumber: 1));
      return wayOf((await rawPackets(2))[1]);
    }

    test('they send it again, and a route only ranked up: the first way gets '
        'its second go', () async {
      expect(await secondAck(way('C0DE1000', 0.6)), '10007777');
    });

    test('the best way gets a second go before the next', () async {
      await connect();
      c.graphRouteCandidates =
          (_, {oneChanceFor}) => [way('10007777', 0.9), way('1000C4197777', 0.5)];
      for (final t in [0, 1, 2]) {
        c.handleFrameForTest(routedNoWayBack(tryNumber: t));
        await rawPackets(c.rawPackets.length + 1);
      }
      expect([for (final f in c.rawPackets) wayOf(f)],
          ['10007777', '10007777', '1000C4197777']);
    });

    test('a routed DM picked up on its way tells Pathfinder the repeaters it '
        'had passed, and its ACK takes Pathfinder\'s route', () async {
      await connect();
      final told = <(Uint8List, bool)>[];
      c.onRoutedCopyOpened = (key, path, width, snr, payload,
          {required wholeWay}) => told.add((path, wholeWay));
      c.graphRouteCandidates = (_, {oneChanceFor}) => [way('10007777', 0.6)];
      // As AD77 passes it on: BEEF still to go.
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x41, 0xBE, 0xEF,
        ..._dm(route: _hex('A277AD77BEEF')),
      ])));
      expect(wayOf((await rawPackets(1)).single), '10007777');
      expect(told.single.$1, _hex('A277AD77'));
      expect(told.single.$2, isTrue, reason: 'the whole way it had come');
    });

    test('a route carried as its ends only does not say the way back', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => [way('10007777', 0.6)];
      // Six repeaters, carried as the first two and the last two.
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x40,
        ..._dm(route: _hex('A277AD7710007777'), routeHops: 6),
      ])));
      expect(wayOf((await rawPackets(1)).single), '10007777');
    });

    // Field, 2026-11-30: 2 of 16 routed ACKs of flooded DMs arrived, and
    // each loss cost three to seven floods of the sender's. Route study,
    // 2026-12-04: a DM's first flood, answered on the way it came, turned
    // round, delivered 3 times in 48; answered by flood, 32 in 53. MeshCore
    // answers its own flooded DMs by flood too.
    test('every flooded try is answered by flood, whatever routes Pathfinder '
        'has', () async {
      await connect();
      c.graphRouteCandidates =
          (_, {oneChanceFor}) => [way('10007777', 0.6), way('1000C4197777', 0.5)];
      for (final (n, t) in [(7, 0), (7, 1), (7, 2), (8, 0)]) {
        c.handleFrameForTest(
            _rxLog(_flooded(_dm(number: n, tryNumber: t), '77771000')));
        await rawPackets(c.rawPackets.length + 1);
      }
      expect([for (final f in c.rawPackets) wayOf(f)],
          ['flood', 'flood', 'flood', 'flood']);
    });

    // Review, 2026-12-05: the flooded ACK went once, with nothing listening
    // for a repeater's copy of it, where the routed ACK it replaced was
    // listened for. Lost at this radio's own doorstep, it cost the sender
    // another flood of the whole DM.
    group('a flooded ACK is listened for', () {
      Future<Uint8List> floodedAck({String came = '77771000'}) async {
        await connect();
        c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
        c.meshTraxAckEchoWaitMs = 300;
        c.handleFrameForTest(_rxLog(_flooded(_dm(), came)));
        final ack = (await rawPackets(1)).single;
        expect(wayOf(ack), 'flood');
        return ack;
      }

      test('no repeater heard passing it on: it goes once more as a new '
          'packet, the same ACK marked a copy, and no more', () async {
        final ack = await floodedAck();
        await Future<void>.delayed(const Duration(milliseconds: 900));
        expect(c.rawPackets, hasLength(2));
        final again = c.rawPackets[1];
        expect(wayOf(again), 'flood');
        expect(again, isNot(ack));
        DirectAck read(Uint8List f) => DirectAck.decode(unframeDirect(
                MeshTraxPacket.open(secret, f.sublist(4))!.blob)!
            .message)!;
        expect(read(ack).copy, 0);
        expect(read(again).copy, 1);
        expect((read(again)..copy = 0).encode(), read(ack).encode());
        await Future<void>.delayed(const Duration(milliseconds: 900));
        expect(c.rawPackets, hasLength(2));
      });

      test('a repeater heard passing it on: it goes once', () async {
        final ack = await floodedAck();
        c.handleFrameForTest(_rxLog(_flooded(ack.sublist(4), '1000')));
        await Future<void>.delayed(const Duration(milliseconds: 900));
        expect(c.rawPackets, hasLength(1));
      });

      // Second review, 2026-12-12: the echo of a flooded ACK proved nothing
      // unless a flooded DM of mine to them was in flight.
      test('a repeater heard passing it on: Pathfinder learns it hears this '
          'radio', () async {
        final ack = await floodedAck();
        final echoes = <String>[];
        c.onOwnAckEcho = (_, path, stride) =>
            echoes.add(PathHelper.formatPathHex(path, stride: stride));
        c.handleFrameForTest(_rxLog(_flooded(ack.sublist(4), '1000')));
        expect(echoes, ['1000']);
      });

      test('no repeater heard here at all: it goes once, its silence says '
          'nothing', () async {
        // Their flood, heard straight from them.
        await floodedAck(came: '');
        await Future<void>.delayed(const Duration(milliseconds: 900));
        expect(c.rawPackets, hasLength(1));
      });
    });

    test('the ACK of a flooded DM waits for the other copies and says the way '
        'of the copy heard best', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      c.meshTraxFloodAnswerWaitMs = 60;
      // First the short way over a weak link, then the same try by a way
      // heard well, then a weaker one again.
      c.handleFrameForTest(_rxLog(_flooded(_dm(), 'BEEF'), snr: -32));
      c.handleFrameForTest(_rxLog(_flooded(_dm(), 'BEEFA277'), snr: 47));
      c.handleFrameForTest(_rxLog(_flooded(_dm(), 'BEEF1000'), snr: -4));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(c.rawPackets, isEmpty, reason: 'it waits for the copies');
      final acks = await rawPackets(1);
      expect(acks, hasLength(1));
      expect(wayOf(acks.single), 'flood');
      final ack = DirectAck.decode(unframeDirect(
              MeshTraxPacket.open(secret, acks.single.sublist(4))!.blob)!
          .message)!;
      expect(ack.cameBy, _hex('BEEFA277'));
      expect(ack.level, 12, reason: 'how well that copy was heard');
    });

    test('a routed DM is answered at once, with no wait', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => [way('A277AA77', 0.6)];
      c.meshTraxFloodAnswerWaitMs = 60000;
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x40,
        ..._dm(route: _hex('AA77A277')),
      ])));
      expect(wayOf((await rawPackets(1)).single), 'A277AA77');
    });

    // Field 2026-12-01: answered 200 ms after the copy straight from the
    // sender, the ACK landed on A277 passing the DM on and both were lost
    // at the sender. Owner: wait for the pass-on.
    Uint8List routedCopy(List<int> hopsAhead, {int tryNumber = 0}) =>
        _rxLog(Uint8List.fromList([
          (payloadTypeGRPDATA << 2) | 0x02,
          0x40 | (hopsAhead.length ~/ 2),
          ...hopsAhead,
          ..._dm(route: _hex('A277'), tryNumber: tryNumber),
        ]));

    test('a routed DM heard before its repeater passed it on is answered '
        'once the pass-on is heard', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      c.meshTraxPassOnWaitMs = 60000;
      c.handleFrameForTest(routedCopy(_hex('A277')));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(c.rawPackets, isEmpty, reason: 'A277 has yet to pass it on');
      c.handleFrameForTest(routedCopy(const []));
      expect(await rawPackets(1), hasLength(1),
          reason: 'the repeat is over: the ACK goes');
    });

    test('the pass-on never heard: answered after the wait, once', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      c.meshTraxPassOnWaitMs = 60;
      c.handleFrameForTest(routedCopy(_hex('A277')));
      expect(await rawPackets(1), hasLength(1));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(c.rawPackets, hasLength(1));
    });

    test('another copy with as many hops ahead is not the pass-on', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      c.meshTraxPassOnWaitMs = 60000;
      c.handleFrameForTest(routedCopy(_hex('A277')));
      c.handleFrameForTest(routedCopy(_hex('A277')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(c.rawPackets, isEmpty);
    });

    test('the next message starts from the best way again', () async {
      await connect();
      c.graphRouteCandidates =
          (_, {oneChanceFor}) => [way('10007777', 0.6), way('1000C4197777', 0.5)];
      c.handleFrameForTest(routedNoWayBack(number: 7));
      await rawPackets(1);
      c.handleFrameForTest(routedNoWayBack(number: 8));
      await rawPackets(2);
      expect([for (final f in c.rawPackets) wayOf(f)], ['10007777', '10007777']);
    });

    // Owner, 2026-11-28: the ACK's data must not go to waste. A message
    // sent again says the ACK of the try before did not arrive.
    test('they send it again: Pathfinder is told the way that lost the ACK',
        () async {
      await connect();
      c.graphRouteCandidates =
          (_, {oneChanceFor}) => [way('10007777', 0.6), way('1000C4197777', 0.5)];
      final lost = <String>[];
      c.onMeshTraxAckLost = (contact, route,
              {required number, required tryNumber}) =>
          lost.add('${contact.name}:'
              '${PathHelper.formatPathHex(route.pathBytes, stride: 2)}:'
              'try $tryNumber');
      c.handleFrameForTest(routedNoWayBack());
      await rawPackets(1);
      // Another copy of the same try says nothing.
      c.handleFrameForTest(routedNoWayBack());
      expect(lost, isEmpty);
      c.handleFrameForTest(_rxLog(_flooded(_dm(tryNumber: 1), '77771000')));
      await rawPackets(2);
      expect(lost, ['A:1000,7777:try 0']);
      // The second try came as a flood and its ACK went by flood, which has
      // no route to hold anything against.
      c.handleFrameForTest(routedNoWayBack(tryNumber: 2));
      await rawPackets(3);
      expect(lost, ['A:1000,7777:try 0']);
    });

    test('their next DM says my ACK reached them: Pathfinder is told the '
        'way it went', () async {
      await connect();
      c.graphRouteCandidates =
          (_, {oneChanceFor}) => [way('10007777', 0.6), way('1000C4197777', 0.5)];
      final arrived = <String>[], lost = <String>[];
      String hops(PathSelection r) =>
          PathHelper.formatPathHex(r.pathBytes, stride: 2);
      c.onMeshTraxAckArrived =
          (_, route, {required number, required tryNumber, passedOn}) =>
              arrived.add(hops(route));
      c.onMeshTraxAckLost = (_, route, {required number, required tryNumber}) =>
          lost.add(hops(route));
      // Message 7: try 0 answered by 1000,7777, try 1 by flood.
      c.handleFrameForTest(routedNoWayBack());
      await rawPackets(1);
      c.handleFrameForTest(_rxLog(_flooded(_dm(tryNumber: 1), '77771000')));
      await rawPackets(2);
      expect(lost, ['1000,7777']);
      // Message 8 says the ACK of message 7, try 1, was heard: it went by
      // flood, which is no route to tell Pathfinder of.
      c.handleFrameForTest(_rxLog(_flooded(
          _dm(number: 8, ackHeard: DirectMessage.ackHeardFor(8, 7, 1)),
          '1000')));
      expect(arrived, isEmpty);
      // The ACK that was late, not lost: it is told when they say so.
      c.handleFrameForTest(_rxLog(_flooded(
          _dm(number: 9, ackHeard: DirectMessage.ackHeardFor(9, 7, 0)),
          '1000')));
      expect(arrived, ['1000,7777']);
      // Said again on its next try: told once.
      c.handleFrameForTest(_rxLog(_flooded(
          _dm(
              number: 9,
              tryNumber: 1,
              ackHeard: DirectMessage.ackHeardFor(9, 7, 0)),
          '1000')));
      expect(arrived, hasLength(1));
    });

    // Owner, 2026-11-28: "I don't care about the ack. It can contain as
    // much as you want." It says all it can while it can still be heard.
    test('to a contact far away the ACK still fits, and keeps the whole '
        'path the flood came by', () async {
      await connect();
      c.graphDistanceTo = (_) => 30;
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      final path = List.generate(30, (i) => [0x10 + i, 0x00])
          .expand((b) => b)
          .toList();
      // A flooded DM is answered by flood; the second try's ACK is the one
      // looked at.
      for (final t in [0, 1]) {
        c.handleFrameForTest(_rxLog(Uint8List.fromList([
          (payloadTypeGRPDATA << 2) | 0x01, 0x40 | 30, ...path,
          ..._dm(tryNumber: t),
        ])));
        await rawPackets(t + 1);
      }
      final frame = c.rawPackets[1];
      expect(wayOf(frame), 'flood');
      // A flood back over 32 repeaters adds 64 bytes of codes.
      expect(frame.length - 2 + 64, lessThanOrEqualTo(heardPacketMaxBytes));
      final ack = DirectAck.decode(unframeDirect(
              MeshTraxPacket.open(secret, frame.sublist(4))!.blob)!
          .message)!;
      expect(ack.cameBy, path, reason: 'the whole of it fits');
      expect(ack.cameByHops, 0);
    });

    test('when the whole would not be heard, the path is cut to its ends',
        () async {
      await connect();
      final path = List.generate(32, (i) => [0x10 + i, 0x00])
          .expand((b) => b)
          .toList();
      // A DM routed over 32 repeaters, and Pathfinder's route for its ACK
      // as long, written out in full.
      final back = PathHelper.reverseHops(Uint8List.fromList(path), stride: 2);
      c.graphRouteCandidates = (_, {oneChanceFor}) => [
            PathSelection(
              pathBytes: back,
              hopCount: 32,
              hashSize: 2,
              useFlood: false,
              source: RouteSource.graph,
              estDelivery: 0.6,
            ),
          ];
      c.handleFrameForTest(routed(_dm(route: Uint8List.fromList(path))));
      final frame = (await rawPackets(1)).single;
      expect(frame.length - 2, lessThanOrEqualTo(heardPacketMaxBytes),
          reason: 'the ACK on the 32 repeaters turned round can be heard too');
      final ack = DirectAck.decode(unframeDirect(
              MeshTraxPacket.open(secret, frame.sublist(4 + back.length))!
                  .blob)!
          .message)!;
      expect(ack.cameBy, [...path.sublist(0, 4), ...path.sublist(60)]);
      expect(ack.cameByHops, 32);
      expect(ack.route, back, reason: 'its own route still whole');
    });

    // Seam walk, 2026-11-28: the radio hands over a standard DM once, on
    // its first arrival. Every heard copy of a MeshTrax DM went to the
    // intake, and the longest way any copy came was taken for how far away
    // they are: the room shrank for 30 days.
    test('a later copy of the same packet, by a longer way, is not how far '
        'away they are', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      final before = c.meshTraxDmTextRoomFor(a);
      c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
      await rows();
      final longWay = List.generate(14, (i) => [0x10 + i, 0x00])
          .expand((b) => b)
          .toList();
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x01, 0x40 | 14, ...longWay, ..._dm(),
      ])));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(await rows(), hasLength(1));
      expect(c.meshTraxDmTextRoomFor(a), before);
    });

    // Review, 2026-11-29: the same for a flooded ACK or hello of theirs.
    test('a later copy of a flooded ACK, by a longer way, is not how far '
        'away they are', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      final before = c.meshTraxDmTextRoomFor(a);
      final ack = MeshTraxPacket.seal(
        secret,
        toByte: bPub[0],
        fromByte: aPub[0],
        dataType: dataTypeMeshTraxAck,
        blob: frameDirect(DirectAck(level: 3).encode(),
            senderSortsAbove: false),
      );
      c.handleFrameForTest(_rxLog(_flooded(ack, 'A277')));
      final longWay = List.generate(14, (i) => [0x10 + i, 0x00])
          .expand((b) => b)
          .toList();
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x01, 0x40 | 14, ...longWay, ...ack,
      ])));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(c.runsMeshTrax(a.publicKeyHex), isTrue, reason: 'it was read');
      expect(c.meshTraxDmTextRoomFor(a), before);
    });

    // Owner's review, 2026-11-28: the distance their own floods showed is
    // remembered, so a later flood to them is still sized for it.
    test('how far their flood came is remembered for the room of mine',
        () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      expect(c.meshTraxDmTextRoomFor(a), 112);
      final path = List.generate(14, (i) => [0x10 + i, 0x00])
          .expand((b) => b)
          .toList();
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x01, 0x40 | 14, ...path, ..._dm(),
      ])));
      await rows();
      expect(c.meshTraxDmTextRoomFor(a), 96,
          reason: '14 repeaters and a margin of 2');
      // A later flood of theirs by a shorter way does not shrink it.
      c.handleFrameForTest(
          _rxLog(_flooded(_dm(number: 8), 'A277BEEF')));
      await rows(atLeast: 2);
      expect(c.meshTraxDmTextRoomFor(a), 96);
      expect(
          PrefsManager.instance.getStringList('meshtrax_flood_distance')!.single,
          startsWith('${a.publicKeyHex}:14:'));
    });

    test('a route the user pinned is used as the radio holds it', () async {
      await connect();
      c.graphRouteCandidates = (_, {oneChanceFor}) => [way('10007777', 0.6)];
      await c.setPathOverride(a, pathLen: 3, pathBytes: routeBack);
      a = c.contacts.single;
      c.handleFrameForTest(_rxLog(_flooded(_dm(), '77771000')));
      expect(wayOf((await rawPackets(1)).single), 'BEEFAD77A277');
    });

    // Owner, 2026-12-01: "the most important thing to know from whomever
    // sends something ... is what repeaters the sender hears best". Their
    // list decides in Pathfinder whether the way their DM came leads
    // (their_best_test); it reaches Pathfinder before the ACK's route is
    // chosen.
    test('their list and the way their DM came reach Pathfinder before its '
        'ACK takes a route', () async {
      await connect();
      final order = <String>[];
      c.onRoutedCopyOpened = (key, path, width, snr, payload,
          {required wholeWay}) => order.add('way');
      c.onMeshTraxEnds = (contact, hears, heardBy, width) => order.add('list');
      c.graphRouteCandidates = (_, {oneChanceFor}) {
        order.add('route');
        return [way('C0DE1000', 0.6)];
      };
      c.handleFrameForTest(routed(_dm(
          number: 1, route: _hex('77771000'), hears: _hex('100090'))));
      expect(wayOf((await rawPackets(1)).single), 'C0DE1000');
      expect(order.take(3), ['way', 'list', 'route']);
    });

    test('a routed version-1 DM with no hops left is not taken as heard '
        'straight from them', () async {
      await connect();
      final told = <Uint8List>[];
      c.onRoutedCopyOpened = (key, path, width, snr, payload,
          {required wholeWay}) => told.add(path);
      c.graphRouteCandidates = (_, {oneChanceFor}) => [way('A277', 0.9)];
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02,
        0x40,
        ..._dm(number: 1),
      ])));
      await rawPackets(1);
      expect(told.single, isEmpty,
          reason: 'version 0 carries its route: none, so no repeater, as '
              "Pathfinder is told (its rule 1, Direct)");
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02,
        0x40,
        ..._dm(number: 2, version: directVersion1),
      ])));
      await rawPackets(2);
      expect(told, hasLength(1),
          reason: 'version 1 says nothing of the way: nothing is told');
    });
  });

  // What Pathfinder is told: as of a flooded firmware DM the app opened,
  // the repeaters the copy had passed, whose first heard the sender.
  group('Pathfinder hears of it', () {
    late List<(String, List<int>, int, int)> told;
    var routedTold = 0;
    final wholeWays = <bool>[];
    Future<void> listen() async {
      await connect();
      told = [];
      routedTold = 0;
      wholeWays.clear();
      c.onFloodCopyOpened = (key, path, width, snr, payload) =>
          told.add((key, path, width, snr));
      // A routed packet has its own hook: only its first repeater was
      // asked, so Pathfinder holds nothing against the others.
      c.onRoutedCopyOpened = (key, path, width, snr, payload,
          {required wholeWay}) {
        routedTold++;
        wholeWays.add(wholeWay);
        told.add((key, path, width, snr));
      };
    }

    test('a flooded DM: the path it came by', () async {
      await listen();
      c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277BEEF')));
      final (key, path, width, snr) = told.single;
      expect(key, a.publicKeyHex);
      expect(path, _hex('A277BEEF'));
      expect(width, 2);
      expect(snr, 0x30);
      expect(routedTold, 0, reason: 'a flood: every doorstep was asked');
    });

    test('a routed DM on its way: its route as far as it had come', () async {
      await listen();
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x41, 0xBE, 0xEF,
        ..._dm(route: _hex('A277AD77BEEF')),
      ])));
      expect(told.single.$2, _hex('A277AD77'));
      expect(routedTold, 1, reason: 'addressed to A277 alone');
    });

    test('a routed DM heard from their own radio: no repeater between us',
        () async {
      await listen();
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x43, ..._hex('A277AD77BEEF'),
        ..._dm(route: _hex('A277AD77BEEF')),
      ])));
      expect(told.single.$2, isEmpty);
    });

    test('a routed packet: the links between the repeaters it passed, each '
        'once', () async {
      await listen();
      final links = <(List<int>, int)>[];
      c.onMeshTraxRouteTravelled =
          (travelled, width) => links.add((travelled, width));
      final payload = _dm(route: _hex('A277AD771000BEEF'));
      // As AD77 passes it on, then as BEEF hands it over.
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x42, ..._hex('1000BEEF'), ...payload,
      ])));
      expect(links.single.$1, _hex('A277AD77'));
      expect(links.single.$2, 2);
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x40, ...payload,
      ])));
      expect(links, hasLength(2));
      expect(links[1].$1, _hex('AD771000BEEF'),
          reason: 'from the last repeater told of: A277>AD77 is not twice');
      // The same copy again adds nothing.
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x40, ...payload,
      ])));
      expect(links, hasLength(2));
    });

    test('a flood, or a route of one repeater, has no link inside it',
        () async {
      await listen();
      var called = 0;
      c.onMeshTraxRouteTravelled = (_, _) => called++;
      c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277BEEF')));
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x40, ..._dm(number: 9, route: _hex('A277')),
      ])));
      expect(called, 0);
    });

    // Owner, 2026-11-28: a long route is carried as its ends, "leaving
    // the middle to pathfinder".
    group('a route carried as its ends', () {
      final ends = _hex('A277AA77FE53AF27');
      late List<List<int>> links;
      Future<void> hear() async {
        await listen();
        links = [];
        c.onMeshTraxRouteTravelled = (travelled, _) => links.add(travelled);
      }

      test('heard at its end: their doorstep, and the links inside each end',
          () async {
        await hear();
        c.handleFrameForTest(_rxLog(Uint8List.fromList([
          (payloadTypeGRPDATA << 2) | 0x02, 0x40,
          ..._dm(route: ends, routeHops: 14),
        ])));
        expect(told.single.$2, _hex('A277AA77'),
            reason: 'A277 heard them; the middle is not in the packet');
        expect(links, [_hex('FE53AF27'), _hex('A277AA77')]);
        expect(links.any((l) => l.length > 4), isFalse,
            reason: 'no link across the middle: AA77 and FE53 are not '
                'neighbours');
        expect((await rows()).single.text, said);
      });

      test('heard with its last repeater still to go', () async {
        await hear();
        c.handleFrameForTest(_rxLog(Uint8List.fromList([
          (payloadTypeGRPDATA << 2) | 0x02, 0x41, 0xAF, 0x27,
          ..._dm(route: ends, routeHops: 14),
        ])));
        expect(told.single.$2, _hex('A277AA77'));
        expect(links, [_hex('A277AA77')]);
      });

      test('heard from their own radio, every repeater still to go', () async {
        await hear();
        c.handleFrameForTest(_rxLog(Uint8List.fromList([
          (payloadTypeGRPDATA << 2) | 0x02, 0x45,
          ..._hex('A277AA771000FE53AF27'),
          ..._dm(route: ends, routeHops: 5),
        ])));
        expect(told.single.$2, isEmpty, reason: 'no repeater between us');
        expect(links, isEmpty);
      });

      test('what is still to go must end as the route does', () async {
        await hear();
        c.handleFrameForTest(_rxLog(Uint8List.fromList([
          (payloadTypeGRPDATA << 2) | 0x02, 0x41, 0xBE, 0xEF,
          ..._dm(route: ends, routeHops: 14),
        ])));
        expect(told, isEmpty);
      });
    });

    test('a route that does not fit the hops still to go says nothing',
        () async {
      await listen();
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x41, 0xBE, 0xEF,
        ..._dm(route: _hex('A2771000')),
      ])));
      expect(told, isEmpty);
      expect((await rows()).single.text, said, reason: 'still a message');
    });

    test('their ACK: the way it came', () async {
      await listen();
      final ack = MeshTraxPacket.seal(
        secret,
        toByte: bPub[0],
        fromByte: aPub[0],
        dataType: dataTypeMeshTraxAck,
        blob: frameDirect(
          DirectAck(number: 3, route: _hex('A277BEEF')).encode(),
          senderSortsAbove: false,
        ),
      );
      // As A277 passes it on: BEEF still to go.
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02, 0x41, 0xBE, 0xEF, ...ack,
      ])));
      expect(told.single.$2, _hex('A277'));
    });
  });

  // Owner, 2026-11-27: "We know what we can hear and we know what can hear
  // us." Each phone sends its two lists; Pathfinder gets the other phone's.
  group('the repeaters each phone hears and is heard by', () {
    test("their lists in a DM are handed to Pathfinder", () async {
      await connect();
      final got = <(List<int>, List<int>, int)>[];
      c.onMeshTraxEnds =
          (contact, hears, heardBy, width) => got.add((hears, heardBy, width));
      c.handleFrameForTest(_rxLog(_flooded(
          _dm(hears: _hex('100085'), heardBy: _hex('A2778A630B00')), 'A277')));
      final (hears, heardBy, width) = got.single;
      expect(hears, _hex('100085'));
      expect(heardBy, _hex('A2778A630B00'));
      expect(width, 2);
    });

    test('a DM without them hands nothing over', () async {
      await connect();
      var calls = 0;
      c.onMeshTraxEnds = (_, _, _, _) => calls++;
      c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
      expect(calls, 0);
    });

    // Owner, 2026-12-01: "We keep track of the repeaters that hear us, we
    // don't want anyone telling us that."
    test('my best repeaters go in the ACK, and none that hear me', () async {
      await connect();
      c.meshTraxBest = (width) {
        expect(width, 2);
        return _hex('BEEF88');
      };
      c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
      final ack = ackIn((await rawPackets(1)).single);
      expect(ack.hears, _hex('BEEF88'));
      expect(ack.heardBy, isEmpty);
    });
  });

  // Owner, 2026-12-01: 1.12.2 talks version 0 to 1.12.1 "for a while
  // (marked to delete in a few weeks)"; "1.12.1 will ignore a meshtrax
  // 1.12.2 packet version 1"; "1.12.2 learns that the other is 1.12.1 and
  // knows how to talk to them"; "1.12.2 knows when receiving version 1".
  group('version 1, and version 0 for 1.12.1', () {
    ({int version, bool readsVersion1, DirectAck ack}) sentAck(
        Uint8List frame, int pathBytes) {
      final opened =
          MeshTraxPacket.open(secret, frame.sublist(4 + pathBytes))!;
      final framed = unframeDirect(opened.blob)!;
      return (
        version: framed.version,
        readsVersion1: framed.readsVersion1,
        ack: DirectAck.decode(framed.message)!,
      );
    }

    test('their packet says which version they read', () async {
      await connect();
      final key = a.publicKeyHex;
      c.handleFrameForTest(_rxLog(_flooded(_dm(number: 1), 'A277')));
      expect(c.readsMeshTraxVersion1(key), isFalse, reason: '1.12.1');
      c.handleFrameForTest(
          _rxLog(_flooded(_dm(number: 2, readsVersion1: true), 'A277')));
      expect(c.readsMeshTraxVersion1(key), isTrue,
          reason: 'version 0 with the bit: 1.12.2');
      c.handleFrameForTest(_rxLog(_flooded(_dm(number: 3), 'A277')));
      expect(c.readsMeshTraxVersion1(key), isFalse,
          reason: 'the newest packet decides');
      c.handleFrameForTest(_rxLog(
          _flooded(_dm(number: 4, version: directVersion1), 'A277')));
      expect(c.readsMeshTraxVersion1(key), isTrue);
      expect(await rawPackets(4), hasLength(4),
          reason: 'every one of them read and answered');
    });

    test('to 1.12.1, the ACK is version 0 with the bit, as 1.12.1 reads it: '
        'its route inside, and the way their DM came', () async {
      await connect();
      c.meshTraxBest = (_) => _hex('BEEF88');
      c.handleFrameForTest(_rxLog(_flooded(_dm(), '77771000')));
      final sent = sentAck((await rawPackets(1)).single, routeBack.length);
      expect(sent.version, directVersion0);
      expect(sent.readsVersion1, isTrue);
      expect(sent.ack.route, routeBack);
      expect(sent.ack.cameBy, _hex('77771000'));
      expect(sent.ack.hears, _hex('BEEF88'));
      expect(sent.ack.heardBy, isEmpty);
    });

    test('to 1.12.2, the ACK is version 1: no route of its own, my best '
        'repeaters, and the way their flood came', () async {
      await connect();
      c.meshTraxBest = (_) => _hex('BEEF88');
      c.handleFrameForTest(_rxLog(
          _flooded(_dm(version: directVersion1), '77771000AAAABBBBCCCC')));
      final sent = sentAck((await rawPackets(1)).single, routeBack.length);
      expect(sent.version, directVersion1);
      expect(sent.ack.route, isEmpty);
      expect(sent.ack.hears, _hex('BEEF88'));
      expect(sent.ack.heardBy, isEmpty);
      expect(sent.ack.cameBy, _hex('77771000BBBBCCCC'),
          reason: 'five repeaters: its first two and last two');
      expect(sent.ack.cameByHops, 5);
    });

    test('to 1.12.2, the ACK of a routed DM says nothing of the way',
        () async {
      await connect();
      c.handleFrameForTest(_rxLog(Uint8List.fromList([
        (payloadTypeGRPDATA << 2) | 0x02,
        0x40,
        ..._dm(version: directVersion1),
      ])));
      final sent = sentAck((await rawPackets(1)).single, routeBack.length);
      expect(sent.version, directVersion1);
      expect(sent.ack.cameBy, isEmpty);
      expect(sent.ack.route, isEmpty);
    });
  });

  // Owner, 2026-11-28, after the audit: only a packet to me marks a
  // contact. A photo or TRAX packet on a channel names its sender by the
  // start of their key, which someone else's key can share, and a contact
  // marked wrongly stays marked.
  test('a photo or TRAX packet on a channel marks nobody', () async {
    await connect();
    void heard(int type, List<int> blob) =>
        c.handleFrameForTest(Uint8List.fromList(
            [27, 0x30, 0, 0, 0, 0xFF, type, 0x01, blob.length, ...blob]));
    // A photo packet that starts with the first two bytes of A's key.
    heard(0x72, [aPub[0], aPub[1], 7, 0x12, 0, 1, 2, 3]);
    heard(
        0x71,
        TraxReport(
          seq: 0,
          senderPrefix: aPub.sublist(0, 4),
          sentAt: DateTime.utc(2026, 11, 27, 12),
          lat: 36.457,
          lon: -116.866,
        ).encode());
    expect(c.runsMeshTrax(a.publicKeyHex), isFalse);
  });

  test("without the radio's key nothing is opened", () async {
    await connect(keyExport: false);
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(await rows(atLeast: 0), isEmpty);
    expect(c.rawPackets, isEmpty);
  });

  test('firmware before 1.16: the message, but no ACK it cannot send',
      () async {
    await connect(verCode: 12);
    c.handleFrameForTest(_rxLog(_flooded(_dm(), 'A277')));
    expect((await rows()).single.text, said);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(c.rawPackets, isEmpty);
  });
}
