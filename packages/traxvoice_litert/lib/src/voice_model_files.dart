import 'package:traxpix_litert/traxpix_litert.dart' show ImageCodecFile;

/// Where the voice model's files live: beside the photo models in MeshTrax's
/// maps bucket, each in a folder named by its SHA-256. Nothing there is ever
/// overwritten; a new version goes to a new path (docs/technical/voice-plan.md).
const String kVoiceModelBaseUrl =
    'https://maps.meshtrax.io/models/voice/v1-litert';

/// Kyutai's LiteRT encoder, first part (convolutions), 2 s fixed.
const String kMimiEncConvFile = 'mimi_enc_conv_fp16.tflite';

/// Kyutai's LiteRT encoder, second part (transformer), 2 s fixed.
const String kMimiEncTxFile = 'mimi_enc_tx_fp16.tflite';

/// Mimi's quantizer, its first 4 codebooks.
const String kMimiQuantizerFile = 'mimi_rvq_4cb.bin';

/// MeshTrax's own export of Mimi's decoder, 20 s fixed.
const String kMimiDecoderFile = 'mimi_decoder_20s_fp16.tflite';

/// The entropy-coding tables of table id 1.
const String kVoiceTablesV1File = 'mimi_sparse_v1.bin';

/// RNNoise's weights.
const String kRnnoiseWeightsFile = 'rnnoise_weights_blob.bin';

/// The files the app downloads for voice notes, 208,317,249 bytes in all.
const List<ImageCodecFile> kVoiceModelFiles = [
  ImageCodecFile(
    kMimiEncConvFile,
    25348960,
    'ed26b976c200f65e8d14c4daf7f0549e671ca5ceb48ad3cb791abd1e871944b2',
    base: kVoiceModelBaseUrl,
  ),
  ImageCodecFile(
    kMimiEncTxFile,
    52627312,
    '56eaaa6eb24017e714efcbd8935065209c7e3ff0a0e780aa297cc9f941a0d178',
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
    2233,
    '256b59dca52cd89eda18ab797ae0a11127e1d2f2acf6572fb518c559e02dfc30',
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
