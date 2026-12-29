import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/meshtrax_dm.dart';
import 'package:meshtrax/helpers/meshtrax_packet.dart';
import 'package:meshtrax/helpers/passing_copy.dart';
import 'package:meshtrax/helpers/region_helper.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/models/path_selection.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxproto/traxproto.dart';

// The radio pushes a DM's RX log copy as the DM arrives, and the app opens
// it with the radio's key. The app reads the key as the radio identifies
// itself, before the contact download, so a DM that comes during the rest
// of the sync is handled as it comes. It keeps the key over a dropped link
// to the same radio, and drops it on Disconnect or for another radio. The
// keys and packets are those of passing_copy_connector_test.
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
// Another radio, with a key of its own.
final otherPub = _hex(
  '5E7A1BD85D5BBFAED3993642E929D8147370FA489F3D7E6DFB3A482332E01ACE',
);
final bPrivateExport = _hex(
  'B858735F5199592E891F93AF8A0BF28D09863C220B4A5D49F38A84D7D776576B'
  '9DC78FB0C1780A36F11825D1D1D4459BFAE1C107EA24B10C997317C716C7A8F5',
);
final secretBA = _hex(
  '6AE94F988F1088625142CA4FC203441B0FCB04CFAB09C1519DE71CA518911707',
);
// A's DM to B as BEEF passes it on: BEEF still to go, which the radio drops.
final dmFromAd77 = _hex('0A41BEEFE7C33A54219B42238925027937BB7F0A51F893E3');
final dmPayload = dmFromAd77.sublist(4);
// The same DM with no hops left: the copy the radio opens itself.
final dmLastCopy = Uint8List.fromList([0x0A, 0x40, ...dmPayload]);
// The same DM by flood: through A277 then AD77, and through BEEF.
final dmFlood = Uint8List.fromList([
  0x09,
  0x42,
  0xA2,
  0x77,
  0xAD,
  0x77,
  ...dmPayload,
]);
final dmFloodViaBeef = Uint8List.fromList([
  0x09,
  0x41,
  0xBE,
  0xEF,
  ...dmPayload,
]);

// B's stored route back to A, and Pathfinder's second route.
final routeBack = _hex('BEEFAD77A277');
final pf1 = PathSelection(
  pathBytes: routeBack,
  hopCount: 3,
  hashSize: 2,
  useFlood: false,
);
final pf2 = PathSelection(
  pathBytes: _hex('5B98A277'),
  hopCount: 2,
  hashSize: 2,
  useFlood: false,
);
final ackHash = _hex('1FEE94EB00');

/// The app's second ACK, MULTIPART, routed on [route] (2-byte hops).
List<int> _secondAck(List<int> route) => [
  cmdSendRawPacket,
  0,
  0x2A,
  0x40 | route.length ~/ 2,
  ...route,
  0x13,
  ...ackHash,
];

// A day ago: a claim over 30 days old is shown at its arrival.
final dayAgo = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 86400;

/// [dmFromAd77] sealed again with send time [secs], and with [text] of
/// its own seven characters.
Uint8List _dmFromAd77SentAt(int secs, {String text = 'hello B'}) {
  final plain = PassingCopyOpener.macThenDecrypt(
    secretBA,
    dmPayload.sublist(2),
  )!;
  ByteData.sublistView(plain).setUint32(0, secs, Endian.little);
  plain.setRange(5, 12, utf8.encode(text));
  return Uint8List.fromList([
    ...dmFromAd77.sublist(0, 6),
    ...PassingCopyOpener.encryptThenMac(secretBA, plain),
  ]);
}

/// A DM from A that the radio hands over from its queue, sent at [secs].
Uint8List _queued(String text, int secs) => Uint8List.fromList([
  respCodeContactMsgRecvV3,
  0x30,
  0,
  0,
  ...aPub.sublist(0, 6),
  0xFF,
  txtTypePlain,
  ...(ByteData(4)..setUint32(0, secs, Endian.little)).buffer.asUint8List(),
  ...utf8.encode(text),
]);

/// The radio's answer to CMD_GET_DEFAULT_FLOOD_SCOPE.
Uint8List _scopeFrame(String name, Uint8List key) => Uint8List.fromList([
  respCodeDefaultFloodScope,
  ...utf8.encode(name),
  ...List.filled(31 - name.length, 0),
  ...key,
]);

final northKey = RegionHelper.keyFor('north');

