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
import 'package:meshtrax/models/chat_icon.dart';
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
import 'package:meshtrax/widgets/chat_avatar.dart';
import 'package:meshtrax/widgets/contact_tile.dart';
import 'package:meshtrax/widgets/icon_help.dart';
import 'package:meshtrax/widgets/trax_dialogs.dart';

// Owner, 2026-12-02: icons for channels and contacts, bigger circles, an
// emoji, an icon from a set or a photo; a chosen icon carries a small badge
// at its upper edge so "we know what a hashtag room private channel public
// is".
final _camp = Channel(
  index: 2,
  name: 'Camp crew',
  psk: Uint8List.fromList(List.generate(16, (i) => 0x70 + i)),
);

final _ana = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x11 + i)),
  name: 'Ana',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 2, 9),
);

final _campKey = 'channel:${_camp.idKey}';
final _at = DateTime(2026, 12, 2, 10);

class _Radio extends MeshCoreConnector {
  final deleted = <int>[];

  @override
  bool get isConnected => true;

  @override
  List<Channel> get channels => deleted.isEmpty ? [_camp] : const [];

  @override
  List<Contact> get chatContacts => [_ana];

  @override
  ChannelMessage? latestChannelMessage(Channel c) => ChannelMessage(
    senderKey: null,
    senderName: 'Ana',
    text: 'Water at the spring',
    timestamp: _at,
    isOutgoing: false,
    status: ChannelMessageStatus.sent,
    channelIndex: c.index,
    messageId: c.name,
  );

  @override
  ChannelMessage? newestUnreadChannelMessage(Channel c) => null;

  @override
  int latestChannelSortUs(Channel c) => _at.microsecondsSinceEpoch;

  @override
  Message? latestContactMessage(Contact c) => Message(
    senderKey: c.publicKey,
    text: 'See you at the trailhead',
    timestamp: _at,
    isOutgoing: false,
    status: MessageStatus.sent,
    messageId: c.name,
  );

  @override
  int latestContactArrivalUs(Contact c) => _at.microsecondsSinceEpoch;

  @override
  Future<void> deleteChannel(int index) async => deleted.add(index);

  @override
  void clearMessagesForChannel(int channelIndex, {Duration? olderThan}) {}
}

Future<AppSettingsService> _pumpChats(
  WidgetTester tester, {
  Map<String, ChatIcon> icons = const {},
  double height = 900,
  double navBar = 0,
}) async {
  final radio = _Radio();
  final settings = AppSettingsService();
  addTearDown(radio.dispose);
  for (final e in icons.entries) {
    await settings.setChatIcon(e.key, e.value);
  }
  tester.view.physicalSize = Size(412, height);
  tester.view.devicePixelRatio = 1;
  tester.view.padding = FakeViewPadding(bottom: navBar);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        ChangeNotifierProvider.value(value: settings),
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
  return settings;
}

Finder _rowAvatar(String title) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
  matching: find.byType(ChatAvatar),
);

Finder _inRow(String title, IconData icon) =>
    find.descendant(of: _rowAvatar(title), matching: find.byIcon(icon));

Finder _inSheet(Finder finder) =>
    find.descendant(of: find.byType(BottomSheet), matching: finder);

