import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A waiting message (no repeater passed its packet on) is told of every
// repeater heard: a relayed packet, a Discover answer, or a repeater's own
// zero-hop advert. It wakes only on a repeater that hears this radio: its
// answer to this radio's own Discover (owner, 2026-11-30).
class _Retry extends MessageRetryService {
  int heard = 0;
  int heardBy = 0;
  @override
  void noteRepeaterHeard() => heard++;
  @override
  void noteHeardByRepeater() => heardBy++;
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
}

/// A repeater's answer to the Discover tagged [tag].
Uint8List _answer(int tag) {
  final w = BytesBuilder();
  w.add([pushCodeControlData, 35, 0xA0, 0]);
  w.add([ctlTypeNodeDiscoverResp | advTypeRepeater, 26]);
  w.add((ByteData(4)..setUint32(0, tag, Endian.little)).buffer.asUint8List());
  w.add(_key(0x20));
  return w.toBytes();
}

Uint8List _key(int seed) =>
    Uint8List.fromList(List.generate(32, (i) => seed + i));

Uint8List _advert(int type, {List<int> path = const [], bool shared = false}) {
  final w = BytesBuilder();
  w.add([pushCodeLogRxData, 40, 0xA0]);
  if (shared) {
    w.add([(payloadTypeADVERT << 2) | 0x03, 0, 0, 0, 0, 0]);
  } else {
    w.add([
      (payloadTypeADVERT << 2) | (path.isEmpty ? 0x01 : 0x00),
      path.length,
    ]);
    w.add(path);
  }
  w.add(_key(0x20));
  w.add((ByteData(4)..setUint32(0, 1752854400, Endian.little)).buffer.asUint8List());
  w.add(Uint8List(64));
  w.addByte(type | 0x80);
  w.add(utf8.encode('Hill'));
  return w.toBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  // Second review, 2026-12-12: a flood's echo woke waiting messages before
  // Pathfinder had filed it, as a Discover answer had.
  test('a flood echo wakes waiting messages only once Pathfinder has read '
      'the frame', () async {
    final r = _Retry();
    r.noteOwnFloodEcho(0x42);
    expect(r.heardBy, 0, reason: 'not in the same turn');
    await Future<void>.delayed(Duration.zero);
    expect(r.heardBy, 1);
  });

  test("a repeater's zero-hop advert counts as a repeater heard", () {
    final retry = _Retry();
    final c = _Connector()..initialize(retryService: retry);
    c.handleFrameForTest(_advert(advTypeRepeater));
    expect(retry.heard, 1);
    c.handleFrameForTest(_advert(advTypeChat));
    expect(retry.heard, 1, reason: "a companion's advert is no repeater");
    c.handleFrameForTest(_advert(advTypeChat, path: [0xA2]));
    expect(retry.heard, 2, reason: 'relayed: a repeater carried it');
  });

  test("a neighbour's shared copy of a repeater's advert does not count", () {
    final retry = _Retry();
    final c = _Connector()..initialize(retryService: retry);
    c.handleFrameForTest(_advert(advTypeRepeater, shared: true));
    expect(retry.heard, 0);
  });

  test('a repeater answering my Discover hears this radio; one answering '
      "somebody else's is only heard", () async {
    final retry = _Retry();
    final c = _Connector()..initialize(retryService: retry);
    await c.sendRepeaterDiscovery(automatic: true);
    c.handleFrameForTest(_answer(c.pendingDiscoverTag! ^ 1));
    expect(retry.heard, 1);
    expect(retry.heardBy, 0, reason: 'it answered another radio');
    c.handleFrameForTest(_answer(c.pendingDiscoverTag!));
    expect(retry.heard, 2);
    expect(retry.heardBy, 0,
        reason: 'the wake waits until Pathfinder has read the answer');
    await Future<void>.delayed(Duration.zero);
    expect(retry.heardBy, 1);
  });

  test("a repeater's advert, however well heard, says nothing of who hears "
      'this radio', () {
    final retry = _Retry();
    final c = _Connector()..initialize(retryService: retry);
    c.handleFrameForTest(_advert(advTypeRepeater));
    expect(retry.heard, 1);
    expect(retry.heardBy, 0);
  });
}
