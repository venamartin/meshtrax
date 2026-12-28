import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/screens/chats_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

Channel _unnamed(int index) => Channel(
  index: index,
  name: '',
  psk: Uint8List.fromList(List.generate(16, (i) => 0x40 * index + i)),
);

final _quiet = _unnamed(2);
final _busy = _unnamed(3);

/// Two unnamed channels: one with no messages yet, one with a message.
class _Radio extends MeshCoreConnector {
  @override
  bool get isConnected => true;

  @override
  List<Channel> get channels => [_quiet, _busy];

  @override
  ChannelMessage? latestChannelMessage(Channel channel) => channel == _busy
      ? ChannelMessage(
          senderKey: null,
          senderName: 'Ana',
          text: 'Road is clear',
          timestamp: DateTime(2026, 12, 27, 10),
          isOutgoing: false,
          status: ChannelMessageStatus.sent,
          channelIndex: channel.index,
          messageId: 'a1',
        )
      : null;

  @override
  ChannelMessage? newestUnreadChannelMessage(Channel channel) => null;

  @override
  int latestChannelSortUs(Channel channel) =>
      latestChannelMessage(channel)?.timestamp.microsecondsSinceEpoch ?? 0;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('an unnamed channel is numbered in the app language', (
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
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: const ChatsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kanal 2'), findsOneWidget);
    expect(find.text('Kanal 3'), findsOneWidget);
  });
}
