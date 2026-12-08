import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/services/companion_cli_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Firmware 1.18 CLI: [66][command] -> [29][reply]. A command shaped
// "XX|cmd" gets "XX|" echoed at the start of its reply.
class _Radio extends MeshCoreConnector {
  final commands = <String>[];
  // Reply per command (token stripped); null = stay silent.
  String? Function(String command) answer = (_) => null;
  // Replies to another app's commands, delivered before ours.
  final otherAppReplies = <String>[];
  // Firmware 1.19, with the `gps` commands.
  bool gpsCommands = false;

  @override
  bool get isConnected => true;

  @override
  bool get supportsGpsStatus => gpsCommands;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] != cmdRunCliCommand) return;
    final text = utf8.decode(data.sublist(1));
    commands.add(text);
    for (final r in otherAppReplies) {
      scheduleMicrotask(() => handleFrameForTest(_reply(r)));
    }
    final reply = answer(text.substring(3));
    if (reply == null) return;
    scheduleMicrotask(
        () => handleFrameForTest(_reply('${text.substring(0, 3)}$reply')));
  }

  static Uint8List _reply(String text) =>
      Uint8List.fromList([respCodeCliReply, ...utf8.encode(text)]);
}

Uint8List _deviceInfo(int verCode) => Uint8List(82)
  ..[0] = respCodeDeviceInfo
  ..[1] = verCode
  ..[2] = 50
  ..[3] = 8;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Radio radio;
  late CompanionCliService cli;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    radio = _Radio();
    cli = CompanionCliService(radio);
  });

  test('sends a tokened command and returns the reply without the token',
      () async {
    radio.answer = (c) => c == 'get name' ? '> Base' : null;

    expect(await cli.run('get name'), '> Base');
    expect(radio.commands.single, matches(RegExp(r'^[0-9A-F]{2}\|get name$')));
  });

  test("another app's replies are not taken for ours", () async {
    radio.otherAppReplies.addAll(['ZZ|> theirs', 'Unknown command']);
    radio.answer = (_) => '> ours';

    expect(await cli.run('get tx'), '> ours');
  });

  test('a get is asked twice before giving up', () {
    fakeAsync((async) {
      // Built inside the fake zone: its command queue starts from a
      // Future, and one made in setUp never resolves under fakeAsync.
      final cli = CompanionCliService(radio);
      var calls = 0;
      radio.answer = (_) => ++calls == 1 ? null : '> 1';
      String? result;
      cli.run('get wifi.enabled').then((r) => result = r);
      async.flushMicrotasks();

      async.elapse(CompanionCliService.attemptTimeout);
      async.flushMicrotasks();

      expect(radio.commands, hasLength(2));
      expect(result, '> 1');
    });
  });

  test('a set is asked once', () {
    fakeAsync((async) {
      final cli = CompanionCliService(radio);
      Object? error;
      cli.run('set wifi.enabled 1').catchError((Object e) {
        error = e;
        return '';
      });
      async.flushMicrotasks();

      async.elapse(CompanionCliService.attemptTimeout * 2);

      expect(radio.commands, hasLength(1));
      expect(error, isA<TimeoutException>());
    });
  });

  test('commands go out one at a time', () async {
    radio.answer = (c) => '> $c';

    final results = await Future.wait([cli.run('get a1'), cli.run('get b2')]);

    expect(results, ['> get a1', '> get b2']);
    expect(radio.commands.map((c) => c.substring(3)), ['get a1', 'get b2']);
  });

  test('a trailing space survives: it is how a value is set empty', () async {
    radio.answer = (_) => '> wifi.pwd updated (reboot to apply)';

    await cli.run('set wifi.pwd ');

    expect(radio.commands.single.substring(3), 'set wifi.pwd ');
  });

  test('a CLI reply is a known frame, not "Unknown frame code"', () async {
    final printed = <String>[];
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) printed.add(message);
    };
    addTearDown(() => debugPrint = original);
    radio.answer = (_) => '> 20';

    await cli.run('get tx');

    expect(printed.where((m) => m.startsWith('Unknown frame code')), isEmpty);
  });

  test('reboot, poweroff and shutdown go out without a token', () async {
    await cli.sendWithoutReply('reboot');

    expect(radio.commands.single, 'reboot');
  });

  group('CliReply', () {
    test('classifies the firmware wordings', () {
      expect(CliReply('> 920.0,250.0,11,5').kind, CliReplyKind.value);
      expect(CliReply('v1.18.0 (Build: 15 Oct 2026)').kind, CliReplyKind.value);
      expect(CliReply('OK - reboot to apply').kind, CliReplyKind.ok);
      expect(CliReply('Error, invalid radio params').kind, CliReplyKind.error);
      expect(CliReply('ERROR: af must be 0-9').kind, CliReplyKind.error);
      expect(CliReply('Error: unsupported').kind, CliReplyKind.error);
      expect(CliReply('Unknown command').kind, CliReplyKind.unknown);
    });

    test('strips the value marker', () {
      expect(CliReply('> 192.168.1.42').value, '192.168.1.42');
      expect(CliReply('> (not set)').value, '(not set)');
      expect(CliReply('Heltec V4').value, 'Heltec V4');
    });
  });

  group('WiFi probe', () {
    test('an older radio is never asked', () async {
      radio.handleFrameForTest(_deviceInfo(13));

      await radio.probeWifiForTest();

      expect(radio.supportsCompanionCli, isFalse);
      expect(radio.commands, isEmpty);
      expect(radio.hasWifi, isNull);
    });

    test('a WiFi build answers with a value, even when WiFi is off',
        () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (c) => c == 'get wifi.enabled' ? '> 0' : null;

      await radio.probeWifiForTest();

      expect(radio.hasWifi, isTrue);
    });

    test('a BLE-only build does not know the key', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (_) => 'Unknown command';

      await radio.probeWifiForTest();

      expect(radio.hasWifi, isFalse);
    });
  });

  // Firmware 1.19: `get ble.name`, `set ble.name`, and on a board with a
  // buzzer `get buzzer`, `set buzzer on|off`. A radio that does not know a
  // key answers "Unknown command", and its setting is not shown.
  group('the Bluetooth name and the buzzer', () {
    test('are read where the radio knows them', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (c) => switch (c) {
        'get ble.name' => '> Trail radio',
        'get buzzer' => '> off',
        _ => 'Unknown command',
      };

      await radio.probeCliSettingsForTest();

      expect(radio.bleName, 'Trail radio');
      expect(radio.buzzerOn, isFalse);
    });

    test('stay unknown on firmware that knows neither', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (_) => 'Unknown command';

      await radio.probeCliSettingsForTest();

      expect(radio.bleName, isNull);
      expect(radio.buzzerOn, isNull);
    });

    test('a radio with no buzzer still has its name', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (c) =>
          c == 'get ble.name' ? '> MeshCore-1A2B3C4D' : 'Unknown command';

      await radio.probeCliSettingsForTest();

      expect(radio.bleName, 'MeshCore-1A2B3C4D');
      expect(radio.buzzerOn, isNull);
    });

    test('a new name is set, then read back from the radio', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      var name = 'MeshCore-1A2B3C4D';
      radio.answer = (c) {
        if (c.startsWith('set ble.name ')) {
          name = c.substring(13);
          return '> BLE name is now $name (reboot to apply)';
        }
        return c == 'get ble.name' ? '> $name' : 'Unknown command';
      };

      expect(await radio.setBleName('Trail radio'), isTrue);
      expect(radio.bleName, 'Trail radio');
      expect(radio.commands.map((c) => c.substring(3)), [
        'set ble.name Trail radio',
        'get ble.name',
      ]);
    });

    test('an empty name goes back to the radio\'s own', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (c) => switch (c) {
        'set ble.name' =>
          '> BLE name reset to MeshCore-1A2B3C4D (reboot to apply)',
        'get ble.name' => '> MeshCore-1A2B3C4D',
        _ => 'Unknown command',
      };

      expect(await radio.setBleName(''), isTrue);
      expect(radio.bleName, 'MeshCore-1A2B3C4D');
    });

    test('a name the radio refuses is not taken', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (c) => switch (c) {
        'get ble.name' => '> MeshCore-1A2B3C4D',
        _ => 'Error, bad chars',
      };
      await radio.probeCliSettingsForTest();

      expect(await radio.setBleName('a:b'), isFalse);
      expect(radio.bleName, 'MeshCore-1A2B3C4D');
    });

    test('the buzzer turns only when the radio says OK', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (c) => switch (c) {
        'get ble.name' => '> MeshCore-1A2B3C4D',
        'get buzzer' => '> on',
        'set buzzer off' => 'OK',
        _ => 'Error: state must be on or off',
      };
      await radio.probeCliSettingsForTest();
      expect(radio.buzzerOn, isTrue);

      expect(await radio.setBuzzer(false), isTrue);
      expect(radio.buzzerOn, isFalse);

      radio.answer = (_) => 'Unknown command';
      expect(await radio.setBuzzer(true), isFalse);
      expect(radio.buzzerOn, isFalse);
    });
  });

  // Firmware 1.19: `gps period` answers "> 0 (continuous)" or the seconds;
  // `gps period <seconds>` answers OK, and turns the GPS on.
  group('the GPS sleep', () {
    test('is read on firmware 1.19', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.gpsCommands = true;
      var period = '> 600';
      radio.answer = (c) => switch (c) {
        'get ble.name' => '> MeshCore-1A2B3C4D',
        'gps period' => period,
        _ => 'Unknown command',
      };

      await radio.probeCliSettingsForTest();
      expect(radio.gpsPeriod, const Duration(minutes: 10));

      period = '> 0 (continuous)';
      await radio.probeCliSettingsForTest();
      expect(radio.gpsPeriod, Duration.zero);
    });

    test('older firmware is never asked', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.answer = (c) =>
          c == 'get ble.name' ? '> MeshCore-1A2B3C4D' : 'Unknown command';

      await radio.probeCliSettingsForTest();

      expect(radio.gpsPeriod, isNull);
      expect(
        radio.commands.map((c) => c.substring(3)),
        isNot(contains('gps period')),
      );
    });

    test('is set only when the radio says OK, and turns the GPS on', () async {
      radio.handleFrameForTest(_deviceInfo(14));
      radio.gpsCommands = true;
      radio.answer = (c) => switch (c) {
        'gps period 300' => 'OK',
        _ => 'Error, invalid gps period',
      };
      expect(radio.gpsOn, isFalse);

      expect(await radio.setGpsPeriod(const Duration(minutes: 5)), isTrue);
      expect(radio.gpsPeriod, const Duration(minutes: 5));
      expect(radio.gpsOn, isTrue);

      expect(await radio.setGpsPeriod(const Duration(minutes: 7)), isFalse);
      expect(radio.gpsPeriod, const Duration(minutes: 5));
    });
  });
}
