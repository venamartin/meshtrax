import 'dart:typed_data';

/// Whether a picture ([rgba] pixels, [width] wide) is all but one flat
/// colour: of every fourth pixel across and down, fewer than 1 in 100 are
/// more than 24 away from its usual colour in red, green or blue.
///
/// Set on 1,710 first frames of YouTube Shorts: those under the line are
/// black or white with at most a speck or a small word, which in a tall box
/// looks like no picture at all.
bool isBlankPicture(ByteData rgba, int width) {
  final height = rgba.lengthInBytes ~/ (4 * width);
  final spots = [
    for (var y = 0; y < height; y += 4)
      for (var x = 0; x < width; x += 4) (y * width + x) * 4,
  ];
  // The middle value of one channel over the spots.
  int usual(int channel) {
    final counts = List.filled(256, 0);
    for (final i in spots) {
      counts[rgba.getUint8(i + channel)]++;
    }
    var seen = 0;
    for (var value = 0; value < 255; value++) {
      seen += counts[value];
      if (seen * 2 > spots.length) return value;
    }
    return 255;
  }

  final colour = [usual(0), usual(1), usual(2)];
  final off = spots.where(
    (i) => [0, 1, 2].any((c) => (rgba.getUint8(i + c) - colour[c]).abs() > 24),
  );
  return off.length * 100 < spots.length;
}
