import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxvoice/traxvoice.dart';

import 'golden.dart';

void main() {
  final g = golden('trim_vectors.json');
  final sr = g['sample_rate'] as int;
  final hop = g['frame_samples'] as int;
  final probs = List<double>.from(g['probs'] as List);

  test('pauses as pauses.py finds them', () {
    final got = voicePauses(probs, hop, sampleRate: sr);
    expect([
      for (final s in got) [s.start, s.end],
    ], g['pauses']);
  });

  test('shortened as pauses.py shortens', () {
    final x = floats(g['input'] as String);
    final want = floats(g['output'] as String);
    final got = voiceShorten(
      x,
      voicePauses(probs, hop, sampleRate: sr),
      cap: g['cap'] as double,
      sampleRate: sr,
    );
    expect(got.length, want.length);
    var worst = 0.0;
    for (var i = 0; i < got.length; i++) {
      worst = max(worst, (got[i] - want[i]).abs());
    }
    expect(worst, lessThan(1e-6));
  });

  test('nothing to trim leaves the audio as it is', () {
    final x = Float32List.fromList(List.generate(4800, (i) => sin(i / 10)));
    expect(voiceShorten(x, const []), x);
  });

  test('all pause comes out empty', () {
    final x = Float32List(48000);
    final pauses = voicePauses(List.filled(100, 0.0), 480);
    expect(voiceShorten(x, pauses), isEmpty);
  });

  double gain(double hz) {
    final x = Float32List.fromList(
      List.generate(48000, (i) => sin(2 * pi * hz * i / 48000)),
    );
    final y = voiceHalve(x);
    expect(y.length, 24000);
    var peak = 0.0;
    for (var i = 2000; i < 22000; i++) {
      peak = max(peak, y[i].abs());
    }
    return peak;
  }

  test('48 to 24 kHz keeps speech and stops aliasing', () {
    expect(gain(1000), closeTo(1, 0.01));
    expect(gain(6000), closeTo(1, 0.02));
    expect(gain(15000), lessThan(0.01)); // would fold to 9 kHz
  });
}
