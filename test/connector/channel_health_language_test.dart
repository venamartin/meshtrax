import 'dart:async';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _ops = Uint8List.fromList(List.generate(16, (i) => 0x30 + i));
final _unnamed = Uint8List.fromList(List.generate(16, (i) => 0x50 + i));

/// Another key whose on-air hash (the first SHA-256 byte) is [other]'s.
Uint8List _sameHashAs(Uint8List other) {
  final hash = crypto.sha256.convert(other).bytes[0];
  for (var i = 0; ; i++) {
    final key = Uint8List(16)
      ..[0] = 0xc0
      ..[1] = i;
    if (crypto.sha256.convert(key).bytes[0] == hash) return key;
  }
}

/// Slots 1 and 2 hold one key, slot 3 has a key and no name, and slot 4's
/// key has slot 3's on-air hash.
class _Radio extends MeshCoreConnector {
  final _slots = {
    0: ('Public', Channel.parsePskHex(Channel.publicChannelPsk)),
    1: ('Ops', _ops),
    2: ('Ops', _ops),
    3: ('', _unnamed),
    4: ('Trail', _sameHashAs(_unnamed)),
  };

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] != cmdGetChannel) return;
    final (name, psk) = _slots[data[1]]!;
    final info = Uint8List(50)
      ..[0] = respCodeChannelInfo
      ..[1] = data[1]
      ..setRange(2, 2 + name.length, name.codeUnits)
      ..setRange(34, 50, psk);
    scheduleMicrotask(() => handleFrameForTest(info));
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

  test('the channel slot warnings are in the app language', () async {
    final radio = _Radio()..initialize(retryService: MessageRetryService());
    addTearDown(radio.dispose);

    await radio.getChannels(maxChannels: 5, force: true);
    await pumpEventQueue(times: 200);

    expect(radio.channelHealthWarnings, [
      'Platz 3 hat einen Schlüssel, aber keinen Namen.',
      'Doppelter Kanal: Die Plätze 1, 2 haben denselben Schlüssel (Ops). '
          'Löschen Sie den überzähligen Platz.',
      'Die Kanäle Kanal 3, Trail haben denselben Funk-Hash – die Zustellung '
          'funktioniert weiter, aber das Entschlüsseln dauert länger, und für '
          'Mithörende sieht der Verkehr gleich aus.',
    ]);
  });
}
