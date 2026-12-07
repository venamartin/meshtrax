import 'package:traxshare/traxshare.dart' show TrailPoint;
import 'package:xml/xml.dart';

import 'line.dart';

/// A waypoint to write.
class TrexGpxWaypoint {
  const TrexGpxWaypoint(
    this.position, {
    this.name,
    this.note,
    this.symbol,
    this.photo,
    this.time,
    this.cover = false,
  });

  final TrailPoint position;
  final String? name;
  final String? note;
  final String? symbol;

  /// A photo's file beside the GPX file, as a `link` (a Trex's photo).
  final String? photo;

  /// When it was added, as `time`.
  final DateTime? time;

  /// The photo on the Trex's card: `type` "cover".
  final bool cover;
}

/// A Trex to write: one `trk`.
class TrexGpx {
  const TrexGpx({
    required this.name,
    required this.line,
    this.notes,
    this.sourceText,
    this.heights,
    this.waypoints = const [],
  });

  final String name;
  final String? notes;
  final String? sourceText;
  final TrexLine line;

  /// MeshTrax's own heights for the line; each point's `ele` comes from
  /// them, and is left out where they're unknown.
  final TrexHeights? heights;
  final List<TrexGpxWaypoint> waypoints;
}

const _gpxNamespace = 'http://www.topografix.com/GPX/1/1';

/// A GPX 1.1 file of [trex], each a `trk` with one `trkseg` per segment,
/// and all their waypoints as `wpt`. Elements go in the schema's order,
/// with no extensions, so any GPX reader takes it. [title] names the file
/// in its metadata: the Trex's own name when there's one.
String writeGpx(List<TrexGpx> trex, {required DateTime time, String? title}) {
  final b = XmlBuilder();
  b.processing('xml', 'version="1.0" encoding="UTF-8"');
  b.element(
    'gpx',
    attributes: {
      'version': '1.1',
      'creator': 'MeshTrax',
      'xmlns': _gpxNamespace,
      'xmlns:xsi': 'http://www.w3.org/2001/XMLSchema-instance',
      'xsi:schemaLocation': '$_gpxNamespace $_gpxNamespace/gpx.xsd',
    },
    nest: () {
      final name = title ?? (trex.length == 1 ? trex.single.name : null);
      b.element(
        'metadata',
        nest: () {
          if (name != null) b.element('name', nest: name);
          b.element('time', nest: time.toUtc().toIso8601String());
        },
      );
      for (final t in trex) {
        for (final w in t.waypoints) {
          b.element(
            'wpt',
            attributes: _position(w.position),
            nest: () {
              if (w.time case final time?) {
                b.element('time', nest: time.toUtc().toIso8601String());
              }
              if (_has(w.name)) b.element('name', nest: w.name);
              if (_has(w.note)) b.element('desc', nest: w.note);
              if (_has(w.photo)) {
                b.element(
                  'link',
                  attributes: {'href': w.photo!},
                  nest: () => b.element('type', nest: 'image/jpeg'),
                );
              }
              if (_has(w.symbol)) b.element('sym', nest: w.symbol);
              if (w.cover) b.element('type', nest: 'cover');
            },
          );
        }
      }
      for (final t in trex) {
        b.element(
          'trk',
          nest: () {
            b.element('name', nest: t.name);
            final desc = [t.notes, t.sourceText].where(_has).join('\n\n');
            if (desc.isNotEmpty) b.element('desc', nest: desc);
            final along = t.line.alongOfPoints();
            for (var s = 0; s < t.line.segments.length; s++) {
              b.element(
                'trkseg',
                nest: () {
                  final seg = t.line.segments[s];
                  for (var i = 0; i < seg.length; i++) {
                    final h = t.heights?.at(along[s][i]) ?? double.nan;
                    b.element(
                      'trkpt',
                      attributes: _position(seg[i]),
                      nest: () {
                        if (!h.isNaN) {
                          b.element('ele', nest: h.toStringAsFixed(1));
                        }
                      },
                    );
                  }
                },
              );
            }
          },
        );
      }
    },
  );
  final xml = b.buildDocument().toXmlString(
    pretty: true,
    // Keep the line breaks in notes and names.
    preserveWhitespace: (n) =>
        n is XmlElement && n.childElements.isEmpty && n.children.isNotEmpty,
  );
  return '$xml\n';
}

bool _has(String? s) => s != null && s.trim().isNotEmpty;

Map<String, String> _position(TrailPoint p) => {
  'lat': p.lat.toStringAsFixed(7),
  'lon': p.lon.toStringAsFixed(7),
};
