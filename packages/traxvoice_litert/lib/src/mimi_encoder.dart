import 'dart:typed_data';

import 'package:traxpix_litert/traxpix_litert.dart'
    show LiteRtEnvironment, LiteRtModel;
import 'package:traxvoice/traxvoice.dart' show VoiceQuantizer, mimiLatentDim;

import 'voice_model_files.dart';

/// What turns 24 kHz audio into Mimi's codes as it comes: [MimiEncoder], or
/// a stand-in where LiteRT isn't (tests).
abstract interface class VoiceEncoder {
  /// Adds 24 kHz samples; returns the codes of the frames now final, one
  /// list of indices per frame.
  List<List<int>> add(Float32List samples);

  /// The codes of the rest, up to the end of the audio.
  List<List<int>> finish();

  /// Frees what it holds; call it also on cancel and errors.
  void dispose();
}

/// Mimi's sample rate.
const int mimiSampleRate = 24000;

/// Samples of one Mimi frame (80 ms).
const int mimiFrameSamples = 1920;

/// Frames in one run of the encoder graph (20 s), as for the decoder.
const int _windowFrames = 250;

/// Frames of a window that overlap the one before (4 s of history).
const int _contextFrames = 50;

/// Frames each window after the first adds.
const int _stepFrames = _windowFrames - _contextFrames;

const int _windowSamples = _windowFrames * mimiFrameSamples;

/// Mimi's encoder on MeshTrax's own LiteRT export
/// (`tool/mimi_entropy/export_mimi.py --part encoder`), fixed at 20 s, run as
/// `litert_mimi.py`'s `encode_long` does and as [MimiDecoder] decodes: a note
/// up to 20 s in one run; a longer one in 20 s windows, each starting 4 s
/// before the previous one ends and keeping what comes after those 4 s.
///
/// Feed it 24 kHz audio as it comes ([add]); it runs a window as soon as one
/// is complete and returns the codes that are final (the first after 20 s,
/// then every 16 s). [finish] pads the end with silence and returns the rest.
///
/// Memory is critical: the graph peaks at about 1.3 GB while it runs, so it
/// is loaded for each window run and freed straight after (loading takes
/// about 0.15 s on a Galaxy S20). Between runs a recording holds only its
/// audio. Never run it while the decoder is loaded.
class MimiEncoder implements VoiceEncoder {
  final LiteRtEnvironment _env;
  final String _path;
  final int _threads;
  final VoiceQuantizer quantizer;
  final int codebooks;
  // audio from sample [_base] on; what the next window doesn't need is dropped
  Float32List _buf = Float32List(_windowSamples);
  int _base = 0;
  int _len = 0; // samples in _buf
  final Float32List _window = Float32List(_windowSamples);
  int _next = 0; // the next window to run
  int _framesOut = 0;
  bool _done = false;

  MimiEncoder._(
    this._env,
    this._path,
    this._threads,
    this.quantizer,
    this.codebooks,
  );

  /// An encoder for one recording, its graph in [dir] (the downloaded voice
  /// files). Nothing is loaded until a window runs.
  factory MimiEncoder.open(
    LiteRtEnvironment env,
    String dir, {
    required VoiceQuantizer quantizer,
    required int codebooks,
    int threads = 4,
  }) {
    if (codebooks < 2 || codebooks > 4) {
      throw ArgumentError('2 to 4 codebooks');
    }
    return MimiEncoder._(
      env,
      '$dir/$kMimiEncoderFile',
      threads,
      quantizer,
      codebooks,
    );
  }

  /// Frames coded so far.
  int get frames => _framesOut;

  int get _end => _base + _len;

  /// Adds 24 kHz samples; returns the codes of the frames now final, one
  /// list of [codebooks] indices per frame.
  @override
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
  @override
  List<List<int>> finish() {
    if (_done) throw StateError('encoder already finished');
    _done = true;
    final total = (_end + mimiFrameSamples - 1) ~/ mimiFrameSamples;
    final out = <List<int>>[];
    // the windows encode_long runs: until one reaches the end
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
    // checked before every load, as the plan asks: what else runs may have
    // grown since the recording started
    if (!voiceHasRoom()) throw StateError('not enough free memory for Mimi');
    final model = LiteRtModel.load(_env, _path, threads: _threads);
    final Float32List latents;
    try {
      latents = model.run([_window]).values.first; // [512][250]
    } finally {
      model.dispose();
    }
    final first = k == 0 ? 0 : _contextFrames;
    final n = _windowFrames - first;
    final kept = Float32List(mimiLatentDim * n);
    for (var c = 0; c < mimiLatentDim; c++) {
      for (var t = 0; t < n; t++) {
        kept[c * n + t] = latents[c * _windowFrames + first + t];
      }
    }
    final codes = quantizer.quantize(kept, n, codebooks);
    _framesOut += n;
    return codes;
  }

  /// Drops the audio. Call it when the recording ends or is cancelled.
  @override
  void dispose() {
    _buf = Float32List(0);
    _len = 0;
  }
}
