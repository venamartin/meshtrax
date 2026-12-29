import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/screens/settings_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/notification_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Radio extends MeshCoreConnector {
  bool connected = true;

  @override
  bool get isConnected => connected;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
    PackageInfo.setMockInitialValues(
      appName: 'MeshTrax',
      packageName: 'test',
      version: '1',
      buildNumber: '1',
      buildSignature: '',
    );
    NotificationService().setLocale(const Locale('de'));
    addTearDown(() => NotificationService().setLocale(const Locale('en')));
  });

  Future<_Radio> showSettingsInGerman(WidgetTester tester) async {
    final radio = _Radio();
    addTearDown(radio.dispose);
    tester.view.physicalSize = const Size(412, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider.value(value: AppSettingsService()),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(0.5)),
            child: child!,
          ),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pump();
    addTearDown(() => tester.pump(const Duration(minutes: 1)));
    return radio;
  }

  testWidgets('a backup warns and reports in the app language', (tester) async {
    final radio = await showSettingsInGerman(tester);

    await tester.tap(find.text('Dieses Funkgerät sichern'));
    await tester.pumpAndSettle();
    expect(find.text('Dieses Funkgerät sichern?'), findsOneWidget);
    expect(
      find.textContaining('den privaten Schlüssel des Funkgeräts'),
      findsOneWidget,
    );

    radio.connected = false;
    await tester.tap(find.text('Sichern'));
    await tester.pump();
    await tester.pump();

    expect(
      find.text(
        'Sicherung fehlgeschlagen: Sicherung abgebrochen: '
        'Das Funkgerät ist nicht verbunden',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Bad state'), findsNothing);
  });

  testWidgets('Path Hash Size, routes and Purge are in the app language', (
    tester,
  ) async {
    await showSettingsInGerman(tester);

    await tester.tap(find.text('Pfad-Hash-Größe'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Anzahl Bytes pro Hop'), findsOneWidget);
    expect(find.text('1 Byte'), findsOneWidget);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Alle Routen vergessen'));
    await tester.pump();
    expect(
      find.text('Das Funkgerät hat keine gelernten Routen.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Kontakte bereinigen'));
    await tester.pumpAndSettle();
    expect(find.text('Favoriten einbeziehen'), findsOneWidget);
    expect(find.text('Abbrechen'), findsOneWidget);
    expect(find.text('Bereinigen'), findsOneWidget);
  });
}
