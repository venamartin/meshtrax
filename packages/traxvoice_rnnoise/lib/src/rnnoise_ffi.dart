// ignore_for_file: non_constant_identifier_names
// RNNoise's C API (third_party/rnnoise/include/rnnoise.h), from the library
// the build hook makes.
@DefaultAsset('package:traxvoice_rnnoise/src/rnnoise_ffi.dart')
library;

import 'dart:ffi';

@Native<Int Function()>()
external int rnnoise_get_frame_size();

@Native<Pointer<Void> Function(Pointer<Void>)>()
external Pointer<Void> rnnoise_create(Pointer<Void> model);

@Native<Void Function(Pointer<Void>)>()
external void rnnoise_destroy(Pointer<Void> state);

@Native<Float Function(Pointer<Void>, Pointer<Float>, Pointer<Float>)>()
external double rnnoise_process_frame(
  Pointer<Void> state,
  Pointer<Float> out,
  Pointer<Float> input,
);

@Native<Pointer<Void> Function(Pointer<Void>, Int)>()
external Pointer<Void> rnnoise_model_from_buffer(
  Pointer<Void> data,
  int length,
);

@Native<Void Function(Pointer<Void>)>()
external void rnnoise_model_free(Pointer<Void> model);
