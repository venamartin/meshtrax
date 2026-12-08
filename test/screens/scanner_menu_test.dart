import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/helpers/trex_icon.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/app_debug_log_screen.dart';
import 'package:meshtrax/screens/scanner_screen.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoRadio extends MeshCoreConnector {
  @override
  MeshCoreConnectionState get state => MeshCoreConnectionState.disconnected;
}

void main() {
  // The only way into TREX with no radio connected.
  testWidgets("TREX is in the first screen's menu, right under Map", (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: _NoRadio()),
          ChangeNotifierProvider<AppSettingsService>(
            create: (_) => AppSettingsService(),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScannerScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    final map = find.widgetWithText(PopupMenuItem<void>, 'Map');
    final trex = find.widgetWithText(PopupMenuItem<void>, 'TREX');
    expect(tester.getRect(trex).top, tester.getRect(map).bottom);
    expect(
      find.descendant(of: trex, matching: find.byIcon(trexIcon)),
      findsOneWidget,
    );

    // ScannerScreen's dispose schedules work that debounces a notify.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 60));
  });

  // 2026-12-08: a radio that wouldn't connect on someone's Android phone,
  // and no way to turn the log on, since that needed a connected radio.
  testWidgets('the debug log can be turned on and read with no radio', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'terms_accepted_v1': true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    final settings = AppSettingsService();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: _NoRadio()),
          ChangeNotifierProvider<AppSettingsService>.value(value: settings),
          ChangeNotifierProvider(create: (_) => AppDebugLogService()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ScannerScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(settings.settings.appDebugLogEnabled, isFalse);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App Debug Logging'));
    await tester.pumpAndSettle();
    expect(settings.settings.appDebugLogEnabled, isTrue);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('App Debug Log'));
    await tester.pumpAndSettle();
    expect(find.byType(AppDebugLogScreen), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 60));
  });
}
