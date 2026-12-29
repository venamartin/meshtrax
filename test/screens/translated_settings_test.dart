import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/screens/app_settings_screen.dart';
import 'package:meshtrax/screens/scanner_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/chat_text_scale_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

class _NoDownloads implements PackDownloader {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoRadio extends MeshCoreConnector {
  @override
  MeshCoreConnectionState get state => MeshCoreConnectionState.disconnected;
}

Widget _inGerman(Widget home) => MaterialApp(
  locale: const Locale('de'),
  localizationsDelegates: appLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  late Directory tmp;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'terms_accepted_v1': true});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = await Directory.systemTemp.createTemp('translated_settings');
  });
  tearDown(() => tmp.delete(recursive: true));

  testWidgets('App settings cards are in the app language', (tester) async {
    tester.view.physicalSize = const Size(412, 8000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MeshCoreConnector()),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
          ChangeNotifierProvider(create: (_) => ChatTextScaleService()),
          ChangeNotifierProvider(create: (_) => UiViewStateService()),
          ChangeNotifierProvider(
            create: (_) => MapPacksService(
              manager: PackManager(Directory('${tmp.path}/packs')),
              downloader: _NoDownloads(),
              cacheDir: tmp,
            ),
          ),
        ],
        child: _inGerman(const AppSettingsScreen()),
      ),
    );
    await tester.pump();

    for (final text in [
      'Nutzungsbedingungen',
      'Verbindung',
      'Beim Start automatisch verbinden',
      'Beim Chatten automatisch als Favorit markieren',
      'GIFs im Chat',
      'GIFs als Links senden',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets("the first screen's menu offers auto-connect in the app "
      'language', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: _NoRadio()),
          ChangeNotifierProvider(create: (_) => AppSettingsService()),
        ],
        child: _inGerman(const ScannerScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    expect(find.text('Beim Start automatisch verbinden'), findsOneWidget);

    // ScannerScreen's dispose schedules work that debounces a notify.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 60));
  });
}
