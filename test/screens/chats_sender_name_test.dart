import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/screens/chats_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/icon_help.dart';

// Owner, 2026-12-03: a very long user name in the Chats preview can leave no
// room for the message; cap it (chosen: 40% of the line).
const _long = 'Northern Ridge Search and Rescue';

Channel _channel(int index, String name, int seed) => Channel(
  index: index,
  name: name,
  psk: Uint8List.fromList(List.generate(16, (i) => seed + i)),
);

final _hiking = _channel(1, '#hiking', 0x40);
final _camp = _channel(2, 'Camp crew', 0x70);
final _at = DateTime(2026, 12, 3, 10);
final _ben = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x21 + i)),
  name: 'Ben',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: _at,
);

class _Radio extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  List<Channel> get channels => [_hiking, _camp];

  @override
  ChannelMessage? latestChannelMessage(Channel channel) => ChannelMessage(
    senderKey: null,
    senderName: channel == _hiking ? _long : 'Ana',
    text: 'Road is clear',
    timestamp: _at.subtract(Duration(minutes: channel.index)),
    isOutgoing: false,
    status: ChannelMessageStatus.sent,
    channelIndex: channel.index,
    messageId: channel.name,
  );

  @override
  ChannelMessage? newestUnreadChannelMessage(Channel channel) => null;

  @override
  List<Contact> get chatContacts => [_ben];

  @override
  Message? latestContactMessage(Contact contact) => Message(
    senderKey: contact.publicKey,
    text: 'Heads up: road closed',
    timestamp: _at.subtract(const Duration(minutes: 9)),
    isOutgoing: false,
    status: MessageStatus.sent,
    messageId: 'b1',
  );

  @override
  int latestContactArrivalUs(Contact contact) =>
      latestContactMessage(contact)!.timestamp.microsecondsSinceEpoch;

  @override
  int latestChannelSortUs(Channel channel) =>
      latestChannelMessage(channel)!.timestamp.microsecondsSinceEpoch;
}

/// The sender's name and the message in [title]'s preview line, and the
/// line itself.
(Rect, Rect, Rect) _preview(WidgetTester tester, String title, String name) {
  final row = find.ancestor(of: find.text(title), matching: find.byType(Card));
  final nameText = find.descendant(of: row, matching: find.text(name));
  final line = find.ancestor(of: nameText, matching: find.byType(Row)).first;
  return (
    tester.getRect(nameText),
    tester.getRect(
      find.descendant(of: row, matching: find.text('Road is clear')),
    ),
    tester.getRect(line),
  );
}

Future<void> _pumpChats(WidgetTester tester) async {
  final radio = _Radio();
  addTearDown(radio.dispose);
  tester.view.physicalSize = const Size(412, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        ChangeNotifierProvider.value(value: AppSettingsService()),
        ChangeNotifierProvider.value(value: UiViewStateService()),
        ChangeNotifierProvider.value(value: ChatTextScaleService()),
        ChangeNotifierProvider.value(value: PathGraphService()),
        ChangeNotifierProvider.value(value: MessageRetryService()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const ChatsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({LocationButtonNote.prefKey: true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets(
    'a long sender name keeps to 40% of the line; the message shows',
    (tester) async {
      await _pumpChats(tester);

      final (longName, longMessage, line) = _preview(tester, '#hiking', _long);
      expect(longName.width, lessThanOrEqualTo(line.width * 0.4 + 0.5));
      expect(longMessage.width, greaterThan(line.width * 0.4));

      // A short name takes only its own width, the message right after it.
      final (name, message, _) = _preview(tester, 'Camp crew', 'Ana');
      expect(name.width, lessThan(line.width * 0.4));
      expect(message.left - name.right, lessThan(40), reason: 'just ": "');
    },
  );

  // Owner, 2026-12-03: a message's own "word:" was drawn as its sender.
  testWidgets("a person's message with a colon is all message, no sender", (
    tester,
  ) async {
    await _pumpChats(tester);

    final row = find.ancestor(
      of: find.text('Ben'),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: row, matching: find.text('Heads up: road closed')),
      findsOne,
    );
    expect(
      find.descendant(of: row, matching: find.text('Heads up')),
      findsNothing,
    );
  });

  // Owner, 2026-12-03: spaced like the most used messaging apps (chosen:
  // tighter cards and a 13 sp preview), the icon sizes unchanged.
  testWidgets('rows are spaced for more of the last message', (tester) async {
    await _pumpChats(tester);

    final row = find.ancestor(
      of: find.text('Camp crew'),
      matching: find.byType(Card),
    );
    final icon = tester.getRect(
      find.descendant(of: row, matching: find.byType(CircleAvatar)),
    );
    expect(icon.left, 16, reason: '4 dp card margin + 12 dp padding');
    expect(tester.getRect(find.text('Camp crew')).left - icon.right, 12);
    final preview = tester.widget<RichText>(
      find.descendant(
        of: find.descendant(of: row, matching: find.text('Road is clear')),
        matching: find.byType(RichText),
      ),
    );
    expect(preview.text.style?.fontSize, 13);
  });
}
