/// RNNoise for MeshTrax voice notes: noise suppression and a speech
/// probability per 10 ms at 48 kHz (Xiph's RNNoise, built by this package's
/// hook, weights loaded from a file). See docs/technical/voice-plan.md.
///
/// - [RnnoiseWeights]: the weights, loaded while a recording runs.
/// - [RnnoiseDenoiser]: one recording's RNNoise state.
library;

export 'src/rnnoise.dart';
