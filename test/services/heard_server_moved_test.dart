import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/services/heard_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Northern California's observer server moved from corescope.stonekitty.net
// to cs.baymc.org (owner, 2026-12-12). A saved old address moves on the
// first start; only a user with checks on is told.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<HeardService> attach(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    final radio = MeshCoreConnector();
    addTearDown(radio.dispose);
    HeardService.resetForTesting();
    HeardService.instance.attach(radio);
    await pumpEventQueue();
    return HeardService.instance;
  }

  test('checks on with stonekitty: moved to cs.baymc.org and told once',
      () async {
    final ear = jsonEncode({'k@m910525_62500_7_5': 1797000000000});
    final heard = await attach({
      'heard_check_enabled': true,
      'heard_check_server': 'https://corescope.stonekitty.net',
      'heard_check_last_ear': ear,
    });
    expect(heard.server, 'https://cs.baymc.org');
    expect(heard.enabled, isTrue);
    final prefs = PrefsManager.instance;
    expect(prefs.getString('heard_check_server'), 'https://cs.baymc.org');
    expect(prefs.getString('heard_check_last_ear'), ear,
        reason: 'the same observers, so what they heard is kept');
    expect(heard.serverMoved, isTrue);

    await heard.serverMoveShown();
    expect(heard.serverMoved, isFalse);

    final again = await attach({
      'heard_check_enabled': true,
      'heard_check_server': 'https://cs.baymc.org',
    });
    expect(again.serverMoved, isFalse, reason: 'the next start says nothing');
  });

  test('checks off with stonekitty: moved quietly', () async {
    final heard = await attach({
      'heard_check_enabled': false,
      'heard_check_server': 'https://corescope.stonekitty.net',
    });
    expect(heard.server, 'https://cs.baymc.org');
    expect(heard.serverMoved, isFalse);
  });

  test('stonekitty typed by hand, with a slash or no https, moves too',
      () async {
    for (final typed in [
      'https://corescope.stonekitty.net/',
      'corescope.stonekitty.net',
      'HTTPS://CoreScope.StoneKitty.net',
    ]) {
      final heard = await attach({
        'heard_check_enabled': true,
        'heard_check_server': typed,
      });
      expect(heard.server, 'https://cs.baymc.org', reason: typed);
    }
  });

  test('another server, or none, is left alone', () async {
    for (final server in ['https://live.chattamesh.com', '']) {
      final heard = await attach({
        'heard_check_enabled': true,
        'heard_check_server': server,
      });
      expect(heard.server, server);
      expect(heard.serverMoved, isFalse);
    }
  });
}
