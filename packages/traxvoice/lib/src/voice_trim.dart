import 'dart:math';
import 'dart:typed_data';

/// Speech where RNNoise's speech probability is at least this.
const double voiceSpeechThreshold = 0.5;

/// Speech kept around what the VAD calls speech, each side, so word onsets
/// and endings survive (seconds).
const double voiceSpeechPad = 0.1;

/// Longest pause kept inside a note (seconds); the owner's pick by ear.
const double voicePauseCap = 0.4;

/// A stretch of samples, [start, end).
typedef VoiceSpan = ({int start, int end});

/// The pauses in audio of [frameSamples]-sample frames (RNNoise's 10 ms), from
/// RNNoise's speech probability per frame: speech is a frame at or above
/// [voiceSpeechThreshold], widened by [voiceSpeechPad] each side; the rest is
/// pause. `tool/mimi_entropy/pauses.py`'s `vad_spans`.
List<VoiceSpan> voicePauses(
  List<double> probs,
  int frameSamples, {
  int sampleRate = 48000,
}) {
  final n = probs.length;
  final pad = (voiceSpeechPad * sampleRate / frameSamples).round();
  final speech = List<bool>.filled(n, false);
  for (var i = 0; i < n; i++) {
    if (probs[i] >= voiceSpeechThreshold) {
      for (var j = max(0, i - pad); j <= min(n - 1, i + pad); j++) {
        speech[j] = true;
      }
    }
  }
  final spans = <VoiceSpan>[];
  int? start;
  for (var i = 0; i <= n; i++) {
    final s = i == n || speech[i];
    if (!s && start == null) {
      start = i;
    } else if (s && start != null) {
      spans.add((start: start * frameSamples, end: i * frameSamples));
      start = null;
    }
  }
  return spans;
}

/// [x] with its pauses ([voicePauses]) shortened: those at the start and end
/// removed, each one inside longer than [cap] seconds cut to [cap] (half kept
/// at each end) with a 10 ms crossfade over the join.
/// `tool/mimi_entropy/pauses.py`'s `shorten`.
Float32List voiceShorten(
  Float32List x,
  List<VoiceSpan> pauses, {
  double cap = voicePauseCap,
  int sampleRate = 48000,
}) {
  final fade = sampleRate ~/ 100;
  var spans = List<VoiceSpan>.of(pauses);
  var lo = 0, hi = x.length;
  if (spans.isNotEmpty && spans.first.start == 0) {
    lo = min(spans.first.end, hi);
    spans.removeAt(0);
  }
  if (spans.isNotEmpty && spans.last.end >= x.length - fade) {
    hi = max(lo, spans.last.start);
    spans.removeLast();
  }
  final keep = (cap * sampleRate).toInt() ~/ 2;
  spans = [
    for (final s in spans)
      if (s.end - s.start > cap * sampleRate && s.start >= lo && s.end <= hi) s,
  ];
  final out = <double>[];
  var pos = lo;
  for (final s in spans) {
    final headEnd = s.start + keep;
    for (var i = pos; i < headEnd; i++) {
      out.add(x[i]);
    }
    final tailStart = s.end - keep;
    var i = tailStart;
    if (headEnd - pos >= fade && keep >= fade) {
      final base = out.length - fade;
      for (var j = 0; j < fade; j++) {
        final r = j / (fade - 1); // 0 to 1, both ends included
        out[base + j] = out[base + j] * (1 - r) + x[tailStart + j] * r;
      }
      i += fade;
    }
    for (; i < s.end; i++) {
      out.add(x[i]);
    }
    pos = s.end;
  }
  for (var i = pos; i < hi; i++) {
    out.add(x[i]);
  }
  return Float32List.fromList(out);
}

/// 48 kHz to 24 kHz: a low-pass at about 10.5 kHz (63-tap windowed sinc,
/// Blackman window) and every second sample, for Mimi.
Float32List voiceHalve(Float32List x48) {
  final taps = _halfband;
  final half = taps.length ~/ 2;
  final n = x48.length ~/ 2;
  final out = Float32List(n);
  for (var o = 0; o < n; o++) {
    final c = o * 2;
    var s = 0.0;
    for (var k = 0; k < taps.length; k++) {
      final i = c + k - half;
      if (i >= 0 && i < x48.length) s += taps[k] * x48[i];
    }
    out[o] = s;
  }
  return out;
}

final Float64List _halfband = () {
  const n = 63;
  const cutoff = 10500 / 48000; // of the sample rate
  final h = Float64List(n);
  var sum = 0.0;
  for (var i = 0; i < n; i++) {
    final m = i - (n - 1) / 2;
    final sinc = m == 0 ? 2 * cutoff : sin(2 * pi * cutoff * m) / (pi * m);
    final w =
        0.42 -
        0.5 * cos(2 * pi * i / (n - 1)) +
        0.08 * cos(4 * pi * i / (n - 1));
    h[i] = sinc * w;
    sum += h[i];
  }
  for (var i = 0; i < n; i++) {
    h[i] /= sum;
  }
  return h;
}();
