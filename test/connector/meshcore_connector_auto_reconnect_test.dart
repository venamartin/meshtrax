import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';

void main() {
  group('shouldKeepAutoReconnect', () {
    test('a silent handshake on an automatic retry keeps the loop alive', () {
      // Field report: the radio at the edge of range linked but never
      // answered SELF_INFO. Treating that like a user attempt marked the
      // disconnect manual and ended reconnection with nothing on screen.
      expect(
        MeshCoreConnector.shouldKeepAutoReconnect(
          autoRetry: true,
          kind: MeshCoreBleFailure.handshakeTimeout,
        ),
        isTrue,
      );
    });

    test('a pairing failure stops the loop even on an automatic retry', () {
      expect(
        MeshCoreConnector.shouldKeepAutoReconnect(
          autoRetry: true,
          kind: MeshCoreBleFailure.pairingFailed,
        ),
        isFalse,
      );
    });

    // 2026-12-08: an Android phone that couldn't reach a radio it had never
    // paired with kept retrying it in the background, and a second tap on
    // the radio did nothing while it did.
    test('any other failure: a retry keeps going, a user\'s tap stops', () {
      expect(
        MeshCoreConnector.shouldKeepAutoReconnect(autoRetry: true),
        isTrue,
      );
      expect(
        MeshCoreConnector.shouldKeepAutoReconnect(autoRetry: false),
        isFalse,
      );
    });

    test('a user attempt always stops so the scanner can show the error', () {
      for (final kind in MeshCoreBleFailure.values) {
        expect(
          MeshCoreConnector.shouldKeepAutoReconnect(
            autoRetry: false,
            kind: kind,
          ),
          isFalse,
          reason: kind.name,
        );
      }
    });
  });
}
