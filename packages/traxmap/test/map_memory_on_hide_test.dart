import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_map_vector_tiles/flutter_map_vector_tiles.dart' as vt;
// The package's own caches, filled and checked as the maps use them; not
// exported.
// ignore: implementation_imports
import 'package:flutter_map_vector_tiles/src/grid/raster_tile_store.dart';
// ignore: implementation_imports
import 'package:flutter_map_vector_tiles/src/grid/tile_result_cache.dart';
// ignore: implementation_imports
import 'package:flutter_map_vector_tiles/src/grid/tile_store.dart';
// ignore: implementation_imports
import 'package:flutter_map_vector_tiles/src/pipeline/executor/executor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traxmap/src/renderer/flutter_map_renderer.dart';
import 'package:traxmap/src/renderer/map_memory_on_hide.dart';

import 'support/mvt.dart';

const _key = vt.TileKey(3, 1, 2);
const _imageKey = 'map-memory-test';
const _fiveMinutes = Duration(minutes: 5);
const _second = Duration(seconds: 1);

ui.Image _image() {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(const ui.Rect.fromLTWH(0, 0, 4, 4), ui.Paint());
  final picture = recorder.endRecording();
  final image = picture.toImageSync(4, 4);
  picture.dispose();
  return image;
}

/// A tile in each of the package's caches, put there by its own stores, and
/// an image in Flutter's image cache.
class _Caches {
  final TileResultCache _finished;
  final TileStore _decoded;
  final RasterTileStore _raster;

  _Caches._(this._finished, this._decoded, this._raster);

  static Future<_Caches> fill(WidgetTester tester) async {
    final executor = TilePrepareExecutor(concurrency: 1);
    final decoded = TileStore(
      provider: vt.MemoryVectorTileProvider(
        tiles: {
          _key: encodeMvt({
            'land': [
              (id: 1, type: 3, points: [(0, 0), (4096, 0), (4096, 4096)]),
            ],
          }),
        },
        cacheKey: 'map-memory-test-vector',
      ),
      executor: executor,
      layerProperties: const {'land': null},
    );
    final image = _image();
    late final RasterTileStore raster;
    await tester.runAsync(() async {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      raster = RasterTileStore(
        source: vt.RasterTileSource(
          provider: vt.MemoryVectorTileProvider(
            tiles: {_key: png!.buffer.asUint8List()},
            cacheKey: 'map-memory-test-raster',
          ),
        ),
      );
      (await raster.obtain(_key))!.dispose();
      await decoded.obtain(_key);
    });
    final finished = TileResultCache.forSignature('map-memory-test', 1 << 20)
      ..put(_key, image: null, symbols: const [], renderedWith: const {});
    imageCache.putIfAbsent(
      _imageKey,
      () => OneFrameImageStreamCompleter(
        SynchronousFuture(ImageInfo(image: image)),
      ),
    );
    addTearDown(() {
      imageCache.evict(_imageKey);
      decoded.dispose();
      raster.dispose();
      executor.dispose();
      vt.VectorTileLayer.clearMemoryCache();
    });
    final caches = _Caches._(finished, decoded, raster);
    expect(caches.full, isTrue);
    expect(caches.images, isTrue);
    return caches;
  }

  bool get finished => _finished.length > 0;

  bool get decoded => _decoded.peek(_key) != null;

  bool get raster {
    final tile = _raster.peek(_key);
    tile?.dispose();
    return tile != null;
  }

  bool get images => imageCache.containsKey(_imageKey);

  bool get full => finished && decoded && raster;

  bool get empty => !finished && !decoded && !raster;
}

