import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxvoice_rnnoise/traxvoice_rnnoise.dart';

/// RNNoise's weights file (rnnoise_weights_blob.bin, see
/// third_party/rnnoise/README.meshtrax.md) in the folder TRAXVOICE_MODELS
/// names; the tests that need it skip without.
File? weightsFile() {
  final dir = Platform.environment['TRAXVOICE_MODELS'];
  final f = dir == null ? null : File('$dir/rnnoise_weights_blob.bin');
  return f != null && f.existsSync() ? f : null;
}

void main() {
  final file = weightsFile();
  final skip = file == null
      ? 'set TRAXVOICE_MODELS to a folder with rnnoise_weights_blob.bin'
      : null;
  final g =
      jsonDecode(File('test/golden/rnnoise_vectors.json').readAsStringSync())
          as Map<String, dynamic>;

  Float32List input() {
    final b = base64Decode(g['input_int16'] as String);
    final d = ByteData.sublistView(b);
    return Float32List.fromList([
      for (var i = 0; i < b.length ~/ 2; i++)
        d.getInt16(i * 2, Endian.little) / 32768,
    ]);
  }

  test('denoises as pyrnnoise does, at 48 kHz', () {
    final weights = RnnoiseWeights.fromBytes(file!.readAsBytesSync());
    final rn = RnnoiseDenoiser(weights);
    final out = rn.process(input());
    rn.dispose();
    weights.dispose();

    final probs = List<double>.from(g['probs'] as List);
    expect(out.probs.length, probs.length);
    var worstP = 0.0;
    for (var i = 0; i < probs.length; i++) {
      worstP = max(worstP, (out.probs[i] - probs[i]).abs());
    }
    expect(worstP, lessThan(0.02), reason: 'speech probability');

    final rms = List<double>.from(g['frame_rms'] as List);
    for (var f = 0; f < rms.length; f++) {
      var s = 0.0;
      for (var k = 0; k < rnnoiseFrame; k++) {
        final v = out.audio[f * rnnoiseFrame + k] * 32768;
        s += v * v;
      }
      expect(
        sqrt(s / rnnoiseFrame),
        closeTo(rms[f], 0.02 * rms[f] + 1),
        reason: 'frame $f',
      );
    }

    final want = base64Decode(g['first_out'] as String);
    final wd = ByteData.sublistView(want);
    var sig = 0.0, err = 0.0;
    for (var i = 0; i < want.length ~/ 4; i++) {
      final w = wd.getFloat32(i * 4, Endian.little);
      final d = out.audio[i] * 32768 - w;
      sig += w * w;
      err += d * d;
    }
    expect(
      10 * log(sig / max(err, 1e-9)) / ln10,
      greaterThan(40),
      reason: 'SNR vs pyrnnoise',
    );
  }, skip: skip);

  test('refuses what isn\'t RNNoise weights', () {
    expect(
      () => RnnoiseWeights.fromBytes(Uint8List.fromList(List.filled(64, 7))),
      throwsFormatException,
    );
  });

  test('a closed denoiser refuses frames', () {
    final weights = RnnoiseWeights.fromBytes(file!.readAsBytesSync());
    final rn = RnnoiseDenoiser(weights)..dispose();
    expect(
      () =>
          rn.processFrame(Float32List(rnnoiseFrame), Float32List(rnnoiseFrame)),
      throwsStateError,
    );
    weights.dispose();
    expect(() => RnnoiseDenoiser(weights), throwsStateError);
  }, skip: skip);

  test('loading and freeing again and again does not grow memory', () {
    final bytes = file!.readAsBytesSync();
    final x = input();
    void recording() {
      final weights = RnnoiseWeights.fromBytes(bytes);
      final rn = RnnoiseDenoiser(weights);
      rn.process(x);
      rn.dispose();
      weights.dispose();
    }

    for (var i = 0; i < 20; i++) {
      recording();
    }
    final before = ProcessInfo.currentRss;
    for (var i = 0; i < 300; i++) {
      recording();
    }
    final grown = ProcessInfo.currentRss - before;
    expect(grown, lessThan(30 << 20), reason: 'grew ${grown >> 20} MB');
  }, skip: skip);
}
