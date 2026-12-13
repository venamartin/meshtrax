/// Mimi for MeshTrax voice notes on LiteRT, through traxpix_litert's binding:
/// MeshTrax's own 20 s encoder and decoder, the sender's chain in a worker
/// isolate, decoding in another, and the voice model files the app
/// downloads. Each model is loaded only while it is used and freed straight
/// after. See docs/technical/voice-plan.md.
///
/// - [VoiceRecording]: one note being recorded, 48 kHz microphone samples
///   in, packet bodies out ([VoiceChain] in a worker).
/// - [decodeVoiceNote]: a note's packets to 24 kHz audio.
/// - [MimiEncoder], [MimiDecoder]: Mimi's graphs, in 20 s windows.
library;

export 'src/mimi_decoder.dart' show MimiDecoder;
export 'src/mimi_encoder.dart'
    show MimiEncoder, VoiceEncoder, mimiFrameSamples, mimiSampleRate;
export 'src/mimi_turn.dart' show MimiTurn;
export 'src/voice_chain.dart'
    show VoiceChain, VoiceProgress, voiceTypicalFramesPerPacket;
export 'src/voice_decoding.dart'
    show decodeVoiceNote, voiceNotePlayable, voiceTablesKnown;
export 'src/voice_model_files.dart';
export 'src/voice_recording.dart' show VoiceRecording;
