import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/reaction_helper.dart';
import 'package:meshtrax/helpers/region_helper.dart';
import 'package:meshtrax/models/channel_datagram.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/channel_request.dart';
import 'package:meshtrax/services/packet_hold.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/channel_requests.dart';
import 'package:meshtrax/services/dtp_mesh.dart';
import 'package:meshtrax/services/heard_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/photo_mesh.dart';
import 'package:meshtrax/services/photo_reassembler.dart';
import 'package:meshtrax/services/photo_rules.dart';
import 'package:meshtrax/services/photo_store.dart';
import 'package:meshtrax/services/region_service.dart';
import 'package:meshtrax/services/repair_settings.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pointycastle/export.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxdtp/traxdtp.dart'
    show DtpLayout, DtpReassembler, DtpReceived, DtpRequest, DtpRules;
import 'package:traxheard/traxheard.dart' show Sighting, channelDataPacketHash;
import 'package:traxpix/traxpix.dart'
    show
        ImageChunkSet,
        ImageCodecRatePoint,
        ImageStreamMetadata,
        PhotoExtras,
        buildImageChunks,
        kImageRetryByteOffset,
        photoPacketAgain,
        photoPacketsRequest,
        photoPayload,
        readPhotoPacketsRequest,
        samePhotoPacket;
import 'package:traxproto/traxproto.dart';

// A photo goes into the chat at once; the chat then sends its packets one
// at a time, each on a channel text's terms before the next goes. The radio
// hears its own packets again only as repeaters pass them on, in its raw log;
// a packet sent again has its retry byte bumped, so repeaters pass it on
// again. The chat row shows what was heard. A received photo's row says how
// far it came.

final _psk = Uint8List.fromList(List.generate(16, (i) => 0x40 + i));

/// The repeater that passes packets on: A277, in 2-byte codes.
const _repeater = [0xA2, 0x77];

/// A radio, on 920 MHz unless a test says, that takes every photo packet the
/// chat hands it (OK), and whose repeaters pass on the [n]th packet handed
/// over (0 first), packet [index] of the photo, as [echo] says, through
/// [path].
class _Radio extends MeshCoreConnector {
  _Radio(this.echo);

  bool Function(int n, int index) echo;

  List<int> path = _repeater;

  /// The photo packets the radio took, in order, with each one's path
  /// length (0xFF: a flood, 0: zero hop), data type and when it went.
  final List<Uint8List> blobs = [];
  final List<int> paths = [];
  final List<int> types = [];
  final List<DateTime> handedOver = [];

  /// Told of each packet as the radio takes it.
  void Function(int n, int index)? onPacket;

  /// The radio refuses the [refuseAt]th packet handed to it (0 first), with
  /// error 3.
  int? refuseAt;
  int _handed = 0;

  /// The radio's OK for the [silentAt]th packet handed to it is lost.
  int? silentAt;

  int airtimeMs = 20;

  /// The copies come back with their last byte changed, as another
  /// sender's packet with the same prefix and image id would.
  bool lookalike = false;

  bool heardThisMinute = true;

  /// A repeater hears this radio: it answers its Discover.
  bool hearsMe = true;

  /// The Discovers this radio sent, asking which repeaters hear it.
  int discovers = 0;

  @override
  bool get isConnected => true;

  @override
  bool repeaterHeardWithin(Duration window) => heardThisMinute;

  @override
  int estimatePacketAirtimeMs(int bytes) => airtimeMs;

  @override
  Future<void> writeToTransport(Uint8List data) async {
    void answer(List<int> reply) =>
        Timer.run(() => handleFrameForTest(Uint8List.fromList(reply)));
    if (data[0] == cmdSendControlData && data[1] == ctlTypeNodeDiscoverReq) {
      discovers++;
      answer([respCodeOk]);
      if (hearsMe) {
        final tag = data.sublist(3, 7);
        Timer(
          const Duration(milliseconds: 20),
          () => handleFrameForTest(Uint8List.fromList([
            pushCodeControlData, 35, 0xA0, 0, //
            ctlTypeNodeDiscoverResp | advTypeRepeater, 26, ...tag,
            ...List.generate(32, (i) => 0x20 + i),
          ])),
        );
      }
      return;
    }
    if (data[0] != cmdSendChannelData) {
      answer([respCodeOk]);
      return;
    }
    if (_handed++ == refuseAt) {
      answer([respCodeErr, 3]);
      return;
    }
    final blob = Uint8List.fromList(data.sublist(5));
    final type = data[3] | data[4] << 8;
    final n = blobs.length;
    final index = (blob[5] >> 4) & 0x0F;
    blobs.add(blob);
    paths.add(data[2]);
    types.add(type);
    handedOver.add(DateTime.now());
    onPacket?.call(n, index);
    if (_handed - 1 != silentAt) answer([respCodeOk]);
    if (data[2] == 0xFF && echo(n, index)) {
      final copy = Uint8List.fromList(blob);
      if (lookalike) copy[copy.length - 1] ^= 0xFF;
      Timer(
        const Duration(milliseconds: 30),
        () => handleFrameForTest(_repeated(copy, path: path, dataType: type)),
      );
    }
  }
}

Uint8List _selfInfo({int freqKhz = 920000}) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(Uint8List.fromList(List.filled(32, 0x77)));
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
  w.add(
    (ByteData(8)
          ..setUint32(0, freqKhz, Endian.little)
          ..setUint32(4, 62500, Endian.little))
        .buffer
        .asUint8List(),
  );
  w.add([7, 5]);
  w.add(utf8.encode('Base'));
  return w.toBytes();
}

/// A saved contact named [name], whose key starts with [keyStart].
Uint8List _contact(String name, List<int> keyStart) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add([...keyStart, ...List.filled(32 - keyStart.length, 0x11)]);
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0xFF);
  w.add(Uint8List(maxPathSize));
  w.add(Uint8List(maxNameSize)..setRange(0, name.length, name.codeUnits));
  w.add([1, 0, 0, 0]);
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _channelInfo() => Uint8List.fromList([
  respCodeChannelInfo,
  ...buildSetChannelFrame(1, 'Trip', _psk).sublist(1),
]);

/// [blob] as the radio logs a repeater's copy of it: a flooded channel
/// datagram on Trip of [dataType], sealed as the firmware seals one, through
/// [path] (no repeater: heard from the sender's own radio).
Uint8List _repeated(
  List<int> blob, {
  List<int> path = _repeater,
  int dataType = meshTraxDataType,
}) {
  final plain = [dataType & 0xFF, dataType >> 8, blob.length, ...blob];
  final padded = Uint8List((plain.length + 15) ~/ 16 * 16)
    ..setRange(0, plain.length, plain);
  final cipher = ECBBlockCipher(AESEngine())..init(true, KeyParameter(_psk));
  final sealed = Uint8List(padded.length);
  for (var i = 0; i < padded.length; i += 16) {
    cipher.processBlock(padded, i, sealed, i);
  }
  final mac = crypto.Hmac(
    crypto.sha256,
    Uint8List(32)..setRange(0, 16, _psk),
  ).convert(sealed).bytes;
  return Uint8List.fromList([
    pushCodeLogRxData, 0x14, 0xA0, // SNR, RSSI
    (0x06 << 2) | 0x01, // group datagram, flood
    (1 << 6) | path.length ~/ 2, ...path, // 2-byte codes
    crypto.sha256.convert(_psk).bytes[0],
    mac[0], mac[1],
    ...sealed,
  ]);
}

/// [blob] as the radio hands over a channel datagram of [dataType] it
/// received on Trip: frame 27, with the path length the radio reports
/// (0xFF: it came direct).
Uint8List _received(
  List<int> blob,
  int pathLen, {
  int dataType = meshTraxDataType,
}) => Uint8List.fromList([
  respCodeChannelDataRecv, 0x14, 0, 0, 1, pathLen, //
  dataType & 0xFF, dataType >> 8, blob.length, ...blob,
]);

/// The packet index of each packet handed over.
List<int> _indexes(List<Uint8List> blobs) => [
  for (final b in blobs) (b[5] >> 4) & 0x0F,
];

