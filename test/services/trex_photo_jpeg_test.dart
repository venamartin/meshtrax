import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:meshtrax/services/trex_photo_jpeg.dart';

/// A picture of [w] by [h] pixels, red on the half [redFirst] and blue on
/// the other: top and bottom, or left and right when [sideways].
img.Image picture(int w, int h, {bool sideways = false}) {
  final p = img.Image(width: w, height: h);
  final red = img.ColorRgb8(230, 20, 20), blue = img.ColorRgb8(20, 20, 230);
  img.fill(p, color: blue);
  img.fillRect(
    p,
    x1: 0,
    y1: 0,
    x2: sideways ? w ~/ 2 : w,
    y2: sideways ? h : h ~/ 2,
    color: red,
  );
  return p;
}

/// [bytes] as the app shows it: its size, and how red it is at the middle
/// of its top and of its bottom quarter.
Future<({int w, int h, int top, int bottom})> shown(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final image = (await codec.getNextFrame()).image;
  final rgba = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  int red(int x, int y) => rgba.getUint8((y * image.width + x) * 4);
  final seen = (
    w: image.width,
    h: image.height,
    top: red(image.width ~/ 2, image.height ~/ 8),
    bottom: red(image.width ~/ 2, image.height * 7 ~/ 8),
  );
  image.dispose();
  codec.dispose();
  return seen;
}

bool isJpeg(Uint8List b) => b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF;

void main() {
  // A review, 2026-12-08: the picker is asked for a 1600 px JPEG, and only
  // a phone's gives one. A computer's hands over the file as it is.
  test('a large JPEG is scaled down to 1600 px on its longest side', () async {
    final big = img.encodeJpg(picture(3200, 2400), quality: 95);
    final kept = (await trexPhotoJpeg(big))!;
    expect(isJpeg(kept), isTrue);
    final s = await shown(kept);
    expect((s.w, s.h), (1600, 1200));
    expect(s.top, greaterThan(200), reason: 'red on top');
    expect(s.bottom, lessThan(60), reason: 'blue below');
    expect(kept.length, lessThan(big.length));
  });

  test('a tall one too', () async {
    final big = img.encodeJpg(picture(1500, 3000), quality: 95);
    final s = await shown((await trexPhotoJpeg(big))!);
    expect((s.w, s.h), (800, 1600));
    expect(s.top, greaterThan(200));
    expect(s.bottom, lessThan(60));
  });

  test('one stored sideways comes out the right way up', () async {
    // Stored 3200 wide and 1600 tall with orientation 6: upright it is
    // 1600 wide and 3200 tall, red on top.
    final stored = picture(3200, 1600, sideways: true)
      ..exif.imageIfd.orientation = 6;
    final big = img.encodeJpg(stored, quality: 95);
    final before = await shown(big);
    expect((before.w, before.h), (1600, 3200), reason: 'the test picture');
    final kept = (await trexPhotoJpeg(big))!;
    final s = await shown(kept);
    expect((s.w, s.h), (800, 1600));
    expect(s.top, greaterThan(200), reason: 'red on top');
    expect(s.bottom, lessThan(60), reason: 'blue below');
  });

  test('a JPEG within 1600 px is kept as it is, as a phone hands it '
      'over', () async {
    final small = img.encodeJpg(picture(1600, 1200), quality: 85);
    expect(await trexPhotoJpeg(small), same(small));
    final sideways = File('test/fixtures/photo-orientation-6.jpg')
        .readAsBytesSync();
    expect(await trexPhotoJpeg(sideways), same(sideways));
  });

  test('a picture of another kind becomes a JPEG', () async {
    final png = img.encodePng(picture(800, 600));
    final kept = (await trexPhotoJpeg(png))!;
    expect(isJpeg(kept), isTrue);
    final s = await shown(kept);
    expect((s.w, s.h), (800, 600));
    expect(s.top, greaterThan(200));
    expect(s.bottom, lessThan(60));

    final large = img.encodePng(picture(2400, 1200));
    final scaled = await shown((await trexPhotoJpeg(large))!);
    expect((scaled.w, scaled.h), (1600, 800));
  });

  test('what is no picture is not kept', () async {
    expect(await trexPhotoJpeg(Uint8List.fromList([1, 2, 3, 4, 5])), isNull);
    expect(await trexPhotoJpeg(Uint8List(0)), isNull);
    // A JPEG cut off after its first bytes.
    final cut = img.encodeJpg(picture(3200, 2400)).sublist(0, 12);
    expect(await trexPhotoJpeg(cut), isNull);
  });
}
