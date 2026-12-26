import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The first socket opens [delay] late, then fails or opens as [fails] says.
final class _FirstOpensLate extends IOOverrides {
  _FirstOpensLate(this.delay, {required this.fails});

  final Duration delay;
  final bool fails;
  var _calls = 0;

  @override
  Future<Socket> socketConnect(
    host,
    int port, {
    sourceAddress,
    int sourcePort = 0,
    Duration? timeout,
  }) async {
    if (_calls++ == 0) {
      await Future<void>.delayed(delay);
      if (fails) throw const SocketException('timed out');
    }
    return super.socketConnect(
      host,
      port,
      sourceAddress: sourceAddress,
      sourcePort: sourcePort,
      timeout: timeout,
    );
  }
}

// Review, 2026-12-22: a TCP connect cancelled while its socket was still
// opening finished late, after the next connect was up, and broke it: a
// late failure tore it down, a late success left it with no socket.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  for (final fails in [true, false]) {
    test('a cancelled connect that ${fails ? 'fails' : 'opens'} late leaves '
        'the next one up', () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      // Held: a Socket nothing keeps is closed when it is garbage collected,
      // and the link under test then ends with "Connection reset by peer".
      final accepted = <Socket>[];
      server.listen(accepted.add);
      final c = MeshCoreConnector()
        ..initialize(retryService: MessageRetryService());
      const host = '127.0.0.1';
      try {
        await IOOverrides.runWithIOOverrides(() async {
          unawaited(
            c.connectTcp(host: host, port: server.port).catchError((_) {}),
          );
          await Future<void>.delayed(const Duration(milliseconds: 100));
          await c.cancelAutoConnect();
          expect(c.state, MeshCoreConnectionState.disconnected);

          unawaited(
            c.connectTcp(host: host, port: server.port).catchError((_) {}),
          );
          // Up before the first one ends, 800 ms after it began.
          for (var i = 0; i < 30 && !c.isTcpTransportConnected; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
          expect(c.isTcpTransportConnected, isTrue);

          // The first one ends now.
          await Future<void>.delayed(const Duration(milliseconds: 700));
          expect(c.isTcpTransportConnected, isTrue);
          expect(c.activeTcpEndpoint, '$host:${server.port}');
        }, _FirstOpensLate(const Duration(milliseconds: 800), fails: fails));
      } finally {
        await c.disconnect();
        for (final socket in accepted) {
          socket.destroy();
        }
        await server.close();
        c.dispose();
      }
    });
  }
}
