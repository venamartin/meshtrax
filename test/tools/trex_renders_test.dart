// Renders the Trex screens at phone size (1080 × 2340 at 2.625) with real
// fonts, so they can be looked at before an APK is built. Made-up lines,
// never real files. Skipped unless asked for:
//
//   flutter test test/tools/trex_renders_test.dart \
//     --dart-define=TREX_RENDERS=/path/to/folder
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/l10n/app_localizations.dart';
import 'package:meshtrax/l10n/l10n.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/screens/trex_builder_screen.dart';
import 'package:meshtrax/screens/trex_editor_screen.dart';
import 'package:meshtrax/screens/trex_screen.dart';
import 'package:meshtrax/services/app_settings_service.dart';
import 'package:meshtrax/services/map_packs_service.dart';
import 'package:meshtrax/services/trex_follow_service.dart';
import 'package:meshtrax/services/dtp_chat.dart';
import 'package:meshtrax/services/trex_mesh.dart';
import 'package:meshtrax/services/trex_store.dart';
import 'package:meshtrax/services/world_places_service.dart';
import 'package:meshtrax/storage/app_database.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:meshtrax/utils/app_theme.dart';
import 'package:meshtrax/widgets/trex_message_card.dart';
import 'package:meshtrax/widgets/trex_photos.dart' show TrexPhotoSheet;
import 'package:meshtrax/widgets/trex_progress_bar.dart';
import 'package:meshtrax/widgets/trex_sheet.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:traxdtp/traxdtp.dart' show DtpKey;
import 'package:traxlos/traxlos.dart' show LineHeights;
import 'package:traxmap/traxmap.dart' hide LatLng, LatLngBounds;
import 'package:traxtrex/traxtrex.dart';

import '../helpers/map_fakes.dart';

const _out = String.fromEnvironment('TREX_RENDERS');

/// No downloads: the editor's map is drawn with nothing installed.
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

class _Radio extends MeshCoreConnector {
  TrailPoint here = (lat: 36.45, lon: -116.85);
  var stale = false;
  var connected = true;

  @override
  bool get isConnected => connected;
  @override
  bool get gpsOn => true;
  @override
  bool get selfPositionMayBeOld => stale;
  @override
  DateTime? get selfGpsChangedAt =>
      connected ? DateTime(2026, 12, 4, 13, 42) : null;

  @override
  double? get selfLatitude => here.lat;
  @override
  double? get selfLongitude => here.lon;
  @override
  void addSelfPositionViewer() {}
  @override
  void removeSelfPositionViewer() {}
}

/// Where the map would be: its background and the progress bar on top.
class _MapStandIn extends StatelessWidget {
  const _MapStandIn();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Map'), centerTitle: true),
    body: Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: Color(0xFFF2EFE9))),
        Positioned(
          top: 16,
          left: 16,
          right: 80,
          child: TrexProgressBar(
            onTap: () =>
                showTrexSheet(context, context.read<TrexStore>().active!.id),
          ),
        ),
      ],
    ),
  );
}

/// The SDK's own Roboto and Material Icons, found beside flutter_tester,
/// and the app's TREX icon.
Future<void> _loadFonts() async {
  final exe = Platform.resolvedExecutable;
  final cache = exe.substring(
    0,
    exe.indexOf('/bin/cache/') + '/bin/cache/'.length,
  );
  final dir = '${cache}artifacts/material_fonts';
  Future<ByteData> font(String name) async =>
      ByteData.sublistView(await File('$dir/$name').readAsBytes());
  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(font('Roboto-$w.ttf'));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(font('MaterialIcons-Regular.otf'))).load();
  await (FontLoader(
    'TrexIcons',
  )..addFont(rootBundle.load('assets/fonts/TrexIcons.ttf'))).load();
}

