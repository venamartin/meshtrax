import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Simulator, 2026-12-17 (QUICKFIX): two phones held for quiet air by the
// same packet went 18 ms apart, and the repeater between them heard
// neither. A send that was held then waits a fresh random spread of none to
// one airtime of its packet; one that never waited goes at once.

/// Hands out [picks] in turn, and keeps the bound each was asked under.
class _Picks implements math.Random {
  _Picks(this.picks);

  final List<int> picks;
  final bounds = <int>[];

  @override
  int nextInt(int max) {
    bounds.add(max);
    return picks.removeAt(0) % max;
  }

  @override
  double nextDouble() => throw UnimplementedError();

  @override
  bool nextBool() => throw UnimplementedError();
}

class _Connector extends MeshCoreConnector {
  /// When each standard DM was handed to the radio, by its first text byte.
  final handed = <String, DateTime>{};

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] == cmdSendTxtMsg) {
      handed[String.fromCharCode(data[13])] = DateTime.now();
    }
  }
}

Uint8List _contactFrame(int seed, String name) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(List.generate(32, (i) => seed + i));
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0xFF);
  w.add(Uint8List(maxPathSize));
  w.add(Uint8List(maxNameSize)..setRange(0, name.length, name.codeUnits));
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(List.generate(32, (i) => 0x77 + i));
  w.add(Uint8List(8));
  w.add([0, 0, 0, 1]);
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final quietMs = MeshCoreConnector.radioQuietMs;
  final phones = <({_Connector c, MessageRetryService retry})>[];

  setUp(() async {
    MeshCoreConnector.radioQuietMs = 300;
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  tearDown(() {
    MeshCoreConnector.radioQuietMs = quietMs;
    for (final p in phones) {
      p.retry.dispose();
      p.c.dispose();
    }
    phones.clear();
  });

  /// A phone with contact A, its spread picked by [picks].
  Future<({_Connector c, AppDebugLogService log})> phone(_Picks picks) async {
    final retry = MessageRetryService();
    final log = AppDebugLogService()..setEnabled(true);
    final c = _Connector()
      ..initialize(retryService: retry, appDebugLogService: log)
      ..quietSpread = picks;
    phones.add((c: c, retry: retry));
    c.handleFrameForTest(_selfInfo());
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await c.getContacts();
    c.handleFrameForTest(
      Uint8List.fromList([respCodeContactsStart, 1, 0, 0, 0]),
    );
    c.handleFrameForTest(_contactFrame(0xC3, 'A'));
    c.handleFrameForTest(
      Uint8List.fromList([respCodeEndOfContacts, 0, 0, 0, 0]),
    );
    return (c: c, log: log);
  }

  /// A packet heard: the air is busy.
  final heard = Uint8List.fromList([
    pushCodeLogRxData, 0x30, 0xEC, (payloadTypeGRPDATA << 2) | 0x01, //
    0x41, 0xBE, 0xEF, ...List.filled(24, 0x07),
  ]);

  Iterable<String> spreads(AppDebugLogService log) => log.entries
      .map((e) => e.message)
      .where((m) => m.contains('a random spread'));

  Future<void> handed(_Connector c) async {
    for (var i = 0; i < 100 && c.handed.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  test('two phones held by one packet, their holds ending together, go a '
      'spread apart: each its own pick, up to one airtime', () async {
    final one = _Picks([5]);
    final two = _Picks([90]);
    final p1 = await phone(one);
    final p2 = await phone(two);
    p1.c.handleFrameForTest(heard);
    p2.c.handleFrameForTest(heard);
    await Future.wait([
      p1.c.sendMessage(p1.c.contacts.single, 'a'),
      p2.c.sendMessage(p2.c.contacts.single, 'a'),
    ]);
    await handed(p1.c);
    await handed(p2.c);

    expect(one.bounds, hasLength(1), reason: 'a fresh pick, its own');
    expect(two.bounds, hasLength(1));
    expect(
      one.bounds.single,
      greaterThan(90),
      reason: 'up to one airtime of the packet',
    );
    expect(spreads(p1.log).single, contains('then 5 ms more'));
    expect(spreads(p2.log).single, contains('then 90 ms more'));
    final apart = p2.c.handed['a']!
        .difference(p1.c.handed['a']!)
        .inMilliseconds;
    expect(apart, greaterThanOrEqualTo(60));
  });

  test('a send that was not held goes at once, with no spread', () async {
    final picks = _Picks([400]);
    final p = await phone(picks);
    await p.c.sendMessage(p.c.contacts.single, 'a');
    await handed(p.c);

    expect(p.c.handed, contains('a'));
    expect(picks.bounds, isEmpty);
    expect(spreads(p.log), isEmpty);
  });
}
