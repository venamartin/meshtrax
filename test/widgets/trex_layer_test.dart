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
}
