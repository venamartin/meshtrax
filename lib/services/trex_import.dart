import 'package:flutter/foundation.dart';
import 'package:traxtrex/traxtrex.dart';

import '../models/trex.dart';
import 'trex_store.dart';

/// A file to import: a GPX file, or a zip of them.
typedef TrexFile = ({String name, Uint8List bytes});

/// What an import did.
class TrexImportResult {
  /// GPX files read, those inside zips included.
  int files = 0;
  final added = <Trex>[];

  /// Trex already kept, by name and line.
  int duplicates = 0;

  /// GPX files with no line in them (waypoints only, or nothing).
  final empty = <String>[];

  /// Not GPX, a broken zip, or over the size caps.
  final unreadable = <String>[];
}

/// Imports [files] into [store]: one Trex per track and route (see
/// traxtrex's `draftsFrom`). Reading runs off the main thread.
Future<TrexImportResult> importTrexFiles(
  List<TrexFile> files,
  TrexStore store,
) async {
  final result = TrexImportResult();
  for (final f in files) {
    final read = await compute(readTrexFile, f);
    for (final r in read) {
      if (r.drafts == null) {
        result.unreadable.add(r.name);
        continue;
      }
      result.files++;
      if (r.drafts!.isEmpty) {
        result.empty.add(r.name);
        continue;
      }
      final kept = await store.addDrafts(r.drafts!, source: TrexSource.gpx);
      result.added.addAll(kept.added);
      result.duplicates += kept.duplicates;
    }
  }
  return result;
}

/// Each GPX file in [f] and its drafts; null drafts for a file that can't
/// be read.
@visibleForTesting
List<({String name, List<TrexDraft>? drafts})> readTrexFile(TrexFile f) {
  final isZip = f.bytes.length >= 4 && f.bytes[0] == 0x50 && f.bytes[1] == 0x4B;
  final List<ZippedGpx> gpx;
  if (isZip) {
    try {
      gpx = gpxInZip(f.bytes);
    } on GpxReadException {
      return [(name: f.name, drafts: null)];
    }
  } else {
    gpx = [(name: f.name, bytes: f.bytes)];
  }
  return [for (final g in gpx) (name: g.name, drafts: _drafts(g))];
}

List<TrexDraft>? _drafts(ZippedGpx g) {
  try {
    return draftsFrom(readGpxBytes(g.bytes), fileName: g.name);
  } on GpxReadException {
    return null;
  }
}
