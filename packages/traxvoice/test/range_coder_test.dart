import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxvoice/traxvoice.dart';

import 'golden.dart';

List<int> cumulative(List<int> f) {
  final c = [0];
  for (final x in f) {
    c.add(c.last + x);
  }
  return c;
}

Uint8List encodeAll(List<int> freqs, List<int> symbols) {
  final cum = cumulative(freqs);
  final enc = RangeEncoder();
  for (final s in symbols) {
    enc.encode(cum[s], freqs[s], cum.last);
  }
  return enc.finish();
}

List<int> decodeAll(List<int> freqs, Uint8List bytes, int n) {
  final cum = cumulative(freqs);
  final dec = RangeDecoder(bytes);
  return [
    for (var i = 0; i < n; i++)
      () {
        final t = dec.target(cum.last);
        var s = 0;
        while (cum[s + 1] <= t) {
          s++;
        }
        dec.consume(cum[s], freqs[s]);
        return s;
      }(),
  ];
}

void main() {
  test('same bytes as the Python coder', () {
    for (final c in golden('coder_vectors.json')['range_coder'] as List) {
      final f = c['freqs'];
      final freqs = f is String
          ? List.filled(int.parse(f.split('*')[1].trim()), 1)
          : List<int>.from(f as List);
      final symbols = List<int>.from(c['symbols'] as List);
      final bytes = encodeAll(freqs, symbols);
      expect(bytes, hex(c['bytes'] as String), reason: 'freqs $f');
      expect(decodeAll(freqs, bytes, symbols.length), symbols);
    }
  });

  test('round trip, random tables and symbols', () {
    final rng = Random(1);
    for (var trial = 0; trial < 2000; trial++) {
      final n = [2, 5, 300, 2048][rng.nextInt(4)];
      final total = 1 << (rng.nextBool() ? 15 : 16);
      final freqs = List.filled(n, 1);
      final skew = [1, 3, n][rng.nextInt(3)];
      for (var i = 0; i < total - n; i++) {
        freqs[rng.nextInt(min(n, skew))]++;
      }
      final cum = cumulative(freqs);
      final symbols = [
        for (var i = 0; i < rng.nextInt(200); i++)
          rng.nextDouble() < 0.9
              ? () {
                  final t = rng.nextInt(total);
                  var s = 0;
                  while (cum[s + 1] <= t) {
                    s++;
                  }
                  return s;
                }()
              : rng.nextInt(n),
      ];
      final bytes = encodeAll(freqs, symbols);
      expect(
        decodeAll(freqs, bytes, symbols.length),
        symbols,
        reason: 'trial $trial',
      );
    }
  });

  test('a finished stream drops trailing zero bytes', () {
    final bytes = encodeAll([1, 1], List.filled(16, 0));
    expect(bytes.isEmpty || bytes.last != 0, isTrue);
  });
}
