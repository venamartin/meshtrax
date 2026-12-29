import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';

import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/screens/offline_maps/offline_maps_ui.dart';
import 'package:meshtrax/screens/offline_maps_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/routing_service.dart';

import '../../packages/traxmap/test/support/fake_pmtiles.dart';
import '../helpers/map_fakes.dart';

/// Real catalogue files from maps.meshtrax.io/dev (kept in traxmap's tests).
final _index = File('packages/traxmap/test/support/sample_index.json')
    .readAsStringSync();
final _picker = File('packages/traxmap/test/support/picker.geojson')
    .readAsStringSync();

class _FakeDownloader implements PackDownloader {
  final _updates = StreamController<PackDownload>.broadcast();
  final started = <String>[];
  final cancelled = <String>[];

  void emit(PackDownload d) => _updates.add(d);

  @override
  Stream<PackDownload> get updates => _updates.stream;
  @override
  List<PackDownload> get downloads => const [];
  @override
  Future<void> start(DownloadItem item) async {
    started.add(item.id);
    _updates.add(PackDownload(item, PackDownloadState.queued, progress: 0));
  }

  @override
  Future<void> pause(String id) async {}
  @override
  Future<void> resume(String id) async {}
  @override
  Future<void> cancel(String id) async => cancelled.add(id);
  @override
  Future<void> finish(String id, {String? error}) async {}
}

