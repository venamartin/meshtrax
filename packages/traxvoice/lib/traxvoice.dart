/// Voice notes for MeshTrax: Mimi's tokens entropy coded into traxdtp
/// packets, and the sender's audio steps before Mimi. Pure Dart: it records,
/// plays, runs models and sends nothing; the app does, and feeds it latents,
/// RNNoise's output and packets. See docs/technical/voice-plan.md.
///
/// - [voiceLayout]: the packets of a voice note (traxdtp, kind 6).
/// - [VoicePacker], [voiceBodies], [readVoiceBody]: frames to packet bodies
///   and back; every body decodes on its own.
/// - [VoiceMeta]: a body's first byte, its table id and codebooks.
/// - [VoiceTables]: the entropy-coding tables of one table id.
/// - [RangeEncoder], [RangeDecoder]: the integer range coder.
/// - [VoiceQuantizer]: Mimi's latents to codes and back.
/// - [voicePauses], [voiceShorten], [voiceHalve]: pauses by RNNoise's VAD,
///   shortened, and 48 kHz to 24 kHz.
library;

export 'src/range_coder.dart';
export 'src/voice_packets.dart';
export 'src/voice_quantizer.dart';
export 'src/voice_tables.dart';
export 'src/voice_trim.dart';
