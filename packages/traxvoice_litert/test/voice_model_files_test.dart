import 'package:flutter_test/flutter_test.dart';
import 'package:traxvoice_litert/traxvoice_litert.dart';

void main() {
  test('the voice files the app downloads', () {
    expect(kVoiceModelFiles.map((f) => f.name), [
      kMimiEncConvFile,
      kMimiEncTxFile,
      kMimiQuantizerFile,
      kMimiDecoderFile,
      kVoiceTablesV1File,
      kRnnoiseWeightsFile,
    ]);
    expect(kVoiceModelFiles.fold(0, (s, f) => s + f.bytes), 208317249);
  });

  test('each is served from its own SHA-256 folder under voice/v1-litert', () {
    final all = [...kVoiceModelFiles, ...kVoiceModelLicences];
    for (final f in all) {
      expect(f.sha256, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(f.url, '$kVoiceModelBaseUrl/${f.sha256}/${f.name}');
      expect(
        f.url,
        startsWith('https://maps.meshtrax.io/models/voice/v1-litert/'),
      );
    }
    expect(all.map((f) => f.sha256).toSet().length, all.length);
  });

  test('notices and licences for Mimi (CC BY 4.0) and RNNoise (BSD-3)', () {
    expect(kVoiceModelLicences.map((f) => f.name), [
      'NOTICE.txt',
      'LICENSE-CC-BY-4.0.txt',
      'NOTICE-RNNoise.txt',
      'LICENSE-RNNoise-BSD-3-Clause.txt',
    ]);
  });
}
