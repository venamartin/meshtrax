import 'package:flutter_test/flutter_test.dart';

import 'package:meshtrax/models/app_settings.dart';
import 'package:meshtrax/models/chat_icon.dart';

void main() {
  test('each kind of icon is saved and read back', () {
    const icons = {
      'channel:aa': ChatIcon.emoji('📡', 0xFF00897B),
      'channel:bb': ChatIcon.icon('weather', 0xFF3949AB),
      'contact:cc': ChatIcon.photo('1.png'),
      'contact:dd': ChatIcon.icon(ChatIcon.trax, 0xFFF4511E),
    };
    final back = AppSettings.fromJson(AppSettings(chatIcons: icons).toJson())
        .chatIcons;

    expect(
      {for (final e in back.entries) e.key: e.value.toJson()},
      {for (final e in icons.entries) e.key: e.value.toJson()},
    );
    expect(AppSettings.fromJson(const {}).chatIcons, isEmpty);
  });

  test("an icon this version doesn't have is dropped, not drawn wrong", () {
    final back = AppSettings.fromJson({
      'chat_icons': {
        'channel:aa': {'icon': 'not-an-icon', 'color': 0xFF1E88E5},
        'channel:bb': {'emoji': ''},
        'channel:cc': 'junk',
        'channel:dd': {'emoji': '🔥'},
      },
    }).chatIcons;

    expect(back.keys, ['channel:dd']);
    expect(back['channel:dd']!.color, ChatIcon.colors.first);
  });

  test('a photo has no colour; the others keep theirs', () {
    expect(const ChatIcon.photo('1.png').toJson(), {'photo': '1.png'});
    expect(const ChatIcon.icon('fire', 0xFFE53935).toJson(), {
      'icon': 'fire',
      'color': 0xFFE53935,
    });
  });
}