/// A's MeshTrax DM to B, as its payload.
Uint8List _meshTraxPayload(String text) {
  final packed = MeshTraxDmText.pack(text);
  return MeshTraxPacket.seal(
    secretBA,
    toByte: bPub[0],
    fromByte: aPub[0],
    dataType: dataTypeMeshTraxDm,
    blob: frameDirect(
      DirectMessage(
        number: 7,
        tryNumber: 0,
        time: dayAgo,
        packing: packed.packing,
        text: packed.bytes,
      ).encode(),
      senderSortsAbove: false,
      version: directVersion0,
    ),
  );
}

/// [payload], a MeshTrax packet, as a flood that has passed [path].
Uint8List _flooded(Uint8List payload, String path) => Uint8List.fromList([
  (payloadTypeGRPDATA << 2) | 0x01,
  0x40 | (path.length ~/ 4),
  ..._hex(path),
  ...payload,
]);

/// Records whose DMs woke the DMs waiting for them.
class _HeardFrom extends MessageRetryService {
  final heardFrom = <String>[];

  @override
  void noteHeardFrom(String contactKey) {
    heardFrom.add(contactKey);
    super.noteHeardFrom(contactKey);
  }
}

class _Connector extends MeshCoreConnector {
  final sent = <Uint8List>[];

  /// 'key' for each read of the radio's key and 'contacts' for each
  /// CMD_GET_CONTACTS, in the order they happen.
  final steps = <String>[];

  /// Whether the link is up.
  bool linked = true;

  /// When set, each read of the radio's key waits here for the test to
  /// answer it.
  List<Completer<Uint8List?>>? keyReads;

  /// What the radio answers each command with, in order.
  final answers = <int, List<Uint8List>>{};

  /// The radio's default flood scope, and how often it was read. With
  /// [scopeFromRadio], read from [answers] as the app reads it.
  ({String name, Uint8List key})? scope;
  int scopeReads = 0;
  bool scopeFromRadio = false;

  /// When set, each read of the scope waits here for the test to let it go
  /// on.
  List<Completer<void>>? scopeWaits;

  /// When set, a raw packet the app hands over is not written: the write
  /// throws. Those of the firmware's ACKs are counted in [rawWritesFailed].
  bool rawWritesFail = false;
  int rawWritesFailed = 0;

  @override
  bool get isConnected => linked;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (rawWritesFail && data.isNotEmpty && data[0] == cmdSendRawPacket) {
      if (!_isGroupData(data)) rawWritesFailed++;
      throw Exception('the write failed');
    }
    sent.add(data);
    if (data.isNotEmpty && data[0] == cmdGetContacts) steps.add('contacts');
    for (final answer in answers[data[0]] ?? const <Uint8List>[]) {
      scheduleMicrotask(() => handleFrameForTest(answer));
    }
  }

  @override
  Future<Uint8List?> exportPrivateKey() {
    steps.add('key');
    final reads = keyReads;
    if (reads == null) return Future.value(bPrivateExport);
    final read = Completer<Uint8List?>();
    reads.add(read);
    return read.future;
  }

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async {
    scopeReads++;
    final waits = scopeWaits;
    if (waits != null) {
      final wait = Completer<void>();
      waits.add(wait);
      await wait.future;
    }
    if (scopeFromRadio) return super.getDefaultFloodScope();
    return scope;
  }

  static bool _isRaw(Uint8List f) => f.length > 2 && f[0] == cmdSendRawPacket;
  static bool _isGroupData(Uint8List f) =>
      (f[2] >> 2) & 0x0F == payloadTypeGRPDATA;

  /// The firmware's ACKs.
  List<Uint8List> get acks =>
      sent.where((f) => _isRaw(f) && !_isGroupData(f)).toList();

  /// MeshTrax's own packets.
  List<Uint8List> get meshTraxPackets =>
      sent.where((f) => _isRaw(f) && _isGroupData(f)).toList();

  int get keyReadCount => steps.where((s) => s == 'key').length;

  /// The multi_acks byte of each CMD_SET_OTHER_PARAMS sent.
  List<int> get radioMultiAcks => [
    for (final f in sent)
      if (f.isNotEmpty && f[0] == cmdSetOtherParams) f[4],
  ];
}

