import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/screens/no_radio_map_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/ui_view_state_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/widgets/app_map.dart';
import 'package:meshtrax/widgets/quick_switch_bar.dart';

import '../helpers/map_fakes.dart';

class _NoDownloads implements PackDownloader {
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

void main() {
  late Directory tmp;
  late MapPacksService maps;
  late UiViewStateService viewState;
  late AppSettingsService settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    viewState = UiViewStateService();
    settings = AppSettingsService();
    tmp = await Directory.systemTemp.createTemp('noradiomap');
    maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/packs')),
      downloader: _NoDownloads(),
      cacheDir: tmp,
      styles: StyleRegistry(MemoryStyles(maps: ['osm', 'charts'])),
    );
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(800, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: viewState),
          ChangeNotifierProvider<MapPacksService>.value(value: maps),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: NoRadioMapScreen(),
        ),
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('opens where the map was left; no radio parts', (tester) async {
    const left = MapCamera(center: LatLng(41.8, -71.4), zoom: 11);
    viewState.setMapCamera(left);
    await pumpScreen(tester);

    final map = tester.widget<AppMap>(find.byType(AppMap));
    expect(map.initialCamera?.center, left.center);
    expect(map.initialCamera?.zoom, left.zoom);
    expect(map.overlays, isEmpty);
    expect(find.byType(QuickSwitchBar), findsNothing);
    expect(find.text('Map'), findsOneWidget);
  });

  // Review, 2026-12-22: Back within a second of a pan dropped the save, so
  // the next map opened where it was before the pan.
  testWidgets('left right after a pan, it opens there next time', (
    tester,
  ) async {
    const left = MapCamera(center: LatLng(41.8, -71.4), zoom: 11);
    viewState.setMapCamera(left);
    await pumpScreen(tester);
    await tester.drag(find.byType(AppMap), const Offset(-300, 0));
    await tester.pump(const Duration(milliseconds: 200));
    expect(viewState.mapCamera!.center, left.center, reason: 'not saved yet');

    await tester.pumpWidget(const SizedBox());
    expect(viewState.mapCamera!.center.longitude, isNot(left.center.longitude));
  });

  testWidgets('the layers sheet has no node types', (tester) async {
    await pumpScreen(tester);
    await tester.tap(mapButton('Map layers'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Map type'), findsOneWidget);
    expect(find.text('Map details'), findsOneWidget);
    expect(find.text('Nodes'), findsNothing);
    expect(find.byTooltip('More filters'), findsNothing);
    expect(find.byTooltip('Offline maps'), findsOneWidget);
  });

  testWidgets('no radio: no My location', (tester) async {
    await pumpScreen(tester);
    expect(mapButton('My location'), findsNothing);
    expect(mapButton('Map layers'), findsOneWidget);
  });

  testWidgets('the layers sheet scrolls with the mouse wheel when short', (
    tester,
  ) async {
    await pumpScreen(tester, size: const Size(800, 300));
    await tester.tap(mapButton('Map layers'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final before = tester.getTopLeft(find.text('Map details')).dy;
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    mouse.hover(tester.getCenter(find.text('Map type')));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 200)));
    await tester.pump();
    expect(tester.getTopLeft(find.text('Map details')).dy, lessThan(before));
  });

  testWidgets('the layers sheet offers the legend on maps with symbols', (
    tester,
  ) async {
    Future<void> openLayers() async {
      await tester.tap(mapButton('Map layers'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await pumpScreen(tester);
    expect(find.byTooltip('Legend'), findsNothing, reason: 'not on the map');
    await openLayers();
    expect(
      find.byTooltip('Legend'),
      findsNothing,
      reason: 'the base map has no symbols to explain',
    );
    await tester.tap(find.byTooltip('Close'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    await settings.setChartsNoticeDismissed(true);
    await settings.setMapType('charts');
    await tester.pump();
    await openLayers();
    await tester.tap(find.byTooltip('Legend'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Chart symbols'), findsOneWidget);
    expect(find.text('Mesh'), findsNothing, reason: 'no radio, no nodes');
  });
}
