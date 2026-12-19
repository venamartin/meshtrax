import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:pinenacl/ed25519.dart';
import 'package:shared_preferences/shared_preferences.dart';

// DM rules, section 1, Heard: this radio hears a repeater when it hears that
// repeater send: the last repeater on a packet's path, or its own advert with
// no repeater between. An advert passed on by other repeaters says nothing of
// whether this radio hears the repeater that sent it (simulator audit,
// 2026-12-16: the app counted relayed adverts as heard).
//
// What is heard decides which pass-ons of mine are listened for: the
// connector hands the retry service that check as hearsPassOnBy, and these
// cases ask it. The repeaters and links are the owner's real mesh
// (Pathfinder's file of 2026-12-02): A277→AD77, AD77→BEEF and AD77→A277
// carry. B's keys are the firmware's own, as in second_ack_test.
Uint8List _hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

final bPub = _hex(
  'E7A1BD85D5BBFAED3993642E929D8147370FA489F3D7E6DFB3A482332E01ACE3',
);
final bPrivateExport = _hex(
  'B858735F5199592E891F93AF8A0BF28D09863C220B4A5D49F38A84D7D776576B'
  '9DC78FB0C1780A36F11825D1D1D4459BFAE1C107EA24B10C997317C716C7A8F5',
);

/// Keeps the callbacks the connector hands the retry service.
class _Retry extends MessageRetryService {
  RetryServiceConfig? config;

  @override
  void initialize(RetryServiceConfig config) {
    this.config = config;
    super.initialize(config);
  }
}

class _Connector extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {}

  @override
  Future<Uint8List?> exportPrivateKey() async => bPrivateExport;

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async => null;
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

/// A real Ed25519 key whose public key starts A277, so its adverts carry
/// valid signatures.
final _a277 = SigningKey(
  seed: Uint8List.fromList([
    0xA2,
    0x77,
    for (var i = 0; i < 26; i++) 0x20 + i,
    0x00,
    0x01,
    0x85,
    0xC1,
  ]),
);

/// The radio's log line of A277's own advert, a flood that the repeaters
/// [via] passed on, in turn (none: heard straight from it).
Uint8List _a277Advert({List<String> via = const []}) {
  final key = _a277.verifyKey.asTypedList;
  final time = (ByteData(
    4,
  )..setUint32(0, 1765875600, Endian.little)).buffer.asUint8List();
  final app = Uint8List.fromList([
    advTypeRepeater | 0x80,
    ...utf8.encode('Hill'),
  ]);
  final signed = _a277.sign(Uint8List.fromList([...key, ...time, ...app]));
  final w = BytesBuilder();
  w.add([pushCodeLogRxData, 0x30, 0xEC]);
  w.add([(payloadTypeADVERT << 2) | 0x01, 0x40 | via.length]);
  for (final r in via) {
    w.add(_hex(r));
  }
  w.add(key);
  w.add(time);
  w.add(signed.signature.asTypedList);
  w.add(app);
  return w.toBytes();
}

/// The radio's log line of someone else's flood that came the way [path]:
/// the last repeater on it is the one this radio heard.
Uint8List _floodCame(List<String> path) => Uint8List.fromList([
  pushCodeLogRxData,
  0x30,
  0xEC,
  (payloadTypeGRPDATA << 2) | 0x01,
  0x40 | path.length,
  for (final r in path) ..._hex(r),
  ...List.filled(24, 0x07),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Retry retry;
  late _Connector c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    retry = _Retry();
    c = _Connector()..initialize(retryService: retry);
    c.handleFrameForTest(_deviceInfo());
    c.handleFrameForTest(_selfInfo());
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.preparePassingCopiesForTest();
  });

  tearDown(() => c.dispose());

  /// Whether a pass-on by the repeater [code] would be listened for.
  bool hears(String code) => retry.config!.hearsPassOnBy!(_hex(code), 2);

  test('HD-1: A277\'s advert passed on by AD77 does not make A277 heard; '
      'AD77, the last repeater on its path, is heard', () {
    expect(pubKeyToHex(_a277.verifyKey.asTypedList), startsWith('a277'));
    expect(hears('A277'), isFalse, reason: 'nothing heard yet');
    c.handleFrameForTest(_a277Advert(via: ['AD77']));

    expect(hears('AD77'), isTrue, reason: 'the last repeater on its path');
    expect(
      hears('A277'),
      isFalse,
      reason: 'passed on: it says nothing of whether this radio hears A277',
    );
  });

  test('HD-2: A277\'s advert passed on by AD77, then BEEF: only BEEF is '
      'heard', () {
    c.handleFrameForTest(_a277Advert(via: ['AD77', 'BEEF']));

    expect(hears('BEEF'), isTrue);
    expect(hears('AD77'), isFalse);
    expect(hears('A277'), isFalse);
  });

  test('HD-3: A277\'s own advert with no repeater between makes it heard', () {
    c.handleFrameForTest(_a277Advert());

    expect(hears('A277'), isTrue);
  });

  test('HD-4: a flood that came AD77, A277: A277, the last repeater on its '
      'path, is heard; AD77 is not', () {
    c.handleFrameForTest(_floodCame(['AD77', 'A277']));

    expect(hears('A277'), isTrue);
    expect(hears('AD77'), isFalse);
  });
}
