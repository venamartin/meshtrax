import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_dm.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/helpers/passing_copy.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';

// A DM to a contact whose phone runs MeshTrax goes out as MeshTrax's own
// packet, through the same retry ladder as a firmware DM, and MeshTrax's ACK
// delivers it. Who runs MeshTrax is learned on the air: a phone that gets a
// standard DM sends back a MeshTrax ACK. The keys are the simulation keys
// of passing_copy_connector_test.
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
// A's firmware DM "hello B" to B (MeshCore's own bytes), as a flood that
// passed A277.
final firmwareDmFlooded =
    _hex('0941A277E7C33A54219B42238925027937BB7F0A51F893E3');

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

  /// DMs handed to the radio to send the firmware's way.
  List<Uint8List> get firmwareDms =>
      frames.where((f) => f[0] == cmdSendTxtMsg).toList();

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
  int codeBytes = 0,
  bool readsVersion1 = false,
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
        codeBytes: codeBytes,
      ).encode(),
      senderSortsAbove: false,
      readsVersion1: readsVersion1,
    ),
  ),
]);

/// A's firmware DM [text] stamped [time], as a flood that passed A277.
Uint8List _firmwareDmFromA(int time, String text) => _rxLog([
  0x09, 0x41, 0xA2, 0x77, bPub[0], aPub[0],
  ...PassingCopyOpener.encryptThenMac(secret, [
    time & 0xFF, (time >> 8) & 0xFF, (time >> 16) & 0xFF, time >> 24, 0,
    ...utf8.encode(text),
  ]),
]);

