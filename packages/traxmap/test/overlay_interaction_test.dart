import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:flutter_test/flutter_test.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxmap/src/renderer/flutter_map_renderer.dart';

/// A style with no sources: the renderer needs no packs.
const _style = <String, Object?>{
  'version': 8,
  'sources': <String, Object?>{},
  'layers': [
    {
      'id': 'bg',
      'type': 'background',
      'paint': {'background-color': '#ffffff'},
    },
  ],
};

const _center = LatLng(36.8, -121.8);
const _camera = MapCamera(center: _center, zoom: 10);

void main() {
  late List<LatLng> taps;
  late List<LatLng> longPresses;
  late OfflineMapController controller;

  setUp(() {
    taps = [];
    longPresses = [];
    controller = OfflineMapController();
  });

  Future<void> pumpMap(
    WidgetTester tester, {
    List<MapOverlay> overlays = const [],
    List<Widget> extraLayers = const [],
    ValueChanged<bool>? onCoverageChanged,
    MapCamera? camera = _camera,
    MapFit? fit,
    double maxZoom = 18,
  }) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: FlutterMapRenderer(
          style: _style,
          initialCamera: camera,
          initialFit: fit,
          maxZoom: maxZoom,
          overlays: overlays,
          extraLayers: extraLayers,
          onCoverageChanged: onCoverageChanged,
          controller: controller,
          onTap: taps.add,
          onLongPress: longPresses.add,
        ),
      ),
    );
    // Style load is async; then let the map lay out.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Offset mapCenter(WidgetTester tester) =>
      tester.getCenter(find.byType(fm.FlutterMap));

  testWidgets('map tap and long-press report a position', (tester) async {
    await pumpMap(tester);
    await tester.tapAt(mapCenter(tester));
    await tester.pump(const Duration(milliseconds: 400));
    expect(taps, hasLength(1));
    expect(taps.single.latitude, closeTo(_center.latitude, 0.01));
    expect(taps.single.longitude, closeTo(_center.longitude, 0.01));

    await tester.longPressAt(mapCenter(tester));
    await tester.pump(const Duration(milliseconds: 400));
    expect(longPresses, hasLength(1));
  });

  testWidgets('a right-click is a long-press, on the map and on markers', (
    tester,
  ) async {
    var markerLongPresses = 0;
    final aside = LatLng(_center.latitude, _center.longitude + 0.1);
    await pumpMap(
      tester,
      overlays: [
        MapMarker(
          id: 'm',
          position: aside,
          onTap: () {},
          onLongPress: () => markerLongPresses++,
        ),
      ],
    );
    await tester.tapAt(mapCenter(tester), buttons: kSecondaryButton);
    await tester.pump(const Duration(milliseconds: 400));
    expect(longPresses, hasLength(1));
    expect(longPresses.single.latitude, closeTo(_center.latitude, 0.01));
    expect(taps, isEmpty);

    await tester.tap(
      find.byType(GestureDetector).last,
      buttons: kSecondaryButton,
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(markerLongPresses, 1);
    expect(longPresses, hasLength(1));
  });

  testWidgets('a marker tap goes to the marker, not the map', (tester) async {
    var hits = 0;
    await pumpMap(
      tester,
      overlays: [MapMarker(id: 'm', position: _center, onTap: () => hits++)],
    );
    await tester.tapAt(mapCenter(tester));
    await tester.pump(const Duration(milliseconds: 400));
    expect(hits, 1);
    expect(taps, isEmpty);
  });

  testWidgets('onTapAt says where on the marker the tap landed', (
    tester,
  ) async {
    final at = <Offset>[];
    var plainTaps = 0;
    await pumpMap(
      tester,
      overlays: [
        MapMarker(
          id: 'm',
          position: _center,
          size: const Size(40, 40),
          onTapAt: at.add,
          onTap: () => plainTaps++,
        ),
      ],
    );
    final point = mapCenter(tester) + const Offset(12, -9);
    await tester.tapAt(point);
    await tester.pump(const Duration(milliseconds: 400));
    expect(at, [point]);
    expect(plainTaps, 0);
    expect(taps, isEmpty);
  });

  testWidgets('non-interactive markers and plain lines let taps through', (
    tester,
  ) async {
    var markerHits = 0;
    await pumpMap(
      tester,
      overlays: [
        const MapLine(
          id: 'l',
          points: [LatLng(36.7, -121.9), LatLng(36.9, -121.7)],
          width: 10,
        ),
        MapMarker(
          id: 'pin',
          position: _center,
          interactive: false,
          onTap: () => markerHits++,
        ),
      ],
    );
    await tester.tapAt(mapCenter(tester));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.longPressAt(mapCenter(tester));
    await tester.pump(const Duration(milliseconds: 400));
    expect(markerHits, 0);
    expect(taps, hasLength(1));
    expect(longPresses, hasLength(1));
  });

  testWidgets('a line with only onTap passes long-presses to the map', (
    tester,
  ) async {
    var lineTaps = 0;
    await pumpMap(
      tester,
      overlays: [
        MapLine(
          id: 'l',
          points: const [LatLng(36.7, -121.9), LatLng(36.9, -121.7)],
          width: 10,
          onTap: () => lineTaps++,
        ),
      ],
    );
    await tester.tapAt(mapCenter(tester));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.longPressAt(mapCenter(tester));
    await tester.pump(const Duration(milliseconds: 400));
    expect(lineTaps, 1);
    expect(taps, isEmpty);
    expect(longPresses, hasLength(1));
  });

  testWidgets('labels appear from their labelMinZoom', (tester) async {
    await pumpMap(
      tester,
      overlays: const [
        MapMarker(
          id: 'n',
          position: _center,
          label: 'Node A',
          labelMinZoom: 12,
        ),
      ],
    );
    expect(find.text('Node A'), findsNothing);
    controller.move(_center, zoom: 13);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Node A'), findsOneWidget);
  });

  testWidgets('a label is cut at the style width unless it may be wider', (
    tester,
  ) async {
    const label = 'Last known · 2:02 PM';
    MapMarker marker(double? maxWidth) => MapMarker(
      id: 'self',
      position: _center,
      label: label,
      labelMaxWidth: maxWidth,
    );
    await pumpMap(tester, overlays: [marker(null)]);
    final cut = tester.getSize(find.text(label)).width;
    expect(cut, lessThanOrEqualTo(const MapLabelStyle().maxWidth));

    await pumpMap(tester, overlays: [marker(400)]);
    expect(tester.getSize(find.text(label)).width, greaterThan(cut));
  });

  testWidgets("a point fit past the map's own limit still clears the padding", (
    tester,
  ) async {
    // Offline, the app stops the zoom where nothing is downloaded.
    await pumpMap(tester, maxZoom: 10);
    controller.fitPoints(
      const [_center],
      maxZoom: 14,
      padding: const EdgeInsets.only(bottom: 200),
    );
    await tester.pump();
    expect(controller.camera!.zoom, closeTo(10, 1e-6));
    expect(controller.toScreen(_center)!.dx, closeTo(400, 0.5));
    expect(controller.toScreen(_center)!.dy, closeTo(200, 0.5));
  });

  testWidgets('controller moves and fits in package zoom', (tester) async {
    // A command issued before the map is ready is applied once it is.
    controller.move(const LatLng(36.6, -121.9), zoom: 12);
    expect(controller.isReady, isFalse);
    await pumpMap(tester);
    expect(controller.isReady, isTrue);
    expect(controller.camera!.zoom, closeTo(12, 1e-6));
    expect(controller.camera!.center.latitude, closeTo(36.6, 1e-6));

    // A fit on one point clamps to maxZoom instead of zooming to the limit.
    controller.fitPoints(const [_center], maxZoom: 11);
    await tester.pump();
    expect(controller.camera!.zoom, closeTo(11, 1e-6));
    expect(controller.toScreen(_center)!.dy, closeTo(300, 0.5));

    // Padding moves the point to the middle of what it leaves, as above a
    // sheet over the lower 200 px.
    controller.fitPoints(
      const [_center],
      maxZoom: 11,
      padding: const EdgeInsets.only(bottom: 200),
    );
    await tester.pump();
    expect(controller.camera!.zoom, closeTo(11, 1e-6));
    expect(controller.toScreen(_center)!.dx, closeTo(400, 0.5));
    expect(controller.toScreen(_center)!.dy, closeTo(200, 0.5));

    // A tight box respects maxZoom too.
    controller.fitBounds(
      const LatLngBounds(
        south: 36.8,
        west: -121.8,
        north: 36.8001,
        east: -121.7999,
      ),
      maxZoom: 14,
    );
    await tester.pump();
    expect(controller.camera!.zoom, lessThanOrEqualTo(14 + 1e-6));
    expect(controller.visibleBounds, isNotNull);

    // A box too big for the view stops at minZoom, around its centre.
    controller.fitBounds(
      const LatLngBounds(south: 45, west: -80, north: 62, east: -57),
      minZoom: 6,
    );
    await tester.pump();
    expect(controller.camera!.zoom, closeTo(6, 1e-6));
    expect(controller.camera!.center.longitude, closeTo(-68.5, 0.01));
  });

  testWidgets('initialFit frames the points', (tester) async {
    await pumpMap(
      tester,
      camera: null,
      fit: const MapFit.points([
        LatLng(36.6, -121.9),
        LatLng(36.9, -121.7),
      ], maxZoom: 15),
    );
    final c = controller.camera!;
    expect(c.center.latitude, closeTo(36.75, 0.05));
    expect(c.zoom, inInclusiveRange(7, 12));
  });

  testWidgets('extraLayers are drawn inside the map', (tester) async {
    await pumpMap(tester, extraLayers: const [Center(child: Text('EXTRA'))]);
    expect(find.text('EXTRA'), findsOneWidget);
  });

  testWidgets('updating overlays keeps the map and its vector layer', (
    tester,
  ) async {
    await pumpMap(tester);
    final mapState = tester.state(find.byType(fm.FlutterMap));
    await pumpMap(
      tester,
      overlays: const [MapMarker(id: 'x', position: _center)],
    );
    expect(
      identical(tester.state(find.byType(fm.FlutterMap)), mapState),
      isTrue,
    );
  });

  testWidgets('polygons keep their holes', (tester) async {
    await pumpMap(
      tester,
      overlays: const [
        MapPolygon(
          id: 'p',
          points: [
            LatLng(36.7, -121.9),
            LatLng(36.9, -121.9),
            LatLng(36.9, -121.7),
            LatLng(36.7, -121.7),
          ],
          holes: [
            [
              LatLng(36.75, -121.85),
              LatLng(36.85, -121.85),
              LatLng(36.8, -121.75),
            ],
          ],
        ),
      ],
    );
    final layer = tester.widget<fm.PolygonLayer>(find.byType(fm.PolygonLayer));
    expect(layer.polygons.single.holePointsList, hasLength(1));
  });

  // flutter_map's default subtracted every hole on every frame, which made
  // zooming over the radio reach's shade sluggish (owner, 2026-11-18).
  testWidgets('polygon layers cut holes by the even-odd rule', (tester) async {
    const ring = [
      LatLng(36.7, -121.9),
      LatLng(36.9, -121.9),
      LatLng(36.9, -121.7),
      LatLng(36.7, -121.7),
    ];
    const hole = [
      LatLng(36.75, -121.85),
      LatLng(36.85, -121.85),
      LatLng(36.8, -121.75),
    ];
    await pumpMap(
      tester,
      overlays: [
        const MapPolygon(id: 'passive', points: ring, holes: [hole]),
        MapPolygon(
          id: 'active',
          points: ring,
          holes: const [hole],
          onTap: () {},
        ),
      ],
    );
    // Both the plain layer and the tappable one (a PolygonLayer<MapOverlay>).
    final layers = tester.widgetList<fm.PolygonLayer>(
      find.byWidgetPredicate((w) => w is fm.PolygonLayer),
    );
    expect(layers, hasLength(2));
    for (final layer in layers) {
      expect(layer.painterFillMethod, fm.PolygonPainterFillMethod.evenOdd);
    }
  });

  testWidgets('coverage is reported once, false without packs', (tester) async {
    final reports = <bool>[];
    await pumpMap(tester, onCoverageChanged: reports.add);
    await tester.pump(const Duration(milliseconds: 300));
    expect(reports, [false]);

    controller.move(const LatLng(37.2, -122.0), zoom: 12);
    await tester.pump(const Duration(milliseconds: 300));
    expect(reports, [false], reason: 'only changes are reported');
  });

  test('tile bitmaps default to twice the screen density, capped at 4', () {
    expect(FlutterMapRenderer.effectiveTileResolution(1, null), 2);
    expect(FlutterMapRenderer.effectiveTileResolution(1.5, null), 3);
    expect(FlutterMapRenderer.effectiveTileResolution(3, null), 4);
    expect(FlutterMapRenderer.effectiveTileResolution(4, null), 4);
    expect(FlutterMapRenderer.effectiveTileResolution(3, 1.5), 1.5);
  });

  test('zoom helpers convert both ways', () {
    expect(MapCamera.toFlutterMapZoom(13), 14);
    expect(MapCamera.fromFlutterMapZoom(14), 13);
  });
}
