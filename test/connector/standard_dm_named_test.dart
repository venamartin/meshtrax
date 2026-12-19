import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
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

// DM rules, section 4 (owner, 2026-12-17): the MeshTrax ACK a phone sends
// back for a standard DM (number 0) names that DM by the time it carries,
// the one part of it the radio tells the phone that the sender's phone knows
// too. The phone that sent the standard DM takes its message to that contact
// with that time as delivered, as a late ACK would. It names no try: it
// takes back no try's failure and tells Pathfinder nothing of a route. It
// goes as every ACK goes, by the chooser's way: by flood only when the
// chooser floods. The keys and packets are the firmware's own, as in
// meshtrax_dm_send_test; B's stored route to A is BEEF,AD77,A277, and
// 5B98,A277 is another way there (links of the owner's real mesh).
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

/// A's standard DM "hello B", flooded: A277 heard A.
final standardDmFromA = _hex(
  '0941A277E7C33A54219B42238925027937BB7F0A51F893E3',
);

final routeToA = _hex('BEEFAD77A277');

class _Connector extends MeshCoreConnector {
  final frames = <Uint8List>[];

  /// How long a try waits for its ACK: short, so a test sees it fail.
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

  List<Uint8List> get firmwareDms =>
      frames.where((f) => f[0] == cmdSendTxtMsg).toList();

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

/// A's MeshTrax ACK for a standard DM of mine (number 0), flooded through
/// A277, naming that DM by the time [dmTime] it carries.
Uint8List _namingAckFromA(int dmTime) => _rxLog([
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
      DirectAck(tryNumber: 77, dmTime: dmTime).encode(),
      senderSortsAbove: false,
      readsVersion1: true,
    ),
  ),
]);

