import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/chats_screen.dart';
import 'package:meshtrax/screens/scanner_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  MeshCoreConnectionState now = MeshCoreConnectionState.disconnected;

  @override
  MeshCoreConnectionState get state => now;

  @override
  bool get isConnected => now == MeshCoreConnectionState.connected;

  void comeOnline() {
    now = MeshCoreConnectionState.connected;
    notifyListeners();
  }
}

// Review, 2026-12-22: the radio connected while the map was open over the
// first screen, and back on it the app waited for the connector's next news,
// up to tens of seconds, before it moved on to Chats.
void main() {
  setUp(() async {
    // The first launch's terms are accepted: their dialog is not on top.
    SharedPreferences.setMockInitialValues({'terms_accepted_v1': true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  testWidgets('back on the first screen, a radio that connected meanwhile '
      'moves on to Chats at once', (tester) async {
    final radio = _Radio();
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
          navigatorObservers: [NotificationService.routeObserver],
          home: const ScannerScreen(),
        ),
      ),
    );
    await tester.pump();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('the map')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    radio.comeOnline();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('the map'), findsOneWidget, reason: 'it stays open');
    expect(find.byType(ChatsScreen), findsNothing);

    navigator.pop();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(ChatsScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 60));
  });
}
