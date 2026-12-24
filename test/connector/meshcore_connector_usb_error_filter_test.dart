import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';

// Review, 2026-12-22: a USB connect cancelled, or its cable pulled, during
// the SELF_INFO wait disconnected a second time, found the transport reset
// to Bluetooth and started the Bluetooth reconnect loop.
void main() {
  bool ignored(MeshCoreConnectionState state, MeshCoreTransportType t) =>
      MeshCoreConnector.shouldIgnoreLateUsbConnectError(
        state: state,
        activeTransport: t,
      );

  test('a link already torn down is not torn down again', () {
    expect(
      ignored(
        MeshCoreConnectionState.disconnected,
        MeshCoreTransportType.bluetooth,
      ),
      isTrue,
    );
    expect(
      ignored(
        MeshCoreConnectionState.disconnecting,
        MeshCoreTransportType.usb,
      ),
      isTrue,
    );
  });

  test('another connection that took over is left alone', () {
    expect(
      ignored(MeshCoreConnectionState.connecting, MeshCoreTransportType.tcp),
      isTrue,
    );
  });

  test('a USB link still up is torn down', () {
    expect(
      ignored(MeshCoreConnectionState.connected, MeshCoreTransportType.usb),
      isFalse,
    );
    expect(
      ignored(MeshCoreConnectionState.connecting, MeshCoreTransportType.usb),
      isFalse,
    );
  });
}
