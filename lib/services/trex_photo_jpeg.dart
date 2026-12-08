import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;

/// The longest side, in pixels, of the picture a Trex keeps of a photo,
/// and its JPEG quality.
const trexPhotoMaxPx = 1600;
const trexPhotoQuality = 85;

/// [picked] as the picture a Trex keeps: a JPEG no wider or taller than
/// [trexPhotoMaxPx]. The picker is asked for one, and only a phone's gives
/// one: a computer's hands over the file as it is, of any size and kind.
/// A JPEG that fits is kept as it is; anything else is scaled down and
/// written again, the right way up. Null when it isn't a picture this
/// device can read.
Future<Uint8List?> trexPhotoJpeg(Uint8List picked) async {
  final isJpeg =
      picked.length > 2 &&
      picked[0] == 0xFF &&
      picked[1] == 0xD8 &&
      picked[2] == 0xFF;
  ui.Codec? codec;
  ui.Image? image;
  try {
    var fits = false;
    codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(picked),
      getTargetSize: (w, h) {
        final longest = max(w, h);
        fits = longest <= trexPhotoMaxPx;
        if (fits) return const ui.TargetImageSize();
        return ui.TargetImageSize(
          width: max(1, (w * trexPhotoMaxPx / longest).round()),
          height: max(1, (h * trexPhotoMaxPx / longest).round()),
        );
      },
    );
    if (fits && isJpeg) return picked;
    image = (await codec.getNextFrame()).image;
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (rgba == null) return null;
    return await compute(_jpeg, (
      width: image.width,
      height: image.height,
      rgba: rgba.buffer.asUint8List(rgba.offsetInBytes, rgba.lengthInBytes),
    ));
  } on Object {
    return null;
  } finally {
    image?.dispose();
    codec?.dispose();
  }
}

Uint8List _jpeg(({int width, int height, Uint8List rgba}) p) => img.encodeJpg(
  img.Image.fromBytes(
    width: p.width,
    height: p.height,
    bytes: p.rgba.buffer,
    bytesOffset: p.rgba.offsetInBytes,
    numChannels: 4,
  ),
  quality: trexPhotoQuality,
  chroma: img.JpegChroma.yuv420,
);
