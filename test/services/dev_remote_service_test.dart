import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/dev_remote_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The remote bench: a developer's port that tells what the radio and the
// app say and takes a few commands. Only with a key, only to who says it.
class _Connector extends MeshCoreConnector {
  final sent = <Uint8List>[];

  @override
  bool get isConnected => true;
  @override
  String get selfPublicKeyHex => 'ab' * 32;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data);
  }
}

class _Desk {
  _Desk(this.socket) {
    socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((l) => lines.add(jsonDecode(l) as Map<String, dynamic>),
            onDone: () => closed = true, onError: (_) => closed = true);
  }

  final Socket socket;
  final lines = <Map<String, dynamic>>[];
  bool closed = false;

  void say(Map<String, Object?> what) => socket.writeln(jsonEncode(what));

  Future<Map<String, dynamic>?> next(bool Function(Map<String, dynamic>) want) async {
    for (var i = 0; i < 200; i++) {
      final hit = lines.where(want).firstOrNull;
      if (hit != null) return hit;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Connector c;
  late DevRemoteService bench;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = _Connector();
  });

  tearDown(() async {
    await bench.stop();
    c.dispose();
  });

  Future<_Desk> desk() async {
    final at = bench.listeningOn!.split(':');
    return _Desk(await Socket.connect(at[0], int.parse(at[1])));
  }

  DevRemoteService start({String key = 'k3y'}) => bench = DevRemoteService(
        c,
        key: key,
        port: 0,
        bindAddress: InternetAddress.loopbackIPv4,
        keepFile: false,
      );

  test('a build without a key opens no port and listens to nothing',
      () async {
    await start(key: '').start();
    expect(bench.listeningOn, isNull);
    expect(AppLogger.tap, isNull);
    expect(c.devFrameTap, isNull);
  });

  test('the wrong key: the line is closed and nothing is told', () async {
    await runAsync(() async {
      await start().start();
      final d = await desk();
      d.say({'key': 'guess'});
      appLogger.info('a line of the log', tag: 'Test');
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(d.closed, isTrue);
      expect(d.lines, isEmpty);
    });
  });

  test('the key: hello, then the log lines and a raw frame to the radio',
      () async {
    await runAsync(() async {
      await start().start();
      final d = await desk();
      d.say({'key': 'k3y'});
      final hello = await d.next((l) => l['k'] == 'hello');
      expect(hello!['connected'], isTrue);
      expect(hello['key'], 'ab' * 32);

      appLogger.info('way to A: direct', tag: 'PathGraph');
      final log = await d.next((l) => l['k'] == 'log');
      expect(log!['tag'], 'PathGraph');
      expect(log['m'], 'way to A: direct');
      expect(log['l'], 'info');

      // The app's debug log too, on or off: the DM tries live there.
      AppDebugLogService().info('Try 1 of 4 to A: A277', tag: 'AckHash');
      final dbg = await d.next((l) => l['k'] == 'dbg');
      expect(dbg!['tag'], 'AckHash');
      expect(dbg['m'], 'Try 1 of 4 to A: A277');

      c.devMessageTap!({'channel': 2, 'from': 'B', 'out': false, 'text': 'hi'});
      final msg = await d.next((l) => l['k'] == 'msg');
      expect(msg!['channel'], 2);
      expect(msg['text'], 'hi');

      d.say({'cmd': 'raw', 'id': 7, 'f': '0700'});
      final reply = await d.next((l) => l['k'] == 'reply');
      expect(reply!['id'], 7);
      expect(reply['ok'], isTrue);
      expect(c.sent.single, [7, 0]);

      d.say({'cmd': 'dm', 'id': 8, 'to': 'nobody', 'text': 'hi'});
      final no = await d.next((l) => l['id'] == 8);
      expect(no!['ok'], isFalse);
    });
  });

  test('a listener that was away asks for what it missed', () async {
    await runAsync(() async {
      await start().start();
      final before = DateTime.now().millisecondsSinceEpoch;
      appLogger.info('said while nobody listened', tag: 'Test');
      final d = await desk();
      d.say({'key': 'k3y', 'since': before});
      final missed = await d.next((l) => l['k'] == 'log');
      expect(missed!['m'], 'said while nobody listened');
    });
  });
}

Future<void> runAsync(Future<void> Function() body) async {
  await TestWidgetsFlutterBinding.instance.runAsync(body);
}
