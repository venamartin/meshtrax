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
import 'package:meshtrax/widgets/message_text.dart';

// A geo: link with a malformed % escape is plain text, in the Chats list and
// in a bubble.
const _channelText = 'nice view geo:0,0?q=%';
const _dmText = 'geo:1,1?q=%zz';

final _public = Channel(
  index: 0,
  name: 'Public',
  psk: Uint8List.fromList(List.generate(16, (i) => 0x40 + i)),
);
final _at = DateTime(2026, 12, 20, 10);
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
  List<Channel> get channels => [_public];

  @override
  ChannelMessage? latestChannelMessage(Channel channel) => ChannelMessage(
    senderKey: null,
    senderName: 'Ana',
    text: _channelText,
    timestamp: _at,
    isOutgoing: false,
    status: ChannelMessageStatus.sent,
    channelIndex: channel.index,
    messageId: 'p1',
  );

  @override
  ChannelMessage? newestUnreadChannelMessage(Channel channel) => null;

  @override
  List<Contact> get chatContacts => [_ben];

  @override
  Message? latestContactMessage(Contact contact) => Message(
    senderKey: contact.publicKey,
    text: _dmText,
    timestamp: _at.subtract(const Duration(minutes: 1)),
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

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('the Chats list draws a malformed geo: link as text', (
    tester,
  ) async {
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

    expect(tester.takeException(), isNull);
    expect(find.text('Public'), findsOne);
    expect(find.text('Ben'), findsOne);
    expect(find.text(_channelText), findsOne);
    expect(find.text(_dmText), findsOne);
  });

  testWidgets('a bubble draws a malformed geo: link as text', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppSettingsService(),
        child: const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                MessageText(text: _channelText, style: TextStyle()),
                MessageText(text: _dmText, style: TextStyle()),
              ],
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(MessageText), findsNWidgets(2));
    expect(find.textContaining('nice view', findRichText: true), findsOne);
  });
}
