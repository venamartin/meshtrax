import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:traxmap/traxmap.dart';

typedef _Ring = List<(double, double)>;

/// A places file as tool/make_world_places.py writes one: [places] are
/// (country code, country, name, rings), a ring's points (east, north) in
/// degrees.
Uint8List _file(List<(String, String, String, List<_Ring>)> places) {
  const grid = 200;
  final b = BytesBuilder();
  void u16(int v) => b.add([v & 0xFF, v >> 8]);
  void i32(int v) =>
      b.add((ByteData(4)..setInt32(0, v, Endian.little)).buffer.asUint8List());
  void text(String s) {
    final t = utf8.encode(s);
    b
      ..addByte(t.length)
      ..add(t);
  }

  List<int> varint(int v) {
    final out = <int>[];
    while (v >= 0x80) {
      out.add(v & 0x7F | 0x80);
      v >>= 7;
    }
    return out..add(v);
  }

  List<int> signed(int v) => varint(v >= 0 ? 2 * v : -2 * v - 1);

  final countries = <String>[];
  for (final p in places) {
    if (!countries.contains(p.$2)) countries.add(p.$2);
  }
  b.add(ascii.encode('TXPL'));
  b.addByte(1);
  u16(grid);
  u16(countries.length);
  for (final c in countries) {
    text(places.firstWhere((p) => p.$2 == c).$1);
    text(c);
  }
  u16(places.length);
  final all = <List<int>>[];
  for (final (_, country, name, rings) in places) {
    final cells = [
      for (final r in rings)
        [for (final (x, y) in r) ((x * grid).round(), (y * grid).round())],
    ];
    final data = <int>[...varint(cells.length)];
    for (final r in cells) {
      data.addAll(varint(r.length));
      var px = 0, py = 0;
      for (final (x, y) in r) {
        data
          ..addAll(signed(x - px))
          ..addAll(signed(y - py));
        px = x;
        py = y;
      }
    }
    final xs = [for (final r in cells) ...r.map((p) => p.$1)];
    final ys = [for (final r in cells) ...r.map((p) => p.$2)];
    u16(countries.indexOf(country));
    text(name);
    i32(xs.reduce((a, c) => a < c ? a : c));
    i32(ys.reduce((a, c) => a < c ? a : c));
    i32(xs.reduce((a, c) => a > c ? a : c));
    i32(ys.reduce((a, c) => a > c ? a : c));
    b.add(
      (ByteData(
        4,
      )..setUint32(0, data.length, Endian.little)).buffer.asUint8List(),
    );
    all.add(data);
  }
  all.forEach(b.add);
  return b.toBytes();
}

_Ring _box(double west, double south, double east, double north) => [
  (west, south),
  (east, south),
  (east, north),
  (west, north),
];

void main() {
  // Two states of one country side by side, the first with a lake in it,
  // and another country's state to the east of them.
  final places = WorldPlaces.parse(
    _file([
      (
        'USA',
        'United States',
        'West',
        [_box(0, 0, 1, 1), _box(0.4, 0.4, 0.6, 0.6)],
      ),
      ('USA', 'United States', 'East', [_box(1, 0, 2, 1)]),
      ('MX', 'Mexico', 'Far', [_box(2, 0, 3, 1)]),
    ]),
  );

  // A walk through [corners] (east, north), a point every 500 m or so and
  // one at each corner.
  List<LatLng> line(List<(double, double)> corners) {
    const step = 0.0045;
    final out = <LatLng>[];
    for (var i = 0; i + 1 < corners.length; i++) {
      final (ax, ay) = corners[i];
      final (bx, by) = corners[i + 1];
      final far = (bx - ax).abs() > (by - ay).abs() ? bx - ax : by - ay;
      for (var k = 0; k * step < far.abs(); k++) {
        final t = k * step / far.abs();
        out.add(LatLng(ay + (by - ay) * t, ax + (bx - ax) * t));
      }
    }
    return out..add(LatLng(corners.last.$2, corners.last.$1));
  }

  test('a point is in the place whose rings hold it, a hole left out', () {
    expect(places.length, 3);
    expect(places.countries, 2);
    expect(places.at(const LatLng(0.2, 0.2))!.name, 'West');
    expect(places.at(const LatLng(0.5, 0.5)), isNull, reason: 'the lake');
    final far = places.at(const LatLng(0.5, 2.5))!;
    expect((far.name, far.country, far.countryCode), ('Far', 'Mexico', 'MX'));
    expect(places.at(const LatLng(5, 5)), isNull);
  });

  test("a line's places come in order from its start, each once", () {
    final there = places.along(line([(0.2, 0.2), (1.5, 0.2)]));
    expect(there.map((p) => p.name), ['West', 'East']);
    final back = places.along(line([(1.5, 0.2), (0.2, 0.2), (1.5, 0.8)]));
    expect(back.map((p) => p.name), ['East', 'West']);
  });

  test("a place a line only clips isn't one of its places", () {
    // 300 m into East, which the outlines aren't good for.
    expect(places.along(line([(0.5, 0.2), (1.003, 0.2)])).map((p) => p.name), [
      'West',
    ]);
    // A line shorter than that is where most of it is.
    expect(
      places.along(line([(0.999, 0.2), (1.002, 0.2)])).map((p) => p.name),
      hasLength(1),
    );
    expect(places.along(line([(5, 5), (5.1, 5)])), isEmpty);
  });

  test('one country: the names; more: each with its country', () {
    expect(
      worldPlacesText(places.along(line([(0.2, 0.2), (1.5, 0.2)]))),
      'West • East',
    );
    expect(
      worldPlacesText(places.along(line([(1.5, 0.2), (2.5, 0.2)]))),
      'East USA • Far MX',
    );
    expect(worldPlacesText(const []), '');
    expect(
      worldPlacesText(const [
        WorldPlace('Monaco', 'Monaco', 'MC'),
        WorldPlace('Alpes-Maritimes', 'France', ''),
      ]),
      'Monaco • Alpes-Maritimes France',
    );
  });

  test('the bundled file names real places', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final world = await loadBundledPlaces();
    expect(world.length, greaterThan(4000));
    expect(world.countries, greaterThan(200));
    WorldPlace at(double lat, double lon) => world.at(LatLng(lat, lon))!;
    expect(at(36.40, -116.80).name, 'California');
    expect(at(36.40, -116.80).countryCode, 'USA');
    expect(at(36.17, -115.14).name, 'Nevada');
    expect(at(32.56, -116.63).name, 'Baja California');
    expect(at(32.56, -116.63).countryCode, 'MX');
    expect(at(47.421, 10.985).name, 'Bavaria');
    expect(world.at(const LatLng(20, -150)), isNull, reason: 'the Pacific');
    // From San Diego County over the border at Tecate.
    expect(
      worldPlacesText(
        world.along(
          line([(-116.60, 32.70), (-116.62, 32.60), (-116.60, 32.45)]),
        ),
      ),
      'California USA • Baja California MX',
    );
  });

  test('anything but a places file is refused', () {
    expect(
      () => WorldPlaces.parse(Uint8List.fromList(utf8.encode('<gpx></gpx>'))),
      throwsFormatException,
    );
    final whole = _file([
      ('USA', 'United States', 'West', [_box(0, 0, 1, 1)]),
    ]);
    expect(
      () =>
          WorldPlaces.parse(Uint8List.sublistView(whole, 0, whole.length - 3)),
      throwsFormatException,
    );
  });
}
