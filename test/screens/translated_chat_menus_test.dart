import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/models/message.dart';
import 'package:meshtrax/screens/channel_chat_screen.dart';
import 'package:meshtrax/screens/chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

class _Radio extends MeshCoreConnector {
  final posts = StreamController<List<ChannelMessage>>.broadcast();
  List<Message> room = const [];

  @override
  bool get isConnected => true;

  @override
  Stream<List<ChannelMessage>> watchChannelMessages(
    Channel channel, {
    int limit = 200,
  }) => posts.stream;

  @override
  Stream<List<Message>> watchConversation(Contact contact, {int limit = 200}) =>
      Stream.value(room);
}

final _start = DateTime(2026, 12, 27, 8);
final _roomKey = Uint8List.fromList(List.generate(32, (i) => 0x40 + i));
final _authorKey = Uint8List.fromList(List.generate(32, (i) => 0x60 + i));

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  /// The message's menu, as a right-click opens it: the tests run on a
  /// desktop, where a long press on the text selects it.
  Future<void> menuOf(WidgetTester tester, String text) async {
    final mouse = await tester.startGesture(
      tester.getCenter(find.text(text)),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await mouse.up();
    await tester.pumpAndSettle();
  }

  Future<_Radio> pump(WidgetTester tester, Widget screen, _Radio radio) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(radio.posts.close);
    addTearDown(radio.dispose);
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
          navigatorObservers: [NotificationService.routeObserver],
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: screen,
        ),
      ),
    );
    await tester.pump();
    return radio;
  }

  testWidgets("a channel post's Report and Block are in the app language", (
    tester,
  ) async {
    final radio = await pump(
      tester,
      ChannelChatScreen(
        channel: Channel(index: 1, name: '#test', psk: Uint8List(16)),
      ),
      _Radio(),
    );
    radio.posts.add([
      ChannelMessage(
        senderKey: null,
        senderName: 'Ann',
        text: 'hello there',
        timestamp: _start,
        isOutgoing: false,
        status: ChannelMessageStatus.sent,
        channelIndex: 1,
        messageId: 'p1',
      ),
    ]);
    await tester.pumpAndSettle();

    await menuOf(tester, 'hello there');
    expect(find.text('Melden'), findsOneWidget);
    await tester.tap(find.text('Ann blockieren'));
    await tester.pump();

    expect(find.text('Ann blockiert'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("a room post from someone unknown is named and reported in the "
      'app language', (tester) async {
    final room = Contact(
      publicKey: _roomKey,
      name: 'Room',
      type: advTypeRoom,
      pathLength: -1,
      path: Uint8List(0),
      pathHashSize: 1,
      lastSeen: _start,
    );
    await pump(
      tester,
      ChatScreen(contact: room),
      _Radio()
        ..room = [
          Message(
            senderKey: _roomKey,
            text: 'room post',
            timestamp: _start,
            isOutgoing: false,
            status: MessageStatus.sent,
            messageId: 'r1',
            fourByteRoomContactKey: _authorKey.sublist(0, 4),
          ),
        ],
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Unbekannt ['), findsWidgets);
    await menuOf(tester, 'room post');
    expect(find.text('Melden'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
