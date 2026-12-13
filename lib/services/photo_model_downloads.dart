import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:traxpix_litert/traxpix_litert.dart';

import '../services/map_packs_service.dart';
import 'model_downloads.dart';

/// The photo model, downloaded through the map downloader ([ModelDownloads]).
class PhotoModelDownloads extends ModelDownloads {
  /// The [DownloadFile.kind] of a photo model file.
  static const kind = 'photo-model';

  /// The model's LiteRT files.
  static const files = kImageCodecFiles;

  static final int totalBytes = files.fold(0, (sum, f) => sum + f.bytes);

  /// The NOTICE and licences served beside the model, which its licences
  /// require to go with it; kept in the model's `licences` folder.
  static const licences = kImageCodecLicences;

  /// Null until [start], and on the web.
  static PhotoModelDownloads? instance;

  /// Follows the map downloader from now on, installing anything it handed
  /// over while the app was closed. Call once at launch, after the maps.
  /// The model goes in Documents/ft8 unless [dir] is given.
  static Future<void> start(MapPacksService maps, {Directory? dir}) async {
    dir ??= Directory('${(await getApplicationDocumentsDirectory()).path}/ft8');
    instance = PhotoModelDownloads._(maps, dir);
  }

  PhotoModelDownloads._(super.maps, super.dir)
    : super(
        modelKind: kind,
        modelFiles: files,
        modelLicences: licences,
        tag: 'Photos',
        fileName: (l10n, i, n) => l10n.photo_downloadName(i, n),
        licenceName: (l10n, i, n) => l10n.photo_downloadLicenceName(i, n),
      );
}
