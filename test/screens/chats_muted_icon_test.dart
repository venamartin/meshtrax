import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/app_settings.dart';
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
import 'package:meshtrax/widgets/unread_badge.dart';

// Owner, 2026-11-30: "add a channel mute icon in the chats screen for
// channels that are muted".
final _public = Channel(
  index: 0,
  name: 'Public',
  psk: Uint8List.fromList([
    for (var i = 0; i < 32; i += 2)
      int.parse(Channel.publicChannelPsk.substring(i, i + 2), radix: 16),
  ]),
);
final _hiking = Channel(
  index: 1,
  name: '#hiking',
  psk: Uint8List.fromList(List.generate(16, (i) => 0x40 + i)),
);
final _room = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x61 + i)),
  name: 'Club room',
  type: advTypeRoom,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 11, 30, 9),
);

final _at = DateTime(2026, 11, 30, 10);

ChannelMessage _post(Channel channel, String text) => ChannelMessage(
  senderKey: null,
  senderName: 'Ana',
  text: text,
  timestamp: _at,
  isOutgoing: false,
  status: ChannelMessageStatus.sent,
  channelIndex: channel.index,
  messageId: '${channel.index}-$text',
);

class _Radio extends MeshCoreConnector {
  final _latest = {
    _public.idKey: _post(_public, 'Radio check'),
    _hiking.idKey: _post(_hiking, 'Trail is open'),
  };

  @override
  bool get isConnected => true;

  @override
  List<Channel> get channels => [_public, _hiking];

  @override
  List<Contact> get chatContacts => [_room];

  @override
  int getUnreadCountForChannel(Channel channel) => channel.index == 0 ? 12 : 3;

  @override
  ChannelMessage? latestChannelMessage(Channel channel) =>
      _latest[channel.idKey];

  @override
  ChannelMessage? newestUnreadChannelMessage(Channel channel) => null;

  @override
  int latestChannelSortUs(Channel channel) => _at.microsecondsSinceEpoch;

  @override
  Message? latestContactMessage(Contact contact) => Message(
    senderKey: _room.publicKey,
    text: 'Meeting at noon',
    timestamp: _at,
    isOutgoing: false,
    status: MessageStatus.sent,
    messageId: 'r1',
  );
}

Future<AppSettingsService> _pumpChats(WidgetTester tester) async {
  final radio = _Radio();
  final settings = AppSettingsService();
  addTearDown(radio.dispose);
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

/// [title]'s unread count.
UnreadBadge _badge(WidgetTester tester, String title) => tester.widget(
  find.descendant(
    of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
    matching: find.byType(UnreadBadge),
  ),
);

/// The fill of [title]'s unread count.
Color? _fill(WidgetTester tester, String title) =>
    (tester
                .widget<Container>(
                  find.descendant(
                    of: find.byWidget(_badge(tester, title)),
                    matching: find.byType(Container),
                  ),
                )
                .decoration!
            as BoxDecoration)
        .color;

/// Whether [title]'s row shows the muted bell.
bool _mutedRow(WidgetTester tester, String title) => find
    .descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
      matching: find.byIcon(Icons.notifications_off_outlined),
    )
    .evaluate()
    .isNotEmpty;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({LocationButtonNote.prefKey: true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('a muted channel shows the bell, an unmuted one does not', (
    tester,
  ) async {
    await _pumpChats(tester);

    expect(_mutedRow(tester, 'Public'), isTrue, reason: 'muted by default');
    expect(_mutedRow(tester, '#hiking'), isFalse);
    expect(_mutedRow(tester, 'Club room'), isFalse);
  });

  // Owner, 2026-12-03: red by default, like any other chat; grey or
  // another colour can be chosen in App settings.
  testWidgets("a muted channel's count is red until another colour is chosen", (
    tester,
  ) async {
    final settings = await _pumpChats(tester);

    expect(_badge(tester, 'Public').muted, isTrue);
    expect(_badge(tester, '#hiking').muted, isFalse);
    expect(_fill(tester, 'Public'), Colors.redAccent);

    await settings.setMutedCountColor('grey');
    await tester.pumpAndSettle();
    final scheme = Theme.of(tester.element(find.text('Public'))).colorScheme;
    expect(_fill(tester, 'Public'), scheme.outline);

    await settings.setMutedCountColor('teal');
    await tester.pumpAndSettle();
    expect(_fill(tester, 'Public'), UnreadBadge.mutedColors['teal']);
    expect(_fill(tester, '#hiking'), Colors.redAccent);
  });

  test('a colour this version does not have is red', () {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.blue);
    expect(UnreadBadge.look('not-a-colour', scheme).$1, Colors.redAccent);
    expect(
      AppSettings.fromJson(const {}).mutedCountColor,
      'red',
      reason: 'red by default',
    );
    expect(
      AppSettings.fromJson(AppSettings(mutedCountColor: 'amber').toJson())
          .mutedCountColor,
      'amber',
    );
  });

  testWidgets('muting and unmuting changes the row at once', (tester) async {
    final settings = await _pumpChats(tester);

    await settings.muteChannel(_hiking.idKey);
    await settings.unmuteChannel(_public.idKey);
    await tester.pumpAndSettle();

    expect(_mutedRow(tester, '#hiking'), isTrue);
    expect(_badge(tester, '#hiking').muted, isTrue);
    expect(_mutedRow(tester, 'Public'), isFalse);
    expect(_badge(tester, 'Public').muted, isFalse);
  });

  testWidgets('a mute kept by the channel name still shows', (tester) async {
    final settings = await _pumpChats(tester);

    await settings.muteChannel('#hiking');
    await tester.pumpAndSettle();

    expect(_mutedRow(tester, '#hiking'), isTrue);
  });

  // Owner, 2026-11-30, as recommended: rooms too, one rule for every chat.
  testWidgets('a muted room shows the bell too', (tester) async {
    final settings = await _pumpChats(tester);

    await settings.muteContact(_room.publicKeyHex);
    await tester.pumpAndSettle();

    expect(_mutedRow(tester, 'Club room'), isTrue);
  });

  testWidgets('tapping the bell says Muted', (tester) async {
    await _pumpChats(tester);

    await tester.tap(
      find.descendant(
        of: find.ancestor(of: find.text('Public'), matching: find.byType(Card)),
        matching: find.byIcon(Icons.notifications_off_outlined),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Muted'), findsOneWidget);
  });
}
