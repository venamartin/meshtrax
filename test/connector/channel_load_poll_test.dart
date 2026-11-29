import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _u32(List<int> values) {
  final d = ByteData(values.length * 4);
  for (var i = 0; i < values.length; i++) {
    d.setUint32(i * 4, values[i], Endian.little);
  }
  return d.buffer.asUint8List();
}

/// A radio that answers CMD_GET_STATS from its counters.
class _Connector extends MeshCoreConnector {
  int uptime = 1000, tx = 0, rx = 0, received = 0, errors = 0;
  bool answers = true;
  bool supported = true;
  final asked = <int>[];

  @override
  bool get isConnected => true;

  @override
  bool get supportsCompanionRadioStats => supported;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] != cmdGetStats) return;
    asked.add(data[1]);
    if (!answers) return;
    final body = switch (data[1]) {
      statsTypeCore => [0x10, 0x0E, ..._u32([uptime]), 0, 0, 0],
      statsTypeRadio => [0xA6, 0xFF, 0xBA, 0x08, ..._u32([tx, rx])],
      _ => _u32([received, 0, 0, 0, 0, 0, errors]),
    };
    handleFrameForTest([respCodeStats, data[1], ...body]);
  }
}

Uint8List _selfInfo(int keySeed) {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(List.generate(32, (i) => keySeed + i));
  w.add(Uint8List(8)); // lat, lon
  w.add([0, 0, 0, 1]);
  w.add(_u32([910525000, 62500]));
  w.add([7, 5]);
  w.add(utf8.encode('GWQ'));
  return w.toBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector();
  });

  tearDown(() => c.dispose());

  test('one read asks the radio for its three stats and keeps a reading; '
      'the second gives the first sample', () async {
    await c.readChannelLoadForTest();
    expect(c.asked, [statsTypeCore, statsTypeRadio, statsTypePackets]);
    expect(c.channelLoad.samples, isEmpty);

    c
      ..uptime += 1
      ..tx += 1
      ..rx += 1
      ..received += 4
      ..errors += 1;
    await c.readChannelLoadForTest();
    final s = c.channelLoad.samples.single;
    expect(s.seconds, 1);
    expect(s.txAirSecs, 1);
    expect(s.rxAirSecs, 1);
    expect(s.received, 4);
    expect(s.errors, 1);
  });

  test('a radio too old for the stats command is not asked', () async {
    c.supported = false;
    await c.readChannelLoadForTest();
    expect(c.asked, isEmpty);
  });

  test('a radio that does not answer leaves the load as it was', () async {
    await c.readChannelLoadForTest();
    c
      ..uptime += 1
      ..rx += 1;
    await c.readChannelLoadForTest();
    c.answers = false;
    await c.readChannelLoadForTest();
    expect(c.channelLoad.samples, hasLength(1));
  }, timeout: const Timeout(Duration(seconds: 20)));

  test('another radio starts with no load: it hears another place', () async {
    c.handleFrameForTest(_selfInfo(0x10));
    await c.readChannelLoadForTest();
    c
      ..uptime += 1
      ..rx += 1;
    await c.readChannelLoadForTest();
    expect(c.channelLoad.samples, hasLength(1));

    c.handleFrameForTest(_selfInfo(0x10));
    expect(c.channelLoad.samples, hasLength(1), reason: 'the same radio');

    c.handleFrameForTest(_selfInfo(0x60));
    expect(c.channelLoad.samples, isEmpty);
  });
}
