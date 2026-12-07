import 'dart:math';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';

void main() {
  test('ids count up from where they start, and wrap around 255 to 0', () {
    final ids = DtpIdAllocator(seed: 255);
    expect(ids.next(), 255);
    expect(ids.next(), 0);
    expect(ids.next(), 1);
  });

  test('a sender with no number to go on starts at random, within a byte',
      () {
    for (var seed = 0; seed < 50; seed++) {
      final id = DtpIdAllocator(random: Random(seed)).next();
      expect(id, inInclusiveRange(0, 255));
    }
  });
}
