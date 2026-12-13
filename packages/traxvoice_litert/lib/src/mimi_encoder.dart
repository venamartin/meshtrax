import 'dart:typed_data';

import 'package:traxpix_litert/traxpix_litert.dart'
    show LiteRtEnvironment, LiteRtModel;
import 'package:traxvoice/traxvoice.dart' show VoiceQuantizer, mimiLatentDim;

import 'voice_model_files.dart';

/// Mimi's sample rate.
const int mimiSampleRate = 24000;

/// Samples of one Mimi frame (80 ms).
const int mimiFrameSamples = 1920;

/// Frames in one of Kyutai's 2 s encoder windows.
const int _windowFrames = 25;

/// Frames each window after the first adds; the 13 before them are context.
const int _stepFrames = 12;

const int _windowSamples = _windowFrames * mimiFrameSamples;

/// Mimi's encoder on Kyutai's LiteRT graphs, which are fixed at 2 s, as
/// `tool/mimi_entropy/litert_mimi.py` runs it: overlapping windows stepping
/// 0.96 s, each keeping its last 12 frames and using the 13 before as context
/// (the first window keeps all 25). That costs no more bits than encoding the
/// whole clip at once (docs/technical/voice-plan.md, "LiteRT test").
///
/// Feed it 24 kHz audio as it comes ([add]); it runs a window as soon as one
/// is complete and returns the codes that are final, so a recording is
/// coded while it is made. [finish] pads the end with silence and returns the
/// rest. Load it when recording starts and [dispose] it when it stops:
/// memory is critical (about 270 MB).
class MimiEncoder {
  final LiteRtModel _conv;
  final LiteRtModel _tx;
  final VoiceQuantizer quantizer;
  final int codebooks;
  // audio from sample [_base] on; what the next window doesn't need is dropped
  Float32List _buf = Float32List(_windowSamples * 2);
  int _base = 0;
  int _len = 0; // samples in _buf
  final Float32List _window = Float32List(_windowSamples);
  final Float32List _txIn = Float32List(50 * mimiLatentDim);
  int _next = 0; // the next window to run
  int _framesOut = 0;
  bool _done = false;

  MimiEncoder._(this._conv, this._tx, this.quantizer, this.codebooks);

  /// Loads the two encoder graphs from [dir] (the downloaded voice files).
  /// Throws what LiteRT throws; on a throw nothing stays loaded.
  factory MimiEncoder.load(
    LiteRtEnvironment env,
    String dir, {
    required VoiceQuantizer quantizer,
    required int codebooks,
    int threads = 4,
  }) {
    if (codebooks < 2 || codebooks > 4) {
      throw ArgumentError('2 to 4 codebooks');
    }
    final conv = LiteRtModel.load(
      env,
      '$dir/$kMimiEncConvFile',
      threads: threads,
    );
    try {
      final tx = LiteRtModel.load(
        env,
        '$dir/$kMimiEncTxFile',
        threads: threads,
      );
      return MimiEncoder._(conv, tx, quantizer, codebooks);
    } catch (_) {
      conv.dispose();
      rethrow;
    }
  }

  /// Frames coded so far.
  int get frames => _framesOut;

  int get _end => _base + _len;

  /// Adds 24 kHz samples; returns the codes of the frames now final, one
  /// list of [codebooks] indices per frame.
  List<List<int>> add(Float32List samples) {
    if (_done) throw StateError('encoder already finished');
    if (_len + samples.length > _buf.length) {
      final bigger = Float32List((_len + samples.length) * 2);
      bigger.setRange(0, _len, _buf);
      _buf = bigger;
    }
    _buf.setRange(_len, _len + samples.length, samples);
    _len += samples.length;
    final out = <List<int>>[];
    while (_end >= _next * _stepFrames * mimiFrameSamples + _windowSamples) {
      out.addAll(_runWindow(_next++));
    }
    _drop();
    return out;
  }

  /// Drops the samples before the next window's start.
  void _drop() {
    final keepFrom = _next * _stepFrames * mimiFrameSamples;
    final n = keepFrom - _base;
    if (n <= 0) return;
    _buf.setRange(0, _len - n, _buf, n);
    _len -= n;
    _base = keepFrom;
  }

  /// The rest of the codes: the windows still to run, the last padded with
  /// silence, up to the end of the audio (its length rounded up to a frame).
  List<List<int>> finish() {
    if (_done) throw StateError('encoder already finished');
    _done = true;
    final total = (_end + mimiFrameSamples - 1) ~/ mimiFrameSamples;
    final out = <List<int>>[];
    // the windows litert_mimi.py's encode_clip runs: until one reaches the end
    while (_next == 0 || (_next - 1) * _stepFrames + _windowFrames < total) {
      out.addAll(_runWindow(_next++));
    }
    final keep = total - (_framesOut - out.length);
    final codes = keep < out.length ? out.sublist(0, keep < 0 ? 0 : keep) : out;
    _framesOut = total;
    return codes;
  }

  List<List<int>> _runWindow(int k) {
    final start = k * _stepFrames * mimiFrameSamples;
    for (var i = 0; i < _windowSamples; i++) {
      final j = start + i - _base;
      _window[i] = j < _len ? _buf[j] : 0;
    }
    final feat = _conv.run([_window]).values.first; // [512][50]
    for (var c = 0; c < mimiLatentDim; c++) {
      for (var t = 0; t < 50; t++) {
        _txIn[t * mimiLatentDim + c] = feat[c * 50 + t];
      }
    }
    final emb = _tx.run([_txIn]).values.first; // [512][25]
    final first = k == 0 ? 0 : _windowFrames - _stepFrames;
    final n = _windowFrames - first;
    final kept = Float32List(mimiLatentDim * n);
    for (var c = 0; c < mimiLatentDim; c++) {
      for (var t = 0; t < n; t++) {
        kept[c * n + t] = emb[c * _windowFrames + first + t];
      }
    }
    final codes = quantizer.quantize(kept, n, codebooks);
    _framesOut += n;
    return codes;
  }

  void dispose() {
    _conv.dispose();
    _tx.dispose();
    _buf = Float32List(0);
    _len = 0;
  }
}
