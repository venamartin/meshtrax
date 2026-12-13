import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/blank_picture.dart';

void main() {
  // A picture [w] wide and [h] high, each pixel the colour given for it.
  ByteData picture(int w, int h, List<int> Function(int x, int y) colour) {
    final data = ByteData(w * h * 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final c = colour(x, y);
        for (var k = 0; k < 3; k++) {
          data.setUint8((y * w + x) * 4 + k, c[k]);
        }
        data.setUint8((y * w + x) * 4 + 3, 255);
      }
    }
    return data;
  }

  // 100 wide and 60 high: 25 x 15 = 375 spots are looked at.
  bool blank(List<int> Function(int x, int y) colour) =>
      isBlankPicture(picture(100, 60, colour), 100);

  test('one colour, black or not', () {
    expect(blank((_, _) => [0, 0, 0]), isTrue);
    expect(blank((_, _) => [64, 224, 232]), isTrue);
  });

  test('a JPEG\'s small wobbles are still one colour', () {
    expect(blank((x, _) => [100, 100, x % 8 < 4 ? 100 : 124]), isTrue);
    expect(blank((x, _) => [100, 100, x % 8 < 4 ? 100 : 125]), isFalse);
  });

  test('a spot under 1 in 100 is blank, over it is a picture', () {
    // Spots fall on every fourth pixel: x < 12 on the top row is 3 of
    // 375, x < 16 is 4.
    List<int> Function(int, int) spot(int width) =>
        (x, y) => x < width && y < 4 ? [255, 255, 255] : [0, 0, 0];
    expect(blank(spot(12)), isTrue);
    expect(blank(spot(16)), isFalse);
  });

  test('exactly 1 in 100 is a picture', () {
    // 80 x 80: 20 x 20 = 400 spots, 4 of them white.
    final data = picture(
      80,
      80,
      (x, y) => x < 16 && y < 4 ? [255, 255, 255] : [0, 0, 0],
    );
    expect(isBlankPicture(data, 80), isFalse);
  });

  test('a dark scene is a picture', () {
    expect(blank((_, y) => y < 30 ? [10, 10, 20] : [40, 40, 60]), isFalse);
  });

  test('it looks at every fourth pixel along each row', () {
    // 102 wide: white everywhere but the looked-at columns.
    final data = picture(
      102,
      60,
      (x, _) => x % 4 == 0 ? [0, 0, 0] : [255, 255, 255],
    );
    expect(isBlankPicture(data, 102), isTrue);
  });
}