/// Inactive, hidden, paused, as a phone leaves an app. The app comes back
/// after the test even when it fails: the watcher's lifecycle listener
/// outlives each test, and would reject the next test's first step.
void _leave(WidgetTester tester) {
  addTearDown(() => _comeBack(tester));
  for (final state in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

/// Back to resumed from wherever the app is. Tests end visible: hidden,
/// flutter_test can't take their widgets down.
void _comeBack(WidgetTester tester) {
  final states = switch (tester.binding.lifecycleState) {
    AppLifecycleState.paused => const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ],
    AppLifecycleState.hidden => const [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ],
    AppLifecycleState.inactive ||
    AppLifecycleState.detached => const [AppLifecycleState.resumed],
    AppLifecycleState.resumed || null => const <AppLifecycleState>[],
  };
  for (final state in states) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

/// Starts the watcher, which lives as long as the process, with no map left.
Future<void> _noMap(WidgetTester tester) async {
  await tester.pumpWidget(const MapMemoryOnHide(child: SizedBox()));
  await tester.pumpWidget(const SizedBox());
}

Map<String, Object?> _style(Map<String, Object?> sources) => {
  'version': 8,
  'sources': sources,
  'layers': [
    {'id': 'bg', 'type': 'background'},
  ],
};

void main() {
  // The package's caches themselves, not stand-ins: on a new
  // flutter_map_vector_tiles version this fails if the calls stop emptying
  // them.
  testWidgets('with a map mounted, hiding frees the finished and raster '
      'tiles at once and keeps the decoded ones', (tester) async {
    await tester.pumpWidget(const MapMemoryOnHide(child: SizedBox()));
    final caches = await _Caches.fill(tester);

    _leave(tester);
    expect(caches.finished, isFalse);
    expect(caches.raster, isFalse);
    expect(caches.decoded, isTrue, reason: 'the map redraws from them');
    expect(caches.images, isTrue);

    await tester.pump(_fiveMinutes * 2);
    expect(caches.decoded, isTrue, reason: 'nothing more with a map mounted');
    _comeBack(tester);
  });

  // A minimised desktop window goes to hidden and stops there, short of
  // paused.
  testWidgets('hidden alone frees at once', (tester) async {
    await tester.pumpWidget(const MapMemoryOnHide(child: SizedBox()));
    final caches = await _Caches.fill(tester);

    addTearDown(() => _comeBack(tester));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(caches.finished, isFalse);
    _comeBack(tester);
  });

  testWidgets('inactive alone frees nothing', (tester) async {
    Future<void> shade() async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(_fiveMinutes * 2);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    await tester.pumpWidget(const MapMemoryOnHide(child: SizedBox()));
    final caches = await _Caches.fill(tester);

    await shade();
    await tester.pumpWidget(const SizedBox());
    await shade();
    expect(caches.full, isTrue);
  });

  testWidgets('with no map mounted, everything is freed once the app has '
      'been hidden five minutes', (tester) async {
    await _noMap(tester);
    final caches = await _Caches.fill(tester);

    _leave(tester);
    await tester.pump(_fiveMinutes - _second);
    expect(caches.full, isTrue);
    await tester.pump(_second);
    expect(caches.empty, isTrue);
    expect(caches.images, isTrue);
    _comeBack(tester);
  });

  testWidgets('back before five minutes, nothing is freed', (tester) async {
    await _noMap(tester);
    final caches = await _Caches.fill(tester);

    _leave(tester);
    await tester.pump(_fiveMinutes - _second);
    _comeBack(tester);
    expect(caches.full, isTrue);
    // Nor later: flutter_test fails a test that ends with a timer running.
  });

  testWidgets('each hide starts the five minutes again', (tester) async {
    await _noMap(tester);
    final caches = await _Caches.fill(tester);

    _leave(tester);
    await tester.pump(const Duration(minutes: 3));
    _comeBack(tester);
    await tester.pump(const Duration(minutes: 1));
    _leave(tester);
    await tester.pump(_fiveMinutes - _second);
    expect(caches.full, isTrue);
    await tester.pump(_second);
    expect(caches.empty, isTrue);
    _comeBack(tester);
  });

  testWidgets('back from detached, with no onShow: nothing is freed while '
      'visible, and the next hide starts the five minutes again', (
    tester,
  ) async {
    await _noMap(tester);
    final caches = await _Caches.fill(tester);

    _leave(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
    await tester.pump(const Duration(minutes: 1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(_fiveMinutes);
    expect(caches.full, isTrue);

    _leave(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(minutes: 2));
    _leave(tester);
    await tester.pump(_fiveMinutes - _second);
    expect(caches.full, isTrue);
    await tester.pump(_second);
    expect(caches.empty, isTrue);
    _comeBack(tester);
  });

  testWidgets('a map opened while the app is hidden keeps its tiles', (
    tester,
  ) async {
    await _noMap(tester);
    final caches = await _Caches.fill(tester);

    _leave(tester);
    await tester.pump(const Duration(minutes: 1));
    // Hidden, the app draws only forced frames (a rotation, say).
    await tester.pumpWidget(const MapMemoryOnHide(child: SizedBox()));
    tester.binding.scheduleForcedFrame();
    await tester.pump();
    expect(find.byType(MapMemoryOnHide), findsOneWidget);
    await tester.pump(_fiveMinutes);
    expect(caches.full, isTrue);
    _comeBack(tester);
  });

  testWidgets('the renderer\'s tile layer counts as a map, under another '
      'page too', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: FlutterMapRenderer(style: _style({}))),
    );
    await tester.pump();
    expect(find.byType(vt.VectorTileLayer), findsOneWidget);
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pump();
    await tester.pump(_second);
    expect(find.byType(vt.VectorTileLayer), findsNothing);
    expect(
      find.byType(vt.VectorTileLayer, skipOffstage: false),
      findsOneWidget,
    );
    final caches = await _Caches.fill(tester);

    _leave(tester);
    expect(caches.finished, isFalse);
    expect(caches.decoded, isTrue);
    _comeBack(tester);
  });

  // Why freeing them at once changes nothing on screen. If a new
  // flutter_map_vector_tiles version stops doing this, this fails: freeing
  // them early would then make the map draw them again.
  testWidgets('a mounted map throws the finished and raster tiles away '
      'itself when the app comes back, and keeps the decoded ones', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: FlutterMapRenderer(style: _style({}))),
    );
    await tester.pump();
    expect(find.byType(vt.VectorTileLayer), findsOneWidget);

    _leave(tester);
    final caches = await _Caches.fill(tester);
    _comeBack(tester);
    expect(caches.finished, isFalse);
    expect(caches.raster, isFalse);
    expect(caches.decoded, isTrue);
  });

  testWidgets('a renderer still loading its style is no map', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: FlutterMapRenderer(style: _style({}))),
    );
    await tester.pump();
    final caches = await _Caches.fill(tester);
    // The pack opens off the fake clock, so the style stays loading.
    await tester.pumpWidget(
      MaterialApp(
        home: FlutterMapRenderer(
          key: const ValueKey('loading'),
          style: _style({
            'osm': {'type': 'vector', 'url': 'pmtiles:///no/such/pack.pmtiles'},
          }),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(vt.VectorTileLayer), findsNothing);

    _leave(tester);
    expect(caches.full, isTrue);
    await tester.pump(_fiveMinutes);
    expect(caches.empty, isTrue);
    _comeBack(tester);
  });
}
