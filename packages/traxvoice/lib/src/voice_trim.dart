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
/// Blackman window) and every second sample, for Mimi. The whole of [x48] at
/// once; [VoiceHalver] does the same as audio arrives.
Float32List voiceHalve(Float32List x48) {
  final h = VoiceHalver();
  final a = h.add(x48);
  final b = h.finish();
  return Float32List(a.length + b.length)
    ..setAll(0, a)
    ..setAll(a.length, b);
}

/// [voiceHalve] as audio arrives: the same samples, whatever the chunks. An
/// output sample needs 31 input samples after it, so [add] returns what is
/// ready and [finish] the rest (the end padded with silence).
class VoiceHalver {
  static final int _half = _halfband.length ~/ 2;
  Float32List _buf = Float32List(1024);
  int _base = 0; // input index of _buf[0]
  int _len = 0;
  int _next = 0; // the next output sample
  bool _done = false;

  int get _end => _base + _len;

  /// Adds 48 kHz samples; returns the 24 kHz samples now ready.
  Float32List add(Float32List x48) {
    if (_done) throw StateError('halver already finished');
    if (_len + x48.length > _buf.length) {
      final bigger = Float32List((_len + x48.length) * 2);
      bigger.setRange(0, _len, _buf);
      _buf = bigger;
    }
    _buf.setRange(_len, _len + x48.length, x48);
    _len += x48.length;
    // ready when every input it reads has arrived
    var ready = 0;
    while ((_next + ready) * 2 + _half < _end) {
      ready++;
    }
    return _emit(ready, _end);
  }

  /// The rest: every output for the input so far, as [voiceHalve] gives.
  Float32List finish() {
    if (_done) throw StateError('halver already finished');
    _done = true;
    return _emit(_end ~/ 2 - _next, _end);
  }

  Float32List _emit(int count, int inputLength) {
    final out = Float32List(count < 0 ? 0 : count);
    for (var o = 0; o < out.length; o++) {
      final c = (_next + o) * 2;
      var s = 0.0;
      for (var k = 0; k < _halfband.length; k++) {
        final i = c + k - _half;
        if (i >= 0 && i < inputLength) s += _halfband[k] * _buf[i - _base];
      }
      out[o] = s;
    }
    _next += out.length;
    // keep only the input the next output still reads
    final keepFrom = _next * 2 - _half;
    final drop = keepFrom - _base;
    if (drop > 0 && drop <= _len) {
      _buf.setRange(0, _len - drop, _buf, drop);
      _len -= drop;
      _base = keepFrom;
    }
    return out;
  }
}

/// The sender's trimming ([voicePauses] then [voiceShorten]) as RNNoise's
/// frames arrive, with the same result: quiet before the first speech is
/// dropped, a pause still open at the end is dropped, and a pause inside
/// longer than [cap] keeps [cap] seconds with a crossfade. A frame is known
/// to be speech or pause [voiceSpeechPad] (100 ms) after it arrives, and a
/// pause is held until it ends, keeping at most [cap] seconds of it.
class VoiceTrimmer {
  final int frameSamples;
  final int sampleRate;
  final double cap;
  final int _pad;
  final int _keep; // samples kept at each end of a long pause
  final int _fade;
  final List<bool> _raw = []; // RNNoise's own verdict per frame
  final List<Float32List> _waiting = []; // frames not yet decided
  int _decided = 0; // frames decided so far
  bool _started = false;
  // the current pause: its first _keep samples, its last _keep (a ring)
  int _pause = 0; // samples in the pause so far
  late final Float32List _head = Float32List(_keep);
  late final Float32List _tail = Float32List(_keep);

  VoiceTrimmer({
    this.frameSamples = 480,
    this.sampleRate = 48000,
    this.cap = voicePauseCap,
  }) : _pad = (voiceSpeechPad * sampleRate / frameSamples).round(),
       _keep = (cap * sampleRate).toInt() ~/ 2,
       _fade = sampleRate ~/ 100;

  /// Adds one denoised frame and RNNoise's speech probability for it;
  /// returns the audio that is now final.
  Float32List add(Float32List frame, double speechProbability) {
    if (frame.length != frameSamples) {
      throw ArgumentError('frames are $frameSamples samples');
    }
    _raw.add(speechProbability >= voiceSpeechThreshold);
    _waiting.add(Float32List.fromList(frame));
    final out = <double>[];
    while (_decided + _pad < _raw.length) {
      _take(out);
    }
    return Float32List.fromList(out);
  }

  /// The rest, at the end of the recording.
  Float32List finish() {
    final out = <double>[];
    while (_waiting.isNotEmpty) {
      _take(out);
    }
    // a pause open at the end is dropped, like the quiet before the start
    _pause = 0;
    return Float32List.fromList(out);
  }

  void _take(List<double> out) {
    final i = _decided++;
    final frame = _waiting.removeAt(0);
    var speech = false;
    final hi = i + _pad < _raw.length ? i + _pad : _raw.length - 1;
    for (var j = i - _pad < 0 ? 0 : i - _pad; j <= hi && !speech; j++) {
      speech = _raw[j];
    }
    if (!speech) {
      if (_started) _holdPause(frame);
      return;
    }
    if (!_started) {
      _started = true;
    } else if (_pause > 0) {
      _endPause(out);
    }
    out.addAll(frame);
  }

  void _holdPause(Float32List frame) {
    for (final v in frame) {
      if (_pause < _keep) _head[_pause] = v;
      _tail[_pause % _keep] = v;
      _pause++;
    }
  }

  void _endPause(List<double> out) {
    final p = _pause;
    _pause = 0;
    double tailAt(int i) =>
        _tail[(p - _keep + i) % _keep]; // i-th of the last _keep
    if (p <= 2 * _keep) {
      // short: all of it (the head and the tail ring overlap to cover it)
      for (var i = 0; i < p; i++) {
        out.add(i < _keep ? _head[i] : tailAt(i - (p - _keep)));
      }
      return;
    }
    for (var i = 0; i < _keep - _fade; i++) {
      out.add(_head[i]);
    }
    for (var j = 0; j < _fade; j++) {
      final r = j / (_fade - 1);
      out.add(_head[_keep - _fade + j] * (1 - r) + tailAt(j) * r);
    }
    for (var i = _fade; i < _keep; i++) {
      out.add(tailAt(i));
    }
  }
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
