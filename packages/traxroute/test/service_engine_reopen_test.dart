import 'dart:io';

import 'package:test/test.dart';
import 'package:traxroute/traxroute.dart';

/// A stand-in for valhalla_service: answers every GET on the port its
/// config names.
const _fakeService = r'''#!/usr/bin/env python3
import http.server, json, sys
config = json.load(open(sys.argv[1]))
port = int(config['httpd']['service']['listen'].rsplit(':', 1)[1])
class Status(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        import time
        time.sleep(30)
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b'{}')
    def log_message(self, *args):
        pass
http.server.ThreadingHTTPServer(('127.0.0.1', port), Status).serve_forever()
''';

void main() {
  late Directory tmp;
  late File service;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('traxroute-reopen');
    service = File('${tmp.path}/valhalla_service')
      ..writeAsStringSync(_fakeService);
    Process.runSync('chmod', ['+x', service.path]);
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  // Review, 2026-12-22: close() closed the engine's HTTP client for good, so
  // routing a region downloaded after it failed for the rest of the session.
  test('a closed engine opens again', () async {
    final engine = ValhallaServiceEngine(
      executable: service.path,
      workDir: Directory('${tmp.path}/engine'),
    );
    final tiles = File('${tmp.path}/tiles.tar')..writeAsStringSync('');
    await engine.open(tiles);
    await engine.close();
    await engine.open(tiles);
    await engine.close();
  }, skip: Platform.isLinux ? null : 'the Linux engine');

  // Review, 2026-12-22: a service that took the call and never answered
  // held routing up for good.
  test("a route the service doesn't answer ends with a route error", () async {
    final wait = ValhallaServiceEngine.routeWait;
    ValhallaServiceEngine.routeWait = const Duration(milliseconds: 500);
    addTearDown(() => ValhallaServiceEngine.routeWait = wait);
    final engine = ValhallaServiceEngine(
      executable: service.path,
      workDir: Directory('${tmp.path}/engine'),
    );
    addTearDown(engine.close);
    await engine.open(File('${tmp.path}/tiles.tar')..writeAsStringSync(''));
    await expectLater(
      engine.route(
        const RouteRequest([
          (lat: 38.02, lon: -107.67),
          (lat: 37.81, lon: -107.66),
        ], PathType.paved),
      ),
      throwsA(isA<RouteError>()),
    );
  }, skip: Platform.isLinux ? null : 'the Linux engine');
}
