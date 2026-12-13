import 'package:traxpix_litert/traxpix_litert.dart'
    show ImageCodecFile, imageCodecHasRoom;

/// Where the voice model's files live: beside the photo models in MeshTrax's
/// maps bucket, each in a folder named by its SHA-256. Nothing there is ever
/// overwritten; a new version goes to a new path (docs/technical/voice-plan.md).
const String kVoiceModelBaseUrl =
    'https://maps.meshtrax.io/models/voice/v1-litert';

/// MeshTrax's own export of Mimi's encoder, 20 s fixed.
const String kMimiEncoderFile = 'mimi_encoder_20s_fp16.tflite';

/// Mimi's quantizer, its first 4 codebooks.
const String kMimiQuantizerFile = 'mimi_rvq_4cb.bin';

/// MeshTrax's own export of Mimi's decoder, 20 s fixed.
const String kMimiDecoderFile = 'mimi_decoder_20s_fp16.tflite';

/// The entropy-coding tables of table id 1.
const String kVoiceTablesV1File = 'mimi_sparse_v1.bin';

/// RNNoise's weights.
const String kRnnoiseWeightsFile = 'rnnoise_weights_blob.bin';

/// The files the app downloads for voice notes, 209,029,249 bytes in all.
/// Every Mimi file is MeshTrax's own export of kyutai/mimi.
const List<ImageCodecFile> kVoiceModelFiles = [
  ImageCodecFile(
    kMimiEncoderFile,
    78688272,
    '38c2dd6542e90a999167ec197adc1ab620b9e2124b62774b9f7b25d7a7cb52a9',
    base: kVoiceModelBaseUrl,
  ),
  ImageCodecFile(
    kMimiQuantizerFile,
    10485760,
    '45c5b7ce5a9b12b7c00e6e15cee431220b04a1495f61601c89a5fb964eca2d6a',
    base: kVoiceModelBaseUrl,
  ),
  ImageCodecFile(
    kMimiDecoderFile,
    81516256,
    'aba8cd03026dc962be0c429635c21fce53bf38292dcb62c5c64e07a542baa309',
    base: kVoiceModelBaseUrl,
  ),
  ImageCodecFile(
    kVoiceTablesV1File,
    23587537,
    '02cdcd5caccef920b0fdf39b28163dfad48c5ca7c66d8050b9030ac15d84624a',
    base: kVoiceModelBaseUrl,
  ),
  ImageCodecFile(
    kRnnoiseWeightsFile,
    14751424,
    '1b99898350e75656c77d068162fea402afe51eff15dc751989b1e9f53b98bf91',
    base: kVoiceModelBaseUrl,
  ),
];

/// The notices and licences served beside them: Mimi's files are CC BY 4.0
/// (credit Kyutai), RNNoise's weights BSD-3-Clause.
const List<ImageCodecFile> kVoiceModelLicences = [
  ImageCodecFile(
    'NOTICE.txt',
    2234,
    '7a169e3c9ab81bdea5c6dfd4fe269506cba7fbbb8178796b120accf9096c3baa',
    base: kVoiceModelBaseUrl,
  ),
  ImageCodecFile(
    'LICENSE-CC-BY-4.0.txt',
    18656,
    '9e5f1b3c610b9c2da5c313bf81d577a7d1acec686bdb0384edefa6df0f90cd94',
    base: kVoiceModelBaseUrl,
  ),
  ImageCodecFile(
    'NOTICE-RNNoise.txt',
    809,
    'f18cd399ea620522e5a83b94e363b0d74287beb54785701d7c4460dced5bf19d',
    base: kVoiceModelBaseUrl,
  ),
  ImageCodecFile(
    'LICENSE-RNNoise-BSD-3-Clause.txt',
    1612,
    '45d37ca1cdb278c088e1aa85e0e65ca3a534ed86a28dcc96ca16810248a61d35',
    base: kVoiceModelBaseUrl,
  ),
];

/// Memory Mimi's encoder or decoder needs while a 20 s window runs: about
/// 1.3 GB at its peak on a Galaxy S20 (docs/technical/voice-plan.md), plus
/// 0.1 GiB for the app's own growth.
const int kVoiceModelBytes = 1434 * 1024 * 1024;

/// Whether recording or playing a note fits in memory now
/// ([imageCodecHasRoom]). True where the platform can't tell.
bool voiceHasRoom() => imageCodecHasRoom(kVoiceModelBytes);
