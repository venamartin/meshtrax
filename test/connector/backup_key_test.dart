import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/device_backup.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A backup reads the radio's identity key over Bluetooth and USB only.
class _Connector extends MeshCoreConnector {
  _Connector(this.transport);

  final MeshCoreTransportType transport;
  var keyAsked = 0;

  @override
  bool get isConnected => true;

  @override
  MeshCoreTransportType get activeTransport => transport;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    if (data[0] == cmdGetContacts) {
      scheduleMicrotask(() {
        handleFrameForTest([respCodeContactsStart, 0, 0, 0, 0]);
        handleFrameForTest([respCodeEndOfContacts, 0, 0, 0, 0]);
      });
    }
  }

  @override
  Future<Uint8List?> exportPrivateKey() async {
    keyAsked++;
    return Uint8List.fromList(List.filled(64, 0x42));
  }

  @override
  Future<BackupTuning?> getTuningParams() async => null;

  @override
  Future<({String name, Uint8List key})?> getDefaultFloodScope() async => null;
}

Uint8List _selfInfo() {
  final w = BytesBuilder();
  w.add([respCodeSelfInfo, advTypeChat, 20, 22]);
  w.add(Uint8List.fromList(List.filled(32, 0x77)));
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
  w.add(utf8.encode('GWQ'));
  return w.toBytes();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  Future<(_Connector, DeviceBackup)> backUp(
    MeshCoreTransportType transport,
  ) async {
    final c = _Connector(transport);
    addTearDown(c.dispose);
    c.handleFrameForTest(_selfInfo());
    await pumpEventQueue(times: 200);
    c.markChannelsVerifiedForTest();
    return (c, await c.gatherDeviceBackup());
  }

  test('over TCP has no identity key, and never asks for one', () async {
    final (c, backup) = await backUp(MeshCoreTransportType.tcp);
    expect(backup.privateKeyHex, isNull);
    expect(c.keyAsked, 0);
    expect(backup.publicKeyHex, '77' * 32);
  });

  test('over Bluetooth and USB has it', () async {
    for (final transport in [
      MeshCoreTransportType.bluetooth,
      MeshCoreTransportType.usb,
    ]) {
      final (c, backup) = await backUp(transport);
      expect(backup.privateKeyHex, '42' * 64, reason: '$transport');
      expect(c.keyAsked, 1);
    }
  });
}
