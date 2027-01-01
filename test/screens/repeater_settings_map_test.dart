import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/contact.dart';
import 'package:meshtrax/screens/repeater_settings_screen.dart';
import 'package:meshtrax/services/app_debug_log_service.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/app_map.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import '../helpers/cli_node_fakes.dart';
import '../helpers/map_fakes.dart';

// Owner, 2027-01-01: "Have a map selection for the gps position of a
// repeater", as a radio without GPS has for its own.

class _Downloads implements PackDownloader {
  @override
  Stream<PackDownload> get updates => const Stream.empty();
  @override
  List<PackDownload> get downloads => const [];
  @override
  Future<void> start(DownloadItem item) async {}
  @override
  Future<void> pause(String packId) async {}
  @override
  Future<void> resume(String packId) async {}
  @override
  Future<void> cancel(String packId) async {}
  @override
  Future<void> finish(String id, {String? error}) async {}
}

final _repeater = Contact(
  publicKey: Uint8List.fromList(List.generate(32, (i) => 0x90 + i)),
  name: 'Hilltop Repeater',
  type: advTypeRepeater,
  pathLength: -1,
  path: Uint8List(0),
  pathHashSize: 1,
  lastSeen: DateTime(2027, 1, 1),
);

void main() {
  late Directory tmp;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    tmp = await Directory.systemTemp.createTemp('repeatermap');
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<void> open(WidgetTester tester, Map<String, String> answers) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final radio = FakeCliNode(_repeater.publicKey, {
      'get owner.info': '> ',
      ...answers,
    });
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
          ChangeNotifierProvider.value(value: AppDebugLogService()),
          ChangeNotifierProvider.value(value: AppSettingsService()),
          ChangeNotifierProvider.value(value: UiViewStateService()),
          ChangeNotifierProvider.value(
            value: MapPacksService(
              manager: PackManager(Directory('${tmp.path}/packs')),
              downloader: _Downloads(),
              cacheDir: tmp,
              styles: StyleRegistry(MemoryStyles()),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: RepeaterSettingsScreen(repeater: _repeater, password: 'admin'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 4));
  }

  String box(WidgetTester tester, String label) => tester
      .widget<TextField>(find.widgetWithText(TextField, label))
      .controller!
      .text;

  testWidgets('a tap on the map fills latitude and longitude', (tester) async {
    await open(tester, const {});
    await tester.enterText(find.widgetWithText(TextField, 'Latitude'), '37.5');
    await tester.enterText(
      find.widgetWithText(TextField, 'Longitude'),
      '-120.25',
    );

    await tester.tap(find.text('Set on map'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('37.500000, -120.250000'), findsOneWidget);

    // As the other map tests tap: the map's own tap, with its place.
    tester.widget<AppMap>(find.byType(AppMap)).onTap!(
      const LatLng(37.551236, -120.2),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('37.551236, -120.200000'), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(seconds: 1));
    expect(box(tester, 'Latitude'), '37.551236');
    expect(box(tester, 'Longitude'), '-120.200000');
  });

  testWidgets('Cancel leaves the boxes; no position, no OK', (tester) async {
    await open(tester, const {});

    await tester.tap(find.text('Set on map'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Tap the map where the repeater is.'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'OK'))
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pump(const Duration(seconds: 1));
    expect(box(tester, 'Latitude'), isEmpty);
  });
}
