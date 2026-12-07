import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

/// A JPEG with only an EXIF segment holding [lat] and [lon] as GPS tags,
/// in [endian] byte order.
Uint8List jpegAt(double lat, double lon, {Endian endian = Endian.little}) {
  final t = ByteData(200);
  final e = endian;
  t
    ..setUint8(0, e == Endian.little ? 0x49 : 0x4D)
    ..setUint8(1, e == Endian.little ? 0x49 : 0x4D)
    ..setUint16(2, 42, e)
    ..setUint32(4, 8, e);
  // IFD0 at 8: one entry, the GPS IFD's place.
  t
    ..setUint16(8, 1, e)
    ..setUint16(10, 0x8825, e)
    ..setUint16(12, 4, e)
    ..setUint32(14, 1, e)
    ..setUint32(18, 26, e)
    ..setUint32(22, 0, e);
  // The GPS IFD at 26: four entries, then the rationals at 80 and 104.
  void entry(int i, int tag, int type, int count, int value) {
    final at = 28 + i * 12;
    t
      ..setUint16(at, tag, e)
      ..setUint16(at + 2, type, e)
      ..setUint32(at + 4, count, e)
      ..setUint32(at + 8, value, e);
  }

  void ascii(int i, int tag, String c) {
    entry(i, tag, 2, 2, 0);
    t.setUint8(28 + i * 12 + 8, c.codeUnitAt(0));
  }

  void dms(int at, double v) {
    final d = v.abs().floor();
    final m = ((v.abs() - d) * 60).floor();
    final s = ((v.abs() - d - m / 60) * 3600 * 1000).round();
    for (final (i, (n, den)) in [(d, 1), (m, 1), (s, 1000)].indexed) {
      t
        ..setUint32(at + i * 8, n, e)
        ..setUint32(at + i * 8 + 4, den, e);
    }
  }

  t.setUint16(26, 4, e);
  ascii(0, 1, lat < 0 ? 'S' : 'N');
  entry(1, 2, 5, 3, 80);
  ascii(2, 3, lon < 0 ? 'W' : 'E');
  entry(3, 4, 5, 3, 104);
  t.setUint32(76, 0, e);
  dms(80, lat);
  dms(104, lon);
  final tiff = t.buffer.asUint8List();
  final length = 2 + 6 + tiff.length;
  return Uint8List.fromList([
    0xFF, 0xD8, //
    0xFF, 0xE0, 0, 4, 0, 0, // an empty APP0 first
    0xFF, 0xE1, length >> 8, length & 0xFF,
    ...'Exif'.codeUnits, 0, 0,
    ...tiff,
    0xFF, 0xDA, 0, 2,
  ]);
}

void main() {
  test("a photo's place, in either byte order", () {
    for (final e in [Endian.little, Endian.big]) {
      final p = jpegGpsPosition(jpegAt(36.4570, -116.8660, endian: e))!;
      expect(p.lat, closeTo(36.4570, 1e-6));
      expect(p.lon, closeTo(-116.8660, 1e-6));
    }
  });

  test('none without GPS tags, or with them emptied', () {
    expect(
      jpegGpsPosition(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xDA])),
      isNull,
    );
    expect(jpegGpsPosition(jpegAt(0, 0)), isNull);
    expect(
      jpegGpsPosition(Uint8List.fromList('not a photo'.codeUnits)),
      isNull,
    );
    final cut = jpegAt(36.4, -116.8);
    expect(jpegGpsPosition(Uint8List.sublistView(cut, 0, 60)), isNull);
  });
}