/// How many times each packet handed over went before.
List<int> _retries(List<Uint8List> blobs) => [
  for (final b in blobs) b[kImageRetryByteOffset] >> 4,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  final repeatWait = MeshCoreConnector.channelRepeatWait;
  final radioQuiet = MeshCoreConnector.radioQuietMs;
  final askPace = MessageRetryService.askPace;
  late AppSettingsService settings;

  setUpAll(() {
    tmp = Directory.systemTemp.createTempSync('photo-repeats');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tmp.path,
        );
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    settings = AppSettingsService();
    await settings.loadSettings();
    MeshCoreConnector.channelRepeatWait = const Duration(milliseconds: 300);
    MeshCoreConnector.radioQuietMs = 50;
    MessageRetryService.askPace = const Duration(milliseconds: 200);
    PacketHold.time = Duration.zero;
    PhotoMesh.resetForTest();
    ChannelRequests.resetForTest();
    RepairSettings.instance.restartForTest();
  });

  tearDown(() {
    PacketHold.time = const Duration(seconds: 2);
    PhotoMesh.resetForTest();
    ChannelRequests.resetForTest();
    MeshCoreConnector.channelRepeatWait = repeatWait;
    MeshCoreConnector.radioQuietMs = radioQuiet;
    MessageRetryService.askPace = askPace;
  });

  /// Waits until [r]'s photos are done with: every packet went, the chat no
  /// longer listens for copies, and what was heard is written.
  Future<void> settled(_Radio r) async {
    for (var i = 0; i < 600 && PhotoMesh.of(r).busy; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(PhotoMesh.of(r).busy, isFalse, reason: 'still going');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await pumpEventQueue(times: 200);
  }

  Future<_Radio> radio(
    bool Function(int n, int index) echo, {
    int freqKhz = 920000,
    int retries = 1,
  }) async {
    await settings.setMaxChannelMessageRetries(retries);
    final r = _Radio(echo)
      ..initialize(
        retryService: MessageRetryService(),
        appSettingsService: settings,
      );
    r.handleFrameForTest(_selfInfo(freqKhz: freqKhz));
    await pumpEventQueue(times: 200);
    r.handleFrameForTest(_channelInfo());
    await pumpEventQueue(times: 200);
    r.markChannelsVerifiedForTest();
    return r;
  }

  Future<ChannelMessage> photoRow(_Radio r) async {
    final rows = await r.loadChannelMessagesFor(
      r.channels.firstWhere((c) => c.index == 1),
    );
    return rows.singleWhere(PhotoMesh.isPhotoMessage);
  }

  /// Sends a photo of [bytes] (440: 3 packets, 590: 4, 100: 1) on Trip, and
  /// waits until it is done with ([settled]).
  Future<(ChannelMessage, PhotoRecord)> send(
    _Radio r, {
    bool zeroHop = false,
    int bytes = 440,
  }) async {
    final bitstream = Uint8List.fromList(List.generate(bytes, (i) => i * 7));
    await PhotoMesh.of(r).sendPhoto(
      bitstream,
      1,
      zeroHop: zeroHop,
      repairPacket: false,
    );
    await settled(r);
    final row = await photoRow(r);
    return (row, PhotoStore.instance.recordFor(row.messageId)!);
  }

  /// Waits until the photo going waits for a repeater that hears this
  /// radio.
  Future<void> waitingForHearer() async {
    bool waits() => PhotoMesh.sending.value.values
        .any((s) => s.step == PhotoSendStep.waitingForHearer);
    for (var i = 0; i < 200 && !waits(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(waits(), isTrue, reason: 'never waited');
  }

  /// What the chat row of the photo going says it does, each change once.
  List<(PhotoSendStep, int)> watchSteps() {
    final steps = <(PhotoSendStep, int)>[];
    void listen() {
      for (final state in PhotoMesh.sending.value.values) {
        final step = (state.step, state.packet);
        if (steps.isEmpty || steps.last != step) steps.add(step);
      }
    }

    PhotoMesh.sending.addListener(listen);
    addTearDown(() => PhotoMesh.sending.removeListener(listen));
    return steps;
  }

  test('a packet no repeater passed on goes again before the next, its '
      'retry byte bumped, and the photo shows delivered once every packet '
      'was', () async {
    // Packet 1 is lost the first time; the copy sent again gets through.
    final r = await radio((n, index) => index != 1 || n == 2);
    final (row, record) = await send(r);
    expect(_indexes(r.blobs), [0, 1, 1, 2]);
    expect(_retries(r.blobs), [0, 0, 1, 0]);
    expect(samePhotoPacket(r.blobs[2], r.blobs[1]), isTrue);
    expect(r.types, everyElement(meshTraxDataType));
    expect(row.status, ChannelMessageStatus.delivered);
    expect(row.repeatCount, 3);
    expect(row.pathVariants.single, _repeater);
    expect(row.pathHashSize, 2);
    expect(record.packetsPassedOn, 3);
    expect(r.isChannelMessageRetrying(row.messageId), isFalse);
  });

  test('the next packet waits at least a flood gap', () async {
    final r = await radio((n, index) => true);
    await send(r);
    for (var i = 1; i < r.handedOver.length; i++) {
      expect(
        r.handedOver[i].difference(r.handedOver[i - 1]),
        greaterThanOrEqualTo(const Duration(milliseconds: 1020)),
      );
    }
  });

  test('a photo of one packet no repeater passed on goes once more',
      () async {
    final r = await radio((n, index) => n == 1);
    final (row, record) = await send(r, bytes: 100);
    expect(_indexes(r.blobs), [0, 0]);
    expect(_retries(r.blobs), [0, 1]);
    expect(row.status, ChannelMessageStatus.delivered);
    expect(record.packetsPassedOn, 1);
  });

  test('a photo of one packet a repeater passed on goes once only', () async {
    final r = await radio((n, index) => true);
    final (row, _) = await send(r, bytes: 100);
    expect(_indexes(r.blobs), [0]);
    expect(row.status, ChannelMessageStatus.delivered);
  });

  test('each packet no repeater passed on goes again within the channel '
      'retries, waits for a repeater that hears this radio, goes again '
      'within them once more, and the photo stays sent', () async {
    final r = await radio((n, index) => index == 0);
    final (row, record) = await send(r);
    expect(_indexes(r.blobs), [0, 1, 1, 1, 1, 2, 2, 2, 2]);
    expect(_retries(r.blobs), [0, 0, 1, 2, 3, 0, 1, 2, 3]);
    expect(r.discovers, 2, reason: 'one ask for each packet that waited');
    expect(row.status, ChannelMessageStatus.sent);
    expect(row.repeatCount, 1);
    expect(record.packetsPassedOn, 1);
    // The wait is over: the chat shows the amber check.
    expect(r.isChannelMessageRetrying(row.messageId), isFalse);
  });

  test('with three channel retries, a packet no repeater passes on goes '
      'three times more, counting 1, 2 and 3, then waits for a repeater '
      'that hears this radio', () async {
    final r = await radio((n, index) => false, retries: 3)..hearsMe = false;
    await PhotoMesh.of(r).sendPhoto(
      Uint8List.fromList(List.generate(100, (i) => i * 7)),
      1,
      repairPacket: false,
    );
    await waitingForHearer();
    expect(_indexes(r.blobs), [0, 0, 0, 0]);
    expect(_retries(r.blobs), [0, 1, 2, 3]);
    await PhotoMesh.of(r).stopSending(PhotoMesh.sending.value.keys.single);
    await settled(r);
  });

  test('with channel retries off, nothing goes again', () async {
    final r = await radio((n, index) => false, retries: 0);
    final (row, _) = await send(r);
    expect(_indexes(r.blobs), [0, 1, 2]);
    expect(row.status, ChannelMessageStatus.sent);
  });

  test('copies only a car repeater carried are shown, but count for nothing; '
      'without observers, one repeat is enough, as for a text', () async {
    final r = await radio((n, index) => true)
      ..isCarRepeater = (hop, width) => true;
    final (row, record) = await send(r);
    expect(_indexes(r.blobs), [0, 1, 2]);
    expect(row.status, ChannelMessageStatus.sent);
    expect(row.repeatCount, 3);
    expect(record.packetsPassedOn, 0);
  });

  test('Pathfinder hears of the first repeater once per photo', () async {
    final told = <(List<int>, int)>[];
    final r = await radio((n, index) => true)
      ..onOwnEchoHeard = (path, width) => told.add((List.of(path), width));
    final (row, _) = await send(r);
    expect(row.status, ChannelMessageStatus.delivered);
    expect(told, hasLength(1));
    expect(told.single.$1, _repeater);
    expect(told.single.$2, 2);
  });

  test('another sender\'s packet with the same prefix and image id counts '
      'for nothing, and Pathfinder never hears of it', () async {
    final told = <(List<int>, int)>[];
    final r = await radio((n, index) => true)
      ..lookalike = true
      ..onOwnEchoHeard = (path, width) => told.add((List.of(path), width));
    final (row, record) = await send(r);
    expect(_indexes(r.blobs), [0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2]);
    expect(row.repeatCount, 0);
    expect(record.packetsPassedOn, 0);
    expect(told, isEmpty);
  });

  test('zero hop: no repeater carries it, so nothing waits or goes again',
      () async {
    final r = await radio((n, index) => false);
    final (row, record) = await send(r, zeroHop: true);
    expect(_indexes(r.blobs), [0, 1, 2]);
    expect(r.paths, [0, 0, 0], reason: 'path length 0: zero hop');
    expect(row.status, ChannelMessageStatus.sent);
    expect(record.packetsPassedOn, isNull);
    expect(r.isChannelMessageRetrying(row.messageId), isFalse);
  });

  test('the photo is in the chat before its packets go, and shows as going '
      'until it is done with', () async {
    final r = await radio((n, index) => true);
    final bitstream = Uint8List.fromList(List.generate(440, (i) => i * 7));
    await PhotoMesh.of(r).sendPhoto(bitstream, 1, repairPacket: false);
    final row = await photoRow(r);
    expect(r.blobs.length, lessThan(3), reason: 'still going');
    expect(PhotoStore.instance.recordFor(row.messageId)!.outgoing, isTrue);
    expect(PhotoMesh.sending.value, contains(row.messageId));
    expect(r.isChannelMessageRetrying(row.messageId), isTrue);
    await settled(r);
    expect(PhotoMesh.sending.value, isEmpty);
    expect(r.isChannelMessageRetrying(row.messageId), isFalse);
  });

  test('the chat row says what the photo does as its packets go', () async {
    final steps = watchSteps();
    final r = await radio((n, index) => index != 1 || n == 2);
    await send(r);
    expect(steps, [
      (PhotoSendStep.waiting, 0),
      (PhotoSendStep.sending, 1),
      (PhotoSendStep.sending, 2),
      (PhotoSendStep.again, 2),
      (PhotoSendStep.sending, 3),
    ]);
  });

  test('the row shows the copies of the packet going and whether a repeater '
      'passed it on, from each packet afresh; a late copy of an earlier '
      'packet counts for the photo only', () async {
    final seen = <(int, int, bool)>[];
    void listen() {
      for (final s in PhotoMesh.sending.value.values) {
        final now = (s.packet, s.copies, s.passedOn);
        if (s.packet > 0 && (seen.isEmpty || seen.last != now)) seen.add(now);
      }
    }

    PhotoMesh.sending.addListener(listen);
    addTearDown(() => PhotoMesh.sending.removeListener(listen));
    final r = await radio((n, index) => true);
    r.onPacket = (n, index) {
      if (index != 1) return;
      Timer(
        const Duration(milliseconds: 10),
        () => r.handleFrameForTest(_repeated(r.blobs[0], path: [0xB4, 0x36])),
      );
    };
    final (row, _) = await send(r);
    expect(seen, [
      (1, 0, false),
      (1, 1, true),
      (2, 0, false),
      (2, 1, true),
      (3, 0, false),
      (3, 1, true),
    ]);
    expect(row.repeatCount, 4);
  });

  test('a packet the radio refuses fails the photo, and its row says why',
      () async {
    final r = await radio((n, index) => true)..refuseAt = 1;
    final (row, _) = await send(r);
    expect(_indexes(r.blobs), [0], reason: 'nothing after the refused one');
    expect(row.status, ChannelMessageStatus.failed);
    final state = PhotoMesh.sending.value[row.messageId]!;
    expect(state.step, PhotoSendStep.failed);
    final error = state.error! as PhotoSendException;
    expect(error.failure, PhotoSendFailure.refused);
    expect(error.code, 3);
    expect(r.isChannelMessageRetrying(row.messageId), isFalse);
  });

  test('a second photo waits for the first to be done', () async {
    final r = await radio((n, index) => true);
    final first = Uint8List.fromList(List.generate(440, (i) => i * 7));
    final second = Uint8List.fromList(List.generate(290, (i) => i * 5));
    await PhotoMesh.of(r).sendPhoto(first, 1, repairPacket: false);
    await PhotoMesh.of(r).sendPhoto(second, 1, repairPacket: false);
    expect(
      PhotoMesh.sending.value.values.map((s) => s.step),
      contains(PhotoSendStep.waiting),
    );
    await settled(r);
    final ids = [for (final b in r.blobs) b[4]];
    expect(ids, hasLength(5));
    expect(ids.toSet(), hasLength(2));
    expect(ids.sublist(0, 3).toSet(), hasLength(1), reason: 'first all first');
  });

  // Field, 2026-12-02: a photo went out 24 times in 12 minutes while no
  // repeater heard the radio. A packet no repeater or observer heard on any
  // of its tries waits, and the rest of the photo behind it, until a
  // repeater is heard hearing this radio.
  group('while no repeater hears this radio', () {
    Future<_Radio> unheard() async {
      final r = await radio((n, index) => false)..hearsMe = false;
      await PhotoMesh.of(r).sendPhoto(
        Uint8List.fromList(List.generate(440, (i) => i * 7)),
        1,
        repairPacket: false,
      );
      await waitingForHearer();
      return r;
    }

    test('a packet no repeater passed on, after its tries, waits; the next '
        'doesn\'t go, the row says so, and this radio asks who hears it',
        () async {
      final r = await unheard();
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(_indexes(r.blobs), [0, 0]);
      expect(r.discovers, 1);
      final state = PhotoMesh.sending.value.values.single;
      expect(state.step, PhotoSendStep.waitingForHearer);
      expect(state.packet, 1);
      expect(PhotoMesh.isSending(PhotoMesh.sending.value.keys.single), isTrue);
      await PhotoMesh.of(r).stopSending(PhotoMesh.sending.value.keys.single);
      await settled(r);
    });

    test('a repeater that answers the Discover wakes it: it goes again as a '
        'new copy, and the rest follow', () async {
      final r = await unheard();
      r
        ..hearsMe = true
        ..echo = (n, index) => true;
      // A repeater is heard: this radio asks again, and is answered.
      await Future<void>.delayed(const Duration(milliseconds: 250));
      r.handleFrameForTest(_repeated([1, 2, 3, 4, 5, 6], dataType: 0x0300));
      await settled(r);
      expect(_indexes(r.blobs), [0, 0, 0, 1, 2]);
      expect(_retries(r.blobs), [0, 1, 2, 0, 0]);
      expect(r.discovers, 2);
    });

    test('a repeater\'s late copy of an earlier packet wakes it too', () async {
      final r = await radio((n, index) => index == 0 && n == 0)
        ..hearsMe = false;
      await PhotoMesh.of(r).sendPhoto(
        Uint8List.fromList(List.generate(440, (i) => i * 7)),
        1,
        repairPacket: false,
      );
      await waitingForHearer();
      expect(_indexes(r.blobs), [0, 1, 1]);
      r.echo = (n, index) => true;
      r.handleFrameForTest(_repeated(r.blobs[0]));
      await settled(r);
      expect(_indexes(r.blobs), [0, 1, 1, 1, 2]);
      expect(_retries(r.blobs), [0, 0, 1, 2, 0]);
    });

    test('an observer that heard it settles it, and the next goes', () async {
      final r = await unheard();
      r.echo = (n, index) => true;
      r.confirmChannelSendHeard('${PhotoMesh.sending.value.keys.single}/1');
      await settled(r);
      expect(_indexes(r.blobs), [0, 0, 1, 2]);
    });

    test('unheard until its time to go again is over, the group fails, and '
        'a photo failing so says no repeater heard this radio', () async {
      final r = await radio((n, index) => false)..hearsMe = false;
      final channel = r.channels.firstWhere((c) => c.index == 1);
      final blob = Uint8List.fromList(List.generate(40, (i) => i));
      await expectLater(
        r.sendChannelPackets(
          channel: channel,
          groupId: 'unheard',
          dataType: meshTraxDataType,
          packets: [blob, blob],
          againWithin: const Duration(milliseconds: 1500),
        ),
        throwsA(
          isA<ChannelPacketsFailed>().having((e) => e.unheard, 'unheard', true),
        ),
      );
      expect(r.blobs, hasLength(2), reason: 'the second packet never went');
      expect(
        PhotoSendException.from(const ChannelPacketsFailed(unheard: true))
            .failure,
        PhotoSendFailure.unheard,
      );
    });

    // 1.13.0 review: an answer's time to go again ran from its own first
    // packet, however long it had waited its turn; now from the photo's.
    test('a group given a time to go again by goes no more past it', () async {
      final r = await radio((n, index) => false)..hearsMe = false;
      final channel = r.channels.firstWhere((c) => c.index == 1);
      await r.sendChannelPackets(
        channel: channel,
        groupId: 'late',
        dataType: meshTraxDataType,
        packets: [Uint8List.fromList(List.generate(40, (i) => i))],
        againUntil: DateTime.now().subtract(const Duration(seconds: 1)),
      );
      expect(r.blobs, hasLength(1), reason: 'past its time: not sent again');
      expect(r.discovers, 0, reason: 'nor waits for a repeater');
    });

    test('a packet waits once: unheard again after a repeater answered, the '
        'next goes', () async {
      final r = await radio((n, index) => index != 0);
      final (_, record) = await send(r);
      expect(_indexes(r.blobs), [0, 0, 0, 0, 1, 2]);
      expect(r.discovers, 1);
      expect(record.packetsPassedOn, 2);
    });

    test('with channel retries off, nothing waits', () async {
      final r = await radio((n, index) => false, retries: 0)..hearsMe = false;
      final (row, _) = await send(r);
      expect(_indexes(r.blobs), [0, 1, 2]);
      expect(r.discovers, 0);
      expect(row.status, ChannelMessageStatus.sent);
    });

    test('zero hop never waits', () async {
      final r = await radio((n, index) => false)..hearsMe = false;
      await send(r, zeroHop: true);
      expect(_indexes(r.blobs), [0, 1, 2]);
      expect(r.discovers, 0);
    });
  });

  group('stopped', () {
    /// The photo of mine going.
    String going() => PhotoMesh.sending.value.keys.single;

    // Martin, 2026-12-03: a photo going can be stopped, from its menu or by
    // deleting it.
    test('while it goes: no more of its packets go, and its row says so and '
        'is not sent', () async {
      final r = await radio((n, index) => true);
      r.onPacket = (n, _) {
        if (n == 0) unawaited(PhotoMesh.of(r).stopSending(going()));
      };
      final (row, _) = await send(r, bytes: 590);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(_indexes(r.blobs), [0]);
      expect(row.status, ChannelMessageStatus.failed);
      expect(PhotoMesh.sending.value[row.messageId]!.step,
          PhotoSendStep.stopped);
      expect(PhotoMesh.isSending(row.messageId), isFalse);
      expect(r.isChannelMessageRetrying(row.messageId), isFalse);
    });

    // 1.13.0 review: an observer's late word that a packet sent before the
    // stop was heard turned the stopped photo's row to sent.
    test('an observer that heard a packet sent before the stop leaves the '
        'row not sent', () async {
      final r = await radio((n, index) => true);
      r.onPacket = (n, _) {
        if (n == 0) unawaited(PhotoMesh.of(r).stopSending(going()));
      };
      final (row, _) = await send(r, bytes: 590);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(row.status, ChannelMessageStatus.failed);
      r.confirmChannelSendHeard(row.messageId);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect((await photoRow(r)).status, ChannelMessageStatus.failed);
    });

    test('while it waits its turn: none of its packets go, and the photo '
        'before it still does', () async {
      final r = await radio((n, index) => true);
      final first = Uint8List.fromList(List.generate(440, (i) => i * 7));
      final second = Uint8List.fromList(List.generate(290, (i) => i * 5));
      await PhotoMesh.of(r).sendPhoto(first, 1, repairPacket: false);
      await PhotoMesh.of(r).sendPhoto(second, 1, repairPacket: false);
      final waiting = PhotoMesh.sending.value.entries
          .singleWhere((e) => e.value.step == PhotoSendStep.waiting)
          .key;
      expect(PhotoMesh.isSending(waiting), isTrue);
      await PhotoMesh.of(r).stopSending(waiting);
      await settled(r);
      expect(_indexes(r.blobs), [0, 1, 2]);
      expect({for (final b in r.blobs) b[4]}, hasLength(1));
      expect(PhotoMesh.sending.value[waiting]!.step, PhotoSendStep.stopped);
    });

    test('deleting it while it goes stops it', () async {
      final r = await radio((n, index) => true);
      r.onPacket = (n, _) {
        if (n != 0) return;
        unawaited(() async {
          await r.deleteChannelMessage(await photoRow(r));
        }());
      };
      final bitstream = Uint8List.fromList(List.generate(590, (i) => i * 7));
      await PhotoMesh.of(r).sendPhoto(bitstream, 1, repairPacket: false);
      await settled(r);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(_indexes(r.blobs), [0]);
      expect(PhotoMesh.sending.value, isEmpty);
    });

    test('a photo already sent has nothing to stop', () async {
      final r = await radio((n, index) => true);
      final (row, _) = await send(r);
      expect(PhotoMesh.isSending(row.messageId), isFalse);
      await PhotoMesh.of(r).stopSending(row.messageId);
      expect((await photoRow(r)).status, isNot(ChannelMessageStatus.failed));
    });
  });

  // REMOTE MAC's review of #417: copies of mine heard after the chat stopped
  // listening for them reach the photos' receive side, which drops them.
  test('copies of my own photo heard after it was done make no photo coming '
      'in', () async {
    final r = await radio((n, index) => true);
    await send(r, bytes: 590);
    for (final blob in List.of(r.blobs)) {
      r.handleFrameForTest(_repeated(blob));
      r.handleFrameForTest(_received(blob, 1));
    }
    await pumpEventQueue(times: 200);
    expect(PhotoMesh.receiving.value, isEmpty);
    await photoRow(r);
  });

  test('a Nearby only channel sends its photo zero hop, with the zero-hop '
      'gap, and nothing waits or goes again', () async {
    final regions = RegionService();
    await regions.load();
    final r = await radio((n, index) => false)
      ..airtimeMs = 100
      ..regionService = regions;
    await regions.setChannelRegion(
      r.channels.firstWhere((c) => c.index == 1).idKey,
      RegionHelper.nearbyOnly,
    );
    final (row, record) = await send(r);
    expect(r.paths, [0, 0, 0], reason: 'path length 0: zero hop');
    // Zero hop: an airtime and 0.5 s apart, 600 ms; a flood's gap of 8
    // airtimes and 0.5 s would be 1300.
    expect(
      r.handedOver[1].difference(r.handedOver[0]),
      lessThan(const Duration(milliseconds: 1000)),
    );
    expect(row.status, ChannelMessageStatus.sent);
    expect(record.packetsPassedOn, isNull);
    expect(r.isChannelMessageRetrying(row.messageId), isFalse);
  });

  group('a received photo says how far it came', () {
    /// A 3-packet photo from radio BEEF.
    List<Uint8List> theirs(int imgId) => buildImageChunks(
      payload: Uint8List.fromList(List.generate(440, (i) => i * 3)),
      metadata: const ImageStreamMetadata(rate: ImageCodecRatePoint.ft8),
      senderPrefix: 0xBEEF,
      imgId: imgId,
      parity: false,
    ).blobs;

    Future<ChannelMessage> row(_Radio r) async {
      await pumpEventQueue(times: 200);
      return photoRow(r);
    }

    test('through repeaters: the fewest any packet came through, and not '
        'Direct', () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      final blobs = theirs(0x21);
      // Two repeaters, then three, then two, in 2-byte codes.
      r.handleFrameForTest(_received(blobs[0], 0x42));
      r.handleFrameForTest(_received(blobs[1], 0x43));
      r.handleFrameForTest(_received(blobs[2], 0x42));
      final photo = await row(r);
      expect(photo.isOutgoing, isFalse);
      expect(photo.heardDirect, isFalse);
      expect(photo.pathLength, 2);
    });

    test('Direct once a packet was heard from the sender\'s own radio',
        () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      final blobs = theirs(0x22);
      r.handleFrameForTest(_received(blobs[0], 0x42));
      // The raw log heard packet 1 before any repeater passed it on.
      r.handleFrameForTest(_repeated(blobs[1], path: const []));
      r.handleFrameForTest(_received(blobs[1], 0x42));
      r.handleFrameForTest(_received(blobs[2], 0x42));
      final photo = await row(r);
      expect(photo.heardDirect, isTrue);
      expect(photo.pathLength, 0);
    });

    test('zero hop: its frames say it came direct', () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      for (final blob in theirs(0x23)) {
        r.handleFrameForTest(_received(blob, 0xFF));
      }
      final photo = await row(r);
      expect(photo.heardDirect, isTrue);
      expect(photo.pathLength, 0);
    });

    test('a packet sent again fills the one that was lost, and one heard '
        'twice counts once', () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      final blobs = theirs(0x24);
      r.handleFrameForTest(_received(blobs[0], 0x42));
      r.handleFrameForTest(_received(blobs[2], 0x42));
      r.handleFrameForTest(_received(photoPacketAgain(blobs[0], 1), 0x42));
      r.handleFrameForTest(_repeated(photoPacketAgain(blobs[1], 2)));
      final photo = await row(r);
      expect(photo.text, contains('24'));
      expect(photo.text, isNot(contains('incomplete')));
    });

    test('a packet of 0170, as MeshTrax 1.12.0 sent photos, is no photo',
        () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      final meta = const ImageStreamMetadata(
        rate: ImageCodecRatePoint.ft8,
      ).encode();
      r.handleFrameForTest(
        _received(
          [0xBE, 0xEF, 0x25, 0x01, meta, ...List.filled(120, 7)],
          0x41,
          dataType: 0x0170,
        ),
      );
      await pumpEventQueue(times: 200);
      final rows = await r.loadChannelMessagesFor(
        r.channels.firstWhere((c) => c.index == 1),
      );
      expect(rows.where(PhotoMesh.isPhotoMessage), isEmpty);
    });
  });

  group('on a MeshCore frequency, a photo through repeaters', () {
    final preset = meshCoreFrequenciesKhz.first;

    test('that no repeater carried gives back its time, when one was heard '
        'in the last minute', () async {
      final r = await radio((n, index) => false, freqKhz: preset);
      final bitstream = Uint8List.fromList(List.generate(440, (i) => i * 7));
      await PhotoMesh.of(r).sendPhoto(bitstream, 1, repairPacket: false);
      for (var i = 0; i < 40 && r.blobs.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await pumpEventQueue(times: 200);
      expect(
        photoLastSentViaRepeaters(r.selfPublicKeyHex),
        isNotNull,
        reason: 'counted once its first packet went',
      );
      await settled(r);
      expect(photoLastSentViaRepeaters(r.selfPublicKeyHex), isNull);
    });

    test('of one packet doesn\'t count', () async {
      final r = await radio((n, index) => true, freqKhz: preset);
      await send(r, bytes: 100);
      expect(photoLastSentViaRepeaters(r.selfPublicKeyHex), isNull);
    });

    test('keeps them when no repeater was heard in the last minute', () async {
      final r = await radio((n, index) => false, freqKhz: preset)
        ..heardThisMinute = false;
      await send(r);
      expect(photoLastSentViaRepeaters(r.selfPublicKeyHex), isNotNull);
    });

    test('keeps them when any repeater carried it, even a car repeater',
        () async {
      final r = await radio((n, index) => index == 0, freqKhz: preset)
        ..isCarRepeater = (hop, width) => true;
      await send(r);
      expect(photoLastSentViaRepeaters(r.selfPublicKeyHex), isNotNull);
    });

    test('zero hop doesn\'t count', () async {
      final r = await radio((n, index) => false, freqKhz: preset);
      await send(r, zeroHop: true);
      expect(photoLastSentViaRepeaters(r.selfPublicKeyHex), isNull);
    });
  });

  group('Subject only', () {
    test(
      'a photo sent so carries its mark, and keeps where its subject is',
      () async {
        final r = await radio((n, index) => false);
        final bitstream = Uint8List.fromList(List.generate(290, (i) => i * 7));
        await PhotoMesh.of(r).sendPhoto(
          bitstream,
          1,
          subjectOnly: true,
          subjectBox: [0.2, 0.3, 0.7, 0.8],
          repairPacket: false,
        );
        await settled(r);
        final first = r.blobs.first;
        expect(first[6] & 0x80, isNot(0), reason: 'the photo byte has extras');
        // 8 bytes of extras: field 3, Subject only, true; then field 4, the
        // radio's name, which just fits the room the picture leaves.
        expect(first.sublist(7, 10), [8, 0x18, 1]);
        expect(first.sublist(10, 16), [0x22, 4, ...utf8.encode('Base')]);
        expect(first[5] & 0x0F, 2, reason: 'two data packets, as without it');
        final record = PhotoStore.instance.recordFor(
          (await photoRow(r)).messageId,
        )!;
        expect(record.subjectOnly, isTrue);
        expect(record.subjectBox, [0.2, 0.3, 0.7, 0.8]);
      },
    );

    test('a photo received so is marked so', () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      final blobs = buildImageChunks(
        payload: photoPayload(
          Uint8List.fromList(List.generate(290, (i) => i * 3)),
          const PhotoExtras(subjectOnly: true),
        ),
        metadata: const ImageStreamMetadata(
          rate: ImageCodecRatePoint.ft8,
          hasExtras: true,
        ),
        senderPrefix: 0xBEEF,
        imgId: 0x31,
        parity: false,
      ).blobs;
      for (final blob in blobs) {
        r.handleFrameForTest(_received(blob, 0x41));
      }
      await pumpEventQueue(times: 200);
      final record = PhotoStore.instance.recordFor(
        (await photoRow(r)).messageId,
      )!;
      expect(record.subjectOnly, isTrue);
    });
  });

  group('with observers', () {
    final preset = meshCoreFrequenciesKhz.first;

    /// [r] with Check sends with observers on, as the user turns it on.
    Future<void> observe(_Radio r) async {
      await PrefsManager.instance.setBool('heard_check_enabled', true);
      await PrefsManager.instance.setString(
        'heard_check_server',
        'https://cs.baymc.org',
      );
      HeardService.resetForTesting();
      HeardService.instance.attach(r);
      PhotoMesh.observerWaitOverride = const Duration(milliseconds: 300);
    }

    /// An observer heard this radio a moment ago, as it last sent.
    void earLately() => HeardService.instance.heardForTest(
      'earlier',
      const [Sighting(observer: 'Ridge')],
    );

    /// Observers hear packets [heard] (by index) of the photo going, a
    /// moment after each goes.
    void hearing(_Radio r, Set<int> heard) {
      r.onPacket = (n, index) {
        if (!heard.contains(index)) return;
        Timer(const Duration(milliseconds: 15), () {
          final id = PhotoMesh.sending.value.keys.single;
          HeardService.instance.heardForTest(
            HeardService.photoPacketId(id, index),
            [Sighting(observer: 'Ridge $index')],
          );
        });
      };
    }

    tearDown(() {
      HeardService.resetForTesting();
      PhotoMesh.observerWaitOverride = null;
    });

    test('a packet no repeater passed on that an observer heard doesn\'t go '
        'again, as a text doesn\'t; it puts the ear on the photo', () async {
      final r = await radio((n, index) => false);
      await observe(r);
      hearing(r, {1});
      final (row, _) = await send(r);
      expect(_indexes(r.blobs), [0, 0, 0, 0, 1, 2, 2, 2, 2]);
      expect(HeardService.instance.photoPacketsHeard(row.messageId), {1});
      expect(
        HeardService.instance.heardBy(row.messageId)!.map((s) => s.observer),
        ['Ridge 1'],
      );
    });

    // A copy sent again has its own hash; HeardChecker files every hash
    // under the packet (heard_checker_test: a resend is asked about with
    // the first send), so a sighting of any copy is the packet heard.
    test('a packet heard only as its copy sent again goes no more', () async {
      final r = await radio((n, index) => false, retries: 3);
      await observe(r);
      r.onPacket = (n, index) {
        if (r.blobs[n][kImageRetryByteOffset] >> 4 != 1) return;
        Timer(const Duration(milliseconds: 15), () {
          HeardService.instance.heardForTest(
            HeardService.photoPacketId(PhotoMesh.sending.value.keys.single, 0),
            const [Sighting(observer: 'Ridge')],
          );
        });
      };
      final (row, _) = await send(r, bytes: 100);
      expect(_retries(r.blobs), [0, 1], reason: 'not the 4 copies of 3 retries');
      expect(HeardService.instance.photoPacketsHeard(row.messageId), {0});
    });

    test('a packet only one repeater carried goes no more where no observer '
        'heard this radio lately', () async {
      final r = await radio((n, index) => true);
      await observe(r);
      final steps = watchSteps();
      await send(r);
      expect(_indexes(r.blobs), [0, 1, 2]);
      expect(steps.map((s) => s.$1), isNot(contains(PhotoSendStep.observers)));
    });

    // Owner, 2026-12-04: photo #07 in "vena" sent each of its 4 packets
    // twice, though no observer heard any. One unheard extra send is
    // enough to know the observers don't hear this photo.
    test('a packet only one repeater carried waits for the observers, then '
        'goes once more before the next, where none heard it and one heard '
        'this radio lately; the rest of the photo then goes once each', () async {
      final r = await radio((n, index) => true);
      await observe(r);
      earLately();
      final steps = watchSteps();
      await send(r);
      expect(_indexes(r.blobs), [0, 0, 1, 2]);
      expect(_retries(r.blobs), [0, 1, 0, 0]);
      expect(steps.sublist(0, 4), [
        (PhotoSendStep.waiting, 0),
        (PhotoSendStep.sending, 1),
        (PhotoSendStep.observers, 1),
        (PhotoSendStep.again, 1),
      ]);
      expect(steps, isNot(contains((PhotoSendStep.observers, 2))));
      expect(steps, isNot(contains((PhotoSendStep.observers, 3))));
    });

    // Review, 2026-12-22: a once-more send has no timer of its own, so with
    // its OK lost and dropped as overdue nothing settled it.
    test("a once-more send whose OK is lost doesn't hold up the photo",
        () async {
      final window = MeshCoreConnector.givenUpAckWindow;
      MeshCoreConnector.givenUpAckWindow = const Duration(milliseconds: 50);
      addTearDown(() => MeshCoreConnector.givenUpAckWindow = window);
      final r = await radio((n, index) => n == 0)..silentAt = 1;
      await observe(r);
      earLately();
      final sent = send(r, bytes: 100);
      for (var i = 0; i < 300 && r.blobs.length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
      // The next reply the radio gives, to any command.
      r.handleFrameForTest(Uint8List.fromList([respCodeOk]));

      final (row, _) = await sent;
      expect(_retries(r.blobs), [0, 1]);
      expect(row.status, ChannelMessageStatus.delivered);
    });

    test('an observer that heard the photo\'s extra send keeps the extra '
        'sends for the rest of it', () async {
      final r = await radio((n, index) => true);
      await observe(r);
      earLately();
      r.onPacket = (n, index) {
        if (index != 0 || r.blobs[n][kImageRetryByteOffset] >> 4 != 1) return;
        Timer(const Duration(milliseconds: 15), () {
          HeardService.instance.heardForTest(
            HeardService.photoPacketId(PhotoMesh.sending.value.keys.single, 0),
            const [Sighting(observer: 'Ridge')],
          );
        });
      };
      await send(r);
      expect(_indexes(r.blobs), [0, 0, 1, 1, 2, 2]);
    });

    test('a packet an observer heard goes no more, though only one repeater '
        'carried it', () async {
      final r = await radio((n, index) => true);
      await observe(r);
      earLately();
      hearing(r, {0, 1, 2});
      await send(r);
      expect(_indexes(r.blobs), [0, 1, 2]);
    });

    test('two repeaters passed it on: the next goes without asking them',
        () async {
      final r = await radio((n, index) => true)
        ..path = const [0xA2, 0x77, 0xBE, 0xEF];
      await observe(r);
      earLately();
      final steps = watchSteps();
      final (row, _) = await send(r);
      expect(_indexes(r.blobs), [0, 1, 2]);
      expect(steps.map((s) => s.$1), isNot(contains(PhotoSendStep.observers)));
      expect(row.status, ChannelMessageStatus.delivered);
    });

    test(
      'a photo is asked about by all its packets, as the server files them',
      () async {
        final r = await radio((n, index) => true);
        await observe(r);
        final (row, _) = await send(r);
        expect(HeardService.instance.hashesForTest(row.messageId), {
          for (final blob in r.blobs)
            channelDataPacketHash(
              channelKey: _psk,
              dataType: meshTraxDataType,
              data: blob,
            ),
        });
      },
    );

    test('a packet sent again is asked about under its own hash too',
        () async {
      final r = await radio((n, index) => false);
      await observe(r);
      final (row, _) = await send(r, bytes: 100);
      expect(_retries(r.blobs), [0, 1, 2, 3]);
      expect(HeardService.instance.hashesForTest(row.messageId), {
        for (final blob in r.blobs)
          channelDataPacketHash(
            channelKey: _psk,
            dataType: meshTraxDataType,
            data: blob,
          ),
      });
      expect(HeardService.instance.hashesForTest(row.messageId), hasLength(4));
    });

    test('an observer that heard a photo no repeater carried keeps its 20 '
        'minutes', () async {
      final r = await radio((n, index) => false, freqKhz: preset);
      await observe(r);
      final bitstream = Uint8List.fromList(List.generate(440, (i) => i * 7));
      await PhotoMesh.of(r).sendPhoto(bitstream, 1, repairPacket: false);
      HeardService.instance.heardForTest(
        (await photoRow(r)).messageId,
        const [Sighting(observer: 'Ridge')],
      );
      await settled(r);
      expect(photoLastSentViaRepeaters(r.selfPublicKeyHex), isNotNull);
    });

    test('with no observer hearing it, it gives them back after their last '
        'answer', () async {
      final r = await radio((n, index) => false, freqKhz: preset);
      await observe(r);
      await send(r);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      expect(photoLastSentViaRepeaters(r.selfPublicKeyHex), isNull);
    });
  });

  group('lost packets asked for', () {
    final gather = PhotoMesh.askGather;
    final rest = PhotoMesh.askRest;
    final silence = PhotoMesh.askSilence;
    final waitLeast = PhotoMesh.askWaitLeast;
    final waitMost = PhotoMesh.askWaitMost;

    setUp(() {
      PhotoMesh.askGather = const Duration(milliseconds: 100);
      PhotoMesh.askWaitLeast = Duration.zero;
      PhotoMesh.askWaitMost = Duration.zero;
      PackageInfo.setMockInitialValues(
        appName: 'MeshTrax',
        packageName: 'com.vena.meshtrax',
        version: '1.12.1',
        buildNumber: '252',
        buildSignature: '',
      );
    });

    tearDown(() {
      PhotoMesh.askGather = gather;
      PhotoMesh.askRest = rest;
      PhotoMesh.askSilence = silence;
      PhotoMesh.askWaitLeast = waitLeast;
      PhotoMesh.askWaitMost = waitMost;
    });

    /// A photo of 4 data packets and the repair packet, from BEEF.
    ImageChunkSet theirs(int imgId) => buildImageChunks(
      payload: Uint8List.fromList(List.generate(590, (i) => i * 3)),
      metadata: const ImageStreamMetadata(rate: ImageCodecRatePoint.ft8),
      senderPrefix: 0xBEEF,
      imgId: imgId,
      parity: true,
    );

    /// The photo packets [r] took, without its requests.
    List<Uint8List> photoPackets(_Radio r) => [
      for (var i = 0; i < r.blobs.length; i++)
        if (MeshTraxKind.of(r.blobs[i]) == MeshTraxKind.photo) r.blobs[i],
    ];

    /// Waits until [r] took [count] photo packets, or 5 seconds.
    Future<void> taken(_Radio r, int count) async {
      for (var i = 0; i < 100 && photoPackets(r).length < count; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(photoPackets(r), hasLength(count));
    }

    /// [asker] asks [asked] on Trip for packets [missing] of photo [imgId]
    /// of [total] data packets, with request [requestId]; as 1.15.0 asks,
    /// unless it names answer [number].
    void ask(
      _Radio r,
      int imgId,
      int missing, {
      int total = 4,
      int asker = 0xBEEF,
      int asked = 0x7777,
      int requestId = 9,
      int? number,
    }) {
      final request = ChannelRequest(
        kind: ChannelRequestKind.photoPackets,
        id: requestId,
        asker: asker,
        asked: asked,
        build: 252,
        body: number == null
            ? photoPacketsRequest(imgId: imgId, total: total, missing: missing)
            : DtpRequest(
                id: imgId,
                total: total,
                missing: missing,
                answerNumber: number,
                fingerprintIndex: 0,
                fingerprint: 0,
              ).encode(),
      );
      r.handleFrameForTest(_received(request.encode(), 1));
    }

    /// The number the answers to request [requestId] of [asker], an ask from
    /// 1.15.0, go with.
    int legacy({int requestId = 9, int asker = 0xBEEF}) =>
        DtpRequest.legacyAnswerNumber(requestId: requestId, asker: asker);

    /// The requests [r] took.
    List<ChannelRequest> requests(_Radio r) => [
      for (var i = 0; i < r.blobs.length; i++)
        if (MeshTraxKind.of(r.blobs[i]) == MeshTraxKind.request)
          ChannelRequest.decode(r.blobs[i])!,
    ];

    /// BEEF's photo 3a coming in with packets 1 and 4: 2 and 3 are lost.
    Future<_Radio> lostTwo() async {
      final r = await radio((n, index) => true);
      PhotoMesh.of(r);
      final photo = theirs(0x3a);
      r.handleFrameForTest(_received(photo.blobs[0], 1));
      r.handleFrameForTest(_received(photo.blobs[3], 1));
      await pumpEventQueue();
      expect(PhotoMesh.receiving.value.single.lost, 2);
      return r;
    }

    ImageStreamKey coming() => PhotoMesh.receiving.value.single.key;

    // Owner, 2027-01-01: "If it missed the first one, how can it ask for
    // it? Do we have to have the first to even know?" Every packet names
    // its photo, its own number and how many there are.
    test('the first packet lost: the photo starts with the second, and the '
        'ask names the first', () async {
      PhotoMesh.askWaitLeast = Duration.zero;
      PhotoMesh.askWaitMost = Duration.zero;
      final r = await radio((n, index) => true);
      PhotoMesh.of(r);
      final photo = theirs(0x3a);
      r.handleFrameForTest(_received(photo.blobs[1], 1));
      await pumpEventQueue();
      var line = PhotoMesh.receiving.value.single;
      expect((line.received, line.total), (1, 4));

      r.handleFrameForTest(_received(photo.blobs[2], 1));
      r.handleFrameForTest(_received(photo.blobs[3], 1));
      await pumpEventQueue();
      line = PhotoMesh.receiving.value.single;
      // The repair packet may still come and rebuild the one.
      expect((line.received, line.lost, line.canAsk), (3, 0, false));

      PhotoMesh.askSilence = const Duration(milliseconds: 100);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      await PhotoMesh.of(r).sweepForTest();
      line = PhotoMesh.receiving.value.single;
      expect((line.lost, line.canAsk), (1, true));
      expect(await PhotoMesh.of(r).askForRest(coming()), isTrue);
      expect(readPhotoPacketsRequest(requests(r).single.body)!.missing, 0x01);

      r.handleFrameForTest(_received(photoPacketAgain(photo.blobs[0], 8), 1));
      await pumpEventQueue(times: 200);
      final trip = r.channels.firstWhere((c) => c.index == 1);
      expect(
        (await r.loadChannelMessagesFor(trip)).single.text,
        '📷 Photo 3a',
      );
      expect(PhotoMesh.receiving.value, isEmpty);
    });

    test('the first packet lost: the repair packet rebuilds it', () async {
      final r = await radio((n, index) => true);
      PhotoMesh.of(r);
      final photo = theirs(0x3a);
      for (final i in [1, 2, 3, 4]) {
        r.handleFrameForTest(_received(photo.blobs[i], 1));
      }
      await pumpEventQueue(times: 200);
      final trip = r.channels.firstWhere((c) => c.index == 1);
      expect(
        (await r.loadChannelMessagesFor(trip)).single.text,
        '📷 Photo 3a',
      );
      expect(PhotoMesh.receiving.value, isEmpty);
    });

    // Owner, 2027-01-01: some don't want the model, "and so they do not
    // want to see the photo loading indicator in the chat window".
    test('No photos: a photo coming in is dropped, later ones pass by '
        'unseen, and turning photos on ends it', () async {
      final r = await lostTwo();
      final trip = r.channels.firstWhere((c) => c.index == 1);

      PhotoStore.instance.noPhotos = true;
      expect(PhotoMesh.receiving.value, isEmpty);
      final photo = theirs(0x3a);
      r.handleFrameForTest(_received(photo.blobs[1], 1));
      r.handleFrameForTest(_received(photo.blobs[2], 1));
      for (final blob in theirs(0x3b).blobs) {
        r.handleFrameForTest(_received(blob, 1));
      }
      await pumpEventQueue(times: 200);
      expect(PhotoMesh.receiving.value, isEmpty);
      expect(await r.loadChannelMessagesFor(trip), isEmpty);

      PhotoStore.instance.photosEnabled = true;
      expect(PhotoStore.instance.noPhotos, isFalse);
      PhotoStore.instance.photosEnabled = false;
      expect(PhotoStore.instance.noPhotos, isFalse);
      for (final blob in theirs(0x3c).blobs) {
        r.handleFrameForTest(_received(blob, 1));
      }
      await pumpEventQueue(times: 200);
      expect(
        (await r.loadChannelMessagesFor(trip)).single.text,
        '📷 Photo 3c',
      );
    });

    // Martin, 2026-11-27: "if ten people request missing packets, we will
    // flood the mesh. We need to group the requested resends." His pick: a
    // random wait of 5 to 30 s.
    test('a tap\'s ask waits its turn, and the line says so', () async {
      PhotoMesh.askWaitLeast = const Duration(milliseconds: 300);
      PhotoMesh.askWaitMost = const Duration(milliseconds: 300);
      final r = await lostTwo();
      final asked = PhotoMesh.of(r).askForRest(coming());
      await pumpEventQueue();
      var line = PhotoMesh.receiving.value.single;
      expect((line.canAsk, line.asking), (false, true));
      expect(requests(r), isEmpty);

      expect(await asked, isTrue);
      expect(readPhotoPacketsRequest(requests(r).single.body)!.missing, 0x06);
      line = PhotoMesh.receiving.value.single;
      expect((line.asking, line.othersAsked, line.asked), (false, false, 2));
    });

    test('someone else asked for the same packets: no ask goes, the line '
        'says so, and after the rest the button is back', () async {
      PhotoMesh.askRest = const Duration(milliseconds: 400);
      final r = await lostTwo();
      r.airtimeMs = 1;
      ask(r, 0x3a, 0x06, asker: 0xCAFE, asked: 0xBEEF);
      await pumpEventQueue();

      expect(await PhotoMesh.of(r).askForRest(coming()), isTrue);
      expect(requests(r), isEmpty);
      var line = PhotoMesh.receiving.value.single;
      expect((line.canAsk, line.othersAsked, line.asked), (false, true, 0));

      // Local repair: the rest lasts until the farthest phone that may
      // answer in the sender's place has, 120 airtimes and a gap for each
      // packet asked for (DtpRules.restAfterAsk): 1.2 s here.
      await Future<void>.delayed(const Duration(milliseconds: 1300));
      // Any packet that comes shows the photos again: another photo's.
      r.handleFrameForTest(_received(theirs(0x3b).blobs[0], 1));
      await pumpEventQueue();
      line = PhotoMesh.receiving.value.firstWhere((l) => l.key.imgId == 0x3a);
      expect((line.canAsk, line.othersAsked), (true, false));
      expect(await PhotoMesh.of(r).askForRest(line.key), isTrue);
      expect(readPhotoPacketsRequest(requests(r).single.body)!.missing, 0x06);
    });

    test('someone else asked for some of them: the ask is for the rest '
        'only', () async {
      final r = await lostTwo();
      ask(r, 0x3a, 0x02, asker: 0xCAFE, asked: 0xBEEF);
      await pumpEventQueue();
      expect(await PhotoMesh.of(r).askForRest(coming()), isTrue);
      expect(readPhotoPacketsRequest(requests(r).single.body)!.missing, 0x04);
      expect(PhotoMesh.receiving.value.single.asked, 1);
    });

    test('an ask heard during the wait counts too', () async {
      PhotoMesh.askWaitLeast = const Duration(milliseconds: 300);
      PhotoMesh.askWaitMost = const Duration(milliseconds: 300);
      final r = await lostTwo();
      final asked = PhotoMesh.of(r).askForRest(coming());
      await Future<void>.delayed(const Duration(milliseconds: 100));
      ask(r, 0x3a, 0x06, asker: 0xCAFE, asked: 0xBEEF);
      expect(await asked, isTrue);
      expect(requests(r), isEmpty);
      expect(PhotoMesh.receiving.value.single.othersAsked, isTrue);
    });

    test('asks for another photo, another sender\'s, another count of '
        'packets, or older than the rest don\'t count', () async {
      PhotoMesh.askRest = const Duration(milliseconds: 300);
      final r = await lostTwo();
      r.airtimeMs = 1;
      ask(r, 0x3a, 0x06, asker: 0xCAFE, asked: 0xBEEF);
      // The rest after an ask covers the farthest phone that may answer it
      // in the sender's place: 1.2 s here.
      await Future<void>.delayed(const Duration(milliseconds: 1300));
      ask(r, 0x3b, 0x06, asker: 0xCAFE, asked: 0xBEEF);
      ask(r, 0x3a, 0x06, asker: 0xCAFE, asked: 0x1234);
      ask(r, 0x3a, 0x06, total: 5, asker: 0xCAFE, asked: 0xBEEF);
      await pumpEventQueue();
      expect(await PhotoMesh.of(r).askForRest(coming()), isTrue);
      expect(readPhotoPacketsRequest(requests(r).single.body)!.missing, 0x06);
    });

    // REMOTE MAC's review of #417: each copy's retry byte must count up
    // below its ceiling, or copies would be alike on the air again. Local
    // repair (2026-12-15): the sender's own copies count 0 to 7, as 8 to 15
    // are answers' numbers. With no repeater heard and the highest Max
    // Channel Message Retries (3), a packet goes 8 times, every count of
    // its own. An answer goes with the number its ask named, or for an ask
    // from 1.15.0, 12 + ((request id + the asker's prefix bytes) & 3).
    test('each copy of a packet counts one more, up to the last count of '
        'its own; an answer goes with its ask\'s number', () async {
      PhotoMesh.askRest = Duration.zero;
      final r = await radio((n, index) => false, retries: 3);
      await send(r, bytes: 100);
      expect(_retries(photoPackets(r)), [for (var i = 0; i < 8; i++) i]);
      final imgId = photoPackets(r)[0][4];
      ask(r, imgId, 0x01, total: 1);
      await taken(r, 9);
      await settled(r);
      ask(r, imgId, 0x01, total: 1, requestId: 10, number: 10);
      await taken(r, 10);
      expect(_retries(photoPackets(r)).skip(8), [legacy(), 10]);
    });

    // Local repair (2026-12-15): the sender can't tell an answer lost from
    // one the repeaters dropped as one they had passed on already (another
    // phone's answer to the same ask), and an answer sent again with its
    // count bumped would be a second flood through the whole mesh. Up to
    // 1.15.0 an answer no repeater passed on went again (UMBUNTU 1's
    // simulator, 2026-12-03).
    test('an answer goes once, though no repeater passed it on', () async {
      final r = await radio((n, index) => n == 0);
      await send(r, bytes: 100);
      expect(photoPackets(r), hasLength(1));
      ask(r, photoPackets(r)[0][4], 0x01, total: 1);
      await taken(r, 2);
      await settled(r);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(_retries(photoPackets(r)), [0, legacy()]);
    });

    // Owner, 2026-12-05: a photo seen later could no longer be asked for.
    // Up to 1.13.0 a sender forgot its photo after 20 minutes.
    test('a photo of mine answers an ask hours later; a day on it answers '
        'none', () async {
      PhotoMesh.askRest = Duration.zero;
      final r = await radio((n, index) => true);
      await send(r, bytes: 100);
      final imgId = photoPackets(r)[0][4];
      PhotoMesh.of(r).ageSentPhotoForTest(imgId, const Duration(hours: 5));
      ask(r, imgId, 0x01, total: 1);
      await taken(r, 2);
      expect(_retries(photoPackets(r)), [0, legacy()]);
      await settled(r);

      // 25 hours in: past the day and 20 minutes its receivers keep it.
      PhotoMesh.of(r).ageSentPhotoForTest(imgId, const Duration(hours: 20));
      ask(r, imgId, 0x01, total: 1);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(photoPackets(r), hasLength(2));
    });

    test('a photo of mine still answers after the app was closed, by each '
        'ask\'s number; my next photo takes the next number', () async {
      final r = await radio((n, index) => true);
      await send(r, bytes: 590);
      final imgId = photoPackets(r)[0][4];
      ask(r, imgId, 0x02);
      await taken(r, 5);
      await settled(r);

      await PhotoMesh.restartForTest();
      await PhotoMesh.of(r).sweepForTest();
      ask(r, imgId, 0x02, requestId: 10);
      await taken(r, 6);
      final again = photoPackets(r).sublist(4);
      expect(_indexes(again), [1, 1]);
      expect(_retries(again), [legacy(), legacy(requestId: 10)]);
      await settled(r);

      await PhotoMesh.of(r).sendPhoto(
        Uint8List.fromList(List.generate(100, (i) => i * 5)),
        1,
        zeroHop: true,
        repairPacket: false,
      );
      await settled(r);
      expect(photoPackets(r).last[4], (imgId + 1) & 0xFF);
    });

    test('a photo the chat said is incomplete keeps what came: its line asks '
        'for the rest, and the photo takes the line\'s place', () async {
      PhotoMesh.receiveWindow = const Duration(milliseconds: 200);
      final r = await lostTwo();
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await PhotoMesh.of(r).sweepForTest();
      await pumpEventQueue(times: 200);
      final trip = r.channels.firstWhere((c) => c.index == 1);
      var rows = await r.loadChannelMessagesFor(trip);
      expect(rows.single.text, '📷 Photo 3a incomplete: 2 of 4 packets');
      expect(PhotoMesh.isIncompleteLine(rows.single), isTrue);
      final line = PhotoMesh.incompleteOf(
        rows.single,
        PhotoMesh.receiving.value,
      )!;
      expect((line.received, line.lost, line.canAsk), (2, 2, true));

      expect(await PhotoMesh.of(r).askForRest(line.key), isTrue);
      expect(
        readPhotoPacketsRequest(requests(r).single.body)?.missing,
        0x06,
      );

      final photo = theirs(0x3a);
      r.handleFrameForTest(_received(photo.blobs[1], 1));
      r.handleFrameForTest(_received(photo.blobs[2], 1));
      await pumpEventQueue(times: 200);
      rows = await r.loadChannelMessagesFor(trip);
      expect(rows.single.text, '📷 Photo 3a');
      expect(PhotoMesh.isPhotoMessage(rows.single), isTrue);
      expect(PhotoMesh.receiving.value, isEmpty);
    });

    test('what came of an incomplete photo is kept while the app is closed, '
        'and a packet sent again later is no new photo', () async {
      PhotoMesh.receiveWindow = const Duration(milliseconds: 200);
      final r = await lostTwo();
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await PhotoMesh.restartForTest();
      expect(PhotoMesh.receiving.value, isEmpty);

      await PhotoMesh.of(r).sweepForTest();
      final line = PhotoMesh.receiving.value.single;
      expect((line.received, line.lost, line.canAsk), (2, 2, true));
      expect(line.incompleteSince, isNotNull);

      final photo = theirs(0x3a);
      r.handleFrameForTest(_received(photo.blobs[1], 1));
      r.handleFrameForTest(_received(photo.blobs[2], 1));
      await pumpEventQueue(times: 200);
      final trip = r.channels.firstWhere((c) => c.index == 1);
      expect(
        (await r.loadChannelMessagesFor(trip)).single.text,
        '📷 Photo 3a',
      );

      // Closed again: the photo it has whole is remembered too, so a packet
      // of it that goes again for another receiver starts nothing.
      await PhotoMesh.restartForTest();
      await PhotoMesh.of(r).sweepForTest();
      r.handleFrameForTest(_received(photoPacketAgain(photo.blobs[1], 1), 1));
      await pumpEventQueue(times: 200);
      expect(PhotoMesh.receiving.value, isEmpty);
    });

    // Field, 2026-12-31: a photo came whole in the evening and the app was
    // closed overnight. Its answers to other phones' asks went meanwhile;
    // the radio kept three of them, and handed them over the moment the
    // app was connected again, before what the app kept was taken back.
    // They started the photo again, with Ask for the rest.
    test('a photo received whole before the app was closed is known when '
        'the radio hands over late copies of it at once', () async {
      final r = await radio((n, index) => true);
      PhotoMesh.of(r);
      final photo = buildImageChunks(
        payload: Uint8List.fromList(List.generate(700, (i) => i * 5)),
        metadata: const ImageStreamMetadata(rate: ImageCodecRatePoint.ft8),
        senderPrefix: 0xBEEF,
        imgId: 0x5c,
        parity: true,
      );
      expect(photo.blobs, hasLength(6), reason: '5 data packets and repair');
      for (final blob in photo.blobs) {
        r.handleFrameForTest(_received(blob, 1));
      }
      await pumpEventQueue(times: 200);
      await PhotoMesh.restartForTest();

      // The app starts again: photos listen before the radio is connected.
      final again = _Radio((n, index) => true)
        ..initialize(
          retryService: MessageRetryService(),
          appSettingsService: settings,
        );
      await PhotoMesh.of(again).sweepForTest();
      again.handleFrameForTest(_selfInfo());
      await pumpEventQueue(times: 200);
      again.handleFrameForTest(_channelInfo());
      await pumpEventQueue(times: 200);
      again.markChannelsVerifiedForTest();
      for (final i in [0, 2, 4]) {
        again.handleFrameForTest(
          _received(photoPacketAgain(photo.blobs[i], 9), 1),
        );
      }
      await pumpEventQueue(times: 200);
      expect(PhotoMesh.receiving.value, isEmpty);
      await PhotoMesh.of(again).sweepForTest();
      expect(PhotoMesh.receiving.value, isEmpty);
      final trip = again.channels.firstWhere((c) => c.index == 1);
      final rows = await again.loadChannelMessagesFor(trip);
      expect(rows.single.text, '📷 Photo 5c');
    });

    test('a photo kept for a channel no longer on the radio is forgotten at '
        'the end of its keeping', () async {
      final r = await radio((n, index) => true);
      final now = DateTime.now();
      Map<String, Object?> kept(int id, Duration ago) {
        final at = now.subtract(ago).millisecondsSinceEpoch;
        return {
          'p': 0xBEEF,
          'i': id,
          'c': 'another channel',
          'n': 1,
          'b': {'0': base64Encode(List.filled(40, id))},
          'f': at,
          'l': at,
          'x': 1,
          'd': at,
        };
      }

      final file = File('${tmp.path}/photo_packets.json')
        ..writeAsStringSync(
          jsonEncode({
            'radios': {
              r.selfPublicKeyHex: {
                'received': [
                  kept(1, photoKeepFor + const Duration(minutes: 1)),
                  kept(2, const Duration(hours: 1)),
                ],
                'sent': <Object?>[],
              },
            },
          }),
        );
      await PhotoMesh.of(r).sweepForTest();
      // Something to write.
      r.handleFrameForTest(_received(theirs(0x3a).blobs[0], 1));
      await PhotoMesh.of(r).sweepForTest();
      final radios = jsonDecode(file.readAsStringSync())['radios'] as Map;
      final received = radios[r.selfPublicKeyHex]['received'] as List;
      expect(received.map((t) => (t['c'], t['i'])), [
        ('another channel', 2),
        (r.channels.firstWhere((c) => c.index == 1).idKey, 0x3a),
      ]);
    });

    // 1.13.0 review: a deleted photo went on answering asks.
    test('a deleted photo answers no ask', () async {
      final r = await radio((n, index) => true);
      await send(r, bytes: 100);
      final imgId = photoPackets(r)[0][4];
      await r.deleteChannelMessage(await photoRow(r));
      ask(r, imgId, 0x01, total: 1);
      await Future<void>.delayed(const Duration(milliseconds: 800));
      expect(photoPackets(r), hasLength(1));
    });

    test('a packet whose copies used every count goes no more', () async {
      final r = await radio((n, index) => false);
      final channel = r.channels.firstWhere((c) => c.index == 1);
      final packet = theirs(0x3a).blobs.first;
      await r.sendChannelPackets(
        channel: channel,
        groupId: 'test',
        dataType: meshTraxDataType,
        packets: [packet],
        again: (blob, sendsBefore) => sendsBefore == 0 ? blob : null,
      );
      expect(r.blobs, hasLength(1));
    });

    test('a photo coming in shows how far it came; asking for the rest asks '
        'its sender for just the lost packets, with this build', () async {
      final r = await radio((n, index) => true);
      PhotoMesh.of(r);
      final photo = theirs(0x3a);
      r.handleFrameForTest(_received(photo.blobs[0], 1));
      await pumpEventQueue();
      var line = PhotoMesh.receiving.value.single;
      expect(line.senderName, 'Node beef');
      expect((line.received, line.total, line.lost, line.canAsk), (
        1,
        4,
        0,
        false,
      ));

      // Packet 4 came, so packets 2 and 3 were lost on the way.
      r.handleFrameForTest(_received(photo.blobs[3], 1));
      await pumpEventQueue();
      line = PhotoMesh.receiving.value.single;
      expect((line.received, line.lost, line.canAsk), (2, 2, true));

      expect(await PhotoMesh.of(r).askForRest(line.key), isTrue);
      final i = r.blobs.indexWhere(
        (b) => MeshTraxKind.of(b) == MeshTraxKind.request,
      );
      expect(r.paths[i], 0xFF);
      final request = ChannelRequest.decode(r.blobs[i])!;
      expect(request.kind, ChannelRequestKind.photoPackets);
      expect(request.build, 252);
      expect(request.asker, 0x7777);
      expect(request.asked, 0xBEEF);
      expect(readPhotoPacketsRequest(request.body), (
        imgId: 0x3a,
        total: 4,
        missing: 0x06,
      ));
      line = PhotoMesh.receiving.value.single;
      expect((line.canAsk, line.asked), (false, 2));
    });

    test('one packet missing is not lost while the repair packet may still '
        'rebuild it; after a silence it is', () async {
      PhotoMesh.askSilence = const Duration(milliseconds: 200);
      final r = await radio((n, index) => true);
      PhotoMesh.of(r);
      final photo = theirs(0x3a);
      r.handleFrameForTest(_received(photo.blobs[0], 1));
      r.handleFrameForTest(_received(photo.blobs[2], 1));
      await pumpEventQueue();
      expect(PhotoMesh.receiving.value.single.lost, 0);

      await Future<void>.delayed(const Duration(milliseconds: 300));
      // Any packet that comes shows the photos again: another photo's.
      r.handleFrameForTest(_received(theirs(0x3b).blobs[0], 1));
      await pumpEventQueue();
      final line = PhotoMesh.receiving.value.firstWhere(
        (l) => l.key.imgId == 0x3a,
      );
      expect((line.lost, line.canAsk), (2, true));
    });

    test('the sender sends just the packets asked for, each once, with the '
        'ask\'s number; asked again within the rest, not again', () async {
      final r = await radio((n, index) => true);
      await send(r, bytes: 590);
      final sent = photoPackets(r);
      expect(_indexes(sent), [0, 1, 2, 3]);
      final imgId = sent[0][4];

      ask(r, imgId, 0x06);
      await taken(r, 6);
      final again = photoPackets(r).sublist(4);
      expect(_indexes(again), [1, 2]);
      expect(_retries(again), [legacy(), legacy()]);
      expect(samePhotoPacket(again[0], sent[1]), isTrue);
      expect(r.paths.last, 0xFF);

      ask(r, imgId, 0x02);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(photoPackets(r), hasLength(6));
    });

    test('a photo stopped while it went sends none of its packets again, '
        'though asked', () async {
      final r = await radio((n, index) => true);
      r.onPacket = (n, _) {
        if (n == 0) {
          unawaited(
            PhotoMesh.of(r).stopSending(PhotoMesh.sending.value.keys.single),
          );
        }
      };
      await send(r, bytes: 590);
      expect(photoPackets(r), hasLength(1));
      ask(r, photoPackets(r)[0][4], 0x06);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(photoPackets(r), hasLength(1));
    });

    // Martin, 2026-11-27: packets already sent to one asker don't go again
    // for another, unless asked again after a reasonable wait (askRest).
    test(
      'two people asking for the same packets get one answer; a third '
      'asking for them within the rest gets none, and after it, again',
      () async {
        PhotoMesh.askRest = const Duration(seconds: 3);
        final r = await radio((n, index) => true);
        await send(r, bytes: 590);
        final imgId = photoPackets(r)[0][4];

      ask(r, imgId, 0x06, asker: 0xBEEF);
      ask(r, imgId, 0x06, asker: 0xCAFE);
      await taken(r, 6);
      expect(_indexes(photoPackets(r).sublist(4)), [1, 2]);

      ask(r, imgId, 0x02, asker: 0xD00D);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(photoPackets(r), hasLength(6), reason: 'just sent to the others');

      await Future<void>.delayed(const Duration(seconds: 3));
      // Asked again: a new request (the same one again is that ask).
      ask(r, imgId, 0x02, asker: 0xD00D, requestId: 10);
      await taken(r, 7);
      expect(_indexes(photoPackets(r).sublist(6)), [1]);
    });

    test('a photo goes again as asked at most 6 times, each with its ask\'s '
        'number', () async {
      PhotoMesh.askRest = Duration.zero;
      final r = await radio((n, index) => true);
      await send(r, bytes: 590);
      final imgId = photoPackets(r)[0][4];
      expect(PhotoMesh.askRounds, 6);
      for (var round = 1; round <= 6; round++) {
        ask(r, imgId, 0x02, requestId: 9 + round);
        await taken(r, 4 + round);
      }
      ask(r, imgId, 0x02, requestId: 16);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      final again = photoPackets(r).sublist(4);
      expect(_indexes(again), [1, 1, 1, 1, 1, 1]);
      expect(_retries(again), [
        for (var round = 1; round <= 6; round++) legacy(requestId: 9 + round),
      ]);
    });

    // Local repair (2026-12-15): another phone that holds the photo may
    // answer an ask for it in the sender's place, with the ask's number.
    test('a packet of mine heard in another phone\'s answer since the ask '
        'doesn\'t go again', () async {
      final r = await radio((n, index) => true);
      await send(r, bytes: 590);
      final sent = photoPackets(r);
      final imgId = sent[0][4];
      ask(r, imgId, 0x06, number: 11);
      r.handleFrameForTest(_repeated(photoPacketAgain(sent[2], 11)));
      await taken(r, 5);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final again = photoPackets(r).sublist(4);
      expect(_indexes(again), [1]);
      expect(_retries(again), [11]);
    });

    test('another phone\'s answer for a packet of mine is no repeat of mine: '
        'a packet no repeater passed on still goes again', () async {
      // The first copy isn't passed on; the second is.
      final r = await radio((n, index) => n == 1);
      r.onPacket = (n, _) {
        if (n != 0) return;
        final theirs = photoPacketAgain(r.blobs[0], 11);
        Timer(
          const Duration(milliseconds: 50),
          () => r.handleFrameForTest(_repeated(theirs)),
        );
      };
      await send(r, bytes: 100);
      expect(_retries(photoPackets(r)), [0, 1]);
    });

    test('a request the sender can\'t answer is left alone', () async {
      final r = await radio((n, index) => true);
      await send(r, bytes: 590);
      final imgId = photoPackets(r)[0][4];
      ask(r, imgId, 0x02, total: 5); // not this photo's count
      ask(r, (imgId + 1) & 0xFF, 0x02); // not a photo of mine
      ask(r, imgId, 0x02, asked: 0x1234); // asked of another node
      ask(r, imgId, 0x02, asker: 0x7777); // my own request heard back
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(photoPackets(r), hasLength(4));
    });
  });

  // Field, 2026-12-31: a photo whose rest was asked for again the next
  // morning came whole a second time, 12 hours after the first, and was
  // filed as a second message: a photo's row took copies by its text, and
  // only within five minutes.
  group('a photo that comes whole again', () {
    Uint8List payload(int seed) =>
        Uint8List.fromList(List.generate(590, (i) => i * seed));

    /// BEEF's photo 5c, of 4 data packets and the repair packet.
    List<Uint8List> blobs(int seed) => buildImageChunks(
      payload: payload(seed),
      metadata: const ImageStreamMetadata(rate: ImageCodecRatePoint.ft8),
      senderPrefix: 0xBEEF,
      imgId: 0x5c,
      parity: true,
    ).blobs;

    Future<void> hear(_Radio r, List<Uint8List> blobs) async {
      for (final blob in blobs) {
        r.handleFrameForTest(_received(blob, 1));
      }
      await pumpEventQueue(times: 200);
    }

    Future<List<ChannelMessage>> photoRows(_Radio r) async => [
      for (final m in await r.loadChannelMessagesFor(
        r.channels.firstWhere((c) => c.index == 1),
      ))
        if (PhotoMesh.isPhotoMessage(m)) m,
    ];

    /// The photos the photo store keeps.
    int kept() => Directory('${tmp.path}/photos').existsSync()
        ? Directory('${tmp.path}/photos')
              .listSync()
              .where((f) => f.path.endsWith('.aeic'))
              .length
        : 0;

    test('hours later, is a copy of its row, and nothing more of it is '
        'kept', () async {
      final r = await radio((n, index) => true);
      // Filed as the photo came whole 12 hours ago.
      final ms = DateTime.now()
          .subtract(const Duration(hours: 12))
          .millisecondsSinceEpoch;
      final hash = ReactionHelper.computePhotoHash(payload(3));
      final first = await r.ingestPhotoMessage(
        channelIndex: 1,
        senderName: 'Node beef',
        text: '📷 Photo 5c',
        isOutgoing: false,
        packetHash: 'photo:beef:${0x5c}:$ms:$hash',
        messageId: '${ms}_1_2',
      );
      final before = kept();

      PhotoMesh.of(r);
      await hear(r, blobs(3));
      final rows = await photoRows(r);
      expect(rows.single.messageId, first);
      expect(rows.single.repeatCount, 1);
      expect(kept(), before);
    });

    test('another photo under the same id is a row of its own, though its '
        'text is the same', () async {
      final r = await radio((n, index) => true);
      PhotoMesh.of(r);
      await hear(r, blobs(3));
      await hear(r, blobs(5));
      final rows = await photoRows(r);
      expect(rows.map((m) => m.text), ['📷 Photo 5c', '📷 Photo 5c']);
      expect(rows.map((m) => ReactionHelper.photoHashOf(m.packetHash)), [
        ReactionHelper.computePhotoHash(payload(3)),
        ReactionHelper.computePhotoHash(payload(5)),
      ]);
      for (final row in rows) {
        expect(PhotoStore.instance.recordFor(row.messageId), isNotNull);
      }
    });
  });

  // Field, 2026-12-04: a sender's advert came after their photo, and the
  // photo kept "Node xxxx".
  test("a photo filed before its sender was known takes the sender's name",
      () async {
    final r = await radio((_, _) => false);
    final id = await r.ingestPhotoMessage(
      channelIndex: 1,
      senderName: 'Node a1b2',
      text: '📷 Photo #3a',
      isOutgoing: false,
      packetHash: 'photo:a1b2:3a:1:x',
      notify: false,
    );
    var now = DateTime(2026, 12, 13, 9);
    final names = r.senderNames..clock = () => now;
    await names.renameUnknown();
    expect((await photoRow(r)).senderName, 'Node a1b2');

    r.handleFrameForTest(_contact('Offgrid', [0xa1, 0xb2]));
    await pumpEventQueue(times: 200);
    // Only the contacts changed: the rows are looked at within a minute.
    now = now.add(const Duration(minutes: 1));
    await names.renameUnknown();
    final row = await photoRow(r);
    expect(row.messageId, id);
    expect(row.senderName, 'Offgrid');
  });

  // A photo carries its sender's radio name where the picture leaves room
  // for it, so a receiver that never heard their advert names them.
  group("the sender's name", () {
    /// A photo of 2 packets from radio BEEF, carrying [name] if given.
    List<Uint8List> theirs(int imgId, {String? name}) {
      final extras = PhotoExtras(senderName: name);
      return buildImageChunks(
        payload: photoPayload(
          Uint8List.fromList(List.generate(200, (i) => i * 3)),
          extras,
        ),
        metadata: ImageStreamMetadata(
          rate: ImageCodecRatePoint.ft8,
          hasExtras: !extras.isEmpty,
        ),
        senderPrefix: 0xBEEF,
        imgId: imgId,
        parity: false,
      ).blobs;
    }

    Future<void> hear(_Radio r, List<Uint8List> blobs) async {
      for (final blob in blobs) {
        r.handleFrameForTest(_received(blob, 0x41));
      }
      await pumpEventQueue(times: 200);
    }

    Future<List<ChannelMessage>> rows(_Radio r) =>
        r.loadChannelMessagesFor(r.channels.firstWhere((c) => c.index == 1));

    /// Bob, a saved contact whose key starts as radio BEEF's.
    Future<void> saveBob(_Radio r) async {
      r.handleFrameForTest(_contact('Bob', [0xbe, 0xef]));
      await pumpEventQueue(times: 200);
    }

    /// A row of a Trex from radio BEEF, filed under [name].
    Future<void> trexRow(_Radio r, String name) => r.ingestPhotoMessage(
      channelIndex: 1,
      senderName: name,
      text: '🗺 TREX: Canyon loop 07',
      isOutgoing: false,
      packetHash: 'trex:${0xBEEF}:7:1',
      notify: false,
    );

    test('a photo is filed under the name it carried, before a saved '
        "contact's", () async {
      final r = await radio((n, index) => false);
      await saveBob(r);
      PhotoMesh.of(r);
      await hear(r, theirs(0x51, name: 'Ann'));
      expect((await photoRow(r)).senderName, 'Ann');
    });

    test('a photo whose name is blocked is not kept, though the saved '
        'contact of its key is not blocked', () async {
      final r = await radio((n, index) => false);
      await saveBob(r);
      await settings.blockSender('Ann');
      PhotoMesh.of(r);
      final learned = r.senderNames.revision;
      await hear(r, theirs(0x52, name: 'Ann'));
      expect(await rows(r), isEmpty);
      expect(
        r.senderNames.revision,
        learned + 1,
        reason: 'it came whole: the name it carried was learned',
      );
    });

    // A block made from their contact, or a text of theirs, holds whatever
    // name their photos carry.
    test('a photo whose saved contact is blocked is not kept, whatever name '
        'it carried', () async {
      final r = await radio((n, index) => false);
      await saveBob(r);
      await settings.blockSender('Bob');
      PhotoMesh.of(r);
      final learned = r.senderNames.revision;
      await hear(r, theirs(0x5a, name: 'Robert'));
      expect(await rows(r), isEmpty);
      expect(
        r.senderNames.revision,
        learned + 1,
        reason: 'it came whole: the name it carried was learned',
      );
    });

    test('a later photo that carried none takes the name an earlier one '
        'carried', () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      await hear(r, theirs(0x53, name: 'Ann'));
      final later = theirs(0x54);
      await hear(r, later.sublist(0, 1));
      expect(PhotoMesh.receiving.value.single.senderName, 'Ann');
      await hear(r, later.sublist(1));
      expect((await rows(r)).map((m) => m.senderName), ['Ann', 'Ann']);
    });

    test('a photo and a Trex filed under "Node beef" take the name a later '
        'photo carried', () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      await hear(r, theirs(0x55));
      await trexRow(r, 'Node beef');
      await r.senderNames.renameUnknown();
      expect((await rows(r)).map((m) => m.senderName), [
        'Node beef',
        'Node beef',
      ]);

      await hear(r, theirs(0x56, name: 'Ann'));
      await r.senderNames.renameUnknown();
      expect((await rows(r)).map((m) => m.senderName), ['Ann', 'Ann', 'Ann']);
    });

    // Filed while the app spoke German.
    test('a Trex filed under "Knoten beef" takes the name in English too',
        () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      await trexRow(r, 'Knoten beef');
      await hear(r, theirs(0x5b, name: 'Ann'));
      await r.senderNames.renameUnknown();
      expect((await rows(r)).map((m) => m.senderName), ['Ann', 'Ann']);
    });

    // 1.14 filed a Trex from a node it had no name for under its prefix.
    test('a Trex filed under "BEEF" by 1.14 takes the name too', () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      await trexRow(r, 'BEEF');
      await hear(r, theirs(0x57, name: 'Ann'));
      await r.senderNames.renameUnknown();
      expect((await rows(r)).map((m) => m.senderName), ['Ann', 'Ann']);
    });

    // Blocked before any name of theirs was known: as "Node beef", or as
    // 1.14 filed their Trex, "BEEF".
    for (final standIn in ['Node beef', 'BEEF']) {
      test('a sender blocked as "$standIn" stays blocked once their photos '
          'carry a name, and the rows it hides keep theirs', () async {
        PhotoMesh.receiveWindow = const Duration(milliseconds: 200);
        final r = await radio((n, index) => false);
        await settings.blockSender(standIn);
        PhotoMesh.of(r);
        await trexRow(r, standIn);
        await hear(r, theirs(0x58, name: 'Bob'));
        expect(r.senderNames.known(0xBEEF), 'Bob', reason: 'it came whole');
        await hear(r, theirs(0x59).sublist(0, 1));
        expect(PhotoMesh.receiving.value, isEmpty, reason: 'no strip as Bob');
        // Part of a photo, whose window runs out: no "Photo incomplete".
        await Future<void>.delayed(const Duration(milliseconds: 250));
        await PhotoMesh.of(r).sweepForTest();
        await pumpEventQueue(times: 200);
        await r.senderNames.renameUnknown();
        expect((await rows(r)).map((m) => m.senderName), [standIn]);
        await settings.unblockSender(standIn);
        await PhotoMesh.of(r).sweepForTest();
        expect(
          PhotoMesh.receiving.value.single.incompleteSince,
          isNotNull,
          reason: 'its window ran out',
        );
      });
    }

    test('mine carries the radio\'s name where the picture leaves room for '
        'it', () async {
      // One packet takes 149 bytes: the extras' length, the name (6) and
      // 142 of picture.
      final r = await radio((n, index) => true);
      await send(r, bytes: 142);
      final first = r.blobs.single;
      expect(first[6] & 0x80, isNot(0), reason: 'the photo byte has extras');
      expect(first.sublist(7, 14), [6, 0x22, 4, ...utf8.encode('Base')]);
    });

    // A channel text names its sender as the radio keeps its name, so a
    // block made from one, "Bob ", must catch their photos too.
    test('mine carries the radio\'s name with a trailing space, and a block '
        'on that name catches a photo carrying it', () async {
      final r = await radio((n, index) => true);
      await r.setNodeName('Bob ');
      await send(r, bytes: 100);
      expect(r.blobs.single.sublist(7, 14), [
        6,
        0x22,
        4,
        ...utf8.encode('Bob '),
      ]);

      await settings.blockSender('Bob ');
      await hear(r, theirs(0x5c, name: 'Bob '));
      expect((await rows(r)).map((m) => m.isOutgoing), [true]);
    });

    test('mine leaves the name out where it would take one packet '
        'more', () async {
      final r = await radio((n, index) => true);
      await send(r, bytes: 143);
      final first = r.blobs.single;
      expect(first[6] & 0x80, 0, reason: 'no extras');
      expect(first.length, DtpLayout.headerBytes + 1 + 143);
    });

    // The app holds the radio's name as it was typed until it reads the
    // radio's info again: 31 characters, of any length in bytes.
    test('mine carries a long radio name cut between characters to 31 '
        'bytes', () async {
      final r = await radio((n, index) => true);
      await r.setNodeName('é' * 31);
      await send(r, bytes: 100);
      final first = r.blobs.single;
      // The extras' length, then the name: 15 of its characters, 30 bytes.
      expect(first.sublist(7, 7 + 33), [
        32,
        0x22,
        30,
        ...utf8.encode('é' * 15),
      ]);
    });
  });

  // Owner, 2026-12-07: "We need to be able to receive/send photos and Trex
  // simultaneously." Another kind of transfer is a DtpMesh of its own kind
  // on the same radio: the two share the radio, and neither takes the
  // other's packets.
  group('a transfer of another kind beside a photo', () {
    const layout = DtpLayout(5);
    const rules = DtpRules(
      window: Duration(minutes: 20),
      askWithin: Duration(hours: 24),
      keepFor: Duration(hours: 24, minutes: 20),
      askSilence: Duration(minutes: 3),
      askRest: Duration(minutes: 2),
      askWaitLeast: Duration(seconds: 5),
      askWaitMost: Duration(seconds: 30),
      askGather: Duration(seconds: 10),
      askRounds: 6,
    );

    /// The other kind's side of [r], and the transfers it has whole.
    (DtpMesh, List<DtpReceived>) other(_Radio r) {
      final whole = <DtpReceived>[];
      final mesh = DtpMesh(
        r,
        layout: layout,
        requestKind: 2,
        name: 'other',
        rules: () => rules,
        newReassembler: (prefix) => DtpReassembler(
          layout: layout,
          selfPrefix: prefix,
          ttl: rules.window,
          keepFor: rules.keepFor,
          onDone: whole.add,
        ),
        onReceiving: () {},
        log: (_) {},
      );
      addTearDown(mesh.dispose);
      return (mesh, whole);
    }

    List<Uint8List> bodies() => [
      for (var n = 0; n < 3; n++)
        Uint8List.fromList(List.generate(100, (i) => i + n)),
    ];

    test('both come in at once, their packets mixed, from one sender under '
        'one id', () async {
      final r = await radio((n, index) => false);
      PhotoMesh.of(r);
      final (_, whole) = other(r);
      final photo = buildImageChunks(
        payload: Uint8List.fromList(List.generate(440, (i) => i * 3)),
        metadata: const ImageStreamMetadata(rate: ImageCodecRatePoint.ft8),
        senderPrefix: 0xBEEF,
        imgId: 0x21,
        parity: false,
      ).blobs;
      final others = layout.build(
        bodies: bodies(),
        senderPrefix: 0xBEEF,
        id: 0x21,
        parity: false,
      );
      // Heard in the radio's raw log, as a repeater passes each on.
      for (var i = 0; i < 3; i++) {
        r.handleFrameForTest(_repeated(photo[i]));
        r.handleFrameForTest(_repeated(others[i]));
      }
      await pumpEventQueue(times: 200);
      expect((await photoRow(r)).isOutgoing, isFalse);
      expect(PhotoMesh.receiving.value, isEmpty, reason: 'the photo is whole');
      expect(whole.single.rebuilt.bodies, bodies());
    });

    test('both are sent at once: each goes whole, in its turn, and hears its '
        'own copies', () async {
      final r = await radio((n, index) => true);
      final (mesh, _) = other(r);
      final copies = <int>{};
      final id = mesh.takeId();
      final photo = send(r);
      // The photo is going.
      for (var i = 0; i < 200 && r.blobs.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      final theirs = mesh.send(
        channel: r.channels.firstWhere((c) => c.index == 1),
        messageId: 'other-1',
        id: id,
        packets: layout.build(
          bodies: bodies(),
          senderPrefix: 0x7777,
          id: id,
          parity: false,
        ),
        hasRepair: false,
        gap: Duration.zero,
        zeroHop: false,
        onCopy: (index, path, width) => copies.add(index),
      );
      final (row, record) = await photo;
      await theirs;
      expect([for (final b in r.blobs) b[0] & 0x0F], [3, 3, 3, 5, 5, 5]);
      expect(row.status, ChannelMessageStatus.delivered);
      expect(record.packetsPassedOn, 3);
      expect(copies, {0, 1, 2});
    });

    test('one that failed goes again whole, every packet a new copy',
        () async {
      final r = await radio((n, index) => true)..refuseAt = 1;
      final (mesh, _) = other(r);
      final id = mesh.takeId();
      final channel = r.channels.firstWhere((c) => c.index == 1);
      expect(mesh.canSendAgain('other-1'), isFalse, reason: 'never sent');
      await expectLater(
        mesh.send(
          channel: channel,
          messageId: 'other-1',
          id: id,
          packets: layout.build(
            bodies: bodies(),
            senderPrefix: 0x7777,
            id: id,
            parity: false,
          ),
          hasRepair: false,
          gap: Duration.zero,
          zeroHop: false,
        ),
        throwsA(isA<ChannelPacketsFailed>()),
      );
      expect(_indexes(r.blobs), [0], reason: 'the radio refused packet 1');
      expect(mesh.canSendAgain('other-1'), isTrue);

      final steps = <int>[];
      final again = mesh.sendAgain(
        'other-1',
        onPacket: (index, step) => steps.add(index),
      );
      expect(mesh.canSendAgain('other-1'), isFalse, reason: 'it is going');
      await again;
      expect(_indexes(r.blobs), [0, 0, 1, 2]);
      expect(_retries(r.blobs)[1], greaterThan(0),
          reason: 'a new packet to every repeater');
      expect(layout.same(r.blobs[1], r.blobs[0]), isTrue);
      expect(steps.toSet(), {0, 1, 2});
      expect(mesh.canSendAgain('nothing-of-mine'), isFalse);
    });

    test('a version of its own: the other version of its kind is left '
        'alone', () async {
      final r = await radio((n, index) => false);
      final (_, whole) = other(r);
      const one = DtpLayout(5, version: 1);
      for (final packet in one.build(
        bodies: bodies(),
        senderPrefix: 0xBEEF,
        id: 0x21,
        parity: false,
      )) {
        r.handleFrameForTest(_repeated(packet));
      }
      await pumpEventQueue(times: 200);
      expect(whole, isEmpty);
      expect(layout.version, 0);
    });
  });
}
