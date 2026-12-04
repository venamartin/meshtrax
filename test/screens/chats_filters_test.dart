import 'package:flutter/services.dart';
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
import 'package:meshtrax/services/trax_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/icon_help.dart';

// Owner, 2026-12-03: Chats filters All | Unread and Channels, People, Rooms,
// brought in by a pull down that never marks read, however far it goes, with
// a buzz; kept while one is chosen, gone 30 s after All or after a clear all
// on All; with them in, the full pull marks read, only what's shown; the trip
// channel always stays.

Channel _channel(int index, String name, int seed) => Channel(
  index: index,
  name: name,
  psk: Uint8List.fromList(List.generate(16, (i) => seed + i)),
);

Contact _contact(String name, int type, int seed) => Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => seed + i)),
  name: name,
  type: type,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: _at,
);

final _at = DateTime(2026, 12, 3, 10);
final _hiking = _channel(1, '#hiking', 0x40);
final _camp = _channel(2, 'Camp crew', 0x70);
final _trip = _channel(3, 'Desert trip', 0x90);
final _ben = _contact('Ben', advTypeChat, 0x21);
final _ridge = _contact('Ridge room', advTypeRoom, 0x61);

const _titles = ['#hiking', 'Camp crew', 'Desert trip', 'Ben', 'Ridge room'];

class _Radio extends MeshCoreConnector {
  final unread = <Object, int>{_hiking: 2, _ben: 1};
  final markedRead = <Object>[];

  @override
  bool get isConnected => true;

  @override
  List<Channel> get channels => [_hiking, _camp, _trip];

  @override
  List<Contact> get chatContacts => [_ben, _ridge];

  @override
  int getUnreadCountForChannel(Channel channel) => unread[channel] ?? 0;

  @override
  int getUnreadCountForContact(Contact contact) => unread[contact] ?? 0;

  @override
  int get unreadChatCount => unread.values.where((n) => n > 0).length;

  @override
  void markChatsRead(Iterable<Contact> contacts, Iterable<Channel> channels) {
    markedRead.addAll([...contacts, ...channels]);
    for (final chat in markedRead) {
      unread.remove(chat);
    }
    notifyListeners();
  }

  @override
  ChannelMessage? latestChannelMessage(Channel channel) => ChannelMessage(
    senderKey: null,
    senderName: 'Cy',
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
  Message? latestContactMessage(Contact contact) => Message(
    senderKey: contact.publicKey,
    text: 'See you at camp',
    timestamp: _at.subtract(Duration(minutes: 9 + contact.publicKey[0] % 5)),
    isOutgoing: true,
    status: MessageStatus.sent,
    messageId: contact.name,
  );

  @override
  int latestContactArrivalUs(Contact contact) =>
      latestContactMessage(contact)!.timestamp.microsecondsSinceEpoch;

  @override
  int latestChannelSortUs(Channel channel) =>
      latestChannelMessage(channel)!.timestamp.microsecondsSinceEpoch;
}

class _Trax extends TraxService {
  _Trax(super.connector);

  @override
  bool get isOn => true;

