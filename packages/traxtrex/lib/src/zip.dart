import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'gpx_reader.dart';
import 'gpx_writer.dart';

/// Several Trex for export: a zip of one GPX file per Trex, so each keeps
/// its own waypoints (GPX can't say which track a waypoint belongs to).
/// Files are named after the Trex, made safe for any file system, with
/// " 2", " 3" after names already used.
///
/// [files] go in beside them, by their path in the zip: a Trex's photos.
Uint8List writeGpxZip(
  List<TrexGpx> trex, {
  required DateTime time,
  Map<String, Uint8List> files = const {},
}) {
  final archive = Archive();
  for (final MapEntry(:key, :value) in files.entries) {
    archive.add(ArchiveFile.bytes(key, value));
  }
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
  return s.isEmpty ? 'TREX' : s;
}

/// A GPX file found inside a zip, and the folder it's in there ('' at
/// the top).
typedef ZippedGpx = ({String name, Uint8List bytes, String folder});

/// The photos in a zip: those read, by their path in it, and the paths of
/// those left out.
typedef ZippedPhotos = ({Map<String, Uint8List> found, Set<String> leftOut});

/// The most a zip's photos may unpack to, in all: they are all held in
/// memory at once.
const maxZipPhotoBytes = 200 * 1024 * 1024;

/// The JPEG photos in [zip], by their path in it ("photos/x.jpg"), as
/// MeshTrax's export with photos puts them; none when it isn't a zip. At
/// most [maxTotalBytes] in all: the rest are left out, and so is one that
/// can't be read. One photo may be as large as that allows: a picture
/// picked on a computer is kept as it is, and the zip is its only backup.
ZippedPhotos photosInZip(
  Uint8List zip, {
  int maxTotalBytes = maxZipPhotoBytes,
}) {
  final found = <String, Uint8List>{};
  final leftOut = <String>{};
  if (zip.length < 4 || zip[0] != 0x50 || zip[1] != 0x4B) {
    return (found: found, leftOut: leftOut);
  }
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(zip);
  } catch (_) {
    return (found: found, leftOut: leftOut);
  }
  var total = 0;
  for (final f in archive.files) {
    final path = f.name.replaceAll(r'\', '/');
    final lower = path.toLowerCase();
    if (!f.isFile ||
        path.split('/').any((p) => p == '__MACOSX' || p.startsWith('.')) ||
        !(lower.endsWith('.jpg') || lower.endsWith('.jpeg'))) {
      continue;
    }
    final bytes = _unpacked(f, maxTotalBytes - total);
    if (bytes == null) {
      leftOut.add(path);
      continue;
    }
    total += bytes.length;
    found[path] = bytes;
  }
  return (found: found, leftOut: leftOut);
}

/// [f] unpacked; null when it would be more than [room] bytes, or can't
/// be read.
///
/// The size a zip gives for a file is the zip's own claim, and it is all
/// there is to go by before unpacking. The archive package stops unpacking
/// at that size, so a file within [room] by its claim can't unpack to
/// more. It has no limit for a claim below zero (a zip64 size past 2^63
/// reads so), which is refused here: a few kB could unpack until the
/// memory ran out.
Uint8List? _unpacked(ArchiveFile f, int room) {
  if (f.size < 0 || f.size > room) return null;
  try {
    final bytes = f.readBytes();
    // The claim can be wrong; the bytes can't.
    return bytes == null || bytes.length > room ? null : bytes;
  } catch (_) {
    return null;
  }
}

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
    final room = maxTotalBytes - total;
    final bytes = _unpacked(f, room < maxFileBytes ? room : maxFileBytes);
    if (bytes == null) throw const GpxReadException(GpxProblem.badZip);
    total += bytes.length;
    found.add((
      name: parts.last,
      bytes: bytes,
      folder: parts.sublist(0, parts.length - 1).join('/'),
    ));
  }
  return found;
}
