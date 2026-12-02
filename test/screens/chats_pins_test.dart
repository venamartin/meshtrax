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
import 'package:meshtrax/services/trax_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/icon_help.dart';

// Owner, 2026-12-02: "follow the most popular messaging apps style. Let's
// start with pinning." Chosen as recommended: up to 3 pins, the newest on
// top, kept on the phone, and the long-press menus in the app's look.
Channel _channel(int index, String name, int seed) => Channel(
  index: index,
  name: name,
  psk: Uint8List.fromList(List.generate(16, (i) => seed + i)),
);

final _hiking = _channel(1, '#hiking', 0x40);
final _camp = _channel(2, 'Camp crew', 0x70);
final _trip = _channel(3, 'Desert trip', 0x90);

Contact _contact(int seed, String name, int type) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => seed + i)),
  name: name,
  type: type,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 2, 9),
);

final _room = _contact(0x61, 'Club room', advTypeRoom);
final _ana = _contact(0x11, 'Ana', advTypeChat);
final _ben = _contact(0x21, 'Ben', advTypeChat);

final _at = DateTime(2026, 12, 2, 10);

String _pin(Object chat) => switch (chat) {
  Channel c => 'channel:${c.idKey}',
  Contact c => 'contact:${c.publicKeyHex}',
  _ => throw ArgumentError(chat),
};

class _Radio extends MeshCoreConnector {
  // Minutes ago, by arrival: Ana is newest, the trip oldest.
  final _channelAgo = {_hiking.idKey: 30, _camp.idKey: 20, _trip.idKey: 200};
  final _contactAgo = {_ana.publicKeyHex: 5, _room.publicKeyHex: 100};

  final removed = <Contact>[];

  @override
  bool get isConnected => true;

  @override
  List<Channel> get channels => [_hiking, _camp, _trip];

  @override
  List<Contact> get chatContacts => [_room, _ana, _ben];

  ChannelMessage _post(Channel c) => ChannelMessage(
    senderKey: null,
    senderName: 'Ana',
    text: 'In ${c.name}',
    timestamp: _at.subtract(Duration(minutes: _channelAgo[c.idKey]!)),
    isOutgoing: false,
    status: ChannelMessageStatus.sent,
    channelIndex: c.index,
    messageId: c.name,
  );

  @override
  ChannelMessage? latestChannelMessage(Channel c) => _post(c);

  @override
  ChannelMessage? newestUnreadChannelMessage(Channel c) => null;

  @override
  int latestChannelSortUs(Channel c) =>
      _post(c).timestamp.microsecondsSinceEpoch;

  // Ben has no messages: he is on the list only while pinned.
  @override
  Message? latestContactMessage(Contact c) {
    final ago = _contactAgo[c.publicKeyHex];
    if (ago == null) return null;
    return Message(
      senderKey: c.publicKey,
      text: 'From ${c.name}',
      timestamp: _at.subtract(Duration(minutes: ago)),
      isOutgoing: false,
      status: MessageStatus.sent,
      messageId: c.name,
    );
  }

  @override
  int latestContactArrivalUs(Contact c) =>
      latestContactMessage(c)?.timestamp.microsecondsSinceEpoch ?? 0;

  @override
  Future<bool> removeContact(Contact contact) async {
    removed.add(contact);
    return true;
  }
}

class _Trax extends TraxService {
  _Trax(super.connector);

  @override
  bool get isOn => true;

  @override
  Channel? get tripChannel => _trip;
}

Future<(AppSettingsService, _Radio)> _pumpChats(
  WidgetTester tester, {
  List<Object> pinned = const [],
  List<String> otherPins = const [],
  bool traxOn = false,
}) async {
  final radio = _Radio();
  final settings = AppSettingsService();
  final trax = traxOn ? _Trax(radio) : null;
  addTearDown(() {
    trax?.dispose();
    radio.dispose();
  });
  // Oldest first, so the first named is the newest pin.
  for (final key in otherPins.reversed) {
    await settings.pinChat(key);
  }
  for (final chat in pinned.reversed) {
    await settings.pinChat(_pin(chat));
  }
  tester.view.physicalSize = const Size(412, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        if (trax != null)
          ChangeNotifierProvider<TraxService>.value(value: trax),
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
  return (settings, radio);
}

/// The chat titles from the top of the list down.
List<String> _order(WidgetTester tester) {
  final titles = [
    '#hiking',
    'Camp crew',
    'Desert trip',
    'Club room',
    'Ana',
    'Ben',
  ];
  final shown = [
    for (final t in titles)
      if (find.text(t).evaluate().isNotEmpty) t,
  ];
  shown.sort(
    (a, b) => tester
        .getTopLeft(find.text(a).first)
        .dy
        .compareTo(tester.getTopLeft(find.text(b).first).dy),
  );
  return shown;
}

bool _pinnedRow(WidgetTester tester, String title) => find
    .descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(Card)),
      matching: find.byIcon(Icons.push_pin),
    )
    .evaluate()
    .isNotEmpty;

Future<void> _longPress(WidgetTester tester, String title) async {
  await tester.longPress(find.text(title));
  await tester.pumpAndSettle();
}

