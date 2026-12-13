import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxvoice/traxvoice.dart';

import 'golden.dart';

/// Frame-by-frame trimming, everything it gives concatenated.
Float32List streamTrim(
  Float32List x,
  List<double> probs,
  int frame, {
  int sampleRate = 48000,
}) {
  final t = VoiceTrimmer(frameSamples: frame, sampleRate: sampleRate);
  final out = <double>[];
  for (var f = 0; f < probs.length; f++) {
    out.addAll(
      t.add(Float32List.sublistView(x, f * frame, (f + 1) * frame), probs[f]),
    );
  }
  out.addAll(t.finish());
  return Float32List.fromList(out);
}

void main() {
  test('the streaming trimmer gives what the whole-note trimming gives', () {
    final rng = Random(11);
    for (var trial = 0; trial < 60; trial++) {
      // runs of speech and pause of random lengths, 10 ms frames at 48 kHz
      final probs = <double>[];
      var speech = rng.nextBool();
      while (probs.length < 300 + rng.nextInt(1500)) {
        final run = 1 + rng.nextInt(speech ? 150 : 120);
        for (var i = 0; i < run; i++) {
          probs.add(
            speech ? 0.5 + rng.nextDouble() * 0.5 : rng.nextDouble() * 0.49,
          );
        }
        speech = !speech;
      }
      final x = Float32List.fromList([
        for (var i = 0; i < probs.length * 480; i++)
          sin(i / 7) * 0.3 + (rng.nextDouble() - 0.5) * 0.01,
      ]);
      final want = voiceShorten(x, voicePauses(probs, 480));
      final got = streamTrim(x, probs, 480);
      expect(got.length, want.length, reason: 'trial $trial');
      expect(got, want, reason: 'trial $trial');
    }
  });

  test('all pause, or nothing at all, gives nothing', () {
    expect(streamTrim(Float32List(48000), List.filled(100, 0.1), 480), isEmpty);
    expect(VoiceTrimmer().finish(), isEmpty);
  });

  test('streaming trimming matches pauses.py (golden vectors)', () {
    final g = golden('trim_vectors.json');
    final want = floats(g['output'] as String);
    final got = streamTrim(
      floats(g['input'] as String),
      List<double>.from(g['probs'] as List),
      g['frame_samples'] as int,
      sampleRate: g['sample_rate'] as int,
    );
    expect(got.length, want.length);
    var worst = 0.0;
    for (var i = 0; i < got.length; i++) {
      worst = max(worst, (got[i] - want[i]).abs());
    }
    expect(worst, lessThan(1e-6));
  });

  test('the halver gives the same samples whatever the chunks', () {
    final rng = Random(4);
    final x = Float32List.fromList([
      for (var i = 0; i < 48000 * 3 + 17; i++) rng.nextDouble() * 2 - 1,
    ]);
    final whole = voiceHalve(x);
    expect(whole.length, x.length ~/ 2);
    for (var trial = 0; trial < 20; trial++) {
      final h = VoiceHalver();
      final out = <double>[];
      for (var i = 0; i < x.length;) {
        final n = min(1 + rng.nextInt(3000), x.length - i);
        out.addAll(h.add(Float32List.sublistView(x, i, i + n)));
        i += n;
      }
      out.addAll(h.finish());
      expect(Float32List.fromList(out), whole, reason: 'trial $trial');
    }
  });
}
