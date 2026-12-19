import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';

// DM rules, section 2, "A try with no ACK", and section 3, the last row:
// every version-1 MeshTrax DM names the last DM of mine their phone got and
// its tries that arrived. When their next one comes within 15 minutes of a
// try of mine whose ACK wait had already ended, and does not name it, that
// try did not arrive, unless that DM names a later DM of mine. A try still
// waiting for its ACK when their DM comes is left out (reading Qq). It is
// held against the links of my route nobody was heard carrying, never
// against the end: the connector tells Pathfinder the try and its route.
// My tries go on B's stored route to A, BEEF,AD77,A277: links of the
// owner's real mesh. The keys are the simulation keys of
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
// B's stored route to A.
final routeToA = _hex('BEEFAD77A277');

class _Connector extends MeshCoreConnector {
  final frames = <Uint8List>[];

  /// How long a try waits for its ACK, before the MeshTrax ACK's way back
  /// is added: short, so a test sees a try's wait end.
  int ackWaitMs = 200;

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
  }) => ackWaitMs;

  /// MeshTrax's own packets handed to the radio.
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

Uint8List _contactFrame() {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(aPub);
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0x43); // 3 hops, 2 bytes each
  w.add(Uint8List(maxPathSize)..setRange(0, routeToA.length, routeToA));
  w.add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _rxLog(List<int> packet) =>
    Uint8List.fromList([pushCodeLogRxData, 0x30, 0xEC, ...packet]);

/// A MeshTrax ACK from A to B that answers no message, flooded through
/// A277: A runs MeshTrax and reads version 1.
Uint8List _helloFromA() => _rxLog([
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
      DirectAck(number: 0, tryNumber: 0, triesArrived: 1).encode(),
      senderSortsAbove: false,
      readsVersion1: true,
    ),
  ),
]);

