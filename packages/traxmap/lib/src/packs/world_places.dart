import 'dart:convert';
import 'dart:typed_data';

import 'geo.dart';

/// A state or province, and the country it is in.
class WorldPlace {
  const WorldPlace(this.name, this.country, this.countryCode);

  final String name;
  final String country;

  /// The country's short code as people say it ("USA", "MX"); '' where it
  /// has none.
  final String countryCode;

  @override
  bool operator ==(Object other) =>
      other is WorldPlace && other.name == name && other.country == country;

  @override
  int get hashCode => Object.hash(name, country);

  @override
  String toString() => '$name, $country';
}

/// The world's states and provinces, bundled beside the base map
/// (`assets/world/states.bin`, [loadBundledPlaces]): which one a point is
/// in, and which ones a line passes through.
///
/// The file is Natural Earth's states and provinces, the base map's own
/// source, each outline thinned to 0.004 of a degree and put on a grid of
/// 1/200 of a degree, so a border is right to about 700 m. Its making
/// belongs with the base map's, in traxmapmaker. Its layout, little-endian:
///
///     "TXPL", version 1 (1 byte), grid cells in a degree (2 bytes)
///     countries (2 bytes), each: its code and its name
///     places (2 bytes), each: its country (2 bytes), its name, the box
///         around it (west, south, east, north: 4 bytes each, in cells),
///         the bytes its rings take (4 bytes)
///     every place's rings, in the same order
///
/// A code or a name is a length byte and UTF-8. A place's rings: how many,
/// then each as its number of points, its first point (east, north in
/// cells) and a step to each next one, all as varints, zigzag where they
/// can be negative. A ring closes itself, and a hole is a ring like any
/// other.
class WorldPlaces {
  WorldPlaces._(this._bytes, this._grid, this._countries, this._regions);

  /// Reads the file; throws a [FormatException] when it isn't one.
  factory WorldPlaces.parse(Uint8List bytes) {
    if (bytes.length < 11 ||
        ascii.decode(bytes.sublist(0, 4), allowInvalid: true) != 'TXPL' ||
        bytes[4] != 1) {
      throw const FormatException('not a places file');
    }
    final data = ByteData.sublistView(bytes);
    var o = 5;
    String text() {
      final n = bytes[o++];
      final s = utf8.decode(bytes.sublist(o, o + n));
      o += n;
      return s;
    }

    try {
      final grid = data.getUint16(o, Endian.little);
      o += 2;
      final countries = <(String, String)>[];
      final countryCount = data.getUint16(o, Endian.little);
      o += 2;
      for (var i = 0; i < countryCount; i++) {
        countries.add((text(), text()));
      }
      final regionCount = data.getUint16(o, Endian.little);
      o += 2;
      final heads = <(int, String, int, int, int, int, int)>[];
      for (var i = 0; i < regionCount; i++) {
        final country = data.getUint16(o, Endian.little);
        o += 2;
        final name = text();
        heads.add((
          country,
          name,
          data.getInt32(o, Endian.little),
          data.getInt32(o + 4, Endian.little),
          data.getInt32(o + 8, Endian.little),
          data.getInt32(o + 12, Endian.little),
          data.getUint32(o + 16, Endian.little),
        ));
        o += 20;
      }
      final regions = <_Region>[];
      for (final (country, name, west, south, east, north, length) in heads) {
        if (country >= countries.length || o + length > bytes.length) {
          throw const FormatException('a broken places file');
        }
        regions.add(
          _Region(
            WorldPlace(name, countries[country].$2, countries[country].$1),
            west,
            south,
            east,
            north,
            o,
          ),
        );
        o += length;
      }
      return WorldPlaces._(bytes, grid, countries.length, regions);
    } on RangeError {
      throw const FormatException('a short places file');
    }
  }

  final Uint8List _bytes;
  final int _grid;
  final int _countries;
  final List<_Region> _regions;

  /// How many states and provinces it holds, in how many countries.
  int get length => _regions.length;
  int get countries => _countries;

  /// The place [p] is in; null at sea, or between two outlines.
  WorldPlace? at(LatLng p) => _regionAt(p, null)?.place;

  /// The places a line through [points] passes through, in order from its
  /// start, each once. A place counts once [atLeast] of the points are in
  /// it: the outlines are right to about 700 m, so a point or two just over
  /// a border could be the neighbour's. When none has that many, the one
  /// with the most.
  List<WorldPlace> along(Iterable<LatLng> points, {int atLeast = 2}) {
    final seen = <_Region, int>{};
    _Region? last;
    for (final p in points) {
      final r = _regionAt(p, last);
      if (r == null) continue;
      seen[r] = (seen[r] ?? 0) + 1;
      last = r;
    }
    if (seen.isEmpty) return const [];
    final enough = [
      for (final e in seen.entries)
        if (e.value >= atLeast) e.key.place,
    ];
    if (enough.isNotEmpty) return enough;
    final most = seen.entries.reduce((a, b) => b.value > a.value ? b : a);
    return [most.key.place];
  }

  _Region? _regionAt(LatLng p, _Region? likely) {
    final x = ((p.longitude + 180) % 360 - 180) * _grid, y = p.latitude * _grid;
    if (likely != null && _inside(likely, x, y)) return likely;
    for (final r in _regions) {
      if (!identical(r, likely) && _inside(r, x, y)) return r;
    }
    return null;
  }

  /// Inside an odd number of its rings: a hole is a ring too.
  bool _inside(_Region r, double x, double y) {
    if (x < r.west || x > r.east || y < r.south || y > r.north) return false;
    var inside = false;
    for (final ring in r.rings ??= _rings(r.offset)) {
      final n = ring.length ~/ 2;
      for (var i = 0, j = n - 1; i < n; j = i++) {
        final xi = ring[2 * i], yi = ring[2 * i + 1];
        final xj = ring[2 * j], yj = ring[2 * j + 1];
        if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) {
          inside = !inside;
        }
      }
    }
    return inside;
  }

  List<Int32List> _rings(int offset) {
    var o = offset;
    int varint() {
      var v = 0, shift = 0;
      while (true) {
        final b = _bytes[o++];
        v |= (b & 0x7F) << shift;
        if (b & 0x80 == 0) return v;
        shift += 7;
      }
    }

    int signed() {
      final u = varint();
      return u.isEven ? u ~/ 2 : -(u + 1) ~/ 2;
    }

    final rings = <Int32List>[];
    final count = varint();
    for (var k = 0; k < count; k++) {
      final n = varint();
      final ring = Int32List(2 * n);
      var x = 0, y = 0;
      for (var i = 0; i < n; i++) {
        x += signed();
        y += signed();
        ring[2 * i] = x;
        ring[2 * i + 1] = y;
      }
      rings.add(ring);
    }
    return rings;
  }
}

class _Region {
  _Region(
    this.place,
    this.west,
    this.south,
    this.east,
    this.north,
    this.offset,
  );

  final WorldPlace place;
  final int west, south, east, north;

  /// Where its rings start in the file; read when a point first falls in
  /// its box.
  final int offset;
  List<Int32List>? rings;
}

/// [places] as one line: "California • Nevada", and with each one's country
/// when they aren't all in one: "California USA • Baja California MX".
String worldPlacesText(List<WorldPlace> places) {
  final abroad = places.map((p) => p.country).toSet().length > 1;
  return [
    for (final p in places)
      if (!abroad)
        p.name
      else if (p.name == p.country)
        p.name
      else
        '${p.name} ${p.countryCode.isEmpty ? p.country : p.countryCode}',
  ].join(' • ');
}
