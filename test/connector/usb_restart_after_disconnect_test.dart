import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Review, 2026-12-24: the restart of a silent USB radio dropped the link
// after its 100 ms pulse whatever had happened meanwhile. A Disconnect in
// that window was followed by a second, unasked one, which started the
// Bluetooth reconnect to the radio remembered from before.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MeshCoreConnector c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'last_ble_device_id': 'AA:BB:CC:DD:EE:FF',
      'last_transport': 'usb',
      'last_usb_port': '/dev/ttyACM0',
    });
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    c = MeshCoreConnector()..initialize(retryService: MessageRetryService());
  });

  tearDown(() => c.dispose());

  test(
    'a restart that ends after a Disconnect leaves it disconnected',
    () async {
      await c.disconnect(manual: true);
      expect(c.willAutoReconnect, isFalse);

      await c.restartSilentUsbRadioForTest();

      expect(
        c.willAutoReconnect,
        isFalse,
        reason: 'no reconnect after Disconnect',
      );
      expect(c.state, MeshCoreConnectionState.disconnected);
    },
  );
}