PathSelection _way(String hex) => PathSelection(
  pathBytes: _hex(hex),
  hopCount: hex.length ~/ 4,
  hashSize: 2,
  useFlood: false,
  source: RouteSource.graph,
  estDelivery: 0.9,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late MessageRetryService retry;
  late Contact a;

  /// What Pathfinder was told of my tries.
  late List<String> told;

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  Future<void> until(bool Function() done) async {
    for (var i = 0; i < 150 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await settle();
  }

  Future<Message> mine(String text) async =>
      (await c.loadMessagesFor(a))
          .singleWhere((m) => m.isOutgoing && m.text == text);

  /// The MeshTrax ACK in the raw packet [frame] handed to the radio.
  DirectAck ackIn(Uint8List frame) {
    final hops = frame[3] & 0x3F;
    final width = (frame[3] >> 6) + 1;
    final opened = MeshTraxPacket.open(
      secret,
      frame.sublist(4 + hops * width),
    )!;
    expect(opened.dataType, dataTypeMeshTraxAck);
    return DirectAck.decode(unframeDirect(opened.blob)!.message)!;
  }

  /// The way the raw packet [frame] goes: its route as hex, or 'flood'.
  String wayOf(Uint8List frame) {
    if (frame[2] & 0x03 == 0x01) return 'flood';
    final hops = frame[3] & 0x3F;
    return frame
        .sublist(4, 4 + hops * 2)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();
  }

  /// Sends [text] to A, a standard DM, which the radio takes.
  Future<int> sendStandard(String text) async {
    await c.sendMessage(a, text);
    await until(() => c.firmwareDms.isNotEmpty);
    final dm = c.firmwareDms.single;
    final time = ByteData.sublistView(dm, 3, 7).getUint32(0, Endian.little);
    final code = MessageRetryService.computeExpectedAckHash(
      time,
      dm[2],
      text,
      bPub,
    );
    c.handleFrameForTest(
      Uint8List.fromList([respCodeSent, 0, ..._u32(code), ..._u32(3000)]),
    );
    await settle();
    return time;
  }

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
    told = [];
    c.onSendAttemptResult = (
      contact,
      route,
      delivered,
      tripMs,
      hopsHeard, {
      bool? showsEnd,
      number,
      tryNumber,
    }) => told.add(delivered ? 'delivered' : 'failed');
    c.onSendArrivedAfterAll = (
      contact,
      route,
      hopsHeard, {
      bool? showsEnd,
      number,
      tryNumber,
    }) => told.add('taken back');
    c.onMeshTraxTryArrived = (contact, route, {number, tryNumber}) =>
        told.add('try arrived');
  });

  tearDown(() => retry.dispose());

  group('the phone a standard DM came to', () {
    test(
      'SN-1: its MeshTrax ACK names that DM by the time it carries',
      () async {
        final copy =
            PassingCopyOpener(
              privateKey: bPrivateExport,
              selfKey: bPub,
            ).openAny(
              flood: true,
              pathLenRaw: 0x41,
              pathBytes: standardDmFromA.sublist(2, 4),
              payload: standardDmFromA.sublist(4),
              contactKeys: [aPub],
            )!;
        c.handleFrameForTest(_rxLog(standardDmFromA));
        await until(() => c.ours.isNotEmpty);

        final ack = ackIn(c.ours.single);
        expect(ack.number, 0, reason: 'it answers no MeshTrax DM');
        expect(ack.dmTime, copy.timestamp);
        expect(ack.dmTime, isNot(0));
      },
    );

    test('SN-2: it goes by the chooser\'s way, the first one too: no flood '
        'while a route is known', () async {
      c.graphRouteCandidates = (_, {oneChanceFor}) => [_way('5B98A277')];
      c.handleFrameForTest(_rxLog(standardDmFromA));
      await until(() => c.ours.isNotEmpty);

      expect(wayOf(c.ours.first), '5B98A277');
    });

    // Field, 2026-12-12: an ACK went on A277 alone, the way of a copy heard
    // at -4 dB, 75 ms before the copy through AA77 came in at +12 dB. "The
    // DM's way and list reach Pathfinder before its ACK's route is chosen"
    // (section 3).
    test('SN-7: it chooses its way as it goes, after the flood\'s copies '
        'have reached Pathfinder', () async {
      var routes = [_way('A277')];
      c.graphRouteCandidates = (_, {oneChanceFor}) => routes;
      c.handleFrameForTest(_rxLog(standardDmFromA));
      await Future<void>.delayed(const Duration(milliseconds: 75));
      expect(c.ours, isEmpty, reason: 'its way is not chosen yet');
      // The copy through AA77, heard better: Pathfinder now ranks its way
      // first.
      c.handleFrameForTest(
        _rxLog([0x09, 0x41, 0xAA, 0x77, ...standardDmFromA.sublist(4)]),
      );
      routes = [_way('A277AA77'), _way('A277')];
      await until(() => c.ours.isNotEmpty);

      expect(wayOf(c.ours.single), 'A277AA77');
    });

    test('SN-3: by flood only when the chooser floods', () async {
      c.graphRouteCandidates = (_, {oneChanceFor}) => const [];
      c.handleFrameForTest(_rxLog(standardDmFromA));
      await until(() => c.ours.isNotEmpty);

      expect(wayOf(c.ours.first), 'flood');
    });
  });

  group('the phone that sent the standard DM', () {
    test('SN-4: their MeshTrax ACK naming it delivers my message, and names '
        'no try: Pathfinder is told nothing of a route', () async {
      c.ackWaitMs = 60000;
      final time = await sendStandard('hello');
      c.handleFrameForTest(_namingAckFromA(time));
      await settle();

      final message = await mine('hello');
      expect(message.status, MessageStatus.delivered);
      expect(message.deliveredLate, isFalse);
      expect(told, isEmpty);
    });

    test('SN-5: after "Failed", within the late-ACK time, it still delivers '
        'my message, and takes back no try\'s failure', () async {
      retry.setMaxRetries(1);
      final time = await sendStandard('are you there');
      await until(() => told.isNotEmpty);
      expect(told, ['failed'], reason: 'its one try timed out, told at once');
      await Future<void>.delayed(const Duration(seconds: 1));
      expect((await mine('are you there')).status, MessageStatus.failed);

      c.handleFrameForTest(_namingAckFromA(time));
      await settle();

      final message = await mine('are you there');
      expect(message.status, MessageStatus.delivered);
      expect(message.deliveredLate, isTrue);
      expect(told, ['failed'], reason: 'its failure stands: no try named');
    }, timeout: const Timeout(Duration(minutes: 1)));

    test('SN-6: an ACK naming another time delivers nothing', () async {
      c.ackWaitMs = 60000;
      final time = await sendStandard('hello');
      c.handleFrameForTest(_namingAckFromA(time + 1));
      await settle();

      expect((await mine('hello')).status, isNot(MessageStatus.delivered));
    });

    // Review, 2026-12-17: the name went to the one message still waiting
    // with that second, though it named the one delivered.
    test('SN-8: DM1 delivered by its radio\'s ACK, DM2 of the same second '
        'on the air: DM1\'s name, late, leaves DM2 undelivered', () async {
      c.ackWaitMs = 60000;
      // Both made in one second.
      while (DateTime.now().millisecond > 500) {}
      await c.sendMessage(a, 'first');
      await c.sendMessage(a, 'second');
      await until(() => c.firmwareDms.isNotEmpty);
      int sent(int i) {
        final dm = c.firmwareDms[i];
        final ts = ByteData.sublistView(dm, 3, 7).getUint32(0, Endian.little);
        final code = MessageRetryService.computeExpectedAckHash(
          ts,
          dm[2],
          i == 0 ? 'first' : 'second',
          bPub,
        );
        c.handleFrameForTest(
          Uint8List.fromList([respCodeSent, 0, ..._u32(code), ..._u32(3000)]),
        );
        return code;
      }

      final first = sent(0);
      await settle();
      // The radio's ACK of DM1: delivered, and DM2 goes.
      c.handleFrameForTest(
        Uint8List.fromList([pushCodeSendConfirmed, ..._u32(first), ..._u32(600)]),
      );
      await until(() => c.firmwareDms.length == 2);
      sent(1);
      await settle();
      final time = ByteData.sublistView(
        c.firmwareDms[0],
        3,
        7,
      ).getUint32(0, Endian.little);
      expect(
        ByteData.sublistView(c.firmwareDms[1], 3, 7).getUint32(0, Endian.little),
        time,
        reason: 'the same second',
      );
      c.handleFrameForTest(_namingAckFromA(time));
      await settle();

      expect((await mine('first')).status, MessageStatus.delivered);
      expect((await mine('second')).status, isNot(MessageStatus.delivered));
    });
  });
}