Uint8List _selfInfo({required int extraAcks, Uint8List? pubKey}) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(pubKey ?? bPub);
  w.add(Uint8List(8));
  w.add([extraAcks, 0, 0, 1]);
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
  w.addByte(0x43); // 3 hops, 2 bytes each
  w.add(Uint8List(maxPathSize)..setRange(0, routeBack.length, routeBack));
  w.add(Uint8List(maxNameSize)..setRange(0, 1, 'A'.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _rxLog(Uint8List packet, {int snr = 0x30}) =>
    Uint8List.fromList([pushCodeLogRxData, snr & 0xFF, 0xEC, ...packet]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late Contact a;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  tearDown(() => c.dispose());

  Future<void> waitFor(bool Function() done) async {
    for (var i = 0; i < 100 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  /// The radio identifies itself (DEVICE_INFO, SELF_INFO), and the contact
  /// download it starts has sent A: the download is still going.
  Future<void> identify({int radioExtraAcks = 1, Uint8List? pubKey}) async {
    final downloads = c.steps.where((s) => s == 'contacts').length;
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo(extraAcks: radioExtraAcks, pubKey: pubKey));
    await waitFor(
      () => c.steps.where((s) => s == 'contacts').length > downloads,
    );
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame());
    a = c.contacts.single;
  }

  void contactsEnd() => c.handleFrameForTest(
    Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
  );

  /// The radio's queue is read to its end: this link's sync is done.
  void drainEnd() =>
      c.handleFrameForTest(Uint8List.fromList([respCodeNoMoreMessages]));

  /// A connector with Pathfinder on or off, not linked to a radio yet.
  Future<void> start({
    bool pathfinder = false,
    MessageRetryService? retry,
  }) async {
    final settings = AppSettingsService();
    await settings.setPathGraphEnabled(pathfinder);
    c = _Connector()
      ..initialize(
        retryService: retry ?? MessageRetryService(),
        appSettingsService: settings,
      )
      ..meshTraxFloodAnswerWaitMs = 0
      ..meshTraxPassOnWaitMs = 0;
    if (pathfinder) c.graphRouteCandidates = (_, {oneChanceFor}) => [pf1, pf2];
  }

  /// The Bluetooth link drops; the radio is not back yet.
  void drop() {
    c.linked = false;
    c.handleBleDropForTest();
  }

  /// The link to radio B comes back, and its sync runs to the end.
  Future<void> relink({int radioExtraAcks = 0}) async {
    c.linked = true;
    await identify(radioExtraAcks: radioExtraAcks);
    contactsEnd();
    drainEnd();
  }

  Future<List<Message>> rows({int atLeast = 1}) async {
    var found = <Message>[];
    for (var i = 0; i < 100; i++) {
      found = await c.loadMessagesFor(a);
      if (found.length >= atLeast) return found;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return found;
  }

  Future<List<Uint8List>> acks(int count) async {
    await waitFor(() => c.acks.length >= count);
    return c.acks;
  }

  Future<List<Uint8List>> meshTraxPackets(int count) async {
    await waitFor(() => c.meshTraxPackets.length >= count);
    return c.meshTraxPackets;
  }

  test('the key is read before the contact download starts', () async {
    await start();
    await identify();
    expect(c.steps, ['key', 'contacts']);
  });

  test("a DM the radio opened, heard during the contact download: the app's "
      'second ACK goes as it comes', () async {
    // The radio was set to one ACK when the app last sent the second.
    await start(pathfinder: true);
    await identify(radioExtraAcks: 0);
    c.handleFrameForTest(_rxLog(dmLastCopy));

    final sent = await acks(1);
    expect(sent, hasLength(1));
    final want = _secondAck(pf2.pathBytes);
    expect(sent.single.sublist(0, want.length), want);
    contactsEnd();
  });

  test('Pathfinder off: a DM the radio opened during the contact download '
      'gets no ACK from the app; the radio sends both', () async {
    await start();
    await identify();
    c.handleFrameForTest(_rxLog(dmLastCopy));
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(c.acks, isEmpty);
  });

  test(
    'a copy the radio drops, heard during the contact download: its ACKs '
    "go as it comes, and it is stored once the radio's queue is read",
    () async {
      await start();
      await identify();
      c.handleFrameForTest(_rxLog(dmFromAd77));

      // As BaseChatMesh::sendAckTo: the extra MULTIPART ACK, then the ACK.
      final sent = await acks(2);
      expect(sent, hasLength(2));
      expect(sent[1].sublist(0, 15), [
        cmdSendRawPacket,
        0,
        0x0E,
        0x43,
        ...routeBack,
        ...ackHash,
      ]);
      contactsEnd();
      drainEnd();
      final m = (await rows()).single;
      expect(m.text, 'hello B');
      expect(m.passingCopyHopsLeft, 'BEEF');
    },
  );

  test('a MeshTrax DM heard during the contact download: answered as it '
      "comes, and stored once the radio's queue is read", () async {
    await start();
    await identify();
    c.handleFrameForTest(
      _rxLog(_flooded(_meshTraxPayload('At the trailhead'), 'A277')),
    );

    expect(await meshTraxPackets(1), hasLength(1), reason: "MeshTrax's ACK");
    contactsEnd();
    drainEnd();
    final m = (await rows()).single;
    expect(m.text, 'At the trailhead');
  });

  test('the link drops: the key is kept, a DM heard before the radio '
      'identifies itself again gets its second ACK, and the key is not read '
      'again', () async {
    await start(pathfinder: true);
    await identify(radioExtraAcks: 0);
    contactsEnd();

    drop();
    c.linked = true;
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_rxLog(dmLastCopy));
    final sent = await acks(1);
    expect(sent, hasLength(1));
    final want = _secondAck(pf2.pathBytes);
    expect(sent.single.sublist(0, want.length), want);

    await identify(radioExtraAcks: 0);
    expect(c.keyReadCount, 1);
  });

  test('Disconnect drops the key and what was answered with it', () async {
    await start(pathfinder: true);
    await identify(radioExtraAcks: 0);
    contactsEnd();
    c.handleFrameForTest(_rxLog(dmLastCopy));
    expect(await acks(1), hasLength(1));

    await c.disconnect();
    c.keyReads = [];
    final downloads = c.steps.where((s) => s == 'contacts').length;
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo(extraAcks: 1));
    await waitFor(() => c.keyReads!.isNotEmpty);
    expect(c.keyReads, hasLength(1), reason: 'read again');
    expect(c.isOwnDm(dmPayload), isNull, reason: 'no key until it is read');

    c.keyReads!.single.complete(bPrivateExport);
    await waitFor(
      () => c.steps.where((s) => s == 'contacts').length > downloads,
    );
    c.handleFrameForTest(_rxLog(dmLastCopy));
    expect(await acks(2), hasLength(2), reason: 'answered again');
  });

  test("another radio's SELF_INFO drops the key and what was answered with "
      'it', () async {
    await start(pathfinder: true);
    await identify(radioExtraAcks: 0);
    contactsEnd();
    c.handleFrameForTest(_rxLog(dmLastCopy));
    expect(await acks(1), hasLength(1));

    drop();
    c.linked = true;
    c.keyReads = [];
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo(extraAcks: 1, pubKey: otherPub));
    await waitFor(() => c.keyReads!.isNotEmpty);
    expect(c.keyReads, hasLength(1), reason: "the other radio's key is read");

    // Back to B: its key is read again, and the DM is answered again.
    drop();
    c.linked = true;
    c.keyReads!.single.complete(null);
    await Future<void>.delayed(Duration.zero);
    final downloads = c.steps.where((s) => s == 'contacts').length;
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo(extraAcks: 0));
    await waitFor(() => c.keyReads!.length > 1);
    expect(c.keyReads, hasLength(2));
    c.keyReads![1].complete(bPrivateExport);
    await waitFor(
      () => c.steps.where((s) => s == 'contacts').length > downloads,
    );
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame());
    c.handleFrameForTest(_rxLog(dmLastCopy));
    expect(await acks(2), hasLength(2));
  });

  test('a link to another device drops the key before anything is heard; '
      'one back to the same device keeps it', () async {
    await start(pathfinder: true);
    c.linkToForTest('ble:B');
    await identify(radioExtraAcks: 0);
    contactsEnd();

    drop();
    c.linkToForTest('ble:B');
    c.linked = true;
    expect(c.isOwnDm(dmPayload), isNotNull, reason: 'the same device');

    drop();
    c.linkToForTest('ble:C');
    c.linked = true;
    expect(c.isOwnDm(dmPayload), isNull, reason: 'another device');
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_rxLog(dmLastCopy));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(c.acks, isEmpty, reason: 'nothing answered with the old key');
  });

  test('a key read the dropped link asked for answers after the radio is '
      'back: it touches nothing, and the new read gives the key', () async {
    await start();
    c.keyReads = [];
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo(extraAcks: 1));
    await waitFor(() => c.keyReads!.isNotEmpty);
    expect(c.keyReads, hasLength(1));

    drop();
    c.linked = true;
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo(extraAcks: 1));
    await waitFor(() => c.keyReads!.length > 1);
    expect(c.keyReads, hasLength(2));

    c.keyReads![0].complete(bPrivateExport);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.isOwnDm(dmPayload), isNull);
    c.keyReads![1].complete(bPrivateExport);
    await waitFor(() => c.isOwnDm(dmPayload) != null);
    expect(c.isOwnDm(dmPayload), isNotNull);
  });

  // The link drops while an answer waits its turn to go. It never reached
  // the radio, so a copy heard on the next link gets it.
  group('an answer the link took with it is given on the next link', () {
    test('the ACK for a copy the radio drops', () async {
      await start();
      await identify();
      contactsEnd();
      c.handleFrameForTest(_rxLog(dmFromAd77));
      drop();

      await relink(radioExtraAcks: 1);
      c.handleFrameForTest(_rxLog(dmFromAd77));
      expect(await acks(2), hasLength(2));
    });

    test('the second ACK for a routed DM', () async {
      await start(pathfinder: true);
      await identify(radioExtraAcks: 0);
      contactsEnd();
      c.handleFrameForTest(_rxLog(dmLastCopy));
      drop();

      await relink();
      c.handleFrameForTest(_rxLog(dmLastCopy));
      expect(await acks(1), hasLength(1));
    });

    test('the second ACK for a copy the radio drops, after its stand-in '
        'went', () async {
      await start(pathfinder: true);
      await identify(radioExtraAcks: 0);
      contactsEnd();
      drainEnd();
      c.handleFrameForTest(_rxLog(dmFromAd77));
      expect(await acks(1), hasLength(1), reason: 'the stand-in');
      drop();

      await relink();
      c.handleFrameForTest(_rxLog(dmFromAd77));
      final sent = await acks(2);
      expect(sent, hasLength(2), reason: 'the second ACK, and no stand-in');
      final want = _secondAck(pf2.pathBytes);
      expect(sent[1].sublist(0, want.length), want);
    });

    // As on the DM's first copy: one route, the same route.
    group('the second ACK for a copy the radio drops, after its stand-in '
        'went, goes on the stored route again', () {
      Future<void> answeredAfterDrop() async {
        contactsEnd();
        drainEnd();
        c.handleFrameForTest(_rxLog(dmFromAd77));
        expect(await acks(1), hasLength(1), reason: 'the stand-in');
        drop();

        await relink();
        c.handleFrameForTest(_rxLog(dmFromAd77));
        final sent = await acks(2);
        expect(sent, hasLength(2));
        final want = _secondAck(routeBack);
        expect(sent[1].sublist(0, want.length), want);
      }

      test('when it is the only route known', () async {
        await start(pathfinder: true);
        c.graphRouteCandidates = (_, {oneChanceFor}) => [pf1];
        await identify(radioExtraAcks: 0);
        await answeredAfterDrop();
      });

      test('when the user pinned it', () async {
        await start(pathfinder: true);
        await identify(radioExtraAcks: 0);
        await c.setPathOverride(a, pathLen: 3, pathBytes: routeBack);
        await answeredAfterDrop();
      });
    });

    test('the second ACK for a flooded DM', () async {
      await start(pathfinder: true);
      await identify(radioExtraAcks: 0);
      contactsEnd();
      c.handleFrameForTest(_rxLog(dmFlood));
      drop();

      await relink();
      c.handleFrameForTest(_rxLog(dmFloodViaBeef));
      await Future<void>.delayed(const Duration(seconds: 2));
      expect(await acks(1), hasLength(1));
    });

    test("MeshTrax's ACK", () async {
      await start();
      await identify();
      contactsEnd();
      final payload = _meshTraxPayload('At the trailhead');
      c.handleFrameForTest(_rxLog(_flooded(payload, 'A277')));
      drop();

      await relink(radioExtraAcks: 1);
      c.handleFrameForTest(_rxLog(_flooded(payload, 'BEEFA277')));
      expect(await meshTraxPackets(1), hasLength(1));
    });

    test("MeshTrax's ACK whose wait for the flood's copies ended after the "
        'link went', () async {
      await start();
      await identify();
      contactsEnd();
      c.meshTraxFloodAnswerWaitMs = 200;
      final payload = _meshTraxPayload('At the trailhead');
      c.handleFrameForTest(_rxLog(_flooded(payload, 'A277')));
      drop();
      await Future<void>.delayed(const Duration(milliseconds: 400));

      await relink(radioExtraAcks: 1);
      c.handleFrameForTest(_rxLog(_flooded(payload, 'BEEFA277')));
      expect(await meshTraxPackets(1), hasLength(1));
    });
  });

  group('an answer that reached the radio before the link dropped is not '
      'given again on the next link', () {
    test('the second ACK for a flooded DM', () async {
      await start(pathfinder: true);
      await identify(radioExtraAcks: 0);
      contactsEnd();
      c.handleFrameForTest(_rxLog(dmFlood));
      expect(await acks(1), hasLength(1));
      drop();

      await relink();
      c.handleFrameForTest(_rxLog(dmFloodViaBeef));
      await Future<void>.delayed(const Duration(milliseconds: 2500));
      expect(c.acks, hasLength(1));
    });

    test("MeshTrax's ACK", () async {
      await start();
      await identify();
      contactsEnd();
      final payload = _meshTraxPayload('At the trailhead');
      c.handleFrameForTest(_rxLog(_flooded(payload, 'A277')));
      expect(await meshTraxPackets(1), hasLength(1));
      drop();

      await relink(radioExtraAcks: 1);
      c.handleFrameForTest(_rxLog(_flooded(payload, 'BEEFA277')));
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(c.meshTraxPackets, hasLength(1));
      expect(await c.loadMessagesFor(a), hasLength(1));
    });
  });

  group('the default flood scope', () {
    // syncTime's CMD_SET_DEVICE_TIME is refused with an ERR when the radio's
    // clock is ahead (companion_radio MyMesh.cpp), and the scope read runs
    // beside it as the link starts.
    test(
      'an ERR that comes while its read waits does not end the read',
      () async {
        await start();
        await identify();
        contactsEnd();
        c.scopeFromRadio = true;
        c.answers[cmdGetDefaultFloodScope] = [
          Uint8List.fromList([respCodeErr, 6]),
          _scopeFrame('north', northKey),
        ];
        final scope = await c.getDefaultFloodScope();
        expect(scope?.name, 'north');
      },
    );

    test('another identity on the same link: its scope is read again with '
        'its key', () async {
      await start(pathfinder: true);
      await identify(radioExtraAcks: 0);
      contactsEnd();
      drainEnd();
      expect(c.scopeReads, 1);

      c.handleFrameForTest(_deviceInfo());
      c.handleFrameForTest(_selfInfo(extraAcks: 0, pubKey: otherPub));
      await waitFor(() => c.scopeReads > 1);
      expect(c.scopeReads, 2);
    });

    test('it is read on every link; the key once', () async {
      await start(pathfinder: true);
      c.graphRouteCandidates = (_, {oneChanceFor}) => [];
      await identify(radioExtraAcks: 0);
      contactsEnd();
      drainEnd();
      expect(c.scopeReads, 1);

      drop();
      c.scope = (name: 'north', key: northKey);
      await relink();
      expect(c.scopeReads, 2);
      expect(c.keyReadCount, 1);
      c.handleFrameForTest(_rxLog(dmFlood));
      await Future<void>.delayed(const Duration(seconds: 2));
      final sent = await acks(1);
      expect(sent, hasLength(1));
      expect(sent.single[2] & 0x03, 0x00, reason: 'a flood in its scope');
    });

    test('one the app writes is the one its flooded ACKs carry', () async {
      await start(pathfinder: true);
      c.graphRouteCandidates = (_, {oneChanceFor}) => [];
      await identify(radioExtraAcks: 0);
      contactsEnd();
      drainEnd();
      c.answers[cmdSetDefaultFloodScope] = [
        Uint8List.fromList([respCodeOk]),
      ];
      expect(await c.setRadioDefaultRegion('north'), isTrue);

      c.handleFrameForTest(_rxLog(dmFlood));
      await Future<void>.delayed(const Duration(seconds: 2));
      final sent = await acks(1);
      expect(sent, hasLength(1));
      expect(sent.single[2] & 0x03, 0x00, reason: 'a flood in its scope');
    });
  });

  group("a DM the app opens during the sync waits for the radio's queue", () {
    final bWaiting = 'opened_waiting_${pubKeyToHex(bPub)}';
    final shown = <String>[];
    setUp(() {
      shown.clear();
      NotificationService.debugOnShow = (n) => shown.add(n.body);
    });
    tearDown(() => NotificationService.debugOnShow = null);

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    test('the older DM the radio queued comes first, each is stored once, '
        'and notified in that order', () async {
      await start();
      await identify();
      // M2, picked up on its way during the contact download.
      c.handleFrameForTest(_rxLog(_dmFromAd77SentAt(now - 60)));
      expect(await acks(2), hasLength(2), reason: 'its ACKs go as it comes');
      contactsEnd();
      // The drain: M1, queued while the app was away, then the radio's own
      // copy of M2.
      // One a round trip, as the drain asks for each.
      c.handleFrameForTest(_queued('Older one', now - 600));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      c.handleFrameForTest(_queued('hello B', now - 60));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      drainEnd();

      final stored = await rows(atLeast: 2);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect((await c.loadMessagesFor(a)).map((m) => m.text), [
        'Older one',
        'hello B',
      ]);
      expect(stored, hasLength(2));
      expect(shown, ['Older one', 'hello B']);
    });

    test('a DM of theirs that waits to be stored still wakes my DMs waiting '
        'for them at once', () async {
      final retry = _HeardFrom();
      await start(retry: retry);
      await identify();
      c.handleFrameForTest(_rxLog(_dmFromAd77SentAt(now - 60)));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(retry.heardFrom, [a.publicKeyHex], reason: 'before the drain');
      expect(await c.loadMessagesFor(a), isEmpty, reason: 'still waiting');
    });

    test('kept over a dropped link, and stored when the next link has read '
        'the queue', () async {
      await start();
      await identify();
      c.handleFrameForTest(_rxLog(_dmFromAd77SentAt(now - 60)));
      contactsEnd();
      drop();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(await c.loadMessagesFor(a), isEmpty);

      await relink(radioExtraAcks: 1);
      expect((await rows()).single.text, 'hello B');
    });

    // Review, 2026-12-22: it was answered at once but held only in
    // memory, so an app the phone closed before the drain lost it.
    test('an app closed before the drain keeps it, for that radio\'s next '
        'drain', () async {
      await start();
      await identify();
      c.handleFrameForTest(_rxLog(_dmFromAd77SentAt(now - 60)));
      contactsEnd();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final closed = c;
      closed.linked = false;
      closed.dispose();

      await start();
      await relink(radioExtraAcks: 1);
      expect((await rows()).single.text, 'hello B');
      expect(PrefsManager.instance.getString(bWaiting), isNull);
    });

    test('kept for one radio, stored before another radio\'s link takes '
        'over', () async {
      await start();
      await identify();
      c.handleFrameForTest(_rxLog(_dmFromAd77SentAt(now - 60)));
      contactsEnd();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final closed = c;
      closed.linked = false;
      closed.dispose();
      expect(PrefsManager.instance.getString(bWaiting), isNotNull);

      // B's link drops before its key is read; another radio comes.
      await start();
      c.keyReads = [];
      c.handleFrameForTest(_deviceInfo());
      c.handleFrameForTest(_selfInfo(extraAcks: 1));
      drop();
      c.linked = true;
      c.handleFrameForTest(_deviceInfo());
      c.handleFrameForTest(_selfInfo(extraAcks: 1, pubKey: otherPub));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(PrefsManager.instance.getString(bWaiting), isNull);
      expect(
        PrefsManager.instance.getString(
          'opened_waiting_${pubKeyToHex(otherPub)}',
        ),
        isNull,
      );
    });

    test('Disconnect stores it at once', () async {
      await start();
      await identify();
      c.handleFrameForTest(_rxLog(_dmFromAd77SentAt(now - 60)));
      await c.disconnect();
      expect((await rows()).single.text, 'hello B');
    });

    test('a link that ends any other way (USB, TCP, a failed reconnect) '
        'stores it at once, while the radio is still known', () async {
      await start();
      await identify();
      c.handleFrameForTest(_rxLog(_dmFromAd77SentAt(now - 60)));
      await c.disconnect(manual: false);
      c.linkToForTest('ble:C');
      expect((await rows()).single.text, 'hello B');
    });

    test('at most 64 wait; the oldest is stored at once', () async {
      await start();
      await identify();
      for (var i = 0; i < 65; i++) {
        final text = 'msg ${'$i'.padLeft(3, '0')}';
        c.handleFrameForTest(
          _rxLog(_dmFromAd77SentAt(now - 600 + i, text: text)),
        );
      }
      final m = (await rows()).single;
      expect(m.text, 'msg 000');
      contactsEnd();
      drainEnd();
      expect(await rows(atLeast: 65), hasLength(65));
    });
  });

  group('who sends the second ACK', () {
    test('the radio says it sends both as the link comes back: the app sends '
        'none until it has set the radio to one again', () async {
      await start(pathfinder: true);
      await identify(radioExtraAcks: 0);
      contactsEnd();
      drainEnd();

      drop();
      c.scopeWaits = [];
      c.linked = true;
      c.handleFrameForTest(_deviceInfo());
      c.handleFrameForTest(_selfInfo(extraAcks: 1));
      await waitFor(() => c.scopeWaits!.isNotEmpty);
      c.handleFrameForTest(_rxLog(dmLastCopy));
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(c.acks, isEmpty, reason: 'the radio sent both');

      c.scopeWaits!.single.complete();
      await waitFor(() => c.radioMultiAcks.isNotEmpty);
      expect(c.radioMultiAcks, [0]);
    });

    test('the app takes it over between two copies of a DM the radio drops: '
        'the stand-in carried both, so no third goes', () async {
      await start(pathfinder: true);
      await identify(radioExtraAcks: 0);
      contactsEnd();
      drainEnd();

      drop();
      c.scopeWaits = [];
      c.linked = true;
      c.handleFrameForTest(_deviceInfo());
      c.handleFrameForTest(_selfInfo(extraAcks: 1));
      await waitFor(() => c.scopeWaits!.isNotEmpty);
      c.handleFrameForTest(_rxLog(dmFromAd77));
      expect(await acks(2), hasLength(2), reason: 'both, as the radio would');

      c.scopeWaits!.single.complete();
      await waitFor(() => c.radioMultiAcks.isNotEmpty);
      c.handleFrameForTest(_rxLog(dmFromAd77));
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(c.acks, hasLength(2));
    });

    test('an ERR while one ACK is being set does not stop the app sending '
        'the second: an ERR names no command (the clock set backwards is '
        'refused the same way)', () async {
      await start(pathfinder: true);
      c.answers[cmdSetOtherParams] = [
        Uint8List.fromList([respCodeErr, 6]),
      ];
      await identify(radioExtraAcks: 1);
      contactsEnd();
      expect(c.radioMultiAcks, [0]);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      c.handleFrameForTest(_rxLog(dmLastCopy));
      expect(await acks(1), hasLength(1));
      expect(c.multiAcks, 0);
    });
  });

  // The radio's own ACK went on its stored route as the DM came. The app's
  // second ACK, taken back, goes as it would have on that first copy: with
  // no other way known, on the stored route again (one route, the same
  // route), not by flood.
  test('a second ACK the link took with it: on the next link, with no other '
      'way known, it goes on the stored route again', () async {
    await start(pathfinder: true);
    c.graphRouteCandidates = (_, {oneChanceFor}) => [];
    await identify(radioExtraAcks: 0);
    contactsEnd();
    drainEnd();
    c.handleFrameForTest(_rxLog(dmLastCopy));
    drop();

    await relink();
    c.handleFrameForTest(_rxLog(dmLastCopy));
    final sent = await acks(1);
    expect(sent, hasLength(1));
    final want = _secondAck(routeBack);
    expect(sent.single.sublist(0, want.length), want);
  });

  group(
    'an answer that never reached the radio is given for the next copy',
    () {
      test('the write of its packet failed', () async {
        await start();
        await identify();
        contactsEnd();
        drainEnd();
        c.rawWritesFail = true;
        c.handleFrameForTest(_rxLog(dmFromAd77));
        await waitFor(() => c.rawWritesFailed >= 2);
        c.rawWritesFail = false;

        c.handleFrameForTest(_rxLog(dmFromAd77));
        expect(await acks(2), hasLength(2));
      });

      test('the link was going when its time came', () async {
        await start();
        await identify();
        contactsEnd();
        drainEnd();
        c.handleFrameForTest(_rxLog(dmFromAd77));
        c.linked = false;
        await Future<void>.delayed(
          Duration(milliseconds: c.passingCopyHoldMsForTest(24, 1) + 600),
        );
        c.linked = true;
        expect(c.acks, isEmpty);

        c.handleFrameForTest(_rxLog(dmFromAd77));
        expect(await acks(2), hasLength(2));
      });
    },
  );
}
