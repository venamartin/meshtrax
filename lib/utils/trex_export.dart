import 'dart:convert';
import 'dart:io';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:traxtrex/traxtrex.dart';

import '../models/trex.dart';
import 'platform_info.dart';

/// One Trex as GPX: its line, MeshTrax's heights, its waypoints, and each
/// photo whose path is in [photos] as a waypoint linking to it in photos/
/// beside the file, with when it was added and whether it's the cover.
TrexGpx trexGpx(Trex t, {Set<String> photos = const {}}) => TrexGpx(
  name: t.name,
  notes: t.notes,
  sourceText: t.sourceText,
  line: t.line,
  heights: t.heights,
  waypoints: [
    for (final w in t.waypoints)
      TrexGpxWaypoint(w.position, name: w.name, note: w.note, symbol: w.symbol),
    for (final p in t.photos)
      if (photos.contains(_inZip(p)))
        TrexGpxWaypoint(
          p.position,
          name: p.caption,
          symbol: 'Photo',
          photo: _inZip(p),
          time: p.createdAt,
          cover: p.id == t.coverPhotoId,
        ),
  ],
);

/// Shares [trex] as GPX: one Trex as a .gpx file, several as a zip of one
/// file each (docs/technical/trex-plan.md, "Export GPX"). With [photos]
/// (each photo's file from [photoFile]) it's always a zip, the photos in
/// its photos/ folder: their backup. Windows and Linux save instead:
/// sharing fails on Windows and leaves the window disabled, and Linux
/// can't share a file at all. False when it wasn't shared or saved.
Future<bool> exportTrex(
  List<Trex> trex, {
  Rect? sharePositionOrigin,
  DateTime? now,
  File? Function(TrexPhoto photo)? photoFile,
}) async {
  if (kIsWeb || trex.isEmpty) return false;
  final time = now ?? DateTime.now();
  final one = trex.length == 1 && photoFile == null;
  final files = photoFile == null
      ? const <String, Uint8List>{}
      : await _photoFiles(trex, photoFile);
  final Uint8List bytes = one
      ? Uint8List.fromList(
          utf8.encode(writeGpx([trexGpx(trex.single)], time: time)),
        )
      : writeGpxZip(
          [for (final t in trex) trexGpx(t, photos: files.keys.toSet())],
          time: time,
          files: files,
        );
  final name = trex.length == 1 ? safeFileName(trex.single.name) : 'Trex';
  final ext = one ? 'gpx' : 'zip';
  final mime = one ? 'application/gpx+xml' : 'application/zip';
  try {
    if (PlatformInfo.isWindows || PlatformInfo.isLinux) {
      final saved = await FileSaver.instance.saveAs(
        name: name,
        bytes: bytes,
        fileExtension: ext,
        mimeType: MimeType.custom,
        customMimeType: mime,
      );
      return saved != null && saved.isNotEmpty;
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$name.$ext');
    await file.writeAsBytes(bytes);
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          subject: one ? trex.single.name : 'Trex',
          files: [XFile(file.path, mimeType: mime)],
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
      return result.status == ShareResultStatus.success;
    } finally {
      if (await file.exists()) await file.delete();
    }
  } on Object catch (e) {
    debugPrint('Trex export failed: $e');
    return false;
  }
}

String _inZip(TrexPhoto p) => 'photos/${p.file}';

/// The photos of [trex] that are on this phone, by their path in the zip.
Future<Map<String, Uint8List>> _photoFiles(
  List<Trex> trex,
  File? Function(TrexPhoto photo) photoFile,
) async => {
  for (final t in trex)
    for (final p in t.photos)
      if (photoFile(p) case final f? when await f.exists())
        _inZip(p): await f.readAsBytes(),
};
