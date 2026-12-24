import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/device_backup.dart';
import 'package:meshtrax/services/ble_debug_log_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The BLE debug log is always on, "Copy log" puts each entry's hexPreview
// on the clipboard and long-press copies the full payload, so the radio's
// private key (backup export, restore import) and channel secrets must
// never be stored in it.
final _key = Uint8List.fromList(List.generate(64, (i) => 0xA0 ^ i));

class _Connector extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    // Run the real sendFrame so its debug-log call happens; the transport
    // write afterwards has no link in a unit test and may throw.
    try {
      await super.sendFrame(data,
          channelSendQueueId: channelSendQueueId,
          expectsGenericAck: expectsGenericAck);
    } catch (_) {}
    final reply = data[0] == cmdExportPrivateKey
        ? Uint8List.fromList([respCodePrivateKey, ..._key])
        : Uint8List.fromList([respCodeOk]);
    scheduleMicrotask(() => handleFrameForTest(reply));
  }
}

String _hex(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join(' ');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('private key bytes never reach the BLE debug log', () async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();

    final log = BleDebugLogService();
    final c = _Connector();
    c.initialize(retryService: MessageRetryService(), bleDebugLogService: log);

    final exported = await c.exportPrivateKey();
    expect(exported, _key, reason: 'harness: export round-trip works');
    final imported = await c.importPrivateKey(_key);
    expect(imported, PrivateKeyImportResult.ok,
        reason: 'harness: import round-trip works');

    // What "Copy log" puts on the clipboard (ble_debug_log_screen.dart:46).
    final copyLog =
        log.entries.map((e) => '${e.description}\n${e.hexPreview}\n').join();
    // Any 8 consecutive key bytes is already a leak.
    final keyFragment = _hex(_key.sublist(0, 8));
    expect(copyLog.contains(keyFragment), isFalse,
        reason: '"Copy log" text contains private key bytes');

    // What long-press copies (ble_debug_log_screen.dart:123-125).
    final payloadHex = log.entries.map((e) => _hex(e.payload)).join('\n');
    expect(payloadHex.contains(keyFragment), isFalse,
        reason: 'a stored log payload holds private key bytes');

    // The entries are still there and say what happened.
    final described = log.entries.map((e) => e.description).toList();
    expect(described, contains('RX RESP_CODE_PRIVATE_KEY • secret redacted'));
    expect(described, contains('TX CMD_IMPORT_PRIVATE_KEY • secret redacted'));
  });

  test('channel secrets are cut from the log, the name is kept', () {
    final log = BleDebugLogService();
    final secret = Uint8List.fromList(List.generate(16, (i) => 0xC0 + i));
    final set = buildSetChannelFrame(3, 'Private', secret);
    // RESP_CODE_CHANNEL_INFO has the same layout as CMD_SET_CHANNEL.
    final info = Uint8List.fromList([respCodeChannelInfo, ...set.sublist(1)]);

    log.logFrame(set, outgoing: true);
    log.logFrame(info, outgoing: false);

    for (final e in log.entries) {
      expect(e.payload, hasLength(34), reason: 'code, index and name only');
      expect(_hex(e.payload).contains(_hex(secret.sublist(0, 8))), isFalse);
      expect(e.description, endsWith('secret redacted'));
    }
    expect(String.fromCharCodes(log.entries.first.payload.sublist(2, 9)),
        'Private');
  });

  test('frames without a secret are logged whole', () {
    final log = BleDebugLogService();
    final frame = buildGetChannelFrame(3);
    log.logFrame(frame, outgoing: true);
    expect(log.entries.single.payload, frame);
    expect(log.entries.single.description, 'TX CMD_GET_CHANNEL');
  });

  group('passwords and the PIN', () {
    final repeater = Uint8List.fromList(List.generate(32, (i) => 0x40 + i));
    late BleDebugLogService log;
    setUp(() => log = BleDebugLogService());

    String logged() => [
      for (final e in log.entries)
        utf8.decode(e.payload, allowMalformed: true),
    ].join('\n');

    test('a login keeps the key it goes to, not its password', () {
      log.logFrame(buildSendLoginFrame(repeater, 'hunter2'), outgoing: true);
      expect(log.entries.single.payload, [cmdSendLogin, ...repeater]);
    });

    test('a PIN set keeps only its command', () {
      log.logFrame(buildSetDevicePinFrame(123456), outgoing: true);
      expect(log.entries.single.payload, [cmdSetDevicePin]);
    });

    test("a repeater command that sets a password keeps its words, not the "
        "value; its reply keeps only its token", () {
      log.logFrame(
        buildSendCliCommandFrame(repeater, '3A|set guest.password hunter2'),
        outgoing: true,
      );
      log.logFrame(
        buildSendCliCommandFrame(repeater, '3B|password hunter3'),
        outgoing: true,
      );
      final reply = <int>[
        respCodeContactMsgRecvV3, 0, 0, 0, ...repeater.sublist(0, 6), 0,
        txtTypeCliData, 0, 0, 0, 0, ...utf8.encode('3B|password now: hunter3'),
      ];
      log.logFrame(Uint8List.fromList(reply), outgoing: false);

      expect(logged(), isNot(contains('hunter')));
      expect(logged(), contains('3A|set guest.password'));
      expect(logged(), contains('3B|password'));
    });

    test("the radio's device info keeps all but its PIN", () {
      final info = Uint8List.fromList([
        respCodeDeviceInfo, 9, 0, 0, 0x40, 0xE2, 0x01, 0, // PIN 123456
        ...utf8.encode('Ada'),
      ]);
      log.logFrame(info, outgoing: false);
      final kept = log.entries.single.payload;
      expect(kept.sublist(4, 8), [0, 0, 0, 0]);
      expect(kept.sublist(0, 4), info.sublist(0, 4));
      expect(kept.sublist(8), info.sublist(8));
    });

    test('a command to another companion is cut the same way, and so is its '
        'reply', () {
      log.logFrame(
        buildSendCliCommandFrame(
          repeater,
          '1A|set wifi.pwd hunter4',
          txtType: txtTypeCliCommand,
        ),
        outgoing: true,
      );
      log.logFrame(
        buildSendCliCommandFrame(
          repeater,
          '1B|get wifi.pwd',
          txtType: txtTypeCliCommand,
        ),
        outgoing: true,
      );
      log.logFrame(
        Uint8List.fromList([
          respCodeContactMsgRecvV3, 0, 0, 0, ...repeater.sublist(0, 6), 0,
          txtTypeCliData, 0, 0, 0, 0, ...utf8.encode('1B|> hunter4'),
        ]),
        outgoing: false,
      );
      expect(logged(), isNot(contains('hunter')));
      expect(logged(), contains('1A|set wifi.pwd'));
    });

    // Audit, 2026-12-23: bytes that aren't UTF-8 moved the cut past its
    // words: into the value, or past the frame's end, so the frame threw
    // before the app handled it.
    test('a command with bytes that are not UTF-8 is cut at its own words',
        () {
      for (final value in [' hunter5', ' x']) {
        final frame = Uint8List.fromList([
          respCodeContactMsgRecvV3, 0, 0, 0, ...repeater.sublist(0, 6), 0,
          txtTypeCliCommand, 0, 0, 0, 0,
          ...utf8.encode('set pass'), 0xFF, 0xFF, 0xFF, 0xFF,
          ...utf8.encode(value),
        ]);
        log.logFrame(frame, outgoing: false);
        expect(
          log.entries.last.payload,
          frame.sublist(0, frame.length - value.length),
          reason: value,
        );
      }
      expect(logged(), isNot(contains('hunter')));
    });

    test("a token's next reply after its own is kept whole", () {
      log.logFrame(buildRunCliCommandFrame('00|get wifi.pwd'), outgoing: true);
      for (final reply in ['00|> s3cret', '00|> Ridge']) {
        log.logFrame(
          Uint8List.fromList([respCodeCliReply, ...utf8.encode(reply)]),
          outgoing: false,
        );
      }
      expect(logged(), isNot(contains('s3cret')));
      expect(logged(), contains('00|> Ridge'));
    });

    test('the companion CLI: a read of a password keeps the command, its '
        'reply only its token; other commands are kept whole', () {
      log.logFrame(buildRunCliCommandFrame('0C|get wifi.pwd'), outgoing: true);
      log.logFrame(
        Uint8List.fromList([respCodeCliReply, ...utf8.encode('0C|> s3cret')]),
        outgoing: false,
      );
      log.logFrame(buildRunCliCommandFrame('0D|get name'), outgoing: true);
      log.logFrame(
        Uint8List.fromList([respCodeCliReply, ...utf8.encode('0D|> Ada')]),
        outgoing: false,
      );

      expect(logged(), isNot(contains('s3cret')));
      expect(logged(), contains('0C|get wifi.pwd'));
      expect(logged(), contains('0D|> Ada'));
    });
  });
}