Future<void> _openIconSheet(WidgetTester tester, String title) async {
  await tester.longPress(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Change icon'));
  await tester.pumpAndSettle();
}

Finder _colour(int c) => _inSheet(
  find.byWidgetPredicate(
    (w) => w is CircleAvatar && w.backgroundColor == Color(c),
  ),
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({LocationButtonNote.prefKey: true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('a chosen icon shows at 52 dp with the chat type badge', (
    tester,
  ) async {
    await _pumpChats(
      tester,
      icons: {_campKey: const ChatIcon.icon('camp', 0xFFF4511E)},
    );

    expect(tester.getSize(_rowAvatar('Camp crew')), const Size(52, 52));
    expect(_inRow('Camp crew', Icons.cabin), findsOneWidget);
    expect(_inRow('Camp crew', Icons.lock), findsOneWidget);
    // Without a chosen icon the type is the icon itself, with no badge.
    expect(tester.getSize(_rowAvatar('Ana')), const Size(52, 52));
    expect(_inRow('Ana', Icons.person), findsOneWidget);
    expect(
      find.descendant(of: _rowAvatar('Ana'), matching: find.byType(Icon)),
      findsOneWidget,
    );
  });

  testWidgets('Change icon: an icon on a colour is saved and shown', (
    tester,
  ) async {
    final settings = await _pumpChats(tester);

    await _openIconSheet(tester, 'Camp crew');
    expect(_inSheet(find.text('Only on this phone')), findsOneWidget);
    await tester.tap(_inSheet(find.text('Icons')));
    await tester.pumpAndSettle();
    await tester.tap(_inSheet(find.byIcon(Icons.thunderstorm)));
    await tester.tap(_colour(ChatIcon.colors[8]));
    await tester.pumpAndSettle();
    await tester.tap(_inSheet(find.text('Save')));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(settings.settings.chatIcons[_campKey]!.toJson(), {
      'icon': 'weather',
      'color': ChatIcon.colors[8],
    });
    expect(_inRow('Camp crew', Icons.thunderstorm), findsOneWidget);
    expect(_inRow('Camp crew', Icons.lock), findsOneWidget);
  });

  // Owner, 2026-12-02: "add the MeshTrax footprint as an icon".
  testWidgets('the MeshTrax boot print comes first and can be chosen', (
    tester,
  ) async {
    final settings = await _pumpChats(tester);

    await _openIconSheet(tester, 'Camp crew');
    await tester.tap(_inSheet(find.text('Icons')));
    await tester.pumpAndSettle();
    final cells = _inSheet(find.byType(InkWell));
    final first = find.descendant(of: cells, matching: find.byType(TraxIcon));
    expect(first, findsOneWidget);
    expect(
      tester.getTopLeft(first).dy,
      lessThan(
        tester.getTopLeft(_inSheet(find.byIcon(Icons.cell_tower))).dy + 1,
      ),
    );
    await tester.tap(first);
    await tester.pumpAndSettle();
    await tester.tap(_inSheet(find.text('Save')));
    await tester.pumpAndSettle();

    expect(settings.settings.chatIcons[_campKey]!.icon, ChatIcon.trax);
    expect(
      find.descendant(
        of: _rowAvatar('Camp crew'),
        matching: find.byType(TraxIcon),
      ),
      findsOneWidget,
    );
    expect(_inRow('Camp crew', Icons.lock), findsOneWidget);
  });

  testWidgets('every icon in the picker has its own spoken name', (
    tester,
  ) async {
    await _pumpChats(tester);

    await _openIconSheet(tester, 'Camp crew');
    await tester.tap(_inSheet(find.text('Icons')));
    await tester.pumpAndSettle();
    final names = [
      for (final t in tester.widgetList<Tooltip>(
        _inSheet(
          find.descendant(
            of: find.byType(GridView),
            matching: find.byType(Tooltip),
          ),
        ),
      ))
        t.message,
    ];

    expect(names, hasLength(ChatIcon.icons.length + 1));
    expect(names.toSet(), hasLength(names.length));
    expect(names.take(2), ['MeshTrax', 'Tower']);
    expect(names, contains('Earthquake'));
  });

  // Research, 2026-12-02: drawn in its own colour on its own 20% tint,
  // amber read at 1.7:1 on a light screen.
  test('a chosen icon stands out from its own tint, light and dark', () {
    double contrast(Color a, Color b) {
      final (la, lb) = (a.computeLuminance(), b.computeLuminance());
      return (la > lb ? la + 0.05 : lb + 0.05) /
          (la > lb ? lb + 0.05 : la + 0.05);
    }

    for (final (brightness, least) in [
      (Brightness.light, 3.0),
      (Brightness.dark, 4.5),
    ]) {
      final card = ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: brightness,
      ).surfaceContainerLow;
      for (final c in ChatIcon.colors.map(Color.new)) {
        final tint = Color.alphaBlend(c.withValues(alpha: 0.2), card);
        expect(
          contrast(ChatAvatar.ink(c, brightness), tint),
          greaterThanOrEqualTo(least),
          reason: '$brightness ${c.toARGB32().toRadixString(16)}',
        );
      }
    }
  });

  testWidgets('Change icon: an emoji is saved for a person', (tester) async {
    final settings = await _pumpChats(tester);

    await _openIconSheet(tester, 'Ana');
    final save = _inSheet(find.widgetWithText(FilledButton, 'Save'));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.tap(_inSheet(find.text('📡')));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    final key = 'contact:${_ana.publicKeyHex}';
    expect(settings.settings.chatIcons[key]!.toJson(), {
      'emoji': '📡',
      'color': ChatIcon.colors.first,
    });
    expect(
      find.descendant(of: _rowAvatar('Ana'), matching: find.text('📡')),
      findsOneWidget,
    );
  });

  testWidgets('Remove icon gives the chat its own icon back', (tester) async {
    final settings = await _pumpChats(
      tester,
      icons: {_campKey: const ChatIcon.emoji('🔥', 0xFFE53935)},
    );

    await _openIconSheet(tester, 'Camp crew');
    await tester.tap(_inSheet(find.text('Remove icon')));
    await tester.pumpAndSettle();

    expect(settings.settings.chatIcons, isEmpty);
    expect(_inRow('Camp crew', Icons.lock), findsOneWidget);
    expect(
      find.descendant(of: _rowAvatar('Camp crew'), matching: find.text('🔥')),
      findsNothing,
    );
  });

  testWidgets('a deleted channel forgets its icon', (tester) async {
    final settings = await _pumpChats(
      tester,
      icons: {_campKey: const ChatIcon.icon('camp', 0xFFF4511E)},
    );

    await tester.longPress(find.text('Camp crew'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete channel'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(settings.settings.chatIcons, isEmpty);
  });

  // Owner, 2026-12-02: "Make sure none of these drag handle menus hide
  // behind the ||| 0 <".
  testWidgets('the icon sheet ends above the 3-button bar', (tester) async {
    await _pumpChats(tester, height: 640, navBar: 48);

    await _openIconSheet(tester, 'Camp crew');
    await tester.tap(_inSheet(find.text('Icons')));
    await tester.pumpAndSettle();
    final scroll = tester.state<ScrollableState>(
      _inSheet(find.byType(Scrollable)).first,
    );
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump();

    expect(
      tester.getRect(_inSheet(find.text('Save'))).bottom,
      lessThanOrEqualTo(640 - 48),
    );
  });

  testWidgets('Select contact rows show the chosen icon and the badge', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: ContactTile(
            contact: _ana,
            lastSeen: _at,
            unreadCount: 0,
            isFavorite: false,
            onTap: () {},
            onLongPress: () {},
            chosenIcon: const ChatIcon.icon('vehicle', 0xFF1E88E5),
          ),
        ),
      ),
    );

    final avatar = find.byType(ChatAvatar);
    expect(
      find.descendant(of: avatar, matching: find.byIcon(Icons.directions_car)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: avatar, matching: find.byIcon(Icons.person)),
      findsOneWidget,
    );
  });
}