/// A made-up winding line [km] long heading [bearing] from near the
/// radio, with [waypoints] named waypoints along it.
TrexDraft _draft(
  String name,
  double km,
  double bearing, {
  List<(String, String)> waypoints = const [],
  double startLat = 36.40,
  double startLon = -116.90,
  (double, double)? straight,
}) {
  const perM = 1 / 111195.0;
  final pts = <TrailPoint>[];
  final steps = (km * 10).round();
  for (var i = 0; i <= steps; i++) {
    final along = i * 100.0;
    final wiggle = 400 * sin(i / 9) + 150 * sin(i / 2.7);
    final b = bearing * pi / 180;
    pts.add((
      lat: startLat + (along * cos(b) - wiggle * sin(b)) * perM,
      lon:
          startLon +
          (along * sin(b) + wiggle * cos(b)) * perM / cos(startLat * pi / 180),
    ));
  }
  // A straight stretch across open ground, between these fractions of it:
  // the points between its ends left out.
  if (straight != null) {
    final from = (straight.$1 * steps).round();
    pts.removeRange(from + 1, (straight.$2 * steps).round());
  }
  final line = TrexLine(
    [pts],
    straight: straight == null
        ? null
        : [
            [
              for (var i = 0; i < pts.length - 1; i++)
                i == (straight.$1 * steps).round(),
            ],
          ],
  );
  return TrexDraft(
    name: name,
    line: line,
    sourceText: '$name.gpx\n© Example Guides',
    notes: 'High clearance. Rocky past the second gate; the wash is sandy.',
    waypoints: [
      for (var k = 0; k < waypoints.length; k++)
        TrexDraftWaypoint(
          position: line.pointAt(
            line.lengthM * (k + 1) / (waypoints.length + 1),
          ),
          alongM: line.lengthM * (k + 1) / (waypoints.length + 1),
          offM: 0,
          name: waypoints[k].$1,
          symbol: waypoints[k].$2,
        ),
    ],
  );
}

LineHeights _heights(Trex t, double base, double rise) {
  final n = LineHeights.sampleCount(t.lengthM, 30);
  final h = [
    for (var i = 0; i < n; i++)
      base + rise * (0.5 - 0.5 * cos(i / n * 2 * pi)) + 40 * sin(i / 7),
  ];
  var climb = 0.0, descent = 0.0;
  for (var i = 1; i < n; i++) {
    final d = h[i] - h[i - 1];
    if (d > 0) {
      climb += d;
    } else {
      descent -= d;
    }
  }
  return LineHeights(
    heights: h,
    stepM: 30,
    lengthM: t.lengthM,
    climbM: climb,
    descentM: descent,
    highestM: h.reduce(max),
    lowestM: h.reduce(min),
    atLeast: false,
    unknownM: 0,
  );
}

