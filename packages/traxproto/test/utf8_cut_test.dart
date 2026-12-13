import 'dart:convert';

import 'package:test/test.dart';
import 'package:traxproto/traxproto.dart';

void main() {
  test('a text that fits stays whole', () {
    expect(cutUtf8('Base camp', 9), 'Base camp');
    expect(cutUtf8('', 4), '');
  });

  test('a text cut ends between characters, at the most that fits', () {
    expect(cutUtf8('Base camp', 4), 'Base');
    expect(cutUtf8('ab🌲', 5), 'ab', reason: 'the tree takes 4 bytes');
    expect(cutUtf8('ab🌲', 6), 'ab🌲');
    expect(cutUtf8('é' * 31, 31), 'é' * 15);
    expect(utf8.encode(cutUtf8('é' * 31, 31)), hasLength(30));
    expect(cutUtf8('🌲', 0), '');
  });
}
