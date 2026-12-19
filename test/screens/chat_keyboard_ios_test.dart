import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/screens/channel_chat_screen.dart';
import 'package:meshtrax/screens/chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/app_scroll_behavior.dart';

// iPhone users, 2026-12: the keyboard did not go when they swiped down, and
// in a chat Return adds a line, so nothing closed it.
final _start = DateTime(2026, 12, 17, 8);
final _peerKey = Uint8List.fromList(List.generate(32, (i) => 0x5B + i));

class _Radio extends MeshCoreConnector {
  _Radio(this.count);

  final int count;

  @override
  bool get isConnected => true;

  @override
  List<Channel> get channels => const [];

  @override
  Stream<List<ChannelMessage>> watchChannelMessages(
    Channel channel, {
    int limit = 200,
  }) => Stream.value([
    for (var i = 0; i < count; i++)
      ChannelMessage(
        senderName: 'Ridge Walker',
        text: 'post $i',
        timestamp: _start.add(Duration(minutes: i)),
        isOutgoing: false,
        status: ChannelMessageStatus.sent,
        channelIndex: 1,
        messageId: 'p$i',
      ),
  ]);

  @override
  Stream<List<Message>> watchConversation(Contact contact, {int limit = 200}) =>
      Stream.value([
        for (var i = 0; i < count; i++)
          Message(
            senderKey: _peerKey,
            text: 'dm $i',
            timestamp: _start.add(Duration(minutes: i)),
            isOutgoing: false,
            status: MessageStatus.sent,
            messageId: 'd$i',
          ),
      ]);
}

Uint8List _contactFrame(String name) {
  final w = BytesBuilder();
  w.addByte(respCodeContact);
  w.add(_peerKey);
  w.addByte(advTypeChat);
  w.addByte(0);
  w.addByte(0xFF);
  w.add(Uint8List(maxPathSize));
  final nameBytes = Uint8List(maxNameSize);
  nameBytes.setRange(0, name.length, name.codeUnits);
  w.add(nameBytes);
  w.add(Uint8List.fromList([1, 0, 0, 0]));
  w.add(Uint8List(8));
  return w.toBytes();
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

/// Opens the chat, as the app does, and puts the keyboard up in its
/// composer. Returns the composer's focus.
Future<FocusNode> _open(
  WidgetTester tester, {
  bool dm = false,
  int count = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final radio = _Radio(count);
  addTearDown(radio.dispose);
  if (dm) radio.handleFrameForTest(_contactFrame('Ridge'));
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
        scrollBehavior: const AppScrollBehavior(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: dm
            ? ChatScreen(contact: radio.contacts.single)
            : ChannelChatScreen(
                channel: Channel(index: 1, name: '#test', psk: Uint8List(16)),
              ),
      ),
    ),
  );
  await _settle(tester);
  final composer = find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.hintText == 'Type a message...',
  );
  await tester.showKeyboard(composer);
  await _settle(tester);
  final focus = tester
      .widget<EditableText>(
        find.descendant(of: composer, matching: find.byType(EditableText)),
      )
      .focusNode;
  expect(focus.hasFocus, isTrue);
  return focus;
}

/// A tap on the empty top of the message area. The chat's double tap (text
/// size back to normal) holds a single tap until its time is up.
Future<void> _tapMessageArea(WidgetTester tester) async {
  final area = tester.getRect(find.byType(ScrollablePositionedList));
  await tester.tapAt(area.topCenter + const Offset(0, 24));
  await tester.pump(kDoubleTapTimeout + const Duration(milliseconds: 50));
  await _settle(tester);
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  // As in iMessage and WhatsApp: a tap leaves the keyboard, a swipe closes it.
  testWidgets('iOS: a tap on the messages leaves the keyboard up', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final focus = await _open(tester);
    await _tapMessageArea(tester);
    expect(focus.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final dm in [false, true]) {
    for (final count in [1, 40]) {
      testWidgets('iOS: a swipe down closes it (${dm ? 'DM' : 'channel'}, '
          '${count == 1 ? 'one message' : '$count messages'})', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        final focus = await _open(tester, dm: dm, count: count);
        await tester.drag(
          find.byType(ScrollablePositionedList),
          const Offset(0, 300),
        );
        await _settle(tester);
        expect(focus.hasFocus, isFalse);
        debugDefaultTargetPlatformOverride = null;
      });
    }
  }

  testWidgets('iOS: the swipe that closes the keyboard leaves the messages '
      'where they are, and the next one scrolls', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final focus = await _open(tester, count: 40);
    final newest = find.text('post 39');
    final before = tester.getTopLeft(newest);
    await tester.fling(
      find.byType(ScrollablePositionedList),
      const Offset(0, 300),
      2000,
    );
    await _settle(tester);
    expect(focus.hasFocus, isFalse);
    expect(tester.getTopLeft(newest), before);

    await tester.fling(
      find.byType(ScrollablePositionedList),
      const Offset(0, 300),
      2000,
    );
    await _settle(tester);
    expect(newest, findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('iOS: a swipe up scrolls and keeps the keyboard', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final focus = await _open(tester, count: 40);
    final list = find.byType(ScrollablePositionedList);
    await tester.fling(list, const Offset(0, 300), 2000);
    await _settle(tester);
    await tester.fling(list, const Offset(0, 300), 2000);
    await _settle(tester);
    expect(find.text('post 39'), findsNothing);
    await tester.showKeyboard(
      find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == 'Type a message...',
      ),
    );
    await _settle(tester);

    await tester.fling(list, const Offset(0, -300), 2000);
    await _settle(tester);
    expect(focus.hasFocus, isTrue);
    expect(find.text('post 39'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Android: a swipe leaves the keyboard up', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final focus = await _open(tester, count: 40);
    await tester.drag(
      find.byType(ScrollablePositionedList),
      const Offset(0, 300),
    );
    await _settle(tester);
    expect(focus.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    debugDefaultTargetPlatformOverride = null;
  });
}
