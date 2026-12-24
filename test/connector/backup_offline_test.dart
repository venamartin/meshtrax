import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Away extends MeshCoreConnector {
  @override
  bool get isConnected => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  // Review, 2026-12-22: with the radio away, a backup waited 5 minutes
  // behind its progress dialog for a channel read that couldn't come.
  test('a backup with no radio connected stops at once', () async {
    final c = _Away();
    addTearDown(c.dispose);
    await expectLater(
      c.gatherDeviceBackup().timeout(const Duration(seconds: 2)),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('not connected'),
        ),
      ),
    );
  });
}
