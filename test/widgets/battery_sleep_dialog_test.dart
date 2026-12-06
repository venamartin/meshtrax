import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/battery_sleep_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/battery_sleep_dialog.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    settings = AppSettingsService();
    await settings.loadSettings();
    BatterySleepService.shouldWarnForTest = true;
    resetBatterySleepWarningForTest();
  });

  tearDown(() => BatterySleepService.shouldWarnForTest = null);

  /// A screen that asks as it opens, as the Chats screen does.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            key: UniqueKey(),
            builder: (context) {
              showBatterySleepWarningIfNeeded(context);
              return const Scaffold();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // Owner, 2026-12-05: it came up at every switch from the map to Chats,
  // which opens the Chats screen anew.
  testWidgets('Keep MeshTrax running asks once each time the app starts', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Keep MeshTrax running'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    await open(tester);
    expect(
      find.text('Keep MeshTrax running'),
      findsNothing,
      reason: 'the screen opened again in the same run of the app',
    );

    // The app starts again.
    resetBatterySleepWarningForTest();
    await open(tester);
    expect(find.text('Keep MeshTrax running'), findsOneWidget);
  });
}
