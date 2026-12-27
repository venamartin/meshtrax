import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_graph/path_graph.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/screens/path_graph_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/path_graph/path_graph_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';

class _Connector extends MeshCoreConnector {
  @override
  String get selfPublicKeyHex => 'ab' * 32;

  @override
  int get pathHashByteWidth => 2;

  @override
  List<Contact> get contacts => const [];

  @override
  List<Contact> get allContacts => const [];
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    AppDatabase.useInMemoryForTesting();
  });

  // Review, 2026-12-22: a repeater whose key was cut short (a backup edited
  // by hand) broke its sheet.
  testWidgets("a repeater's sheet shows a key shorter than 12 characters", (
    tester,
  ) async {
    late PathGraphService service;
    late AppSettingsService settings;
    final connector = _Connector();
    await tester.runAsync(() async {
      settings = AppSettingsService();
      await settings.loadSettings();
      service = PathGraphService();
      await service.start(connector, database: NativeDatabase.memory());
      final graph = service.graph!
        ..setRadioIdentity('ab' * 32, 2)
        ..ingestNode('C882', name: 'WHITE_WHALE', pubkey: 'c88201');
      graph.observeDiscoverResults([
        const DiscoverResponse(repeaterHash: 'C882', uplinkSnr: 11, rxSnr: 12),
      ]);
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 6000);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: connector),
          ChangeNotifierProvider<PathGraphService>.value(value: service),
          ChangeNotifierProvider<AppSettingsService>.value(value: settings),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const PathGraphScreen(),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('C882'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('C88201'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.runAsync(() => service.stop());
  });
}
