import 'dart:typed_data';

import 'package:traxpix_litert/traxpix_litert.dart'
    show LiteRtEnvironment, LiteRtModel;
import 'package:traxvoice/traxvoice.dart' show VoiceQuantizer;

import 'mimi_encoder.dart' show mimiFrameSamples;
import 'voice_model_files.dart';

/// Frames in one run of the decoder graph (20 s).
const int _windowFrames = 250;

/// Frames of a window that overlap the one before (4 s of history).
const int _contextFrames = 50;

/// Mimi's decoder on MeshTrax's own LiteRT export
/// (`tool/mimi_entropy/export_mimi.py --part decoder`),
/// fixed at 20 s, as `litert_mimi.py`'s `decode_long` runs it: a note up to
/// 20 s in one run; a longer one in 20 s windows, each starting 4 s before the
/// previous one ends and keeping what comes after those 4 s. Mimi's decoder
/// needs 12-20 s of history to sound right; this matches decoding the whole
/// note at once (docs/technical/voice-plan.md).
///
/// Load it to play a note and [dispose] it straight after: it peaks at about
/// 1.28 GB while running. Never load it while the encoder is loaded.
class MimiDecoder {
  final LiteRtModel _model;
  final VoiceQuantizer quantizer;

  MimiDecoder._(this._model, this.quantizer);

  factory MimiDecoder.load(
    LiteRtEnvironment env,
    String dir, {
    required VoiceQuantizer quantizer,
    int threads = 4,
  }) => MimiDecoder._(
    LiteRtModel.load(env, '$dir/$kMimiDecoderFile', threads: threads),
    quantizer,
  );

  /// 24 kHz audio for [codes] (one list of 2-4 indices per frame), as long
  /// as the frames. [onWindow] is called after each 20 s window with the
  /// audio made so far, so playback can start before the end is decoded.
  Float32List decode(
    List<List<int>> codes, {
    void Function(int samplesReady)? onWindow,
  }) {
    final frames = codes.length;
    final out = Float32List(frames * mimiFrameSamples);
    if (frames == 0) return out;
    final cbs = codes.first.length;
    const keep = _windowFrames - _contextFrames;
    for (var k = 0; ; k++) {
      final start = k * keep;
      final n = frames - start < _windowFrames ? frames - start : _windowFrames;
      final window = [
        ...codes.sublist(start, start + n),
        for (var i = n; i < _windowFrames; i++) List<int>.filled(cbs, 0),
      ];
      final audio = _model.run([quantizer.dequantize(window)]).values.first;
      final from = k == 0 ? 0 : _contextFrames * mimiFrameSamples;
      out.setRange(
        start * mimiFrameSamples + from,
        (start + n) * mimiFrameSamples,
        audio,
        from,
      );
      onWindow?.call((start + n) * mimiFrameSamples);
      if (start + _windowFrames >= frames) break;
    }
    return out;
  }

  void dispose() => _model.dispose();
}
