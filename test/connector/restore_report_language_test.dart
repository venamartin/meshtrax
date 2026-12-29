import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/device_backup.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    final answer = switch (data[0]) {
      cmdExportPrivateKey => [respCodeDisabled],
      cmdDeviceQuery => _deviceInfo(),
      cmdAppStart => _selfInfo(),
      cmdGetContacts => [respCodeEndOfContacts, 0, 0, 0, 0],
      // The radio refuses every channel write.
      cmdSetChannel => [respCodeErr, 0],
      _ => expectsGenericAck ? [respCodeOk] : null,
    };
    if (answer != null) {
      scheduleMicrotask(() => handleFrameForTest(Uint8List.fromList(answer)));
    }
  }
}

final _selfKey = Uint8List(32)..fillRange(0, 32, 0x11);

Uint8List _deviceInfo() {
  final frame = Uint8List(82);
  frame[0] = respCodeDeviceInfo;
  frame[1] = 14;
  const version = 'v1.18.0';
  frame.setRange(60, 60 + version.length, version.codeUnits);
  return frame;
}

Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(_selfKey);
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
  w.add(utf8.encode('Gus'));
  return w.toBytes();
}

Future<void> _settle() async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    NotificationService().setLocale(const Locale('de'));
    addTearDown(() => NotificationService().setLocale(const Locale('en')));
  });

  test('a restore lists its problems in the app language', () async {
    final radio = _Radio()..initialize(retryService: MessageRetryService());
    radio.handleFrameForTest(_deviceInfo());
    radio.handleFrameForTest(_selfInfo());
    await _settle();
    radio.markInitialSyncCompleteForTest();

    final report = await radio.restoreDeviceBackup(
      DeviceBackup(
        publicKeyHex: pubKeyToHex(_selfKey),
        name: 'Gus',
        channels: [
          BackupChannel(
            index: 1,
            name: 'Ops',
            pskHex: '00112233445566778899aabbccddeeff',
          ),
        ],
      ),
    );

    expect(report.failures, contains('Kanal „Ops“ wurde nicht angenommen'));
    expect(report.failures, contains('Kanalplatz 2 wurde nicht geleert'));
    expect(report.notes, contains('Pfad-Hash-Größe (nicht in der Sicherung)'));
  });

  test('a backup names what it could not save in the app language', () {
    final backup = DeviceBackup(
      publicKeyHex: pubKeyToHex(_selfKey),
      name: 'Gus',
    );

    expect(
      backup.notSaved,
      containsAll(['Telemetrie-Freigabe', 'Pfad-Hash-Größe']),
    );
  });

  test('an unnamed channel is named in the app language, Public as it is', () {
    final de = lookupAppLocalizations(const Locale('de'));
    final unnamed = Channel(
      index: 3,
      name: '',
      psk: Channel.parsePskHex('00112233445566778899aabbccddeeff'),
    );
    final named = Channel(
      index: 4,
      name: '#hike',
      psk: Channel.parsePskHex('ffeeddccbbaa99887766554433221100'),
    );
    final public = Channel(
      index: 0,
      name: 'Public',
      psk: Channel.parsePskHex(Channel.publicChannelPsk),
    );

    expect(unnamed.displayNameIn(de), 'Kanal 3');
    expect(named.displayNameIn(de), 'hike');
    expect(public.displayNameIn(de), 'Public');
    expect(unnamed.displayName, 'Channel 3');
  });
}
