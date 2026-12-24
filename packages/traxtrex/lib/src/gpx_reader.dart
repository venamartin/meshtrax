import 'dart:convert';
import 'dart:typed_data';

import 'package:traxshare/traxshare.dart' show TrailPoint;
import 'package:xml/xml.dart' show XmlException;
import 'package:xml/xml_events.dart';

/// Why a file couldn't be read.
enum GpxProblem {
  /// Not a GPX file at all.
  notGpx,

  /// More points than [readGpx]'s cap.
  tooBig,

  /// Not a zip file, or a zip over its caps.
  badZip,
}

class GpxReadException implements Exception {
  const GpxReadException(this.problem);
  final GpxProblem problem;

  @override
  String toString() => 'GpxReadException(${problem.name})';
}

/// A track (`trk`) or route (`rte`) from a GPX file.
class GpxTrack {
  GpxTrack({required this.isRoute});

  /// From an `rte`: its points are to be joined by straight stretches.
  final bool isRoute;
  String? name;
  String? description;
  String? comment;

  /// One list per `trkseg`; a single one for an `rte`.
  final segments = <List<TrailPoint>>[];
}

/// A waypoint (`wpt`) from a GPX file.
class GpxWaypoint {
  GpxWaypoint(this.position);

  final TrailPoint position;
  String? name;
  String? description;
  String? comment;
  String? symbol;

  /// Its first `link`'s `href`: a photo's file beside a GPX file that
  /// MeshTrax exported with photos.
  String? link;

  /// Its `time`.
  DateTime? time;

  /// Its `type`: "cover" for the photo on a Trex's card.
  String? type;
}

/// What MeshTrax reads from a GPX file: lines, waypoints and where the file
/// came from. Heights, track times and every extension are left out: a
/// Trex's heights come from the contours packs.
class GpxFile {
  String? name;
  String? description;
  String? author;
  String? copyright;
  String? link;
  final tracks = <GpxTrack>[];
  final waypoints = <GpxWaypoint>[];

  /// Points left out for a missing or impossible latitude or longitude.
  int pointsSkipped = 0;

  /// The XML broke off or went wrong part way, or went on after the
  /// file's end: what came before is kept.
  bool damaged = false;
}

/// Reads GPX [bytes]: UTF-8, with or without a byte-order mark.
GpxFile readGpxBytes(Uint8List bytes, {int maxPoints = 200000}) =>
    readGpx(utf8.decode(bytes, allowMalformed: true), maxPoints: maxPoints);