void main() {
  final key = GlobalKey();

  Future<void> closeSheet(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(TrexScreen))).pop();
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2.625);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_out/$name.png').writeAsBytes(png!.buffer.asUint8List());
    });
  }

  late _Radio radio;
  late AppSettingsService settings;
  late TrexFollowService follow;

  Widget app(
    TrexStore store,
    Brightness brightness, {
    Widget home = const TrexScreen(),
    MapPacksService? maps,
  }) => MultiProvider(
    providers: [
      if (maps != null) ChangeNotifierProvider.value(value: maps),
      ChangeNotifierProvider<TrexStore>.value(value: store),
      ChangeNotifierProvider(
        create: (_) => WorldPlacesService(
          load: () async => WorldPlaces.parse(
            File('packages/traxmap/assets/world/states.bin').readAsBytesSync(),
          ),
        ),
      ),
      ChangeNotifierProvider.value(value: settings),
      ChangeNotifierProvider<MeshCoreConnector>.value(value: radio),
      ChangeNotifierProvider.value(value: follow),
    ],
    child: RepaintBoundary(
      key: key,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme(brightness).copyWith(
          textTheme: appTheme(brightness).textTheme.apply(fontFamily: 'Roboto'),
        ),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );

  late TrexStore seeded, empty;

  // On real time: database calls don't finish inside a widget test's fake
  // clock.
  setUp(() async {
    AppDatabase.useInMemoryForTesting();
    SharedPreferences.setMockInitialValues({});
    PrefsManager.reset();
    await PrefsManager.initialize();
    empty = TrexStore();
    await empty.load();
    seeded = TrexStore(clock: () => DateTime(2026, 12, 4, 14));
    await seeded.load();
    await seedTrex(seeded);
    radio = _Radio();
    settings = AppSettingsService();
    // On the followed Trex, 14 km along.
    radio.here = seeded.active!.line.pointAt(14000);
    follow = TrexFollowService(
      store: seeded,
      connector: radio,
      settings: settings,
      alert: ({
        required name,
        required distance,
        required direction,
        required back,
      }) {},
    )..start();
  });

  testWidgets('Trex screens', (tester) async {
    await tester.runAsync(_loadFonts);
    Directory(_out).createSync(recursive: true);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    for (final dark in [false, true]) {
      final suffix = dark ? '-dark' : '';
      await tester.pumpWidget(
        app(seeded, dark ? Brightness.dark : Brightness.light),
      );
      await shot(tester, 'trex-list$suffix');

      await tester.tap(find.text('Ridge road'));
      await shot(tester, 'trex-sheet$suffix');
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -900),
      );
      await shot(tester, 'trex-sheet-waypoints$suffix');
      await closeSheet(tester);

      if (!dark) {
        await tester.longPress(find.text('Canyon loop'));
        await shot(tester, 'trex-menu');
        await tester.tap(find.text('Colour'));
        await shot(tester, 'trex-colour');
        await closeSheet(tester);

        await tester.tap(find.text('Dry lake crossing'));
        await shot(tester, 'trex-sheet-straight');
        await tester.tap(find.byTooltip('More'));
        await shot(tester, 'trex-sheet-menu');
        await closeSheet(tester);
        await closeSheet(tester);
      }
      await tester.pumpWidget(const SizedBox());
    }

    await tester.pumpWidget(app(empty, Brightness.light));
    await shot(tester, 'trex-empty');
    await tester.tap(find.text('How TREX works'));
    await shot(tester, 'trex-guide');
  }, skip: _out.isEmpty);

  testWidgets('Following a Trex', (tester) async {
    await tester.runAsync(_loadFonts);
    Directory(_out).createSync(recursive: true);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      app(seeded, Brightness.light, home: const _MapStandIn()),
    );
    await shot(tester, 'trex-following');
    await tester.tap(find.byType(TrexProgressBar));
    await shot(tester, 'trex-sheet-following');
    Navigator.of(tester.element(find.byType(_MapStandIn))).pop();
    await tester.pumpAndSettle();

    // Well off it, to the north-west, past the line's bends: the
    // connector's change notice comes on its timer.
    final on = radio.here;
    radio.here = (
      lat: on.lat + 1100 / 111195,
      lon: on.lon - 1100 / 111195 / cos(on.lat * pi / 180),
    );
    radio.notifyListeners();
    await tester.pump(const Duration(milliseconds: 100));
    await shot(tester, 'trex-off');

    // The radio's position gone old: last known, no warning.
    radio.stale = true;
    radio.notifyListeners();
    await tester.pump(const Duration(milliseconds: 100));
    await shot(tester, 'trex-stale');

    // The radio gone mid-follow: the numbers as last known.
    radio.here = on;
    radio.notifyListeners();
    await tester.pump(const Duration(milliseconds: 100));
    radio.connected = false;
    radio.notifyListeners();
    await tester.pump(const Duration(milliseconds: 100));
    await shot(tester, 'trex-disconnected');
    radio.connected = true;
    radio.stale = false;
    radio.notifyListeners();
    await tester.pump(const Duration(milliseconds: 100));

    final active = seeded.active!;
    unawaited(
      showModalBottomSheet<void>(
        context: tester.element(find.byType(_MapStandIn)),
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => TrexWaypointSheet(
          trexId: active.id,
          waypoint: active.waypoints[1],
          onOpenTrex: () {},
        ),
      ),
    );
    await shot(tester, 'trex-waypoint');
    Navigator.of(tester.element(find.byType(_MapStandIn))).pop();
    await tester.pumpAndSettle();

    // A waypoint tapped in the Trex's sheet says how much of the screen the
    // sheet covers, so the map shows it above.
    double? covered;
    unawaited(
      showModalBottomSheet<void>(
        context: tester.element(find.byType(_MapStandIn)),
        isScrollControlled: true,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => TrexSheet(
          trexId: active.id,
          onWaypoint: (_, sheetHeight) => covered = sheetHeight,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('V0702 Spring'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('V0702 Spring'));
    final sheet = tester.getSize(find.byType(TrexSheet)).height;
    expect(covered, sheet + kMinInteractiveDimension);
    expect(covered, inInclusiveRange(300, 2340 / 2.625));
  }, skip: _out.isEmpty);

  testWidgets('Editing a Trex', (tester) async {
    await tester.runAsync(_loadFonts);
    Directory(_out).createSync(recursive: true);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final id = seeded.all.firstWhere((t) => t.name == 'Mine track').id;
    final tmp = Directory.systemTemp.createTempSync('trexmap');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final maps = MapPacksService(
      manager: PackManager(Directory('${tmp.path}/packs')),
      downloader: _NoDownloads(),
      cacheDir: tmp,
      styles: StyleRegistry(MemoryStyles()),
    );
    await tester.pumpWidget(
      app(
        seeded,
        Brightness.light,
        home: TrexEditorScreen(trexId: id),
        maps: maps,
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shot(tester, 'trex-editor');

    final handles = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey &&
          '${(w.key! as ValueKey).value}'.startsWith('trex-handle'),
    );
    await tester.tap(handles.at(handles.evaluate().length ~/ 2));
    await shot(tester, 'trex-editor-point');

    await tester.longPressAt(const Offset(120, 300));
    await shot(tester, 'trex-waypoint-form');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      app(
        seeded,
        Brightness.light,
        home: const TrexBuilderScreen(),
        maps: maps,
      ),
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shot(tester, 'trex-builder-empty');
    for (final at in const [
      Offset(80, 520),
      Offset(160, 380),
      Offset(260, 420),
      Offset(300, 220),
    ]) {
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shot(tester, 'trex-builder');
  }, skip: _out.isEmpty);

  testWidgets('Photos on a Trex', (tester) async {
    await tester.runAsync(_loadFonts);
    Directory(_out).createSync(recursive: true);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final dir = Directory.systemTemp.createTempSync('trexphotos');
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = TrexStore(
      clock: () => DateTime(2026, 12, 4, 14),
      photoFolder: () async => dir,
    );
    late Trex ridge;
    await tester.runAsync(() async {
      await store.load();
      ridge = store.all.firstWhere((t) => t.name == 'Ridge road');
      for (final (i, along) in [3000.0, 9000.0, 15500.0, 26000.0].indexed) {
        await store.addPhoto(
          ridge.id,
          await _scene(i),
          ridge.line.pointAt(along),
          caption: ['The gate', 'First view', 'Spring', 'Old mine'][i],
        );
      }
      final first = store.byId(ridge.id)!.photos.first;
      await store.setCover(ridge.id, first.id);
      // Decoded now, on real time, at the sizes the screens ask for (a
      // widget test's clock never finishes a picture's loading): whole,
      // and as the card's, the strip's and the map sheet's pictures.
      for (final p in store.byId(ridge.id)!.photos) {
        final file = FileImage(store.photoFile(p)!);
        for (final ImageProvider<Object> image in [
          file,
          ResizeImage(file, width: (64 * 2.625).round()),
          ResizeImage(file, width: (88 * 2.625).round()),
          // The map's photo sheet: a screen wide.
          ResizeImage(file, width: 1080),
        ]) {
          await _decode(image);
        }
      }
    });

    await tester.pumpWidget(app(store, Brightness.light));
    await tester.pumpAndSettle();
    await shot(tester, 'trex-list-cover');

    await tester.tap(find.text('Ridge road'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -1400),
    );
    await tester.pumpAndSettle();
    await shot(tester, 'trex-sheet-photos');

    await tester.tap(find.bySemanticsLabel(RegExp('^Spring, ')));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await shot(tester, 'trex-photo');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await closeSheet(tester);

    await tester.longPress(find.text('Ridge road'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await shot(tester, 'trex-delete-photos');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // The sheet a photo on the map opens.
    final spring = store.byId(ridge.id)!.photos[2];
    await tester.pumpWidget(
      app(
        store,
        Brightness.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  useSafeArea: true,
                  builder: (_) => TrexPhotoSheet(
                    trexId: ridge.id,
                    photoId: spring.id,
                    onOpenTrex: () {},
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await shot(tester, 'trex-photo-sheet');
  }, skip: _out.isEmpty);

  testWidgets('A Trex in a chat', (tester) async {
    await tester.runAsync(_loadFonts);
    Directory(_out).createSync(recursive: true);
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final tmp = Directory.systemTemp.createTempSync('trexshares');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final mesh = TrexMesh(
      radio,
      shares: TrexShareStore(folder: () async => tmp),
    );
    final ridge = seeded.all.firstWhere((t) => t.name == 'Ridge road');
    final share = TrexMesh.bodiesFor(ridge);
    await tester.runAsync(() async {
      await mesh.shares.save('in', share.bodies);
      await mesh.shares.save('out', share.bodies);
      // One of mine that has gone, and isn't followed.
      final canyon = seeded.all.firstWhere((t) => t.name == 'Canyon loop');
      await mesh.shares.save(
        'gone',
        TrexMesh.bodiesFor(canyon).bodies,
        from: canyon.id,
      );
      await mesh.shares.load('in');
      await mesh.shares.load('out');
      await mesh.shares.load('gone');
    });
    TrexMesh.sending.value = {'out': DtpSendState(2, share.packets)};
    TrexMesh.receiving.value = [
      (
        key: DtpKey(
          kind: trexLayout.kind,
          senderPrefix: 0x5678,
          id: 9,
          channelIndex: 0,
        ),
        senderName: 'Alex',
        received: 2,
        total: 4,
        lost: 1,
        canAsk: true,
        askableAt: null,
        asking: false,
        othersAsked: false,
        asked: 0,
        incompleteSince: null,
      ),
    ];
    addTearDown(() {
      TrexMesh.sending.value = {};
      TrexMesh.receiving.value = const [];
    });

    Widget bubble(Widget child, {required bool mine}) => Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.all(8),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: mine ? const Color(0xFFD6E4FF) : const Color(0xFFEDEFF4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: child,
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [Provider.value(value: mesh)],
        child: app(
          seeded,
          Brightness.light,
          home: Scaffold(
            appBar: AppBar(title: const Text('Trip'), centerTitle: true),
            bottomNavigationBar: const TrexReceivingStrip(channelIndex: 0),
            body: ListView(
              children: [
                bubble(
                  const TrexMessageCard(
                    messageId: 'in',
                    senderName: 'Sam',
                    tripChannel: true,
                  ),
                  mine: false,
                ),
                bubble(
                  const TrexMessageCard(
                    messageId: 'out',
                    senderName: 'Me',
                  ),
                  mine: true,
                ),
                bubble(
                  const TrexMessageCard(
                    messageId: 'gone',
                    senderName: 'Me',
                    tripChannel: true,
                  ),
                  mine: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await shot(tester, 'trex-chat');
  }, skip: _out.isEmpty);
}

Future<void> seedTrex(TrexStore store) async {
  final added = (await store.addDrafts([
    _draft('Old wagon road', 62, 80, startLat: 36.10, startLon: -117.20),
    _draft(
      'Dry lake crossing',
      31,
      150,
      startLat: 36.60,
      startLon: -116.60,
      straight: (0.4, 0.6),
    ),
    _draft('Mine track', 9, 20),
    _draft(
      'Ridge road',
      46,
      45,
      waypoints: [
        ('V0701 Gate', 'Information'),
        ('V0702 Spring', 'Water Source'),
        ('V0703 Cabin', 'Lodge'),
        ('V0704 Old mine', 'Mine'),
        ('V0705 Camp', 'Campground'),
        ('V0706 Summit', 'Flag, Blue'),
      ],
    ),
    _draft('Canyon loop', 18, 300),
  ], source: TrexSource.gpx)).added;
  final byName = {for (final t in added) t.name: t};
  await store.setHeights(
    byName['Ridge road']!.id,
    _heights(byName['Ridge road']!, 900, 1200),
    'renders',
  );
  await store.setHeights(
    byName['Canyon loop']!.id,
    _heights(byName['Canyon loop']!, 400, 300),
    'renders',
  );
  await store.setHeights(
    byName['Mine track']!.id,
    _heights(byName['Mine track']!, 1300, 500),
    'renders',
  );
  await store.follow(byName['Ridge road']!.id);
}

/// A made-up landscape photo, as PNG bytes (any picture Flutter decodes
/// stands in for a JPEG here).
Future<Uint8List> _scene(int i) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  const size = Size(800, 600);
  final skies = [
    const Color(0xFF90CAF9),
    const Color(0xFFFFCC80),
    const Color(0xFFB3E5FC),
    const Color(0xFFCE93D8),
  ];
  canvas
    ..drawRect(Offset.zero & size, Paint()..color = skies[i % 4])
    ..drawPath(
      Path()
        ..moveTo(0, 420)
        ..lineTo(200 + i * 60, 180)
        ..lineTo(420, 380)
        ..lineTo(620 - i * 30, 220)
        ..lineTo(800, 400)
        ..lineTo(800, 600)
        ..lineTo(0, 600)
        ..close(),
      Paint()..color = const Color(0xFF8D6E63),
    )
    ..drawRect(
      const Rect.fromLTWH(0, 500, 800, 100),
      Paint()..color = const Color(0xFFD7CCC8),
    );
  final image = await recorder.endRecording().toImage(800, 600);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return png!.buffer.asUint8List();
}

/// [image] decoded into the image cache.
Future<void> _decode(ImageProvider<Object> image) {
  final done = Completer<void>();
  final stream = image.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (_, _) {
      if (!done.isCompleted) done.complete();
      stream.removeListener(listener);
    },
    onError: (_, _) {
      if (!done.isCompleted) done.complete();
    },
  );
  stream.addListener(listener);
  return done.future;
}
