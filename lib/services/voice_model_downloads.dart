import 'dart:io';

import 'package:traxvoice_litert/traxvoice_litert.dart';

import '../services/map_packs_service.dart';
import 'model_downloads.dart';

/// The voice model (Mimi, its tables and RNNoise's weights), downloaded
/// through the map downloader ([ModelDownloads]) into a `voice` folder in the
/// photo model's, so it moves with it to and from an SD card.
class VoiceModelDownloads extends ModelDownloads {
  /// The [DownloadFile.kind] of a voice model file.
  static const kind = 'voice-model';

  static final int totalBytes = kVoiceModelFiles.fold(
    0,
    (sum, f) => sum + f.bytes,
  );

  /// Null until [start], and where voice notes can't be recorded or played.
  static VoiceModelDownloads? instance;

  /// Follows the map downloader from now on, installing anything it handed
  /// over while the app was closed. Call once at launch, after the maps;
  /// [modelDir] is the photo model's folder.
  static void start(MapPacksService maps, {required Directory modelDir}) {
    instance = VoiceModelDownloads._(maps, Directory('${modelDir.path}/voice'));
  }

  VoiceModelDownloads._(super.maps, super.dir)
    : super(
        modelKind: kind,
        modelFiles: kVoiceModelFiles,
        modelLicences: kVoiceModelLicences,
        tag: 'Voice',
        fileName: (l10n, i, n) => l10n.voice_downloadName(i, n),
        licenceName: (l10n, i, n) => l10n.voice_downloadLicenceName(i, n),
      );
}
