/// Mimi for MeshTrax voice notes on LiteRT, through traxpix_litert's binding:
/// Kyutai's encoder in overlapping 2 s windows and MeshTrax's own 20 s
/// decoder, and the voice model files the app downloads. Load each model
/// only while it is used and dispose it straight after.
/// See docs/technical/voice-plan.md.
library;

export 'src/mimi_decoder.dart' show MimiDecoder;
export 'src/mimi_encoder.dart'
    show MimiEncoder, mimiFrameSamples, mimiSampleRate;
export 'src/voice_model_files.dart';
