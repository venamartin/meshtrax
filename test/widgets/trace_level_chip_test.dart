import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/widgets/trace_level_chip.dart';
import 'package:traxmap/latlong2.dart';
import 'package:traxmap/traxmap.dart' hide LatLng, LatLngBounds;

void main() {
  // This radio, A about 8 km east of it, B about 5.5 km north of A: out to
  // B over A, and back the same way.
  const me = LatLng(41.80, -71.50);
  const a = LatLng(41.80, -71.40);
  const b = LatLng(41.85, -71.40);
  const levels = [12.0, 11.5, 9.8, 12.5];

  List<String> ids(List<MapMarker> chips) => [for (final c in chips) c.id];

  test('zoomed in, each link has its level, a third of the way from the '
      'radio that heard it', () {
    final chips = traceLevelMarkers(
      levels: levels,
      out: const [me, a, b],
      back: const [b, a, me],
      zoom: 12,
      spreadingFactor: 7,
    );
    expect(ids(chips), [
      'trace-level:0',
      'trace-level:1',
      'trace-level:2',
      'trace-level:3',
    ]);
    LatLng at(int i) => chips[i].position.toLatLong2();
    // A heard this radio: on the line between them, near A.
    expect(at(0).latitude, closeTo(41.80, 1e-6));
    expect(at(0).longitude, closeTo(-71.4333, 1e-3));
    // B heard A: near B.
    expect(at(1).latitude, closeTo(41.8333, 1e-3));
    // A heard B: near A.
    expect(at(2).latitude, closeTo(41.8167, 1e-3));
    // This radio heard A: near this radio.
    expect(at(3).longitude, closeTo(-71.4667, 1e-3));
    final chip = chips.first.child! as TraceLevelChip;
    expect(chip.level, 12.0);
    expect(chip.tier, 0);
    expect(chips.every((c) => !c.receivesGestures), isTrue);
  });

  test('zoomed out, none fits', () {
    expect(
      traceLevelMarkers(
        levels: levels,
        out: const [me, a, b],
        back: const [b, a, me],
        zoom: 6,
        spreadingFactor: 7,
      ),
      isEmpty,
    );
  });

  test('a link with a radio that has no place has no level', () {
    final chips = traceLevelMarkers(
      levels: levels,
      out: const [null, a, b],
      back: const [b, a, null],
      zoom: 12,
      spreadingFactor: 7,
    );
    expect(ids(chips), ['trace-level:1', 'trace-level:2']);
  });

  test('levels that do not match the links show nothing', () {
    expect(
      traceLevelMarkers(
        levels: const [12.0, 11.5, 9.8],
        out: const [me, a, b],
        back: const [b, a, me],
        zoom: 12,
        spreadingFactor: 7,
      ),
      isEmpty,
    );
  });

  testWidgets('the chip shows the decibels', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: TraceLevelChip(level: -2.4, tier: 1)),
      ),
    );
    expect(find.text('−2 dB'), findsOneWidget);
  });
}