/// Opens [title]'s long-press menu on a short screen with Android's
/// 3-button bar (48 px) and scrolls it to the end: [last] must end above
/// the bar.
Future<void> _expectAboveNavBar(
  WidgetTester tester,
  String title,
  String last,
) async {
  tester.view.physicalSize = const Size(412, 640);
  tester.view.padding = const FakeViewPadding(bottom: 48);
  addTearDown(tester.view.resetPadding);
  await tester.pumpAndSettle();
  await tester.longPress(find.text(title));
  await tester.pumpAndSettle();
  final scroll = tester.state<ScrollableState>(
    find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    ),
  );
  scroll.position.jumpTo(scroll.position.maxScrollExtent);
  await tester.pump();
  expect(
    tester.getRect(find.widgetWithText(ListTile, last)).bottom,
    lessThanOrEqualTo(640 - 48),
  );
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({LocationButtonNote.prefKey: true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('pinned chats lead, the newest pin on top; the rest by arrival', (
    tester,
  ) async {
    await _pumpChats(tester, pinned: [_room, _hiking]);

    expect(_order(tester), [
      'Club room',
      '#hiking',
      'Ana',
      'Camp crew',
      'Desert trip',
    ]);
    expect(_pinnedRow(tester, 'Club room'), isTrue);
    expect(_pinnedRow(tester, '#hiking'), isTrue);
    expect(_pinnedRow(tester, 'Ana'), isFalse);
  });

  testWidgets('Pin in the long-press menu puts the chat on top', (
    tester,
  ) async {
    final (settings, _) = await _pumpChats(tester);

    await _longPress(tester, 'Camp crew');
    await tester.tap(find.text('Pin'));
    await tester.pumpAndSettle();

    expect(_order(tester).first, 'Camp crew');
    expect(_pinnedRow(tester, 'Camp crew'), isTrue);
    expect(settings.settings.pinnedChats, [_pin(_camp)]);
  });

  testWidgets('Unpin puts the chat back in its place by arrival', (
    tester,
  ) async {
    final (settings, _) = await _pumpChats(tester, pinned: [_trip]);
    expect(_order(tester).first, 'Desert trip');

    await _longPress(tester, 'Desert trip');
    expect(find.text('Pin'), findsNothing);
    await tester.tap(find.text('Unpin'));
    await tester.pumpAndSettle();

    expect(_order(tester).last, 'Desert trip');
    expect(_pinnedRow(tester, 'Desert trip'), isFalse);
    expect(settings.settings.pinnedChats, isEmpty);
  });

  testWidgets('a 4th pin is refused with a snack bar', (tester) async {
    final (settings, _) = await _pumpChats(
      tester,
      pinned: [_hiking, _camp, _room],
    );

    await _longPress(tester, 'Ana');
    await tester.tap(find.text('Pin'));
    await tester.pumpAndSettle();

    expect(find.text('You can pin up to 3 chats'), findsOneWidget);
    expect(_pinnedRow(tester, 'Ana'), isFalse);
    expect(settings.settings.pinnedChats, hasLength(3));
  });

  testWidgets("pins for chats this radio doesn't have don't count", (
    tester,
  ) async {
    final elsewhere = [
      for (var i = 0; i < 3; i++) 'contact:${'ab' * 31}${'0$i'}',
    ];
    final (settings, _) = await _pumpChats(tester, otherPins: elsewhere);

    await _longPress(tester, 'Ana');
    await tester.tap(find.text('Pin'));
    await tester.pumpAndSettle();

    expect(_order(tester).first, 'Ana');
    expect(settings.settings.pinnedChats, [_pin(_ana), ...elsewhere]);
  });

  testWidgets('a pinned person stays on the list with no messages', (
    tester,
  ) async {
    await _pumpChats(tester);
    expect(find.text('Ben'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await _pumpChats(tester, pinned: [_ben]);

    expect(_order(tester).first, 'Ben');
    expect(_pinnedRow(tester, 'Ben'), isTrue);
  });

  testWidgets('in TRAX mode the trip channel stays above the pins', (
    tester,
  ) async {
    await _pumpChats(tester, pinned: [_hiking], traxOn: true);

    expect(_order(tester).take(2), ['Desert trip', '#hiking']);
  });

  testWidgets('deleting a pinned person drops the pin', (tester) async {
    final (settings, radio) = await _pumpChats(tester, pinned: [_ana]);

    await _longPress(tester, 'Ana');
    await tester.tap(find.text('Delete Contact'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(radio.removed, [_ana]);
    expect(settings.settings.pinnedChats, isEmpty);
  });

  // CLAUDE.md's long-press menus: drag handle, a header, risky rows after a
  // divider, no Cancel row.
  testWidgets('the long-press menus have a header and no Cancel row', (
    tester,
  ) async {
    await _pumpChats(tester);

    await _longPress(tester, 'Camp crew');
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('Camp crew')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Private channel')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Cancel')),
      findsNothing,
    );
    expect(
      find.descendant(of: sheet, matching: find.byType(Divider)),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byType(Divider)).dy,
      lessThan(tester.getTopLeft(find.text('Clear Chat')).dy),
    );
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    await _longPress(tester, 'Club room');
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Room'),
      ),
      findsOneWidget,
    );
    expect(find.text('Cancel'), findsNothing);
  });

  // Owner, 2026-12-02: "Make sure none of these drag handle menus hide
  // behind the ||| 0 <".
  for (final (title, last) in [
    ('Camp crew', 'Delete channel'),
    ('Ana', 'Delete Contact'),
  ]) {
    testWidgets("$title's menu ends above the 3-button bar", (tester) async {
      await _pumpChats(tester);
      await _expectAboveNavBar(tester, title, last);
    });
  }

  test('pins are saved with the settings', () {
    final settings = AppSettings(pinnedChats: ['channel:aa', 'contact:bb']);
    final back = AppSettings.fromJson(settings.toJson());

    expect(back.pinnedChats, ['channel:aa', 'contact:bb']);
    expect(AppSettings.fromJson(const {}).pinnedChats, isEmpty);
  });
}
