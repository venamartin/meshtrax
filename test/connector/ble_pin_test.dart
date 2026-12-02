import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  final sent = <Uint8List>[];
  Map<int, List<int>> answers = {};

  @override
  bool get isConnected => true;

  @override
  Future<void> sendFrame(
    Uint8List data, {
    String? channelSendQueueId,
    bool expectsGenericAck = false,
  }) async {
    sent.add(data);
    final answer = answers[data[0]];
    if (answer != null) scheduleMicrotask(() => handleFrameForTest(answer));
  }
}

/// CMD_DEVICE_QUERY's reply: the saved PIN is bytes 4–7, little-endian
/// (companion_radio MyMesh.cpp).
Uint8List _deviceInfo({required int code, int pin = 0}) {
  final frame = Uint8List(82);
  frame[0] = respCodeDeviceInfo;
  frame[1] = code;
  ByteData.sublistView(frame).setUint32(4, pin, Endian.little);
  return frame;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  _Radio radio({required int code, int pin = 0}) => _Radio()
    ..initialize(retryService: MessageRetryService())
    ..handleFrameForTest(_deviceInfo(code: code, pin: pin));

  test('reads the saved PIN from the device info', () {
    expect(radio(code: 14, pin: 482913).blePin, 482913);
    expect(radio(code: 14).blePin, 0);
  });

  test('offered from firmware 1.4.0 (ver 3)', () {
    expect(radio(code: 3).supportsBlePin, isTrue);
    expect(radio(code: 2).supportsBlePin, isFalse);
  });

  test('saves a PIN with CMD_SET_DEVICE_PIN', () async {
    final r = radio(code: 14)
      ..answers = {
        cmdSetDevicePin: [respCodeOk],
      };

    expect(await r.setBlePin(482913), isTrue);

    expect(r.sent.single, [cmdSetDevicePin, 0x61, 0x5E, 0x07, 0x00]);
    expect(r.blePin, 482913);
  });

  test('0 puts the default back', () async {
    final r = radio(code: 14, pin: 482913)
      ..answers = {
        cmdSetDevicePin: [respCodeOk],
      };

    expect(await r.setBlePin(0), isTrue);

    expect(r.sent.single, [cmdSetDevicePin, 0, 0, 0, 0]);
    expect(r.blePin, 0);
  });

  test('a refused PIN keeps the saved one', () async {
    final r = radio(code: 14, pin: 482913)
      ..answers = {
        cmdSetDevicePin: [respCodeErr, 6],
      };

    expect(await r.setBlePin(123456), isFalse);

    expect(r.blePin, 482913);
  });
}