  @override
  Channel? get tripChannel => _trip;
}

Future<_Radio> _pumpChats(
  WidgetTester tester, {
  bool traxOn = false,
  UiViewStateService? view,
}) async {
  final radio = _Radio();
  final trax = traxOn ? _Trax(radio) : null;
  addTearDown(() {
    trax?.dispose();
    radio.dispose();
  });
  // Wide enough for every chip in the test font.
  tester.view.physicalSize = const Size(800, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
        if (trax != null)
          ChangeNotifierProvider<TraxService>.value(value: trax),
        ChangeNotifierProvider.value(value: AppSettingsService()),
        ChangeNotifierProvider.value(value: view ?? UiViewStateService()),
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
  return radio;
}

/// The chats the list shows.
Set<String> _shown(WidgetTester tester) => {
  for (final title in _titles)
    if (find.text(title).evaluate().isNotEmpty) title,
};

bool _filtersShow(WidgetTester tester) =>
    find.text('Unread').hitTestable().evaluate().isNotEmpty;

/// A pull down from the top of the list, as a [share] of the finger's travel
/// that asks to mark read: a quarter of the list's height once the filters are
/// in, made a quarter longer by the heavier pull. The filters come in at 64%.
/// A test drag's first 20 dp only start it.
Future<void> _pull(WidgetTester tester, double share) async {
  final list = tester.getSize(find.byType(RefreshIndicator)).height;
  final asks = (list - 52) / 4 / 0.8;
  await tester.drag(
    find.text('Camp crew'),
    Offset(0, share * asks + kDragSlopDefault),
  );
  await tester.pumpAndSettle();
}

/// The buzzes the app asks the phone for.
List<String> _haptics(WidgetTester tester) {
  final haptics = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') {
      haptics.add(call.arguments as String);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return haptics;
}

Future<void> _tap(WidgetTester tester, String chip) async {
  await tester.tap(find.widgetWithText(ChoiceChip, chip));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({LocationButtonNote.prefKey: true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('a pull down shows the filters with a buzz; '
      'they go 30 s after All', (tester) async {
    final haptics = _haptics(tester);
    await _pumpChats(tester);
    expect(_filtersShow(tester), isFalse);

    await _pull(tester, 0.5);
    expect(_filtersShow(tester), isFalse);
    expect(haptics, isEmpty);

    await _pull(tester, 0.9);
    expect(_filtersShow(tester), isTrue);
    expect(find.byType(AlertDialog), findsNothing);
    expect(haptics, ['HapticFeedbackType.lightImpact']);

    await _tap(tester, 'Unread');
    expect(_shown(tester), {'#hiking', 'Ben'});
    await tester.drag(find.text('Ben'), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(_filtersShow(tester), isTrue);

    await _tap(tester, 'All');
    expect(_shown(tester), _titles.toSet());
    await tester.pump(const Duration(seconds: 29));
    await tester.pumpAndSettle();
    expect(_filtersShow(tester), isTrue);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(_filtersShow(tester), isFalse);
  });

  testWidgets('left on All after the pull, the filters go after 30 s, '
      'and hidden no screen reader finds them', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pumpChats(tester);
    expect(find.bySemanticsLabel('Unread'), findsNothing);

    await _pull(tester, 0.9);
    expect(_filtersShow(tester), isTrue);
    expect(find.bySemanticsLabel('Unread'), findsOneWidget);

    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(_filtersShow(tester), isFalse);
    expect(find.bySemanticsLabel('Unread'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a pull that brings the filters in never marks read, however '
      'long; the next pull does, and on All the filters go with it', (
    tester,
  ) async {
    final haptics = _haptics(tester);
    final radio = await _pumpChats(tester);

    await tester.drag(find.text('Camp crew'), const Offset(0, 600));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
    expect(_filtersShow(tester), isTrue);
    expect(haptics, hasLength(1));

    await tester.drag(find.text('Camp crew'), const Offset(0, 450));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mark 2 chats as read?'), findsOneWidget);
    await tester.tap(find.text('Mark read'));
    await tester.pumpAndSettle();
    expect(radio.unread, isEmpty);
    expect(find.text('Unread'), findsNothing);
    expect(haptics, hasLength(1));

    // Gone again, the filters come back first.
    await tester.drag(find.text('Camp crew'), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(_filtersShow(tester), isTrue);
  });

  testWidgets('a kind narrows the list; tapped again it clears', (
    tester,
  ) async {
    await _pumpChats(tester);
    await _pull(tester, 0.9);

    await _tap(tester, 'Rooms');
    expect(_shown(tester), {'Ridge room'});
    await _tap(tester, 'People');
    expect(_shown(tester), {'Ben'});
    await _tap(tester, 'Channels');
    expect(_shown(tester), {'#hiking', 'Camp crew', 'Desert trip'});
    await _tap(tester, 'Unread');
    expect(_shown(tester), {'#hiking'});

    await _tap(tester, 'Channels');
    expect(_shown(tester), {'#hiking', 'Ben'});
    expect(_filtersShow(tester), isTrue);
  });

  // Field, 2026-12-03: a filter chosen, then the Map tab and back to Chats,
  // and the filters were gone.
  testWidgets('a filter chosen stays when the map hands back to Chats', (
    tester,
  ) async {
    final view = UiViewStateService();
    await _pumpChats(tester, view: view);
    await _pull(tester, 0.9);
    await _tap(tester, 'Rooms');
    expect(_shown(tester), {'Ridge room'});

    // The map takes Chats' place and gives it back: Chats is built anew.
    await tester.pumpWidget(const SizedBox());
    await _pumpChats(tester, view: view);
    expect(_filtersShow(tester), isTrue);
    expect(_shown(tester), {'Ridge room'});

    // Back on All, the next Chats starts on All with the filters away.
    await _tap(tester, 'Rooms');
    await tester.pumpWidget(const SizedBox());
    await _pumpChats(tester, view: view);
    expect(_shown(tester), containsAll(['Ridge room', 'Ben', 'Camp crew']));
    expect(_filtersShow(tester), isFalse);
  });

  testWidgets('under Unread a chat read stays until the filter changes', (
    tester,
  ) async {
    final radio = await _pumpChats(tester);
    await _pull(tester, 0.9);
    await _tap(tester, 'Unread');

    radio.unread.remove(_hiking);
    radio.notifyListeners();
    await tester.pumpAndSettle();
    expect(_shown(tester), {'#hiking', 'Ben'});

    await _tap(tester, 'Channels');
    expect(_shown(tester), isEmpty);
    expect(find.text('No unread channels'), findsOneWidget);

    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(_shown(tester), _titles.toSet());
    expect(_filtersShow(tester), isTrue);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(_filtersShow(tester), isFalse);
  });

  testWidgets('the full pull under a filter marks only the chats shown read', (
    tester,
  ) async {
    final radio = await _pumpChats(tester);
    await _pull(tester, 0.9);
    await _tap(tester, 'People');

    await tester.drag(find.text('Ben'), const Offset(0, 400));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mark the 1 chat shown as read?'), findsOneWidget);
    await tester.tap(find.text('Mark read'));
    await tester.pumpAndSettle();

    expect(radio.markedRead, [_ben]);
    expect(radio.unread, {_hiking: 2});
    expect(_filtersShow(tester), isTrue);
  });

  testWidgets('in TRAX mode the trip channel stays whatever the filter', (
    tester,
  ) async {
    await _pumpChats(tester, traxOn: true);
    await _pull(tester, 0.9);

    await _tap(tester, 'Rooms');
    expect(_shown(tester), {'Desert trip', 'Ridge room'});
    await _tap(tester, 'Unread');
    expect(_shown(tester), {'Desert trip'});
    expect(find.text('No unread rooms'), findsOneWidget);
  });

  testWidgets('on iOS too the filters come in and only the next pull asks', (
    tester,
  ) async {
    await _pumpChats(tester);

    // Little by little: past the top an iOS pull has friction.
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Camp crew')),
    );
    await gesture.moveBy(const Offset(0, kDragSlopDefault));
    // Hidden, the filters aren't built at all.
    bool comingIn() => find.text('Unread').evaluate().isNotEmpty;
    for (var i = 0; i < 200 && !comingIn(); i++) {
      await gesture.moveBy(const Offset(0, 4));
      await tester.pump();
    }
    expect(comingIn(), isTrue);
    // On iOS letting go anywhere past a sixth would ask: this pull doesn't.
    for (var i = 0; i < 100; i++) {
      await gesture.moveBy(const Offset(0, 4));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(_filtersShow(tester), isTrue);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.drag(find.text('Camp crew'), const Offset(0, 600));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mark 2 chats as read?'), findsOneWidget);
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('a desktop shows the filters without a pull', (tester) async {
    await _pumpChats(tester);
    expect(_filtersShow(tester), isTrue);

    await _tap(tester, 'Unread');
    await _tap(tester, 'All');
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(_filtersShow(tester), isTrue);
  }, variant: const TargetPlatformVariant({TargetPlatform.linux}));
}