/// A MeshTrax DM from A, heard as A277 passes it on, naming DM [got] of
/// mine and its tries [gotTries] (version 1 only).
Uint8List _dmFromA({
  int number = 41,
  int version = directVersion1,
  int got = 0,
  int gotTries = 0,
}) => _rxLog([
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
        number: number,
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

  /// Pathfinder told: tries their DM left out, and tries told failed at
  /// their timeout.
  late List<String> notArrived;
  late List<String> timedOut;

  String hexOf(PathSelection route) => route.useFlood
      ? 'flood'
      : PathHelper.formatPathHex(route.pathBytes, stride: route.hashSize);

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  Future<void> until(bool Function() done, {int tenths = 300}) async {
    for (var i = 0; i < tenths && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await settle();
  }

  /// My MeshTrax DMs handed to the radio.
  List<DirectMessage> dms() => [
    for (final f in c.ours)
      if (MeshTraxPacket.open(secret, f.sublist(4 + (f[3] & 0x3F) * 2))
          case final o? when o.dataType == dataTypeMeshTraxDm)
        DirectMessage.decode(unframeDirect(o.blob)!.message)!,
  ];

  Future<Message> mine(String text) async =>
      (await c.loadMessagesFor(a))
          .singleWhere((m) => m.isOutgoing && m.text == text);

  setUp(() async {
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
    c.handleFrameForTest(_contactFrame());
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    a = c.contacts.single;
    await c.preparePassingCopiesForTest();
    // Version 1 carries this phone's best repeaters, which Pathfinder keeps.
    c.meshTraxBest = (_) => _hex('BEEF88A27790');
    c.handleFrameForTest(_helloFromA());
    notArrived = [];
    timedOut = [];
    c.onMeshTraxTryNotArrived = (contact, route, {number, tryNumber}) =>
        notArrived.add(hexOf(route));
    c.onSendAttemptResult =
        (contact, route, delivered, tripMs, hopsHeard, {bool? showsEnd, number, tryNumber}) {
          if (!delivered) timedOut.add(hexOf(route));
        };
  });

  tearDown(() => retry.dispose());

  /// Sends [text] and waits until its first try, a MeshTrax DM on the
  /// stored route, has timed out.
  Future<void> sendAndTimeOut(String text) async {
    await c.sendMessage(a, text);
    await until(() => timedOut.isNotEmpty);
    expect(timedOut, ['BEEF,AD77,A277']);
    expect(dms(), hasLength(1), reason: 'a MeshTrax DM');
  }

  test('NA-1: their version-1 DM, 1 minute after my try\'s ACK wait ended, '
      'names none of mine: that try did not arrive', () async {
    await sendAndTimeOut('are you there');
    c.handleFrameForTest(_dmFromA());
    await settle();

    expect(notArrived, ['BEEF,AD77,A277']);
  });

  test('NA-2: their DM names a later DM of mine: the earlier one\'s tries '
      'are not said to have failed', () async {
    retry.setMaxRetries(2);
    await sendAndTimeOut('first');
    // The second try, the last, goes as a standard DM and is not answered
    // either; then the next message goes.
    await c.sendMessage(a, 'second');
    await until(() => dms().length == 2, tenths: 600);
    expect(dms(), hasLength(2));
    final later = dms().last.number;
    c.handleFrameForTest(_dmFromA(got: later, gotTries: 1));
    await settle();

    expect(notArrived, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test(
    'NA-3: their DM comes 16 minutes after my try: it says nothing of it',
    () async {
      await sendAndTimeOut('an hour ago');
      c.ageMyTriesForTest(const Duration(minutes: 16));
      c.handleFrameForTest(_dmFromA());
      await settle();

      expect(notArrived, isEmpty);
    },
  );

  test('NA-4: their DM is version 0 (1.12.1), which names no DM of mine: it '
      'says nothing of my try', () async {
    await sendAndTimeOut('old app');
    c.handleFrameForTest(_dmFromA(version: directVersion0));
    await settle();

    expect(notArrived, isEmpty);
  });

  test('NA-5: a try still waiting for its ACK when their DM comes is left '
      'out: their DM may have left before it arrived', () async {
    c.ackWaitMs = 60000;
    await c.sendMessage(a, 'crossing');
    await until(() => dms().isNotEmpty);
    expect(dms(), hasLength(1));
    c.handleFrameForTest(_dmFromA());
    await settle();

    expect(notArrived, isEmpty);
    expect(timedOut, isEmpty);
  });

  // Review, 2026-12-17: tries are this radio's, kept over a dropped link.
  test('a dropped link keeps my tries: after the reconnect, their DM that '
      'leaves one out still says it did not arrive', () async {
    await sendAndTimeOut('before the drop');
    await c.disconnect(manual: false);
    // The same radio again.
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
    c.handleFrameForTest(_dmFromA());
    await settle();

    expect(notArrived, ['BEEF,AD77,A277']);
  });

  // Review, 2026-12-17: only a try of 32 or more arrived, or an older
  // phone's bit names two tries: no bit names a try, and the DM their DM
  // names is delivered all the same, naming no try.
  test('their DM names my DM and no try of it: delivered, no try taken '
      'back, nothing told of a route', () async {
    c.ackWaitMs = 60000;
    final named = <int?>[];
    c.onMeshTraxTryArrived = (contact, route, {number, tryNumber}) =>
        named.add(tryNumber);
    var takenBack = 0;
    c.onSendArrivedAfterAll =
        (contact, route, hopsHeard, {bool? showsEnd, number, tryNumber}) =>
            takenBack++;
    await c.sendMessage(a, 'named');
    await until(() => dms().isNotEmpty);
    c.handleFrameForTest(_dmFromA(got: dms().single.number, gotTries: 0));
    await settle();

    expect((await mine('named')).status, MessageStatus.delivered);
    expect(named, isEmpty);
    expect(takenBack, 0);
    expect(timedOut, isEmpty);
    expect(notArrived, isEmpty, reason: 'its try is still waiting');
  });

  test('NA-6: their DM names try 1 of my DM and not try 0: try 0 did not '
      'arrive, and the DM is delivered', () async {
    retry.setMaxRetries(3);
    await sendAndTimeOut('twice');
    // Try 1 goes after the pause, on the same route.
    await until(() => dms().length == 2);
    expect(dms().map((d) => d.tryNumber), [0, 1]);
    final number = dms().first.number;
    c.handleFrameForTest(_dmFromA(got: number, gotTries: 2));
    await settle();

    expect(notArrived, ['BEEF,AD77,A277'], reason: 'try 0 only, once');
    expect((await mine('twice')).status, MessageStatus.delivered);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
