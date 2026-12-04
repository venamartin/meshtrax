import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'gpx_reader.dart';
import 'gpx_writer.dart';

/// Several Trex for export: a zip of one GPX file per Trex, so each keeps
/// its own waypoints (GPX can't say which track a waypoint belongs to).
/// Files are named after the Trex, made safe for any file system, with
/// " 2", " 3" after names already used.
Uint8List writeGpxZip(List<TrexGpx> trex, {required DateTime time}) {
  final archive = Archive();
  final used = <String>{};
  for (final t in trex) {
    final base = safeFileName(t.name);
    var name = base;
    for (var n = 2; !used.add(name.toLowerCase()); n++) {
      name = '$base $n';
    }
    archive.add(ArchiveFile.string('$name.gpx', writeGpx([t], time: time)));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

/// [name] with the characters file systems refuse replaced, at most 80
/// characters; "Trex" when nothing is left.
String safeFileName(String name) {
  var s = name
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '_')
      .trim()
      .replaceAll(RegExp(r'^\.+|\.+$'), '');
  if (s.length > 80) s = s.substring(0, 80).trim();
  return s.isEmpty ? 'Trex' : s;
}

/// A GPX file found inside a zip.
typedef ZippedGpx = ({String name, Uint8List bytes});

/// Every `.gpx` file in [zip], in folders too, in the zip's order. macOS's
/// `__MACOSX` copies and hidden files are skipped, and so is everything
/// that isn't GPX. Throws [GpxReadException] ([GpxProblem.badZip]) when
/// [zip] isn't a zip, or its GPX files would unpack to more than
/// [maxTotalBytes], or one of them to more than [maxFileBytes].
List<ZippedGpx> gpxInZip(
  Uint8List zip, {
  int maxTotalBytes = 100 * 1024 * 1024,
  int maxFileBytes = 50 * 1024 * 1024,
}) {
  // Every zip starts "PK"; the decoder takes anything else as an empty one.
  if (zip.length < 4 || zip[0] != 0x50 || zip[1] != 0x4B) {
    throw const GpxReadException(GpxProblem.badZip);
  }
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(zip);
  } catch (_) {
    throw const GpxReadException(GpxProblem.badZip);
  }
  final found = <ZippedGpx>[];
  var total = 0;
  for (final f in archive.files) {
    if (!f.isFile) continue;
    final parts = f.name.split(RegExp(r'[/\\]'));
    if (parts.any((p) => p == '__MACOSX' || p.startsWith('.'))) continue;
    if (!parts.last.toLowerCase().endsWith('.gpx')) continue;
    if (f.size > maxFileBytes || total + f.size > maxTotalBytes) {
      throw const GpxReadException(GpxProblem.badZip);
    }
    final Uint8List bytes;
    try {
      bytes = f.readBytes() ?? Uint8List(0);
    } catch (_) {
      throw const GpxReadException(GpxProblem.badZip);
    }
    // The header's size can lie; the bytes can't.
    total += bytes.length;
    if (bytes.length > maxFileBytes || total > maxTotalBytes) {
      throw const GpxReadException(GpxProblem.badZip);
    }
    found.add((name: parts.last, bytes: bytes));
  }
  return found;
}
