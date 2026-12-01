import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Owner, 2026-11-30: how long a message waits for a repeater that hears
// this radio "can be a setting and default to 1 hr".
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  test('the wait limit is an hour, and follows the setting', () async {
    final settings = AppSettingsService();
    final svc = MessageRetryService()
      ..initialize(RetryServiceConfig(
        sendMessage: (_, _, _, _) {},
        addMessage: (_, _) {},
        updateMessage: (_) {},
        appSettingsService: settings,
      ));
    expect(MessageRetryService().waitLimit, const Duration(hours: 1));
    expect(svc.waitLimit, const Duration(hours: 1));
    await settings.setMessageWaitLimitMinutes(360);
    expect(svc.waitLimit, const Duration(hours: 6));
  });
}
