import 'package:file_selector/file_selector.dart' show XTypeGroup;
import 'package:flutter/foundation.dart';
import 'package:traxtrex/traxtrex.dart';

import '../models/trex.dart';
import 'trex_store.dart';

/// A file to import: a GPX file, or a zip of them.
typedef TrexFile = ({String name, Uint8List bytes});

/// The files the picker offers for an import. Android's picker goes by the
/// type each storage app gives a file, and greys out the rest. Those types
/// differ from app to app: a zip in a Google Drive folder could not be
/// picked (owner, 2026-12-07), as Drive calls a zip made on Windows
/// "application/x-zip-compressed". So on Android any file may be picked,
/// and [importTrexFiles] names the ones it could not read. Elsewhere the
/// dialog shows GPX and zip files.
List<XTypeGroup> trexImportTypes({required bool android}) => [
  if (android)
    const XTypeGroup(label: 'GPX')
  else
    const XTypeGroup(
      label: 'GPX',
      extensions: ['gpx', 'zip'],
      mimeTypes: [
        'application/gpx+xml',
        'application/zip',
        'application/xml',
        'text/xml',
        'application/octet-stream',
      ],
      uniformTypeIdentifiers: ['public.data'],
    ),
];

/// What an import did.
class TrexImportResult {
  /// GPX files read, those inside zips included.
  int files = 0;
  final added = <Trex>[];

  /// Trex already kept, by name and line.
  int duplicates = 0;

  /// Photos brought back to Trex already kept, from a backup zip.
  int photos = 0;

  /// Photos of the Trex in a zip whose pictures were left out of reading
  /// it: more than can be held at once, or not readable.
  int photosLeftOut = 0;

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
      for (final d in r.drafts!) {
        result.photosLeftOut += d.photosLeftOut;
      }
      final kept = await store.addDrafts(r.drafts!, source: TrexSource.gpx);
      result.added.addAll(kept.added);
      result.duplicates += kept.duplicates;
      result.photos += kept.photos;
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
    gpx = [(name: _gpxName(f.name), bytes: f.bytes, folder: '')];
  }
  // A zip MeshTrax exported with photos: they come back with their Trex.
  final photos = isZip ? photosInZip(f.bytes) : null;
  return [
    for (final g in gpx)
      if (_drafts(g, photos) case final drafts?)
        (name: g.name, drafts: drafts)
      else
        // Not GPX after all: under the name it was picked by.
        (name: isZip ? g.name : f.name, drafts: null),
  ];
}

/// Android's file picker hands over a file whose type it doesn't know,
/// as GPX is, named "x.bin": [name] as the GPX file it is.
String _gpxName(String name) => name.toLowerCase().endsWith('.bin')
    ? '${name.substring(0, name.length - 4)}.gpx'
    : name;

/// The drafts in [g]; null when it can't be read, whatever went wrong:
/// one file that breaks the reader mustn't end the import of the others
/// without a word.
List<TrexDraft>? _drafts(ZippedGpx g, ZippedPhotos? photos) {
  try {
    return draftsFrom(
      readGpxBytes(g.bytes),
      fileName: g.name,
      photos: photos?.found ?? const {},
      photosLeftOut: photos?.leftOut ?? const {},
      folder: g.folder,
    );
  } on Object {
    return null;
  }
}