void main() {
  late Directory tmp;
  late _FakeDownloader downloader;
  late MapPacksService maps;

  Future<MapPacksService> catalogue(String index) async {
    final maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/maps/packs')),
      downloader: downloader,
      cacheDir: Directory('${tmp.path}/maps'),
      indexUrl: Uri.parse('https://maps.example/dev/index.json'),
      styles: StyleRegistry(MemoryStyles()),
      client: MockClient(
        (request) async => switch (request.url.path) {
          '/dev/index.json' => http.Response.bytes(utf8.encode(index), 200),
          '/dev/picker.geojson' => http.Response(_picker, 200),
          _ => http.Response('', 404),
        },
      ),
    );
    await maps.start();
    await maps.refresh();
    return maps;
  }

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('offlinemaps');
    downloader = _FakeDownloader();
    maps = await catalogue(_index);
  });
  tearDown(() => tmp.delete(recursive: true));

  Future<void> open(
    WidgetTester tester, {
    required Size size,
    String? region,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<MeshCoreConnector>(
            create: (_) => MeshCoreConnector(),
          ),
          ChangeNotifierProvider<AppSettingsService>(
            create: (_) => AppSettingsService(),
          ),
          ChangeNotifierProvider<MapPacksService>.value(value: maps),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: OfflineMapsScreen(initialRegionPath: region),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('phone: the download button clears the navigation buttons',
      (tester) async {
    tester.view.padding = const FakeViewPadding(bottom: 48);
    await open(tester, size: const Size(400, 500));
    await tester.tap(find.textContaining('North America'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('United States'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Rhode Island'));
    await tester.pumpAndSettle();

    final button = find.byType(FilledButton);
    await tester.dragUntilVisible(
      button,
      find.byType(ListView).first,
      const Offset(0, -200),
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.getRect(button).bottom, lessThanOrEqualTo(500 - 48));
  });

  testWidgets('phone: browse to Rhode Island and download it', (tester) async {
    await open(tester, size: const Size(400, 900));

    // Nothing installed: the screen opens on Maps, at the top level.
    expect(find.text('World'), findsOneWidget);
    expect(find.textContaining('North America'), findsOneWidget);
    expect(find.textContaining('Geofabrik'), findsOneWidget);

    await tester.tap(find.textContaining('North America'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('United States'));
    await tester.pumpAndSettle();
    expect(find.text('Regions in United States of America'), findsOneWidget);
    // The map alone, 34.1 MB: contours and hill shading are opt-in.
    expect(find.textContaining('Rhode Island  34 MB'), findsOneWidget);
    expect(find.textContaining('California  2 inside'), findsOneWidget);

    await tester.tap(find.textContaining('Rhode Island'));
    await tester.pumpAndSettle();
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('USGS topo map'), findsOneWidget);
    expect(
      find.text('North America › United States of America'),
      findsOneWidget,
    );
    expect(find.text('Download 34 MB'), findsOneWidget);

    await tester.tap(find.text('Download 34 MB'));
    // Queued rows show an indeterminate bar, which never settles.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(downloader.started, ['us-rhode-island-osm']);
    expect(find.text('Waiting…'), findsOneWidget);

    // Back to the list.
    await tester.tap(find.text('United States of America'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Rhode Island  34 MB'), findsOneWidget);
  });

  testWidgets('wide: one column, the detail in place of the list', (
    tester,
  ) async {
    await open(tester, size: const Size(1200, 900));
    await tester.tap(find.textContaining('Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Watsonville'));
    await tester.pumpAndSettle();
    expect(find.text('Map'), findsOneWidget);
    expect(
      find.text('NOAA charts'),
      findsNothing,
      reason: 'charts are picked in the Charts tab, not per region',
    );
    expect(find.text('Regions in Test'), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, 'Test'));
    await tester.pumpAndSettle();
    expect(find.text('Regions in Test'), findsOneWidget);
  });

  testWidgets('a deep link opens the region detail', (tester) async {
    await open(
      tester,
      size: const Size(400, 900),
      region: 'north-america/us/rhode-island',
    );
    expect(find.text('Rhode Island'), findsOneWidget);
    expect(find.text('Download 34 MB'), findsOneWidget);
  });

  testWidgets('hill shading is offered, not ticked, where a region has it', (
    tester,
  ) async {
    final index = jsonDecode(_index) as Map<String, Object?>;
    final packs = (index['packs']! as List).cast<Map<String, Object?>>();
    final usgs = packs.firstWhere((p) => p['id'] == 'us-rhode-island');
    packs.add({
      ...usgs,
      'id': 'us-rhode-island-terrain',
      'kind': 'terrain',
      'bytes': 2000000,
      'sha256': '0' * 64,
    });
    await tester.runAsync(
      () async => maps = await catalogue(jsonEncode(index)),
    );
    await open(
      tester,
      size: const Size(400, 900),
      region: 'north-america/us/rhode-island',
    );
    expect(find.text('Hill shading'), findsOneWidget);
    expect(
      find.text('Hills and mountains, shaded under the map'),
      findsOneWidget,
    );
    // The map alone (34.1 MB): hill shading (2.0 MB) is opt-in.
    expect(find.text('Download 34 MB'), findsOneWidget);
  });

  testWidgets('Downloaded is empty until something is installed', (
    tester,
  ) async {
    await open(tester, size: const Size(400, 900));
    await tester.tap(find.widgetWithText(Tab, 'Downloaded'));
    await tester.pumpAndSettle();
    expect(find.text('No offline maps yet'), findsOneWidget);

    await tester.tap(find.text('Find maps'));
    await tester.pumpAndSettle();
    expect(find.text('World'), findsOneWidget);
  });

  testWidgets('a pack of a region since split opens its parts', (tester) async {
    // As whole-Alaska packs will once Alaska is 8 regions: here California,
    // which the test catalogue has as Northern and Southern California.
    final file = File('${tmp.path}/whole.src')
      ..writeAsBytesSync(
        fakePmTiles(
          metadata: {'kind': 'osm', 'region': 'north-america/us/california'},
        ),
      );
    await tester.runAsync(() async {
      await maps.manager.install(file, id: 'us-california-osm', move: true);
      await maps.reloadInstalled();
    });
    await open(tester, size: const Size(400, 900));
    await tester.tap(find.widgetWithText(Tab, 'Downloaded'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('California'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Northern California'), findsOneWidget);
    expect(find.textContaining('Southern California'), findsOneWidget);
  });

  testWidgets('a failed download can be retried or removed', (tester) async {
    final osm = maps.index!.packs.firstWhere(
      (e) => e.id == 'us-rhode-island-osm',
    );
    downloader.emit(
      PackDownload(osm, PackDownloadState.failed, error: 'Not enough storage'),
    );
    await open(tester, size: const Size(400, 900));
    await tester.tap(find.widgetWithText(Tab, 'Downloaded'));
    await tester.pumpAndSettle();
    expect(find.text('Download failed: Not enough storage'), findsOneWidget);
    expect(find.byTooltip('Retry'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove'));
    expect(downloader.cancelled, ['us-rhode-island-osm']);
    downloader.emit(PackDownload(osm, PackDownloadState.canceled));
    await tester.pumpAndSettle();
    expect(find.text('Download failed: Not enough storage'), findsNothing);
  });

  testWidgets('a failed download says why in the app language', (tester) async {
    final osm = maps.index!.packs.firstWhere(
      (e) => e.id == 'us-rhode-island-osm',
    );
    downloader.emit(
      PackDownload(
        osm,
        PackDownloadState.failed,
        error: BackgroundPackDownloader.startError,
      ),
    );
    await open(tester, size: const Size(400, 900), locale: const Locale('de'));
    await tester.tap(find.widgetWithText(Tab, 'Heruntergeladen'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Download fehlgeschlagen: Der Download konnte nicht gestartet werden',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a download with no connection says so in the app language', (
    tester,
  ) async {
    final osm = maps.index!.packs.firstWhere(
      (e) => e.id == 'us-rhode-island-osm',
    );
    downloader.emit(
      PackDownload(
        osm,
        PackDownloadState.failed,
        error: BackgroundPackDownloader.connectionError,
      ),
    );
    await open(tester, size: const Size(400, 900), locale: const Locale('de'));
    await tester.tap(find.widgetWithText(Tab, 'Heruntergeladen'));
    await tester.pumpAndSettle();
    expect(
      find.text('Download fehlgeschlagen: Keine Verbindung zum Server'),
      findsOneWidget,
    );
  });

  testWidgets('a failed pack in a region says why in the app language', (
    tester,
  ) async {
    final osm = maps.index!.packs.firstWhere(
      (e) => e.id == 'us-rhode-island-osm',
    );
    downloader.emit(
      PackDownload(
        osm,
        PackDownloadState.failed,
        error: BackgroundPackDownloader.fileSystemError,
      ),
    );
    await open(
      tester,
      size: const Size(400, 900),
      region: 'north-america/us/rhode-island',
      locale: const Locale('de'),
    );
    expect(
      find.descendant(
        of: find.byType(PackRow),
        matching: find.text(
          'Download fehlgeschlagen: Speicher- oder Netzwerkfehler',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a file that would not install says why in the app language', (
    tester,
  ) async {
    const region = 'north-america/us/rhode-island';
    downloader.emit(
      PackDownload(
        DownloadFile(
          id: RoutingService.downloadId(region),
          name: 'Trail routing',
          region: region,
          url: Uri.parse('https://maps.example/dev/routing/b1/ri.tar.gz'),
          bytes: 1000,
          sha256: '0' * 64,
          kind: RoutingService.downloadKind,
        ),
        PackDownloadState.failed,
        error: MapPacksService.fileInstallError,
      ),
    );
    await open(tester, size: const Size(400, 900), locale: const Locale('de'));
    await tester.tap(find.widgetWithText(Tab, 'Heruntergeladen'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Download fehlgeschlagen: '
        'Die heruntergeladene Datei konnte nicht installiert werden',
      ),
      findsOneWidget,
    );
  });

  test('each reason the downloaders name is worded in the app language', () {
    final de = lookupAppLocalizations(const Locale('de'));
    expect(
      [
        for (final error in [
          BackgroundPackDownloader.checkError,
          BackgroundPackDownloader.urlError,
          BackgroundPackDownloader.resumeError,
          BackgroundPackDownloader.unknownError,
          'HTTP 416',
        ])
          downloadError(de, error),
      ],
      [
        'Die heruntergeladene Datei konnte nicht geprüft werden',
        'Ungültige Download-Adresse',
        'Der Download konnte nicht dort fortgesetzt werden, wo er '
            'unterbrochen wurde',
        'Unbekannter Fehler',
        'HTTP 416',
      ],
    );
  });

  testWidgets('a download with no region shows its name once', (tester) async {
    downloader.emit(
      PackDownload(
        DownloadFile(
          id: 'extra',
          name: 'Extra data (1 of 2)',
          url: Uri.parse('https://maps.example/dev/files/extra.bin'),
          bytes: 1000,
          sha256: '0' * 64,
          kind: 'extra',
        ),
        PackDownloadState.running,
        progress: 0.5,
      ),
    );
    await open(tester, size: const Size(400, 900));
    await tester.tap(find.widgetWithText(Tab, 'Downloaded'));
    await tester.pumpAndSettle();
    expect(find.text('Extra data (1 of 2)'), findsOneWidget);
  });

  testWidgets("a drive: only what it holds, Install, and Back to internet", (
    tester,
  ) async {
    final stick = Directory('${tmp.path}/MeshTrax-maps')..createSync();
    final bytes = fakePmTiles(
      metadata: {'kind': 'osm', 'region': 'north-america/us/rhode-island'},
    );
    File('${stick.path}/v1/north-america/us/rhode-island/osm.pmtiles')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    final entry = ((jsonDecode(_index) as Map)['packs'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((p) => p['id'] == 'us-rhode-island-osm');
    File('${stick.path}/index.json').writeAsStringSync(
      jsonEncode({
        'generated': '2026-11-07T19:32:55Z',
        'schema_version': 1,
        'packs': [
          {...entry, 'bytes': bytes.length},
        ],
      }),
    );
    File('${stick.path}/picker.geojson').writeAsStringSync(_picker);
    await tester.runAsync(() => maps.useDrive(IoMapDrive(stick)));

    await open(tester, size: const Size(400, 900));
    expect(
      find.textContaining('Maps on the drive MeshTrax-maps'),
      findsOneWidget,
    );
    await tester.tap(find.textContaining('North America'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('United States'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Rhode Island'), findsOneWidget);
    expect(find.textContaining('California'), findsNothing);

    await tester.tap(find.textContaining('Rhode Island'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^Install \d')), findsOneWidget);
    expect(find.textContaining(RegExp(r'^Download \d')), findsNothing);

    await tester.tap(find.text('Back to internet'));
    await tester.pumpAndSettle();
    expect(maps.drive, isNull);
    expect(find.textContaining('Maps on the drive'), findsNothing);
  });
}
