import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/models/trex.dart';
import 'package:meshtrax/widgets/trex_layer.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxtrex/traxtrex.dart';

void main() {
  final trex = Trex(
    id: 't',
    name: 'Ridge road',
    colour: trexColours[0],
    source: TrexSource.gpx,
    line: TrexLine([
      [(lat: 36.40, lon: -116.80), (lat: 36.42, lon: -116.80)],
    ]),
    createdAt: DateTime(2026, 12, 4),
  );

  List<MapOverlay> draw({
    bool reversed = false,
    ({TrailPoint from, TrailPoint to})? backTo,
  }) => trexOverlays(
    all: [trex],
    active: trex,
    showAll: true,
    dark: false,
    onTap: (_) {},
    reversed: reversed,
    backTo: backTo,
  );

  LatLng marker(List<MapOverlay> o, String id) =>
      o.whereType<MapMarker>().firstWhere((m) => m.id == id).position;

  test('followed from the end, the flags swap ends', () {
    expect(marker(draw(), 'trex-start').latitude, 36.40);
    expect(marker(draw(), 'trex-finish').latitude, 36.42);
    expect(marker(draw(reversed: true), 'trex-start').latitude, 36.42);
    expect(marker(draw(reversed: true), 'trex-finish').latitude, 36.40);
  });

  test('off the Trex, a dotted line back to it', () {
    expect(draw().any((o) => o.id == 'trex-back'), isFalse);
    final back = draw(
      backTo: (
        from: (lat: 36.41, lon: -116.79),
        to: (lat: 36.41, lon: -116.80),
      ),
    ).whereType<MapLine>().singleWhere((l) => l.id == 'trex-back');
    expect(back.pattern, MapLinePattern.dotted);
    expect(back.points.last.longitude, -116.80);
  });

  test('straight stretches dashed, the rest solid', () {
    final mixed = Trex(
      id: 'm',
      name: 'Across the wash',
      colour: trexColours[1],
      source: TrexSource.built,
      line: TrexLine(
        [
          [
            (lat: 36.40, lon: -116.80),
            (lat: 36.41, lon: -116.80),
            (lat: 36.42, lon: -116.79),
          ],
        ],
        straight: [
          [false, true],
        ],
      ),
      createdAt: DateTime(2026, 12, 4),
    );
    final lines = trexOverlays(
      all: [mixed],
      active: mixed,
      showAll: false,
      dark: false,
      onTap: (_) {},
    ).whereType<MapLine>().where((l) => l.id.startsWith('trex-active'));
    expect(lines.map((l) => l.pattern), [
      MapLinePattern.solid,
      MapLinePattern.dashed,
    ]);
  });

  test('zoomed out, the arrows thin so they stay apart', () {
    // 2.2 km: at zoom 16 (1 px is about a metre) 14 arrows 160 px apart;
    // at zoom 10 the whole Trex is 36 px, and one arrow says its way.
    int arrows(double? zoom) => trexOverlays(
      all: [trex],
      active: trex,
      showAll: false,
      dark: false,
      onTap: (_) {},
      zoom: zoom,
    ).where((o) => o.id.startsWith('trex-arrow')).length;
    expect(arrows(null), 3);
    expect(arrows(16), inInclusiveRange(12, 16));
    expect(arrows(13), 2);
    expect(arrows(10), 1);
  });

  test('the Trex whose sheet is open is drawn with its waypoints', () {
    final other = Trex(
      id: 'o',
      name: 'Canyon loop',
      colour: trexColours[1],
      source: TrexSource.gpx,
      line: TrexLine([
        [(lat: 36.50, lon: -116.80), (lat: 36.52, lon: -116.80)],
      ]),
      createdAt: DateTime(2026, 12, 4),
      waypoints: [
        TrexWaypoint(
          position: (lat: 36.51, lon: -116.80),
          alongM: 1100,
          offM: 0,
          name: 'Spring',
          symbol: 'Water Source',
        ),
      ],
    );
    List<MapOverlay> draw({Trex? opened, bool showAll = false}) => trexOverlays(
      all: [trex, other],
      active: trex,
      opened: opened,
      showAll: showAll,
      dark: false,
      onTap: (_) {},
    );
    Iterable<String> pins(List<MapOverlay> o) => o
        .whereType<MapMarker>()
        .where((m) => m.id.startsWith('trex-waypoint'))
        .map((m) => m.label ?? '');
    Iterable<MapLine> linesOf(List<MapOverlay> o) =>
        o.whereType<MapLine>().where((l) => l.id.startsWith('trex:o:'));

    // Not followed, the Trex layer off: nothing of it.
    expect(linesOf(draw()), isEmpty);
    expect(pins(draw()), isEmpty);

    // Its sheet open: its line in full colour and its waypoint, either way.
    for (final showAll in [false, true]) {
      final o = draw(opened: other, showAll: showAll);
      expect(linesOf(o), hasLength(1));
      expect(linesOf(o).single.color.a, 1);
      expect(pins(o), ['Spring']);
    }

    // The layer on, its sheet closed: muted, no waypoints.
    expect(linesOf(draw(showAll: true)).single.color.a, closeTo(0.6, 0.01));
    expect(pins(draw(showAll: true)), isEmpty);

    // The followed one's sheet open: drawn once, as followed.
    final own = draw(opened: trex);
    expect(own.where((o) => o.id.startsWith('trex:t:')), isEmpty);
    expect(own.where((o) => o.id == 'trex-start'), hasLength(1));
  });
}
