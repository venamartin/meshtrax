import 'package:test/test.dart';
import 'package:traxvoice/traxvoice.dart';

import 'golden.dart';

void main() {
  final file = modelFile('mimi_rvq_4cb.bin');
  final skip = file == null ? needsModels : null;
  final g = golden('quantizer_vectors.json');

  test('same codes as litert_mimi.py, and the same latents back', () {
    final q = VoiceQuantizer.parse(file!.readAsBytesSync());
    final frames = g['frames'] as int;
    final codes = [
      for (final c in g['codes'] as List) List<int>.from(c as List),
    ];
    expect(q.quantize(floats(g['latents'] as String), frames, 4), codes);
    expect(q.quantize(floats(g['latents'] as String), frames, 2), [
      for (final c in codes) c.sublist(0, 2),
    ]);
    for (final n in [2, 4]) {
      final want = floats(g['dequantized_$n'] as String);
      final got = q.dequantize([for (final c in codes) c.sublist(0, n)]);
      expect(got.length, want.length);
      var worst = 0.0;
      for (var i = 0; i < got.length; i++) {
        worst = (got[i] - want[i]).abs() > worst
            ? (got[i] - want[i]).abs()
            : worst;
      }
      expect(worst, lessThan(1e-4), reason: '$n codebooks');
    }
  }, skip: skip);

  test('refuses a file of the wrong size', () {
    expect(
      () => VoiceQuantizer.parse(floats('AAAAAA==').buffer.asUint8List()),
      throwsFormatException,
    );
  });
}
