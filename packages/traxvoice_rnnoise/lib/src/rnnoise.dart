import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'rnnoise_ffi.dart';

/// RNNoise's sample rate.
const int rnnoiseSampleRate = 48000;

/// Samples RNNoise takes and gives at a time: 10 ms.
const int rnnoiseFrame = 480;

/// Samples its denoised audio lags the audio given (20 ms, measured against
/// pyrnnoise 0.4.6 at 48 kHz): its speech probabilities fit the denoised
/// audio, so the original audio fits them this much later.
const int rnnoiseDelay = 960;

/// RNNoise works on 16-bit sample values; this package takes and gives -1..1.
const double _scale = 32768;

final _freeModel = NativeFinalizer(
  Native.addressOf<NativeFunction<Void Function(Pointer<Void>)>>(
    rnnoise_model_free,
  ).cast(),
);
final _freeState = NativeFinalizer(
  Native.addressOf<NativeFunction<Void Function(Pointer<Void>)>>(
    rnnoise_destroy,
  ).cast(),
);
final _free = NativeFinalizer(malloc.nativeFree);

/// RNNoise's weights (`rnnoise_weights_blob.bin`, downloaded with the voice
/// models), loaded into native memory. Load them when a recording starts and
/// [dispose] them when it ends: memory is critical on phones. A finalizer
/// frees them if [dispose] is missed.
final class RnnoiseWeights implements Finalizable {
  final Pointer<Uint8> _buffer;
  final Pointer<Void> _model;
  bool _disposed = false;

  RnnoiseWeights._(this._buffer, this._model) {
    _freeModel.attach(this, _model, detach: this);
    _free.attach(this, _buffer.cast(), detach: this);
  }

  /// Throws [FormatException] when RNNoise can't read [bytes].
  factory RnnoiseWeights.fromBytes(Uint8List bytes) {
    // a weights blob is blocks that each start "DNNw"
    if (bytes.length < 64 ||
        bytes[0] != 0x44 ||
        bytes[1] != 0x4E ||
        bytes[2] != 0x4E ||
        bytes[3] != 0x77) {
      throw const FormatException('not RNNoise weights');
    }
    final buffer = malloc<Uint8>(bytes.length);
    buffer.asTypedList(bytes.length).setAll(0, bytes);
    final model = rnnoise_model_from_buffer(buffer.cast(), bytes.length);
    // RNNoise reads the layers when a state is made: try one now, so a bad
    // file fails here and not when recording starts
    final probe = model == nullptr ? nullptr : rnnoise_create(model);
    if (probe == nullptr) {
      if (model != nullptr) rnnoise_model_free(model);
      malloc.free(buffer);
      throw const FormatException('not RNNoise weights');
    }
    rnnoise_destroy(probe);
    return RnnoiseWeights._(buffer, model);
  }

  bool get isDisposed => _disposed;

  Pointer<Void> get _handle {
    if (_disposed) throw StateError('RNNoise weights already freed');
    return _model;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _freeModel.detach(this);
    _free.detach(this);
    rnnoise_model_free(_model);
    malloc.free(_buffer);
  }
}

/// One recording's RNNoise: 48 kHz audio in, denoised audio and a speech
/// probability per 10 ms frame out. Its native state and the two frame
/// buffers are made once and reused for every frame; [dispose] when the
/// recording stops (also on cancel and errors). The [RnnoiseWeights] must
/// outlive it.
final class RnnoiseDenoiser implements Finalizable {
  final RnnoiseWeights weights;
  final Pointer<Void> _state;
  final Pointer<Float> _in;
  final Pointer<Float> _out;
  bool _disposed = false;

  RnnoiseDenoiser._(this.weights, this._state, this._in, this._out) {
    _freeState.attach(this, _state, detach: this);
    _free.attach(this, _in.cast(), detach: this);
    _free.attach(this, _out.cast(), detach: this);
  }

  factory RnnoiseDenoiser(RnnoiseWeights weights) {
    assert(rnnoise_get_frame_size() == rnnoiseFrame);
    final state = rnnoise_create(weights._handle);
    if (state == nullptr) throw StateError('RNNoise state not made');
    return RnnoiseDenoiser._(
      weights,
      state,
      malloc<Float>(rnnoiseFrame),
      malloc<Float>(rnnoiseFrame),
    );
  }

  /// Denoises one frame of [rnnoiseFrame] samples (-1..1) into [output];
  /// returns RNNoise's speech probability for it.
  double processFrame(Float32List input, Float32List output) {
    if (_disposed) throw StateError('RNNoise already closed');
    if (input.length != rnnoiseFrame || output.length != rnnoiseFrame) {
      throw ArgumentError('frames are $rnnoiseFrame samples');
    }
    final i = _in.asTypedList(rnnoiseFrame);
    for (var k = 0; k < rnnoiseFrame; k++) {
      i[k] = input[k] * _scale;
    }
    final p = rnnoise_process_frame(_state, _out, _in);
    final o = _out.asTypedList(rnnoiseFrame);
    for (var k = 0; k < rnnoiseFrame; k++) {
      output[k] = o[k] / _scale;
    }
    return p;
  }

  /// Denoises [x] (48 kHz, -1..1) frame by frame, the last frame padded with
  /// silence: the denoised audio (as long as [x]) and one speech probability
  /// per frame.
  ({Float32List audio, Float32List probs}) process(Float32List x) {
    final frames = (x.length + rnnoiseFrame - 1) ~/ rnnoiseFrame;
    final audio = Float32List(x.length);
    final probs = Float32List(frames);
    final inFrame = Float32List(rnnoiseFrame);
    final outFrame = Float32List(rnnoiseFrame);
    for (var f = 0; f < frames; f++) {
      final start = f * rnnoiseFrame;
      final n = x.length - start < rnnoiseFrame
          ? x.length - start
          : rnnoiseFrame;
      inFrame.fillRange(0, rnnoiseFrame, 0);
      inFrame.setRange(0, n, x, start);
      probs[f] = processFrame(inFrame, outFrame);
      audio.setRange(start, start + n, outFrame);
    }
    return (audio: audio, probs: probs);
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _freeState.detach(this);
    _free.detach(this);
    rnnoise_destroy(_state);
    malloc.free(_in);
    malloc.free(_out);
  }
}
