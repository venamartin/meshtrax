import 'dart:typed_data';

import 'voice_tables.dart' show mimiCodebookSize;

/// Width of the Mimi encoder's output and the decoder's input.
const int mimiLatentDim = 512;

/// Width of the quantizer's codebooks.
const int _codeDim = 256;

/// Codebooks in `mimi_rvq_4cb.bin`.
const int _fileCodebooks = 4;

/// Mimi's split residual vector quantizer, as `tool/mimi_entropy/litert_mimi.py`
/// runs it: codebook 1 is the semantic quantizer, codebooks 2-4 the first
/// acoustic ones, on the residual; each picks its nearest entry by Euclidean
/// distance. Read from `mimi_rvq_4cb.bin` (float32, little-endian): the
/// semantic and acoustic input projections [256 x 512], their output
/// projections [512 x 256], then 4 codebooks [2048 x 256].
///
/// Latents are laid out as Mimi's tensors are, [512][frames]: channel c of
/// frame t at `c * frames + t`.
class VoiceQuantizer {
  final Float32List _semIn, _acoIn, _semOut, _acoOut;
  final List<Float32List> _books;
  final List<Float64List> _norms; // |entry|^2

  VoiceQuantizer._(
    this._semIn,
    this._acoIn,
    this._semOut,
    this._acoOut,
    this._books,
    this._norms,
  );

  static const int fileBytes =
      4 *
      (4 * _codeDim * mimiLatentDim +
          _fileCodebooks * mimiCodebookSize * _codeDim);

  factory VoiceQuantizer.parse(Uint8List bytes) {
    if (bytes.length != fileBytes) {
      throw FormatException(
        'quantizer file is ${bytes.length} bytes, not $fileBytes',
      );
    }
    final all = Float32List(bytes.length ~/ 4);
    final data = ByteData.sublistView(bytes);
    for (var i = 0; i < all.length; i++) {
      all[i] = data.getFloat32(i * 4, Endian.little);
    }
    var o = 0;
    Float32List take(int n) => Float32List.sublistView(all, o, o += n);
    final semIn = take(_codeDim * mimiLatentDim);
    final acoIn = take(_codeDim * mimiLatentDim);
    final semOut = take(mimiLatentDim * _codeDim);
    final acoOut = take(mimiLatentDim * _codeDim);
    final books = [
      for (var k = 0; k < _fileCodebooks; k++)
        take(mimiCodebookSize * _codeDim),
    ];
    final norms = [
      for (final b in books)
        Float64List.fromList([
          for (var j = 0; j < mimiCodebookSize; j++)
            () {
              var s = 0.0;
              for (var d = 0; d < _codeDim; d++) {
                final v = b[j * _codeDim + d];
                s += v * v;
              }
              return s;
            }(),
        ]),
    ];
    return VoiceQuantizer._(semIn, acoIn, semOut, acoOut, books, norms);
  }

  /// Codes of [frames] latent frames, [codebooks] (2-4) each: frame t's codes
  /// at `[t][k]`.
  List<List<int>> quantize(Float32List latents, int frames, int codebooks) {
    _check(latents.length, frames, codebooks);
    final x = Float64List(mimiLatentDim);
    final z = Float64List(_codeDim);
    final out = <List<int>>[];
    for (var t = 0; t < frames; t++) {
      for (var c = 0; c < mimiLatentDim; c++) {
        x[c] = latents[c * frames + t];
      }
      final codes = List<int>.filled(codebooks, 0);
      _project(_semIn, x, z);
      codes[0] = _nearest(0, z);
      _project(_acoIn, x, z);
      for (var k = 1; k < codebooks; k++) {
        final j = _nearest(k, z);
        codes[k] = j;
        final e = _books[k];
        for (var d = 0; d < _codeDim; d++) {
          z[d] -= e[j * _codeDim + d];
        }
      }
      out.add(codes);
    }
    return out;
  }

  /// The decoder's input for these codes: latents [512][codes.length], each
  /// frame's codebook entries summed and projected back.
  Float32List dequantize(List<List<int>> codes) {
    final frames = codes.length;
    final out = Float32List(mimiLatentDim * frames);
    final sem = Float64List(_codeDim);
    final aco = Float64List(_codeDim);
    for (var t = 0; t < frames; t++) {
      final f = codes[t];
      _check(mimiLatentDim * frames, frames, f.length);
      final s = _books[0];
      for (var d = 0; d < _codeDim; d++) {
        sem[d] = s[f[0] * _codeDim + d];
        aco[d] = 0;
      }
      for (var k = 1; k < f.length; k++) {
        final e = _books[k];
        for (var d = 0; d < _codeDim; d++) {
          aco[d] += e[f[k] * _codeDim + d];
        }
      }
      for (var c = 0; c < mimiLatentDim; c++) {
        var v = 0.0;
        final row = c * _codeDim;
        for (var d = 0; d < _codeDim; d++) {
          v += _semOut[row + d] * sem[d];
        }
        if (f.length > 1) {
          for (var d = 0; d < _codeDim; d++) {
            v += _acoOut[row + d] * aco[d];
          }
        }
        out[c * frames + t] = v;
      }
    }
    return out;
  }

  void _check(int length, int frames, int codebooks) {
    if (codebooks < 1 || codebooks > _fileCodebooks) {
      throw ArgumentError('1 to $_fileCodebooks codebooks');
    }
    if (length != mimiLatentDim * frames) {
      throw ArgumentError('latents must be $mimiLatentDim x $frames');
    }
  }

  static void _project(Float32List w, Float64List x, Float64List z) {
    for (var r = 0; r < _codeDim; r++) {
      var s = 0.0;
      final row = r * mimiLatentDim;
      for (var c = 0; c < mimiLatentDim; c++) {
        s += w[row + c] * x[c];
      }
      z[r] = s;
    }
  }

  int _nearest(int k, Float64List z) {
    final e = _books[k];
    final n = _norms[k];
    var best = 0;
    var bestD = double.infinity;
    for (var j = 0; j < mimiCodebookSize; j++) {
      var dot = 0.0;
      final row = j * _codeDim;
      for (var d = 0; d < _codeDim; d++) {
        dot += e[row + d] * z[d];
      }
      final dist = n[j] - 2 * dot;
      if (dist < bestD) {
        bestD = dist;
        best = j;
      }
    }
    return best;
  }
}