/// Reads a GPX 1.0 or 1.1 file, with or without its namespace. Throws
/// [GpxReadException] when it isn't GPX or holds more than [maxPoints]
/// track, route and waypoint points.
GpxFile readGpx(String text, {int maxPoints = 200000}) {
  if (text.startsWith('﻿')) text = text.substring(1);
  final file = GpxFile();
  final path = <String>[];
  var extensionDepth = 0;
  var rootSeen = false;
  var points = 0;
  GpxTrack? track;
  GpxWaypoint? waypoint;
  final textBuffer = StringBuffer();

  TrailPoint? positionOf(XmlStartElementEvent e) {
    double? attr(String name) {
      for (final a in e.attributes) {
        if (a.localName == name) return double.tryParse(a.value.trim());
      }
      return null;
    }

    final lat = attr('lat'), lon = attr('lon');
    if (lat == null || lon == null) return null;
    if (!lat.isFinite || !lon.isFinite) return null;
    if (lat.abs() > 90 || lon.abs() > 180) return null;
    return (lat: lat, lon: lon);
  }

  String? attrOf(XmlStartElementEvent e, String name) {
    for (final a in e.attributes) {
      if (a.localName == name) return a.value.trim();
    }
    return null;
  }

  void start(XmlStartElementEvent e) {
    final name = e.localName;
    if (!rootSeen) {
      if (name != 'gpx') throw const GpxReadException(GpxProblem.notGpx);
      rootSeen = true;
      path.add(name);
      return;
    }
    // After the file's own end: a second file joined on to it, say.
    if (path.isEmpty) {
      file.damaged = true;
      return;
    }
    if (extensionDepth > 0 || name == 'extensions') {
      if (!e.isSelfClosing) extensionDepth++;
      return;
    }
    final parent = path.last;
    switch (name) {
      case 'trk' || 'rte' when parent == 'gpx':
        track = GpxTrack(isRoute: name == 'rte');
        file.tracks.add(track!);
        if (name == 'rte') track!.segments.add([]);
      case 'trkseg' when parent == 'trk':
        track?.segments.add([]);
      case 'trkpt' || 'rtept'
          when parent == (name == 'trkpt' ? 'trkseg' : 'rte'):
        if (++points > maxPoints) {
          throw const GpxReadException(GpxProblem.tooBig);
        }
        final p = positionOf(e);
        if (p == null) {
          file.pointsSkipped++;
        } else if (track != null && track!.segments.isNotEmpty) {
          track!.segments.last.add(p);
        }
      case 'wpt' when parent == 'gpx':
        // Waypoints count toward the cap, as track and route points do.
        if (++points > maxPoints) {
          throw const GpxReadException(GpxProblem.tooBig);
        }
        final p = positionOf(e);
        if (p == null) {
          file.pointsSkipped++;
        } else {
          waypoint = GpxWaypoint(p);
          file.waypoints.add(waypoint!);
        }
      case 'copyright' when parent == 'metadata':
        file.copyright = attrOf(e, 'author');
      case 'link' when parent == 'metadata':
        file.link = attrOf(e, 'href');
      case 'link' when parent == 'wpt':
        waypoint?.link ??= attrOf(e, 'href');
    }
    if (!e.isSelfClosing) path.add(name);
    textBuffer.clear();
  }

  void end(XmlEndElementEvent e) {
    if (extensionDepth > 0) {
      extensionDepth--;
      return;
    }
    // An end tag too many, or one that isn't the open element's: from
    // here on the elements can't be told apart.
    if (path.isEmpty || path.last != e.localName) {
      file.damaged = true;
      return;
    }
    final name = path.removeLast();
    final parent = path.isEmpty ? '' : path.last;
    final value = textBuffer.toString().trim();
    textBuffer.clear();
    String? text() => value.isEmpty ? null : value;
    switch ((parent, name)) {
      case ('gpx', 'trk' || 'rte'):
        track = null;
      case ('gpx', 'wpt'):
        waypoint = null;
      case ('trk' || 'rte', 'name'):
        track?.name = text();
      case ('trk' || 'rte', 'desc'):
        track?.description = text();
      case ('trk' || 'rte', 'cmt'):
        track?.comment = text();
      case ('wpt', 'name'):
        waypoint?.name = text();
      case ('wpt', 'desc'):
        waypoint?.description = text();
      case ('wpt', 'cmt'):
        waypoint?.comment = text();
      case ('wpt', 'sym'):
        waypoint?.symbol = text();
      case ('wpt', 'time'):
        waypoint?.time = DateTime.tryParse(value);
      case ('wpt', 'type'):
        waypoint?.type = text();
      // GPX 1.1 keeps these in metadata; GPX 1.0 at the top.
      case ('metadata' || 'gpx', 'name'):
        file.name = text();
      case ('metadata' || 'gpx', 'desc'):
        file.description = text();
      case ('author', 'name') when path.length >= 2:
        file.author = text();
      case ('gpx', 'author'):
        file.author ??= text();
      case ('copyright', 'license'):
        file.copyright = [file.copyright, text()].nonNulls.join(', ');
      case ('link', 'text') when path.contains('metadata'):
        file.link = [text(), file.link].nonNulls.join(' ');
      case ('gpx', 'url'):
        file.link ??= text();
    }
  }

  try {
    for (final e in parseEvents(text)) {
      if (file.damaged) break;
      switch (e) {
        case XmlStartElementEvent():
          start(e);
        case XmlEndElementEvent():
          end(e);
        case XmlTextEvent():
          if (extensionDepth == 0) textBuffer.write(e.value);
        case XmlCDATAEvent():
          if (extensionDepth == 0) textBuffer.write(e.value);
        default:
      }
    }
  } on XmlException {
    if (!rootSeen) throw const GpxReadException(GpxProblem.notGpx);
    file.damaged = true;
  }
  if (!rootSeen) throw const GpxReadException(GpxProblem.notGpx);
  return file;
}
