import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';

void main() {
  group('shouldScheduleUsbReconnect', () {
    test('schedules for a non-manual drop of a session the radio answered', () {
      final result = MeshCoreConnector.shouldScheduleUsbReconnect(
        manual: false,
        transportAtDisconnect: MeshCoreTransportType.usb,
        sessionWasEstablished: true,
      );

      expect(result, isTrue);
    });

    test('never schedules for a manual disconnect', () {
      final result = MeshCoreConnector.shouldScheduleUsbReconnect(
        manual: true,
        transportAtDisconnect: MeshCoreTransportType.usb,
        sessionWasEstablished: true,
      );

      expect(result, isFalse);
    });

    test('never schedules when no radio answered on the port', () {
      final result = MeshCoreConnector.shouldScheduleUsbReconnect(
        manual: false,
        transportAtDisconnect: MeshCoreTransportType.usb,
        sessionWasEstablished: false,
      );

      expect(result, isFalse);
    });

    test('never schedules for other transports', () {
      for (final transport in [
        MeshCoreTransportType.bluetooth,
        MeshCoreTransportType.tcp,
      ]) {
        final result = MeshCoreConnector.shouldScheduleUsbReconnect(
          manual: false,
          transportAtDisconnect: transport,
          sessionWasEstablished: true,
        );

        expect(result, isFalse, reason: 'transport=$transport');
      }
    });
  });

  group('isUsbAccessRefused', () {
    test('is true for Android refusing access to the radio', () {
      final refused = MeshCoreConnector.isUsbAccessRefused(
        PlatformException(code: 'usb_permission_denied'),
      );

      expect(refused, isTrue);
    });

    test('is false for a radio that is missing or asked again', () {
      for (final code in ['usb_device_missing', 'usb_permission_superseded']) {
        final refused = MeshCoreConnector.isUsbAccessRefused(
          PlatformException(code: code),
        );

        expect(refused, isFalse, reason: 'code=$code');
      }
    });

    test('is false for other errors', () {
      final refused = MeshCoreConnector.isUsbAccessRefused(
        StateError('Timed out waiting for SELF_INFO during connect'),
      );

      expect(refused, isFalse);
    });
  });

  group('reconnectDelayMs', () {
    test('doubles from 1s and stops at 30s', () {
      final delays = [
        for (var attempt = 0; attempt < 8; attempt++)
          MeshCoreConnector.reconnectDelayMs(attempt),
      ];

      expect(delays, [1000, 2000, 4000, 8000, 16000, 30000, 30000, 30000]);
    });

    test('stops at a lower cap when one is given', () {
      final delays = [
        for (var attempt = 0; attempt < 6; attempt++)
          MeshCoreConnector.reconnectDelayMs(attempt, maxMs: 5000),
      ];

      expect(delays, [1000, 2000, 4000, 5000, 5000, 5000]);
    });
  });
}
