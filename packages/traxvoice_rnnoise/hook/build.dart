import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

/// Builds RNNoise (third_party/rnnoise) as a library for the target platform,
/// without its weights: they are a file the app downloads with the voice
/// models (USE_WEIGHTS_FILE), loaded with rnnoise_model_from_buffer.
void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) return;
    final windows = input.config.code.targetOS == OS.windows;
    const dir = 'third_party/rnnoise';
    await CBuilder.library(
      name: 'rnnoise',
      assetName: 'src/rnnoise_ffi.dart',
      sources: [
        for (final f in [
          'celt_lpc.c',
          'denoise.c',
          'kiss_fft.c',
          'nnet.c',
          'nnet_default.c',
          'parse_lpcnet_weights.c',
          'pitch.c',
          'rnn.c',
          'rnnoise_tables.c',
          'rnnoise_data_init.c',
        ])
          '$dir/src/$f',
      ],
      includes: ['$dir/include', '$dir/src'],
      defines: {
        'USE_WEIGHTS_FILE': null,
        'RNNOISE_BUILD': null,
        // rnnoise.h exports only where WIN32 is defined; MSVC doesn't define it
        if (windows) ...{'WIN32': null, 'DLL_EXPORT': null},
      },
      libraries: windows ? const [] : const ['m'],
    ).run(input: input, output: output);
  });
}
