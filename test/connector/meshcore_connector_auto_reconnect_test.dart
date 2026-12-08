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

  // Owner, 2026-12-08: "When i leave home and come back i want my companion
  // to reconnect automatically. or even when i leave it in the car and am
  // out of range." Only a tap that never connected stops and shows why.
  group('stopsAfterFailure', () {
    test(
      'the launch auto-connect and the reconnect after a drop keep going',
      () {
        for (final reachedConnected in [false, true]) {
          expect(
            MeshCoreConnector.stopsAfterFailure(
              userTap: false,
              reachedConnected: reachedConnected,
            ),
            isFalse,
          );
        }
      },
    );

    test('a tap that never connected stops, so the scanner shows why', () {
      expect(
        MeshCoreConnector.stopsAfterFailure(
          userTap: true,
          reachedConnected: false,
        ),
        isTrue,
      );
    });

    test(
      'a link that drops just after a tap connected comes back by itself',
      () {
        expect(
          MeshCoreConnector.stopsAfterFailure(
            userTap: true,
            reachedConnected: true,
          ),
          isFalse,
        );
      },
    );
  });
}