/// A MeshTrax DM from A, heard as A277 passes it on.
Uint8List _dmFromA({
  int number = 7,
  int tryNumber = 0,
  int version = directVersion0,
  int got = 0,
  int gotTries = 0,
}) =>
    _rxLog([
  (payloadTypeGRPDATA << 2) | 0x01,
  0x41, 0xA2, 0x77,
  ...MeshTraxPacket.seal(
    secret,
    toByte: bPub[0],
    fromByte: aPub[0],
    dataType: dataTypeMeshTraxDm,
    blob: frameDirect(
      DirectMessage(
        number: number,
        tryNumber: tryNumber,
        time: 1796170000,
        packing: textPlain,
        text: Uint8List.fromList(utf8.encode('from A')),
        got: got,
        gotTries: gotTries,
      ).encode(),
      senderSortsAbove: false,
      version: version,
    ),
  ),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late MessageRetryService retry;
  late Contact a;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  /// The app holds a send back until the radio has been quiet a moment
  /// after the last packet it heard.
  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 150 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await settle();
  }

  Future<Message> mine(String text) async => (await c.loadMessagesFor(a))
      .singleWhere((m) => m.isOutgoing && m.text == text);

  /// What a MeshTrax packet handed to the radio holds, routed or flooded.
  ({
    int dataType,
    int version,
    bool readsVersion1,
    bool senderSortsAbove,
    Uint8List message,
  }) openedAny(Uint8List frame) {
    final hops = frame[3] & 0x3F;
    final width = (frame[3] >> 6) + 1;
    final payload = frame.sublist(4 + hops * width);
    expect(payload.sublist(0, 2), [aPub[0], bPub[0]], reason: 'to A, from B');
    final o = MeshTraxPacket.open(secret, payload)!;
    final framed = unframeDirect(o.blob)!;
    return (
      dataType: o.dataType,
      version: framed.version,
      readsVersion1: framed.readsVersion1,
      senderSortsAbove: framed.senderSortsAbove,
      message: framed.message,
    );
  }

  /// What a MeshTrax packet handed to the radio holds, which must be routed
  /// on the stored route to A.
  ({
    int dataType,
    int version,
    bool readsVersion1,
    bool senderSortsAbove,
    Uint8List message,
  }) opened(Uint8List frame) {
    expect(frame.sublist(0, 4 + routeToA.length), [
      cmdSendRawPacket, 0, (payloadTypeGRPDATA << 2) | 0x02, 0x43, ...routeToA,
    ]);
    return openedAny(frame);
  }

  bool flooded(Uint8List frame) => frame[2] & 0x03 == 0x01;

  /// A connector as the app starts one, with [prefs] already saved.
  Future<void> start([Map<String, Object> prefs = const {}]) async {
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
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame());
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    a = c.contacts.single;
    await c.preparePassingCopiesForTest();
  }

  // What is saved before the app starts, for a group to set.
  var savedAtStart = <String, Object>{};
  setUp(() => start(savedAtStart));

  tearDown(() => retry.dispose());

  test('a contact not known to run MeshTrax gets the firmware DM', () async {
    await c.sendMessage(a, 'one');
    await settle();
    expect(c.firmwareDms, hasLength(1));
    expect(c.ours, isEmpty);
    expect((await mine('one')).viaMeshTrax, isNull,
        reason: 'nothing to say about the way it went');
  });

  // Owner, 2026-11-27: the message box counts against "the flood figure,
  // 126 packed bytes" (124 since the try number is counted); 2026-11-28: "let's start with the one we know will
  // go MeshTrax DM", so against what a routed try holds too.
  test('the room the message box counts against is what every try holds',
      () {
    expect(c.meshTraxDmTextRoomFor(a), 112,
        reason: 'three repeaters away: a route of up to five, its ends '
            'inside, holds less than a flood');
    c.graphDistanceTo = (_) => 1;
    expect(c.meshTraxDmTextRoomFor(a), 124,
        reason: 'one repeater between: the flood figure');
  });

  // Owner, 2026-11-28: "We need to be able to dm people in San Francisco
  // now ... They are many times more than 8 hops away." A flood grows by a
  // code at every repeater, and over 173 bytes the other phone's app never
  // sees it.
  group('a contact far away', () {
    /// A contact [hops] repeaters away, with no route on the radio.
    void far(int hops) {
      c.handleFrameForTest(
          Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
      c.handleFrameForTest(_contactFrame(route: false));
      c.handleFrameForTest(
          Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
      a = c.contacts.single;
      c.graphDistanceTo = (_) => hops;
      c.handleFrameForTest(_ackFromA());
    }

    test('the room is what is still heard at their distance', () {
      far(14);
      expect(c.meshTraxDmTextRoomFor(a), 96,
          reason: '16 repeaters allowed for: a flood holds 108, a route of '
              '16 with its ends inside 96');
      far(30);
      expect(c.meshTraxDmTextRoomFor(a), 64,
          reason: 'no more than a path can hold, 32 repeaters: a flood '
              'holds 76');
      far(3);
      expect(c.meshTraxDmTextRoomFor(a), 112);
    });

    test('a flood of a text of that room is still heard after 16 repeaters',
        () async {
      far(14);
      final fits = List.generate(108, (i) => 'Q7#Z'[i % 4]).join();
      await c.sendMessage(a, fits);
      await until(() => c.ours.isNotEmpty);
      expect(c.firmwareDms, isEmpty);
      // The frame less its two command bytes is the packet; sixteen
      // repeaters add 32 bytes of codes.
      expect(c.ours.single.length - 2 + 32,
          lessThanOrEqualTo(heardPacketMaxBytes));

      // Answered, so no further try of it follows.
      final first = DirectMessage.decode(unframeDirect(
              MeshTraxPacket.open(secret, c.ours.single.sublist(4))!.blob)!
          .message)!;
      c.handleFrameForTest(_ackFromA(number: first.number));
      await settle();

      // A text that fits a near contact's room does not fit this one's,
      // and goes the firmware's way at once: no flood nobody would see.
      await c.sendMessage(a, List.generate(124, (i) => 'Q7#Z'[i % 4]).join());
      await until(() => c.firmwareDms.isNotEmpty);
      expect(c.ours, hasLength(1));
    });

    test('a long route is carried inside as its ends', () async {
      c.handleFrameForTest(_ackFromA());
      final route = _hex('A277AA771000200081673B0EAE10BD6ED1FE6D23EE40BECB');
      c.graphRouteCandidates = (_, {oneChanceFor}) => [
            PathSelection(
              pathBytes: route,
              hopCount: 12,
              hashSize: 2,
              useFlood: false,
              source: RouteSource.graph,
              estDelivery: 0.6,
            ),
          ];
      await c.sendMessage(a, 'far away');
      await until(() => c.ours.isNotEmpty);
      final frame = c.ours.single;
      expect(frame.sublist(0, 4 + route.length), [
        cmdSendRawPacket, 0, (payloadTypeGRPDATA << 2) | 0x02, 0x4C, ...route,
      ], reason: 'the radios get every repeater');
      final dm = DirectMessage.decode(unframeDirect(
              MeshTraxPacket.open(secret, frame.sublist(4 + route.length))!
                  .blob)!
          .message)!;
      expect(dm.route, _hex('A277AA77EE40BECB'));
      expect(dm.routeHops, 12);
      expect(MeshTraxDmText.unpack(dm.packing, dm.text), 'far away');
    });

    test('their ACK of a flood names only the ends: both are told', () async {
      far(20);
      final ends = <(List<int>, List<int>)>[];
      final replies = <List<int>>[];
      c.onMeshTraxFloodEnds = (_, first, last, _) => ends.add((first, last));
      c.onMeshTraxFloodPath = (_, path, _) => replies.add(path);
      await c.sendMessage(a, 'that far');
      await until(() => c.ours.isNotEmpty);
      final dm = DirectMessage.decode(unframeDirect(
              MeshTraxPacket.open(secret, c.ours.single.sublist(4))!.blob)!
          .message)!;
      c.handleFrameForTest(_ackFromA(
          number: dm.number,
          cameBy: _hex('A277AA77EE40BECB'),
          cameByHops: 30));
      await settle();
      expect(ends.single.$1, _hex('A277'));
      expect(ends.single.$2, _hex('BECB'));
      expect(replies, isEmpty, reason: 'four repeaters are not the route');
      expect((await mine('that far')).status, MessageStatus.delivered);
    });
  });

  test('a text of exactly that room goes as MeshTrax, one byte more does not',
      () async {
    // The radio holds no route: the try floods, as the box assumes.
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame(route: false));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    a = c.contacts.single;
    c.handleFrameForTest(_ackFromA());
    // Nothing Smaz can shrink.
    final fits = List.generate(124, (i) => 'Q7#Z'[i % 4]).join();
    await c.sendMessage(a, fits);
    await until(() => c.ours.isNotEmpty);
    expect(c.ours, hasLength(1));
    expect(c.firmwareDms, isEmpty);
    expect(c.ours.single.length - 2, lessThanOrEqualTo(heardPacketMaxBytes - 16),
        reason: 'still heard after eight repeaters added their codes');
    expect((await mine(fits)).viaMeshTrax, isTrue);
  });

  // A radio may be in use from a 1.12.1 app. Owner, 2026-12-17, of the
  // first one going by flood: "I don't like" it (dm-rules.md, section 4,
  // "Its way").
  test("a firmware DM from them is answered once with MeshTrax's hello: by "
      "the chooser's way, version 0 with the bit", () async {
    c.handleFrameForTest(_rxLog(firmwareDmFlooded));
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    expect(flooded(c.ours.single), isFalse,
        reason: 'it goes as every ACK goes, by the chooser\'s way: with '
            'Pathfinder off, the route the radio holds to them');
    final hello = openedAny(c.ours.single);
    expect(hello.dataType, dataTypeMeshTraxAck);
    expect(hello.senderSortsAbove, isTrue);
    expect(hello.version, directVersion0);
    expect(hello.readsVersion1, isTrue);
    final ack = DirectAck.decode(hello.message)!;
    expect(ack.number, 0, reason: 'it answers no MeshTrax DM');
    expect(ack.level, 12);

    // Another copy, and another DM of theirs: no second hello.
    c.handleFrameForTest(_rxLog(firmwareDmFlooded));
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    expect(c.ours, hasLength(1));
  });

  // Field, 2026-11-28: every DM from a contact beside this radio came on a
  // route, heard first as its sender put it on the air (a hop still to go)
  // and again as the repeater passed it on.
  test('a routed firmware DM, heard on its way and then at its end, is '
      'answered with one hello', () async {
    final payload = firmwareDmFlooded.sublist(4);
    c.handleFrameForTest(_rxLog([0x0A, 0x41, 0xA2, 0x77, ...payload]));
    c.handleFrameForTest(_rxLog([0x0A, 0x40, ...payload]));
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(c.ours, hasLength(1));
    final hello = DirectAck.decode(openedAny(c.ours.single).message)!;
    expect(hello.number, 0);
  });

  // Simulator, 2026-12-17: a routed hello lost on its way left two phones
  // on standard DMs through a whole meeting.
  test('a hello goes again on their next two new standard DMs, not on a '
      'copy of one answered', () async {
    Future<void> theyWrite(int time) async {
      c.handleFrameForTest(_firmwareDmFromA(time, 'hi $time'));
      await Future<void>.delayed(const Duration(milliseconds: 2600));
    }

    await theyWrite(1796170100);
    expect(c.ours, hasLength(1));
    await theyWrite(1796170100);
    expect(c.ours, hasLength(1), reason: 'the same DM again');
    await theyWrite(1796170160);
    await theyWrite(1796170220);
    expect(c.ours, hasLength(3), reason: 'their next two new DMs');
    await theyWrite(1796170280);
    expect(c.ours, hasLength(3), reason: 'then ten minutes, then an hour');
    final dmTimes = [
      for (final f in c.ours) DirectAck.decode(openedAny(f).message)!.dmTime,
    ];
    expect(dmTimes, [1796170100, 1796170160, 1796170220]);
  });

  // Audit, 2026-11-28: every hello was the same packet, which a repeater
  // that carried the first drops; and one went every minute to every
  // contact on a stock app.
  test('a hello is said again after ten minutes, then an hour, and no two '
      'are the same packet', () async {
    Future<void> theyWrite() async {
      c.handleFrameForTest(_rxLog(firmwareDmFlooded));
      await Future<void>.delayed(const Duration(milliseconds: 2600));
    }

    await theyWrite();
    expect(c.ours, hasLength(1));
    c.ageMeshTraxHellosForTest(const Duration(minutes: 9));
    await theyWrite();
    expect(c.ours, hasLength(1), reason: 'not yet ten minutes');
    c.ageMeshTraxHellosForTest(const Duration(minutes: 2));
    await theyWrite();
    expect(c.ours, hasLength(2), reason: 'ten minutes after the first');
    c.ageMeshTraxHellosForTest(const Duration(minutes: 30));
    await theyWrite();
    expect(c.ours, hasLength(2), reason: 'an hour after the second');
    c.ageMeshTraxHellosForTest(const Duration(minutes: 31));
    await theyWrite();
    expect(c.ours, hasLength(3));
    expect([for (final f in c.ours) flooded(f)], [false, false, false],
        reason: "each goes the chooser's way, the first too");

    final hellos = [
      for (final f in c.ours) DirectAck.decode(openedAny(f).message)!,
    ];
    expect(hellos.map((h) => h.number).toSet(), {0});
    expect(hellos.map((h) => h.tryNumber).toSet(), hasLength(3),
        reason: 'a repeater drops a packet it has carried');
    expect({for (final f in c.ours) f.join(',')}, hasLength(3));
  });

  // Simulator, 2026-12-05 to 07: the first hello arrived 31 of 58 times,
  // and in 9 of 42 runs neither phone's did, so both sent standard DMs for
  // the whole run. A hello went once with nothing listening for a
  // repeater's copy of it, where the ACK of a MeshTrax DM is listened for.
  group('a hello is listened for, as the ACK of a MeshTrax DM is', () {
    final theirDm = firmwareDmFlooded.sublist(4);

    Future<Uint8List> floodedHello({List<int>? came}) async {
      c.meshTraxAckEchoWaitMs = 600;
      // Pathfinder knows no way to them: the chooser floods, and the hello
      // with it (dm-rules.md, section 4, "Its way").
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      c.handleFrameForTest(_rxLog(came ?? firmwareDmFlooded));
      await until(() => c.ours.isNotEmpty);
      expect(flooded(c.ours.single), isTrue);
      return c.ours.single;
    }

    test('no repeater heard passing it on: it goes once more as a new '
        'packet, the same hello marked a copy, and no more', () async {
      final hello = await floodedHello();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(c.ours, hasLength(2));
      final again = c.ours[1];
      expect(flooded(again), isTrue);
      expect(again, isNot(hello),
          reason: 'a repeater that received the first drops the same bytes');
      final first = DirectAck.decode(openedAny(hello).message)!;
      final second = DirectAck.decode(openedAny(again).message)!;
      expect(first.copy, 0);
      expect(second.copy, 1);
      expect((second..copy = 0).encode(), first.encode());
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      expect(c.ours, hasLength(2));
    });

    test('a repeater heard passing it on: it goes once', () async {
      final hello = await floodedHello();
      c.handleFrameForTest(
          _rxLog([hello[2], 0x41, 0x10, 0x00, ...hello.sublist(4)]));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(c.ours, hasLength(1));
    });

    test('no repeater heard here at all: it goes once, its silence says '
        'nothing', () async {
      // Their DM, heard straight from them.
      await floodedHello(came: [0x09, 0x00, ...theirDm]);
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(c.ours, hasLength(1));
    });

    test('a routed one, its first repeater not heard passing it on: once '
        'more, as a new packet', () async {
      await floodedHello(came: [0x09, 0x00, ...theirDm]);
      c.ageMeshTraxHellosForTest(const Duration(minutes: 11));
      // Pathfinder off: the route the radio holds to them.
      c.graphRouteCandidates = null;
      // Their next DM comes through BEEF, the first repeater of the route
      // to them: it is heard here.
      c.handleFrameForTest(_rxLog([0x09, 0x41, 0xBE, 0xEF, ...theirDm]));
      await until(() => c.ours.length > 1);
      final routed = c.ours[1];
      expect(flooded(routed), isFalse);
      await Future<void>.delayed(const Duration(seconds: 3));
      expect(c.ours, hasLength(3));
      final again = c.ours[2];
      expect(flooded(again), isFalse);
      expect(again, isNot(routed), reason: 'a new packet');
      expect(DirectAck.decode(openedAny(again).message)!.copy, 1);
      await Future<void>.delayed(const Duration(seconds: 3));
      expect(c.ours, hasLength(3), reason: 'once more, no more');
    });
  });

  // Field, 2026-12-01: a contact's phone learned of mine from my MeshTrax
  // ACK, then got three standard DMs of mine and sent back no MeshTrax ACK,
  // as it already knew mine ran MeshTrax; my phone learned of theirs only
  // when their next DM came, five minutes later.
  test('a standard DM from a 1.12.2 contact gets a MeshTrax ACK back, at '
      'most once a minute', () async {
    c.handleFrameForTest(_ackFromA(readsVersion1: true));
    expect(c.runsMeshTrax(pubKeyToHex(aPub)), isTrue);
    expect(c.readsMeshTraxVersion1(pubKeyToHex(aPub)), isTrue);
    expect(c.ours, isEmpty);

    Future<void> theyWrite() async {
      c.handleFrameForTest(_rxLog(firmwareDmFlooded));
      await Future<void>.delayed(const Duration(milliseconds: 2600));
    }

    await theyWrite();
    expect(c.ours, hasLength(1));
    final ack = openedAny(c.ours.single);
    expect(ack.dataType, dataTypeMeshTraxAck);
    expect(ack.version, directVersion0,
        reason: 'always version 0 with the bit, which both versions read');
    expect(DirectAck.decode(ack.message)!.number, 0,
        reason: 'it answers no MeshTrax DM');

    await theyWrite();
    expect(c.ours, hasLength(1), reason: 'the same minute');
    c.ageMeshTraxHellosForTest(MeshCoreConnector.meshTraxKnownAckGap);
    await theyWrite();
    expect(c.ours, hasLength(2));
  });

  // Review, 2026-12-01: 1.12.1 takes any MeshTrax ACK as "MeshTrax again"
  // and clears its user's Standard button.
  test('a standard DM from a 1.12.1 contact that knows this phone runs '
      'MeshTrax gets none: it would undo their Standard button', () async {
    c.handleFrameForTest(_dmFromA());
    expect(c.readsMeshTraxVersion1(pubKeyToHex(aPub)), isFalse);
    await until(() => c.ours.isNotEmpty);
    final answered = c.ours.length;
    c.handleFrameForTest(_rxLog(firmwareDmFlooded));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    c.ageMeshTraxHellosForTest(const Duration(hours: 2));
    c.handleFrameForTest(_rxLog(firmwareDmFlooded));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(c.ours, hasLength(answered), reason: 'only the ACK of their DM');
  });

  test('a 1.12.1 contact that may not know this phone is told, as anyone '
      'else is', () async {
    // Their phone sent the MeshTrax ACK for a standard DM of mine, which
    // 1.12.1 sends only to a phone it does not know runs MeshTrax.
    c.handleFrameForTest(_ackFromA());
    c.handleFrameForTest(_rxLog(firmwareDmFlooded));
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    expect(c.ours, hasLength(1));
    expect(flooded(c.ours.single), isFalse,
        reason: "by the chooser's way: the route the radio holds to them");
  });

  test('a routed firmware DM heard only at its end is answered too',
      () async {
    c.handleFrameForTest(_rxLog([0x0A, 0x40, ...firmwareDmFlooded.sublist(4)]));
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(c.ours, hasLength(1));
  });

  test("after their MeshTrax ACK, a DM goes as MeshTrax's packet and their "
      'ACK delivers it', () async {
    c.handleFrameForTest(_ackFromA());
    expect(c.runsMeshTrax(a.publicKeyHex), isTrue);

    await c.sendMessage(a, 'Meet at the trailhead at nine');
    await until(() => c.ours.isNotEmpty);
    expect(c.firmwareDms, isEmpty, reason: 'not the firmware way as well');
    final sent = opened(c.ours.single);
    expect(sent.dataType, dataTypeMeshTraxDm);
    expect(sent.senderSortsAbove, isTrue, reason: "B's key sorts above A's");
    final dm = DirectMessage.decode(sent.message)!;
    expect(dm.tryNumber, 0);
    expect(dm.route, routeToA, reason: 'the route it was sent on');
    expect(MeshTraxDmText.unpack(dm.packing, dm.text),
        'Meet at the trailhead at nine');
    expect(dm.packing, textSmaz, reason: 'packed without a setting');
    final stored = await mine('Meet at the trailhead at nine');
    expect(stored.status, MessageStatus.sent);
    expect(stored.viaMeshTrax, isTrue, reason: 'the way it went');
    expect(dm.time, stored.timestamp.millisecondsSinceEpoch ~/ 1000);

    // An ACK for another try or another message changes nothing.
    c.handleFrameForTest(_ackFromA(number: dm.number, tryNumber: 1));
    c.handleFrameForTest(_ackFromA(number: dm.number + 1));
    await settle();
    expect((await mine('Meet at the trailhead at nine')).status,
        MessageStatus.sent);

    c.handleFrameForTest(_ackFromA(number: dm.number));
    await settle();
    expect((await mine('Meet at the trailhead at nine')).status,
        MessageStatus.delivered);
  });

  // Owner, 2026-11-28: the ACK's data must not go to waste. Their ACK lists
  // every try of the message that reached them.
  test('their ACK of a later try names a try whose own ACK never came: '
      'Pathfinder is told it arrived', () async {
    c.handleFrameForTest(_ackFromA());
    final arrived = <List<int>>[];
    c.onMeshTraxTryArrived = (contact, route, {number, tryNumber}) =>
        arrived.add(route.pathBytes.sublist(0, route.hopCount * route.hashSize));
    await c.sendMessage(a, 'did the first one get there');
    await until(() => c.ours.isNotEmpty);
    final dm = DirectMessage.decode(opened(c.ours.single).message)!;

    // An ACK that lists only its own try says nothing of another.
    c.handleFrameForTest(_ackFromA(number: dm.number, tryNumber: 1));
    expect(arrived, isEmpty);
    // Try 1's ACK, listing tries 0 and 1.
    c.handleFrameForTest(
        _ackFromA(number: dm.number, tryNumber: 2, triesArrived: 5));
    expect(arrived, [routeToA]);
    // Told once.
    c.handleFrameForTest(
        _ackFromA(number: dm.number, tryNumber: 3, triesArrived: 13));
    expect(arrived, hasLength(1));
  });

  test('my next DM tells them which ACK of theirs I heard', () async {
    c.handleFrameForTest(_ackFromA());
    await c.sendMessage(a, 'first');
    await until(() => c.ours.isNotEmpty);
    final first = DirectMessage.decode(opened(c.ours.single).message)!;
    expect(first.ackHeardOf, isNull, reason: 'no ACK of theirs heard yet');
    c.handleFrameForTest(_ackFromA(number: first.number));
    await settle();

    await c.sendMessage(a, 'second');
    await until(() => c.ours.length == 2);
    final second = DirectMessage.decode(opened(c.ours[1]).message)!;
    expect(second.ackHeardOf, (number: first.number, tryNumber: 0));
  });

  // Owner, 2026-12-06: "I think we should always include it. It seems like
  // a free way to get an extra ACK out."
  group('a DM says which DM of theirs arrived', () {
    List<DirectMessage> dms() => [
          for (final o in c.ours.map(openedAny))
            if (o.dataType == dataTypeMeshTraxDm)
              DirectMessage.decode(o.message)!,
        ];

    setUp(() {
      c.meshTraxBest = (_) => _hex('BEEF88A27790');
      c.handleFrameForTest(_ackFromA(readsVersion1: true));
    });

    test('mine names the last DM of theirs, and its tries that arrived',
        () async {
      c.handleFrameForTest(_dmFromA(number: 41, version: directVersion1));
      c.handleFrameForTest(
          _dmFromA(number: 41, tryNumber: 2, version: directVersion1));
      await c.sendMessage(a, 'reply');
      await until(() => dms().isNotEmpty);
      expect(dms().single.got, 41);
      expect(dms().single.gotTries, 5, reason: 'tries 0 and 2');
    });

    test('none of theirs has arrived: mine names none', () async {
      await c.sendMessage(a, 'first word');
      await until(() => dms().isNotEmpty);
      expect(dms().single.got, 0);
      expect(dms().single.gotTries, 0);
    });

    test('15 minutes on it tells them nothing: mine names none', () async {
      c.handleFrameForTest(_dmFromA(number: 41, version: directVersion1));
      c.ageMeshTraxGotForTest(const Duration(minutes: 14));
      await c.sendMessage(a, 'soon');
      await until(() => dms().isNotEmpty);
      expect(dms().single.got, 41);
      c.handleFrameForTest(
          _ackFromA(number: dms().single.number, readsVersion1: true));
      c.ageMeshTraxGotForTest(const Duration(minutes: 2));
      await c.sendMessage(a, 'late');
      await until(() => dms().length == 2);
      expect(openedAny(c.ours.last).version, directVersion1);
      expect(dms()[1].got, 0);
    });

    test('to 1.12.1, version 0: mine names none', () async {
      // Version 0 without the bit: they are on 1.12.1.
      c.handleFrameForTest(_dmFromA(number: 41));
      await c.sendMessage(a, 'reply');
      await until(() => dms().isNotEmpty);
      expect(openedAny(c.ours.last).version, directVersion0);
      expect(dms().single.got, 0);
    });

    test('a text of the full room: it gives way last, and goes with seven '
        'bytes less', () async {
      // The radio holds no route: the tries flood, as the box assumes.
      c.handleFrameForTest(
          Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
      c.handleFrameForTest(_contactFrame(route: false));
      c.handleFrameForTest(
          Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
      a = c.contacts.single;
      // A number as the clock gives it in December 2026: seven bytes to say.
      c.handleFrameForTest(
          _dmFromA(number: 29325538, version: directVersion1));
      final room = c.meshTraxDmTextRoomFor(a);
      String text(int n) => List.generate(n, (i) => 'Q7#Z'[i % 4]).join();
      await c.sendMessage(a, text(room));
      await until(() => dms().isNotEmpty);
      expect(c.firmwareDms, isEmpty);
      expect(dms().single.got, 0);
      expect(dms().single.hears.sublist(0, 3), _hex('BEEF88'));
      c.handleFrameForTest(
          _ackFromA(number: dms().single.number, readsVersion1: true));

      await c.sendMessage(a, text(room - 7));
      await until(() => dms().length == 2);
      expect(dms()[1].got, 29325538);
      expect(dms()[1].hears.sublist(0, 3), _hex('BEEF88'));
    });

    test('theirs names my DM: it is delivered, though no ACK came',
        () async {
      await c.sendMessage(a, 'did it get there');
      await until(() => dms().isNotEmpty);
      final dm = dms().single;
      // Another message, or a try never sent, changes nothing.
      c.handleFrameForTest(_dmFromA(
          number: 41, version: directVersion1, got: dm.number + 1, gotTries: 1));
      c.handleFrameForTest(_dmFromA(
          number: 42, version: directVersion1, got: dm.number, gotTries: 2));
      await settle();
      expect((await mine('did it get there')).status, MessageStatus.sent);

      c.handleFrameForTest(_dmFromA(
          number: 43, version: directVersion1, got: dm.number, gotTries: 1));
      await settle();
      expect((await mine('did it get there')).status, MessageStatus.delivered);
    });

    test('theirs names two tries of my DM: Pathfinder is told the earlier '
        'one arrived', () async {
      retry.setMaxRetries(3);
      final arrived = <List<int>>[];
      c.onMeshTraxTryArrived = (contact, route, {number, tryNumber}) => arrived
          .add(route.pathBytes.sublist(0, route.hopCount * route.hashSize));
      await c.sendMessage(a, 'twice');
      for (var i = 0; i < 900 && !dms().any((d) => d.tryNumber == 1); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      final number = dms().first.number;
      c.handleFrameForTest(_dmFromA(
          number: 41, version: directVersion1, got: number, gotTries: 3));
      await settle();
      expect(arrived, [routeToA]);
      expect((await mine('twice')).status, MessageStatus.delivered);
      // Said once.
      c.handleFrameForTest(_dmFromA(
          number: 42, version: directVersion1, got: number, gotTries: 3));
      expect(arrived, hasLength(1));
    }, timeout: const Timeout(Duration(minutes: 4)));
  });

  test('with that note to carry, a text of the full room still goes as '
      'MeshTrax', () async {
    // The radio holds no route: the tries flood, as the box assumes.
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame(route: false));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    a = c.contacts.single;
    DirectMessage dmIn(Uint8List frame) => DirectMessage.decode(unframeDirect(
            MeshTraxPacket.open(secret, frame.sublist(4))!.blob)!
        .message)!;
    c.handleFrameForTest(_ackFromA());
    await c.sendMessage(a, 'first');
    await until(() => c.ours.isNotEmpty);
    c.handleFrameForTest(_ackFromA(number: dmIn(c.ours.single).number));
    await settle();

    // Nothing Smaz can shrink, and exactly the room the box counts.
    final fits = List.generate(124, (i) => 'Q7#Z'[i % 4]).join();
    await c.sendMessage(a, fits);
    await until(() => c.ours.length == 2);
    expect(c.firmwareDms, isEmpty);
    final dm = dmIn(c.ours[1]);
    expect(dm.text, hasLength(124));
    expect(c.ours[1].length - 2, lessThanOrEqualTo(heardPacketMaxBytes - 16),
        reason: 'still heard after eight repeaters added their codes');
  });

  // Owner, 2026-11-28: "We do not use our MeshTrax DM on 1-byte. Just
  // standard DM."
  test('a radio writing 1-byte repeater codes sends the standard DM, and '
      'no hello', () async {
    c.handleFrameForTest(_ackFromA());
    expect(c.runsMeshTrax(a.publicKeyHex), isTrue);
    expect(c.canSendMeshTraxDms, isTrue);
    c.handleFrameForTest(_deviceInfo()..[81] = 0); // 1-byte path hashes
    expect(c.canSendMeshTraxDms, isFalse,
        reason: 'the message box is the standard box on this radio');
    await c.sendMessage(a, 'the standard way');
    await until(() => c.firmwareDms.isNotEmpty);
    expect(c.ours, isEmpty);

    c.handleFrameForTest(_rxLog(firmwareDmFlooded));
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    expect(c.ours, isEmpty, reason: 'it does not say it runs MeshTrax');
  });

  // Owner, 2026-11-28: "Once we have someone on MeshTrax they stay there
  // until the user presses a button ... it sticks in MeshTrax mode and only
  // leaves when the user says so." Field, the same day: two tries with no
  // MeshTrax ACK took two phones off MeshTrax for an hour.
  group('MeshTrax mode stays until the user leaves it', () {
    final key = pubKeyToHex(aPub);

    test('nothing answered: still on MeshTrax, and only the last try of the '
        'message went as a standard DM', () async {
      retry.setMaxRetries(2);
      c.meshTraxBest = (_) => _hex('BEEF88');
      c.handleFrameForTest(_ackFromA(readsVersion1: true));
      await c.sendMessage(a, 'nobody home');
      await until(() => c.ours.isNotEmpty);
      expect(c.firmwareDms, isEmpty, reason: 'the first try is MeshTrax');
      expect(opened(c.ours.single).version, directVersion1);
      // The try times out; the second, the last, goes the standard way.
      for (var i = 0; i < 600 && c.firmwareDms.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect(c.firmwareDms, hasLength(1));
      expect(c.ours, hasLength(1));
      expect(c.runsMeshTrax(key), isTrue);
      expect(c.sendsMeshTrax(key), isTrue, reason: 'the mode did not leave');
      // Simulator, 2026-12-17: an unanswered DM says nothing of the
      // version their phone reads.
      expect(c.readsMeshTraxVersion1(key), isTrue);
    }, timeout: const Timeout(Duration(minutes: 3)));

    // Field, 2026-12-02: their radio on, their MeshTrax not running. Each
    // DM spent four or five MeshTrax tries, about a minute, before the
    // standard DM their radio answered in under a second.
    Future<void> lastTryAnswered(String text) async {
      await c.sendMessage(a, text);
      for (var i = 0;
          i < 600 && !c.firmwareDms.any((f) => utf8.decode(f.sublist(13)) == text);
          i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      final dm = c.firmwareDms.last;
      final ts = ByteData.sublistView(dm, 3, 7).getUint32(0, Endian.little);
      final code =
          MessageRetryService.computeExpectedAckHash(ts, dm[2], text, bPub);
      c.handleFrameForTest(Uint8List.fromList(
          [pushCodeSendConfirmed, ..._u32(code), ..._u32(600)]));
    }

    test('their radio answers the standard last try, their phone answered no '
        'MeshTrax try: standard DMs until their phone sends a MeshTrax '
        'packet', () async {
      retry.setMaxRetries(2);
      c.handleFrameForTest(_ackFromA());
      await lastTryAnswered('nobody home');
      expect(c.ours, hasLength(1), reason: 'the first try was MeshTrax');
      expect(c.sendsMeshTrax(key), isFalse);
      expect(c.meshTraxNotAnswering(key), isTrue);
      expect(c.runsMeshTrax(key), isTrue, reason: 'still known to run it');
      expect(PrefsManager.instance.getStringList('meshtrax_not_answering'),
          [startsWith('$key:')]);

      await c.sendMessage(a, 'still asleep?');
      await until(() => c.firmwareDms.length > 1);
      expect(c.ours, hasLength(1), reason: 'its first try is a standard DM');

      // Their MeshTrax, 1.12.2, runs again: it answers a standard DM of
      // mine.
      c.meshTraxBest = (_) => _hex('BEEF88');
      c.handleFrameForTest(_ackFromA(number: 0, readsVersion1: true));
      expect(c.meshTraxNotAnswering(key), isFalse);
      expect(c.sendsMeshTrax(key), isTrue);
      expect(PrefsManager.instance.getStringList('meshtrax_not_answering'),
          isEmpty);
    }, timeout: const Timeout(Duration(minutes: 3)));

    // Simulator, 2026-12-17: with their app closed, giving version 0 its
    // turn first (in case a 1.12.1 app shares their radio) cost a whole DM
    // and failed one. A 1.12.1 app reads the standard DMs.
    test('after version-1 tries too, their radio answering the standard last '
        'try says their MeshTrax is not running', () async {
      retry.setMaxRetries(2);
      c.meshTraxBest = (_) => _hex('BEEF88');
      c.handleFrameForTest(_ackFromA(readsVersion1: true));
      await lastTryAnswered('version one');
      expect(c.meshTraxNotAnswering(key), isTrue);
      expect(c.sendsMeshTrax(key), isFalse);
      expect(c.readsMeshTraxVersion1(key), isTrue);
    }, timeout: const Timeout(Duration(minutes: 3)));

    // Review, 2026-12-02: their phone's MeshTrax ACK for that standard DM
    // can come before their radio's ACK.
    test('a MeshTrax packet of theirs before their radio answers: nothing is '
        'decided', () async {
      retry.setMaxRetries(2);
      c.handleFrameForTest(_ackFromA());
      await c.sendMessage(a, 'quick hello');
      for (var i = 0; i < 600 && c.firmwareDms.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      c.handleFrameForTest(_ackFromA(number: 0));
      final dm = c.firmwareDms.single;
      final ts = ByteData.sublistView(dm, 3, 7).getUint32(0, Endian.little);
      c.handleFrameForTest(Uint8List.fromList([
        pushCodeSendConfirmed,
        ..._u32(MessageRetryService.computeExpectedAckHash(
            ts, dm[2], 'quick hello', bPub)),
        ..._u32(600),
      ]));
      expect(c.meshTraxNotAnswering(key), isFalse);
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('the button: standard DMs to them, until a MeshTrax DM of theirs '
        'arrives', () async {
      c.handleFrameForTest(_ackFromA());
      c.setMeshTraxStandard(key, true);
      expect(c.runsMeshTrax(key), isTrue, reason: 'still known to run it');
      expect(c.sendsMeshTrax(key), isFalse);
      expect(PrefsManager.instance.getStringList('meshtrax_standard_by_user'),
          [key]);

      await c.sendMessage(a, 'the standard way please');
      await until(() => c.firmwareDms.isNotEmpty);
      expect(c.ours, isEmpty);

      // Their phone sends back a MeshTrax ACK for every standard DM of
      // mine: it would undo the button every time.
      c.handleFrameForTest(_ackFromA(number: 0));
      expect(c.sendsMeshTrax(key), isFalse,
          reason: 'a MeshTrax ACK for a standard DM leaves the choice');

      c.handleFrameForTest(_dmFromA());
      expect(c.sendsMeshTrax(key), isTrue,
          reason: 'their MeshTrax DM brings it back');
      expect(PrefsManager.instance.getStringList('meshtrax_standard_by_user'),
          isEmpty);
    });

    test('the button again brings it back too', () {
      c.handleFrameForTest(_ackFromA());
      c.setMeshTraxStandard(key, true);
      c.setMeshTraxStandard(key, false);
      expect(c.sendsMeshTrax(key), isTrue);
    });
  });

  // Audit, 2026-11-28: the box counted a packet without its try number, so
  // a text of exactly the room fitted the first try and no later one.
  // Owner, 2026-11-28: the wait for a MeshTrax ACK is today's wait plus
  // the ACK's way back.
  test('a MeshTrax try waits longer for its ACK than a standard one',
      () async {
    c.handleFrameForTest(_ackFromA());
    await c.sendMessage(a, 'how long');
    await until(() => c.ours.isNotEmpty);
    await settle();
    final standard = c.calculateTimeout(
        pathLength: 3,
        messageBytes: txtMsgPacketBytes('how long'.length, hops: 3),
        contact: a);
    expect((await mine('how long')).estimatedTimeoutMs,
        greaterThanOrEqualTo(standard + 600));
  });

  test('a text of exactly the room goes as MeshTrax on a later try too',
      () async {
    retry.setMaxRetries(3);
    c.handleFrameForTest(_ackFromA());
    // Nothing Smaz can shrink.
    final fits = List.generate(
        c.meshTraxDmTextRoomFor(a), (i) => 'Q7#Z'[i % 4]).join();
    await c.sendMessage(a, fits);
    // Nothing answers: the second try follows, and the last goes standard.
    for (var i = 0; i < 900 && c.firmwareDms.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final tries = [
      for (final frame in c.ours)
        DirectMessage.decode(unframeDirect(
                MeshTraxPacket.open(
                        secret,
                        // After the path: its length byte counts the codes.
                        frame.sublist(4 +
                            (frame[3] & 0x3F) * ((frame[3] >> 6) + 1)))!
                    .blob)!
            .message)!,
    ];
    // The second try may go out more than once, each a new packet under a
    // number of its own (owner, 2026-12-18: no packet twice).
    expect(tries.first.tryNumber, 0);
    final later = tries.skip(1).map((t) => t.tryNumber).toList();
    expect(later.first, 1);
    expect(later.map((n) => n & 3).toSet(), {1}, reason: 'the same try');
    expect(later.toSet(), hasLength(later.length),
        reason: 'no two the same packet');
    expect(tries.map((t) => t.text.length).toSet(), {fits.length});
  }, timeout: const Timeout(Duration(minutes: 4)));

  // Coordinator, 2026-12-18: a standard DM's number above 3 rides in the
  // radio's tail byte, which a text over maxTextBytesForLateAttempt has no
  // room for, and the radio refuses it (composeMsgPacket). The one try
  // went as MeshTrax's packet, BEEF was not heard passing it on, and its
  // copy, the last try, falls back to a standard DM: under the try's own
  // number.
  test('a long text whose copy goes as a standard DM goes under its own '
      'number, never above 3', () async {
    retry.setMaxRetries(1);
    c.handleFrameForTest(_ackFromA());
    final long = '${'the ' * 39}then';
    expect(utf8.encode(long).length, greaterThan(maxTextBytesForLateAttempt));
    // BEEF, the first repeater of the route to A, is heard here: its
    // pass-on is listened for.
    c.handleFrameForTest(
        _rxLog([0x15, 0x41, 0xBE, 0xEF, ...List.filled(40, 0x5A)]));
    await c.sendMessage(a, long);
    await until(() => c.ours.isNotEmpty);
    expect(c.ours, hasLength(1), reason: 'the try goes as MeshTrax');
    for (var i = 0; i < 300 && c.firmwareDms.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(c.firmwareDms, hasLength(1),
        reason: 'not heard passed on: its copy, a standard DM');
    final dm = c.firmwareDms.single;
    expect(utf8.decode(dm.sublist(13, dm.length - 1)), long);
    expect(dm[2], 0, reason: 'the try\'s own number: the radio takes it');
  }, timeout: const Timeout(Duration(minutes: 2)));

  test("a text too long to be heard goes the firmware's way", () async {
    c.handleFrameForTest(_ackFromA());
    // Nothing Smaz can shrink.
    final long = List.generate(150, (i) => 'Q7#Z'[i % 4]).join();
    await c.sendMessage(a, long);
    await until(() => c.firmwareDms.isNotEmpty);
    expect(c.ours, isEmpty);
    expect(c.firmwareDms, hasLength(1));
    expect((await mine(long)).viaMeshTrax, isFalse,
        reason: 'to a contact on MeshTrax, but as a standard message');
  });

  // The radio holds no route to them, so the try floods; MeshTrax's ACK
  // names the repeaters that flood passed, as a path reply does.
  test("a flooded try's ACK tells Pathfinder the way the flood took",
      () async {
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame(route: false));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    a = c.contacts.single;
    final replies = <(String, List<int>, int)>[];
    c.onMeshTraxFloodPath =
        (contact, path, width) => replies.add((contact.publicKeyHex, path, width));
    c.handleFrameForTest(_ackFromA());

    await c.sendMessage(a, 'which way');
    await until(() => c.ours.isNotEmpty);
    final frame = c.ours.single;
    expect(frame.sublist(0, 4),
        [cmdSendRawPacket, 1, (payloadTypeGRPDATA << 2) | 0x01, 0x40],
        reason: 'a flood, 2-byte codes');
    final framed =
        unframeDirect(MeshTraxPacket.open(secret, frame.sublist(4))!.blob)!;
    final dm = DirectMessage.decode(framed.message)!;
    expect(dm.route, isEmpty, reason: 'a flood carries no route');

    c.handleFrameForTest(
        _ackFromA(number: dm.number, cameBy: _hex('A2771000')));
    await settle();
    final (key, path, width) = replies.single;
    expect(key, a.publicKeyHex);
    expect(path, _hex('A2771000'));
    expect(width, 2);
    expect((await mine('which way')).status, MessageStatus.delivered);
  });

  // Review of the audit's fix, 2026-11-28: the way my flood came to them
  // is written in my flood's codes. Read at the width their ACK names for
  // its own route, it named repeaters that do not exist, and those became
  // the route to them.
  test('the way a flood took is read at the width the flood went out with',
      () async {
    c.handleFrameForTest(Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]));
    c.handleFrameForTest(_contactFrame(route: false));
    c.handleFrameForTest(Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]));
    a = c.contacts.single;
    final replies = <(List<int>, int)>[];
    c.onMeshTraxFloodPath =
        (contact, path, width) => replies.add((path, width));
    c.handleFrameForTest(_ackFromA());
    await c.sendMessage(a, 'which width');
    await until(() => c.ours.isNotEmpty);
    final dm = DirectMessage.decode(unframeDirect(
            MeshTraxPacket.open(secret, c.ours.single.sublist(4))!.blob)!
        .message)!;
    // Their ACK went on a route in 3-byte codes; my flood went in 2-byte.
    c.handleFrameForTest(_ackFromA(
        number: dm.number, cameBy: _hex('A2771000BEEF'), codeBytes: 3));
    await settle();
    expect(replies.single.$1, _hex('A2771000BEEF'));
    expect(replies.single.$2, 2);
  });

  // Second audit, 2026-11-28: the radio learned a route while the DM waited
  // for quiet air. The route was chosen again and recorded, and the packet
  // was built from the one chosen before.
  test('a route learned while the DM waits: the packet leaves on the route '
      'chosen again', () async {
    c.handleFrameForTest(_ackFromA()); // the send now waits for quiet air
    await c.sendMessage(a, 'which way');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(c.ours, isEmpty, reason: 'still waiting');
    c.handleFrameForTest(Uint8List.fromList([pushCodePathUpdated, ...aPub]));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final learned = BytesBuilder()
      ..addByte(respCodeContact)
      ..add(aPub)
      ..add([advTypeChat, 0, 0x41])
      ..add(Uint8List(maxPathSize)..setRange(0, 2, [0xC0, 0xDE]))
      ..add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits))
      ..add([2, 0, 0, 0])
      ..add(Uint8List(8));
    c.handleFrameForTest(learned.toBytes());
    await until(() => c.ours.isNotEmpty);
    final frame = c.ours.single;
    final onAir =
        frame.sublist(4, 4 + (frame[3] & 0x3F) * ((frame[3] >> 6) + 1));
    final recorded = (await mine('which way')).pathBytes;
    expect(onAir, recorded,
        reason: 'the packet went the way the message says it went');
    expect(onAir, [0xC0, 0xDE]);
  });

  // A contact known before 1.12.2 may know this phone runs MeshTrax, and
  // its user may have pressed Standard: answered as 1.12.1 answers one.
  // VERSION 0: a 1.12.1 phone sends no MeshTrax ACK for a standard DM from
  // a phone it knows, so standard DMs to it end by themselves.
  group('standard DMs while their MeshTrax did not answer, after an hour',
      () {
    final key = pubKeyToHex(aPub);
    setUpAll(() => savedAtStart = {
          'meshtrax_contacts': [key],
          'meshtrax_not_answering': [
            '$key:${DateTime.now().subtract(const Duration(minutes: 61)).millisecondsSinceEpoch}',
          ],
        });
    tearDownAll(() => savedAtStart = {});

    test('MeshTrax is tried again', () {
      expect(c.meshTraxNotAnswering(key), isFalse);
      expect(c.sendsMeshTrax(key), isTrue);
    });
  });

  group('standard DMs while their MeshTrax did not answer, within the hour',
      () {
    final key = pubKeyToHex(aPub);
    setUpAll(() => savedAtStart = {
          'meshtrax_contacts': [key],
          'meshtrax_not_answering': [
            '$key:${DateTime.now().subtract(const Duration(minutes: 59)).millisecondsSinceEpoch}',
          ],
        });
    tearDownAll(() => savedAtStart = {});

    test('kept between runs of the app', () {
      expect(c.meshTraxNotAnswering(key), isTrue);
      expect(c.sendsMeshTrax(key), isFalse);
    });

    test('the button brings MeshTrax back', () {
      c.setMeshTraxStandard(key, false);
      expect(c.meshTraxNotAnswering(key), isFalse);
      expect(c.sendsMeshTrax(key), isTrue);
    });

    // 1.13.0 review: a long DM queued behind one whose standard last try
    // their radio answered was never sent, and failed.
    test('a text too long for a standard DM still goes as MeshTrax',
        () async {
      const text = 'Meet at the trailhead at 7:30 tomorrow morning. Bring '
          'water, a jacket and the radio. Weather looks good but it might '
          'be windy up top so dress warm and bring snacks for everyone.';
      expect(utf8.encode(text).length, greaterThan(maxContactMessageBytes()),
          reason: 'too long for a standard DM');
      expect(MeshTraxDmText.pack(text).bytes.length,
          lessThanOrEqualTo(c.meshTraxDmTextRoomFor(a)),
          reason: 'fits a MeshTrax DM');
      await c.sendMessage(a, text);
      await until(() => c.ours.isNotEmpty);
      expect(c.firmwareDms, isEmpty);
    });
  });

  group('on MeshTrax before this version', () {
    setUpAll(() => savedAtStart = {
          'meshtrax_contacts': [pubKeyToHex(aPub)],
        });
    tearDownAll(() => savedAtStart = {});

    test('a contact counts as knowing this phone', () async {
      c.handleFrameForTest(_rxLog(firmwareDmFlooded));
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(c.ours, isEmpty);
      expect(PrefsManager.instance.getStringList('meshtrax_knows_me'),
          [pubKeyToHex(aPub)]);
    });
  });

  group('the DM: version 1 to 1.12.2, version 0 to 1.12.1', () {
    final key = pubKeyToHex(aPub);

    test('to 1.12.1: version 0 with the bit, its route inside, and my best '
        'repeaters while there is room', () async {
      c.meshTraxBest = (_) => _hex('BEEF88A27790');
      c.handleFrameForTest(_ackFromA());
      await c.sendMessage(a, 'short one');
      await until(() => c.ours.isNotEmpty);
      final dm = opened(c.ours.last);
      expect(dm.version, directVersion0);
      expect(dm.readsVersion1, isTrue);
      final message = DirectMessage.decode(dm.message)!;
      expect(message.route, routeToA);
      expect(message.hears, _hex('BEEF88A27790'));
      expect(message.heardBy, isEmpty);
      c.handleFrameForTest(_ackFromA(number: message.number));

      // Nothing Smaz can shrink, the full room: the list gives way.
      final long = List.generate(c.meshTraxDmTextRoomFor(a),
          (i) => 'Q7#Z'[i % 4]).join();
      await c.sendMessage(a, long);
      await until(() => c.ours.length > 1);
      final tight = DirectMessage.decode(opened(c.ours.last).message)!;
      expect(utf8.decode(tight.text), long);
      expect(tight.route, routeToA);
      expect(c.firmwareDms, isEmpty);
    });

    // Owner, 2026-12-01: "the MeshTrax message DM carries the repeaters the
    // sender hears best and nothing more".
    test('to 1.12.2: version 1, no route inside, my best repeaters',
        () async {
      c.meshTraxBest = (_) => _hex('BEEF88A27790');
      c.handleFrameForTest(_ackFromA(readsVersion1: true));
      expect(c.readsMeshTraxVersion1(key), isTrue);
      await c.sendMessage(a, 'short one');
      await until(() => c.ours.isNotEmpty);
      final dm = opened(c.ours.last);
      expect(dm.version, directVersion1);
      final message = DirectMessage.decode(dm.message)!;
      expect(message.route, isEmpty);
      expect(message.routeHops, 0);
      expect(message.hears, _hex('BEEF88A27790'));
      c.handleFrameForTest(_ackFromA(number: message.number));

      // The full room: their best repeater still goes.
      final long = List.generate(c.meshTraxDmTextRoomFor(a),
          (i) => 'Q7#Z'[i % 4]).join();
      await c.sendMessage(a, long);
      await until(() => c.ours.length > 1);
      final tight = DirectMessage.decode(opened(c.ours.last).message)!;
      expect(utf8.decode(tight.text), long);
      expect(tight.hears.sublist(0, 3), _hex('BEEF88'),
          reason: 'my best repeater at least');
      expect(c.firmwareDms, isEmpty);
    });

    test('the room to 1.12.2 has no route inside, and keeps room for my '
        'best repeater', () {
      final v0 = c.meshTraxDmTextRoomFor(a);
      c.handleFrameForTest(_ackFromA(readsVersion1: true));
      c.meshTraxBest = (_) => _hex('BEEF88');
      expect(c.meshTraxDmTextRoomFor(a), v0 + 12 - 5,
          reason: 'a route of five inside, as its ends, costs 8 + 2 and its '
              'count 2; one repeater, 3 + 2');
    });

    // Owner, 2026-12-01: "use standard DM. Let the companion do the dual
    // acks".
    test('to 1.12.2 with no repeater heard to tell of: a standard DM',
        () async {
      c.meshTraxBest = (_) => Uint8List(0);
      c.handleFrameForTest(_ackFromA(readsVersion1: true));
      await c.sendMessage(a, 'short one');
      await until(() => c.firmwareDms.isNotEmpty);
      expect(c.firmwareDms, hasLength(1));
      expect(c.ours, isEmpty);
    });

    test('to 1.12.2 with Pathfinder off: standard DMs, and the message box '
        'is the standard one', () async {
      c.handleFrameForTest(_ackFromA(readsVersion1: true));
      expect(c.meshTraxBest, isNull);
      expect(c.runsMeshTrax(key), isTrue);
      expect(c.sendsMeshTrax(key), isFalse);
      await c.sendMessage(a, 'short one');
      await until(() => c.firmwareDms.isNotEmpty);
      expect(c.ours, isEmpty);
    });
  });

  // Owner, 2026-12-02: one try, one packet. Owner, 2026-12-18: no packet
  // twice. A repeater files a packet as seen when it receives it, passed on
  // or not, so the copy is a new packet of the same try: the same DM, its
  // number, time and text, under a try number of its own, built afresh with
  // my best repeaters as they read by then.
  test('the second copy of a try is a new packet of the same try, built '
      'with my best repeaters as they read by then', () async {
    c.meshTraxBest = (_) => _hex('BEEF88');
    c.handleFrameForTest(_ackFromA(readsVersion1: true));
    // BEEF, the route's first repeater, was heard lately: it is listened
    // for passing the DM on.
    c.handleFrameForTest(_rxLog([
      (payloadTypeGRPDATA << 2) | 0x01,
      0x41, 0xBE, 0xEF,
      ...List.filled(24, 0x5A),
    ]));
    await c.sendMessage(a, 'once');
    await until(() => c.ours.isNotEmpty);
    c.meshTraxBest = (_) => _hex('BEEF90');
    await until(() => c.ours.length > 1);
    expect(c.ours, hasLength(2), reason: 'BEEF was not heard passing it on');
    expect(c.ours[1], isNot(c.ours[0]));
    final first = DirectMessage.decode(opened(c.ours[0]).message)!;
    final copy = DirectMessage.decode(opened(c.ours[1]).message)!;
    expect(first.tryNumber, 0);
    expect(copy.tryNumber, isNot(first.tryNumber));
    expect(copy.tryNumber & 3, first.tryNumber & 3, reason: 'the same try');
    expect(copy.number, first.number);
    expect(copy.time, first.time);
    expect(copy.text, first.text);
    expect(first.hears, _hex('BEEF88'));
    expect(copy.hears, _hex('BEEF90'));
  });

  test('two messages get different numbers', () async {
    c.handleFrameForTest(_ackFromA());
    await c.sendMessage(a, 'first');
    await until(() => c.ours.isNotEmpty);
    c.handleFrameForTest(_ackFromA(
        number: DirectMessage.decode(opened(c.ours.single).message)!.number));
    await c.sendMessage(a, 'second');
    await until(() => c.ours.length > 1);
    final numbers = [
      for (final f in c.ours) DirectMessage.decode(opened(f).message)!.number,
    ];
    expect(numbers, hasLength(2));
    expect(numbers[0], isNot(numbers[1]));
  });
}
