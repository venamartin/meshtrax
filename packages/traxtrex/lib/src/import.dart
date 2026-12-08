import 'dart:math';
import 'dart:typed_data';

import 'package:traxshare/traxshare.dart' show TrailPoint;

import 'gpx_reader.dart';
import 'line.dart';

/// A waypoint of a Trex being imported, placed against its line.
class TrexDraftWaypoint {
  const TrexDraftWaypoint({
    required this.position,
    required this.alongM,
    required this.offM,
    this.name,
    this.note,
    this.symbol,
  });

  final TrailPoint position;

  /// Metres from the start of the line to the point of it nearest the
  /// waypoint, and how far off the line the waypoint is.
  final double alongM;
  final double offM;
  final String? name;
  final String? note;

  /// The file's `sym`, for the app to map onto an icon.
  final String? symbol;
}

/// A photo of a Trex being imported: a waypoint whose link is a photo in
/// the same zip, as MeshTrax exports them.
class TrexDraftPhoto {
  const TrexDraftPhoto({
    required this.position,
    required this.alongM,
    required this.offM,
    required this.jpeg,
    this.caption = '',
    this.time,
    this.cover = false,
  });

  final TrailPoint position;
  final double alongM;
  final double offM;
  final Uint8List jpeg;
  final String caption;

  /// When it was added, as exported; null for now.
  final DateTime? time;

  /// It was the Trex's cover.
  final bool cover;
}

/// A Trex made from one track or route of a GPX file, not yet kept.
class TrexDraft {
  const TrexDraft({
    required this.name,
    required this.line,
    required this.sourceText,
    required this.waypoints,
    this.notes,
    this.photos = const [],
    this.photosLeftOut = 0,
  });

  final String name;
  final String? notes;

  /// The file's name, then its author, copyright and link, one a line.
  final String sourceText;

  /// From an `rte`: every edge straight, between its points.
  final TrexLine line;

  /// In order along the line.
  final List<TrexDraftWaypoint> waypoints;

  /// In order along the line.
  final List<TrexDraftPhoto> photos;

  /// Its photos whose pictures the zip has but that were left out of
  /// reading it (`photosInZip`): each is a waypoint here, without its
  /// picture.
  final int photosLeftOut;
}

/// Douglas–Peucker tolerance for an imported line, metres.
const importToleranceM = 5.0;

/// Most points a Trex keeps; past it the tolerance doubles until it fits.
const maxTrexPoints = 10000;

/// One Trex per track and route in [file]: simplified, named, and with the
/// file's waypoints each given to the Trex whose line passes nearest. A
/// track with no line (fewer than two good points) gives none, and a file
/// of waypoints only gives none at all. A waypoint whose link is one of
/// [photos] (by its path in the zip the file came in, [folder] the GPX
/// file's own) is that photo. One whose link is in [photosLeftOut] stays a
/// waypoint, and is counted for its Trex.
List<TrexDraft> draftsFrom(
  GpxFile file, {
  required String fileName,
  Map<String, Uint8List> photos = const {},
  Set<String> photosLeftOut = const {},
  String folder = '',
}) {
  final base = _baseName(file.name, fileName);
  final source = [
    fileName,
    file.author,
    if (file.copyright != null) '© ${file.copyright}',
    file.link,
  ].nonNulls.where((s) => s.trim().isNotEmpty).join('\n');

  final drafts = <({GpxTrack track, TrexLine line, String name})>[];
  var unnamed = 0;
  for (final t in file.tracks) {
    final line = _simplified(t.segments, straight: t.isRoute);
    if (line.isEmpty) continue;
    final name = t.name?.trim();
    drafts.add((
      track: t,
      line: line,
      name: name != null && name.isNotEmpty
          ? name
          : (++unnamed == 1 ? base : '$base $unnamed'),
    ));
  }
  if (drafts.isEmpty) return const [];

  final waypoints = List.generate(drafts.length, (_) => <TrexDraftWaypoint>[]);
  final pictures = List.generate(drafts.length, (_) => <TrexDraftPhoto>[]);
  final leftOut = List.filled(drafts.length, 0);
  for (final w in file.waypoints) {
    var best = 0;
    TrexSpot? spot;
    for (var i = 0; i < drafts.length; i++) {
      final s = drafts[i].line.nearest(w.position);
      if (spot == null || s.offM < spot.offM) {
        spot = s;
        best = i;
      }
    }
    final path = w.link == null ? null : _inZip(folder, w.link!);
    final jpeg = photos[path];
    if (photosLeftOut.contains(path)) leftOut[best]++;
    if (jpeg != null) {
      pictures[best].add(
        TrexDraftPhoto(
          position: w.position,
          alongM: spot!.alongM,
          offM: spot.offM,
          jpeg: jpeg,
          caption: w.name ?? '',
          time: w.time,
          cover: w.type == 'cover',
        ),
      );
      continue;
    }
    waypoints[best].add(
      TrexDraftWaypoint(
        position: w.position,
        alongM: spot!.alongM,
        offM: spot.offM,
        name: w.name,
        note: w.description ?? w.comment,
        symbol: w.symbol,
      ),
    );
  }

  return [
    for (var i = 0; i < drafts.length; i++)
      TrexDraft(
        name: drafts[i].name,
        notes: _notes(drafts[i].track),
        sourceText: source,
        line: drafts[i].line,
        waypoints: waypoints[i]..sort((a, b) => a.alongM.compareTo(b.alongM)),
        photos: pictures[i]..sort((a, b) => a.alongM.compareTo(b.alongM)),
        photosLeftOut: leftOut[i],
      ),
  ];
}

/// [link], relative to [folder], as a path in the zip.
String _inZip(String folder, String link) {
  final parts = [
    if (folder.isNotEmpty) ...folder.split('/'),
    ...link.replaceAll(r'\', '/').split('/'),
  ];
  final out = <String>[];
  for (final p in parts) {
    if (p.isEmpty || p == '.') continue;
    if (p == '..') {
      if (out.isNotEmpty) out.removeLast();
    } else {
      out.add(p);
    }
  }
  return out.join('/');
}

String _baseName(String? gpxName, String fileName) {
  final n = gpxName?.trim();
  if (n != null && n.isNotEmpty) return n;
  final file = fileName.split(RegExp(r'[/\\]')).last;
  final dot = file.lastIndexOf('.');
  final stem = dot > 0 ? file.substring(0, dot) : file;
  return stem.isEmpty ? 'TREX' : stem;
}

String? _notes(GpxTrack t) {
  final d = t.description?.trim(), c = t.comment?.trim();
  final parts = <String>[
    if (d != null && d.isNotEmpty) d,
    if (c != null && c.isNotEmpty && c != d) c,
  ];
  return parts.isEmpty ? null : parts.join('\n');
}

/// [line] as its exported GPX imports again: every edge following paths,
/// thinned as an import thins.
TrexLine reimported(TrexLine line) =>
    _simplified(line.segments, straight: false);

/// [segments] simplified at [importToleranceM], doubled until the whole
/// line keeps no more than [maxTrexPoints]; every edge [straight] for a
/// route.
TrexLine _simplified(
  List<List<TrailPoint>> segments, {
  required bool straight,
}) {
  final line = TrexLine(
    segments,
    straight: [
      for (final s in segments) List.filled(max(0, s.length - 1), straight),
    ],
  );
  var tolerance = importToleranceM;
  while (true) {
    final thin = line.simplified(tolerance);
    // Every segment keeps its two ends, however thin.
    if (thin.pointCount <= maxTrexPoints ||
        thin.pointCount == 2 * thin.segments.length) {
      return thin;
    }
    tolerance *= 2;
  }
}
