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

/// One Trex as GPX: its line, MeshTrax's heights, its waypoints.
TrexGpx trexGpx(Trex t) => TrexGpx(
  name: t.name,
  notes: t.notes,
  sourceText: t.sourceText,
  line: t.line,
  heights: t.heights,
  waypoints: [
    for (final w in t.waypoints)
      TrexGpxWaypoint(w.position, name: w.name, note: w.note, symbol: w.symbol),
  ],
);

/// Shares [trex] as GPX: one Trex as a .gpx file, several as a zip of one
/// file each (docs/technical/trex-plan.md, "Export GPX"). Windows saves
/// instead, as sharing there fails and leaves the window disabled. False
/// when it wasn't shared or saved.
Future<bool> exportTrex(
  List<Trex> trex, {
  Rect? sharePositionOrigin,
  DateTime? now,
}) async {
  if (kIsWeb || trex.isEmpty) return false;
  final time = now ?? DateTime.now();
  final one = trex.length == 1;
  final Uint8List bytes = one
      ? Uint8List.fromList(
          utf8.encode(writeGpx([trexGpx(trex.single)], time: time)),
        )
      : writeGpxZip([for (final t in trex) trexGpx(t)], time: time);
  final name = one ? safeFileName(trex.single.name) : 'Trex';
  final ext = one ? 'gpx' : 'zip';
  final mime = one ? 'application/gpx+xml' : 'application/zip';
  try {
    if (PlatformInfo.isWindows) {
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
