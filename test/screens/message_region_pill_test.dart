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
import 'package:meshtrax/screens/channel_chat_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

// A message that came in a region says which beside the sender's name: the
// region's name, or "?" for one the app has no name for. One that came with
// no region says nothing.
class _Radio extends MeshCoreConnector {
  _Radio(this.rows);
  final List<ChannelMessage> rows;

  @override
  bool get isConnected => true;

  @override
  Stream<List<ChannelMessage>> watchChannelMessages(
    Channel channel, {
    int limit = 200,
  }) => Stream.value(rows);
}

ChannelMessage _from(String sender, {int? regionCode, String? region}) =>
    ChannelMessage(
      senderName: sender,
      text: 'hello from $sender',
      timestamp: DateTime.now(),
      isOutgoing: false,
      status: ChannelMessageStatus.sent,
      channelIndex: 1,
      messageId: sender,
      regionCode: regionCode,
      region: region,
    );

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('the region shows beside the sender, "?" when unnamed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(
            value: _Radio([
              _from('Ann', regionCode: 0x1A2B, region: 'centralcoast'),
              _from('Bob', regionCode: 0x3C4D),
              _from('Cy'),
            ]),
          ),
          ChangeNotifierProvider.value(value: AppSettingsService()),
          ChangeNotifierProvider.value(value: UiViewStateService()),
          ChangeNotifierProvider.value(value: ChatTextScaleService()),
          ChangeNotifierProvider.value(value: PathGraphService()),
          ChangeNotifierProvider.value(value: MessageRetryService()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: ChannelChatScreen(
            channel: Channel(index: 1, name: '#trip', psk: Uint8List(16)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Finder inRowOf(String sender, String text) => find.descendant(
      of: find
          .ancestor(of: find.text(sender), matching: find.byType(Row))
          .first,
      matching: find.text(text),
    );
    expect(inRowOf('Ann', 'centralcoast'), findsOneWidget);
    expect(inRowOf('Bob', '?'), findsOneWidget);
    expect(find.text('centralcoast'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);

    // Each tag starts with the app's region icon, so "?" can't pass for
    // anything else; a message with no region has no tag.
    for (final text in ['centralcoast', '?']) {
      expect(
        find.descendant(
          of: find
              .ancestor(of: find.text(text), matching: find.byType(Row))
              .first,
          matching: find.byIcon(Icons.hexagon_outlined),
        ),
        findsOneWidget,
      );
    }
    expect(find.byIcon(Icons.hexagon_outlined), findsNWidgets(2));
  });
}
