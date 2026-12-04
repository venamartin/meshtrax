import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/chat_icon.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// A chat that is gone takes its pin and its icon with it, wherever it was
// deleted from (1.13.0 review: from Select contact they stayed, and came
// back pinned when the radio added the contact again).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
  });

  test('a chat that is gone loses its pin and its icon', () async {
    final settings = AppSettingsService();
    await settings.loadSettings();
    const key = 'contact:abcdef';
    await settings.pinChat(key);
    await settings.pinChat('contact:other');
    await settings.setChatIcon(key, const ChatIcon.emoji('🚀', 0xFF2196F3));
    await settings.forgetChat(key);
    expect(settings.settings.pinnedChats, ['contact:other']);
    expect(settings.settings.chatIcons[key], isNull);
  });

  test('a chat with neither is left as it is', () async {
    final settings = AppSettingsService();
    await settings.loadSettings();
    await settings.pinChat('contact:other');
    await settings.forgetChat('contact:abcdef');
    expect(settings.settings.pinnedChats, ['contact:other']);
  });
}
