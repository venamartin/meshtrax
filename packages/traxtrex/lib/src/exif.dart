import 'dart:typed_data';

import 'package:traxshare/traxshare.dart' show TrailPoint;

/// Where a JPEG photo was taken, from its EXIF GPS tags; null when it has
/// none (or the phone took them out), or they make no sense.
TrailPoint? jpegGpsPosition(Uint8List jpeg) {
  try {
    final tiff = _exifTiff(jpeg);
    if (tiff == null) return null;
    return _gps(tiff);
  } on RangeError {
    return null;
  }
}

/// The TIFF block of a JPEG's EXIF segment (APP1, "Exif\0\0").
ByteData? _exifTiff(Uint8List jpeg) {
  if (jpeg.length < 4 || jpeg[0] != 0xFF || jpeg[1] != 0xD8) return null;
  var o = 2;
  while (o + 4 <= jpeg.length && jpeg[o] == 0xFF) {
    final marker = jpeg[o + 1];
    // Start of scan: the picture itself, no more segments.
    if (marker == 0xDA) return null;
    final length = jpeg[o + 2] << 8 | jpeg[o + 3];
    if (length < 2 || o + 2 + length > jpeg.length) return null;
    if (marker == 0xE1 &&
        length >= 8 &&
        jpeg[o + 4] == 0x45 && // E
        jpeg[o + 5] == 0x78 && // x
        jpeg[o + 6] == 0x69 && // i
        jpeg[o + 7] == 0x66 && // f
        jpeg[o + 8] == 0 &&
        jpeg[o + 9] == 0) {
      return ByteData.sublistView(jpeg, o + 10, o + 2 + length);
    }
    o += 2 + length;
  }
  return null;
}

TrailPoint? _gps(ByteData t) {
  final Endian e;
  if (t.getUint8(0) == 0x49 && t.getUint8(1) == 0x49) {
    e = Endian.little;
  } else if (t.getUint8(0) == 0x4D && t.getUint8(1) == 0x4D) {
    e = Endian.big;
  } else {
    return null;
  }
  if (t.getUint16(2, e) != 42) return null;
  final ifd0 = t.getUint32(4, e);
  final gpsIfd = _entries(t, ifd0, e)[0x8825]?.value;
  if (gpsIfd == null) return null;
  final gps = _entries(t, gpsIfd, e);
  String? ref(int tag) {
    final entry = gps[tag];
    return entry == null ? null : String.fromCharCode(entry.inline & 0xFF);
  }

  double? degrees(int tag) {
    final entry = gps[tag];
    if (entry == null || entry.type != 5 || entry.count != 3) return null;
    var d = 0.0;
    for (var i = 0; i < 3; i++) {
      final num = t.getUint32(entry.value + i * 8, e);
      final den = t.getUint32(entry.value + i * 8 + 4, e);
      if (den == 0) return null;
      d += num / den / [1, 60, 3600][i];
    }
    return d;
  }

  final lat = degrees(2), lon = degrees(4);
  if (lat == null || lon == null) return null;
  final p = (lat: ref(1) == 'S' ? -lat : lat, lon: ref(3) == 'W' ? -lon : lon);
  // 0,0 is what a phone that took the place out leaves behind.
  if (p.lat.abs() > 90 || p.lon.abs() > 180 || (p.lat == 0 && p.lon == 0)) {
    return null;
  }
  return p;
}

typedef _Entry = ({int type, int count, int value, int inline});

/// An IFD's entries by tag: each its type, count, and its 4-byte value (or
/// offset), and that value's first byte as written, for one-character
/// strings.
Map<int, _Entry> _entries(ByteData t, int at, Endian e) {
  final n = t.getUint16(at, e);
  return {
    for (var i = 0; i < n; i++)
      t.getUint16(at + 2 + i * 12, e): (
        type: t.getUint16(at + 2 + i * 12 + 2, e),
        count: t.getUint32(at + 2 + i * 12 + 4, e),
        value: t.getUint32(at + 2 + i * 12 + 8, e),
        inline: t.getUint8(at + 2 + i * 12 + 8),
      ),
  };
}
