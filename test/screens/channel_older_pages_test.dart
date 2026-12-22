import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/screens/channel_chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The channel chat watches the newest rows and asks for 200 more when the
// reader nears the top of the list.
class _Radio extends MeshCoreConnector {
  List<ChannelMessage> rows = const [];
  final limits = <int>[];

  @override
  bool get isConnected => true;

  @override
  Stream<List<ChannelMessage>> watchChannelMessages(
    Channel channel, {
    int limit = 200,
  }) async* {
    limits.add(limit);
    yield rows.length > limit ? rows.sublist(rows.length - limit) : rows;
  }

  @override
  Future<ChannelMessage?> oldestUnreadChannelMessage(
    Channel channel,
    int count,
  ) async => null;
}

ChannelMessage _post(int i) => ChannelMessage(
  senderKey: null,
  senderName: i % 10 == 0 ? 'Bob' : 'Ann',
  text: 'post $i',
  timestamp: DateTime(2026, 12, 22, 8).add(Duration(minutes: i)),
  isOutgoing: false,
  status: ChannelMessageStatus.sent,
  channelIndex: 1,
  messageId: 'p$i',
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  // Review, 2026-12-22: with a blocked sender's posts among the newest 200
  // the list shows fewer rows than it watches, and the top was never near
  // enough to ask for more.
  testWidgets('older posts load with a blocked sender among the newest', (
    tester,
  ) async {
    final radio = _Radio()..rows = [for (var i = 0; i < 500; i++) _post(i)];
    final settings = AppSettingsService();
    await settings.blockSender('Bob');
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
          home: ChannelChatScreen(
            channel: Channel(index: 1, name: '#test', psk: Uint8List(16)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(radio.limits, [200]);

    for (var i = 0; i < 40 && radio.limits.length < 2; i++) {
      await tester.drag(
        find.byType(ScrollablePositionedList),
        const Offset(0, 3000),
      );
      await tester.pumpAndSettle();
    }
    expect(radio.limits, [200, 400]);
  });

  testWidgets('older posts load when every post of the window is blocked',
      (tester) async {
    final radio = _Radio()
      ..rows = [
        for (var i = 0; i < 500; i++)
          i < 250 ? _post(i * 10 + 1) : _post(i * 10),
      ];
    final settings = AppSettingsService();
    await settings.blockSender('Bob');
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
          home: ChannelChatScreen(
            channel: Channel(index: 1, name: '#test', psk: Uint8List(16)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(radio.limits, [200, 400]);
  });
}
