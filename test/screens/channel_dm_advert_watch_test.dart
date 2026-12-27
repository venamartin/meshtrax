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
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/screens/channel_chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

// A DM to a channel sender whose key isn't known yet waits for their advert;
// when it comes, a snackbar offers the DM.
class _Radio extends MeshCoreConnector {
  final posts = StreamController<List<ChannelMessage>>.broadcast();
  List<Contact> heard = const [];

  @override
  bool get isConnected => true;

  @override
  List<Contact> get contacts => const [];

  @override
  List<Contact> get discoveredContacts => heard;

  @override
  Stream<List<ChannelMessage>> watchChannelMessages(
    Channel channel, {
    int limit = 200,
  }) => posts.stream;

  @override
  int getUnreadCountForChannelIndex(int channelIndex) => 0;

  @override
  Future<ChannelMessage?> oldestUnreadChannelMessage(
    Channel channel,
    int count,
  ) async => null;

  @override
  void setActiveChannel(int? channelIndex) {}
}

final _channel = Channel(index: 1, name: '#hike', psk: Uint8List(16));

final _ann = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x41 + i)),
  name: 'Ann',
  type: advTypeChat,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2026, 12, 22, 9),
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  // Review, 2026-12-22: the snackbar outlives the chat; its DM, tapped from
  // the chat list, looked for the closed chat's place.
  testWidgets("the advert's DM, tapped after the chat closed, does nothing", (
    tester,
  ) async {
    final radio = _Radio();
    addTearDown(radio.posts.close);
    addTearDown(radio.dispose);
    final navigator = GlobalKey<NavigatorState>();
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
          navigatorKey: navigator,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(body: Text('chats')),
        ),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute(builder: (_) => ChannelChatScreen(channel: _channel)),
    );
    await tester.pumpAndSettle();
    radio.posts.add([
      ChannelMessage(
        senderKey: null,
        senderName: 'Ann',
        text: 'anyone on the ridge?',
        timestamp: DateTime(2026, 12, 22, 10),
        isOutgoing: false,
        status: ChannelMessageStatus.sent,
        channelIndex: 1,
        messageId: 'p1',
      ),
    ]);
    await tester.pumpAndSettle();

    final mouse = await tester.startGesture(
      tester.getCenter(find.text('anyone on the ridge?')),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await mouse.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Direct Message'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ask in channel'));
    await tester.pumpAndSettle();

    radio.heard = [_ann];
    radio.notifyListeners();
    // After the "Watching" snackbar.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Ann is now reachable'), findsOneWidget);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('chats'), findsOneWidget);
    await tester.tap(find.text('DM'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(BottomSheet), findsNothing);
  });
}
