import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:traxdtp/traxdtp.dart' show DtpLayout;
import 'package:traxproto/traxproto.dart'
    show MeshTraxKind, TrexExtrasMessage, cutUtf8, senderNameMaxBytes;
import 'package:traxshare/traxshare.dart'
    show
        TrailPoint,
        decodeTrail,
        encodeTrail,
        lat24,
        lon24,
        positionOf,
        wirePosition;

import 'edit.dart' show TrexEditWaypoint;
import 'line.dart';

/// The version of what a Trex's packets hold ([TrexBodies]): a reader takes
/// only its own.
const trexPacketVersion = 1;

/// The packets a Trex goes as: traxdtp's, of MeshTrax's kind for a Trex at
/// [trexPacketVersion]. traxdtp makes the packets and the repair packet,
/// puts them together again and asks for the lost ones; what is here is
/// what their bodies hold.
const trexLayout = DtpLayout(MeshTraxKind.trex, version: trexPacketVersion);

/// The finest a line goes: every point of it is within this many metres of
/// the line as it arrives, the rounding to the grid counted.
const trexToleranceM = 10.0;

/// Most packets a Trex's line takes; past it the line is thinned harder.
const trexMaxLineParts = 8;

/// What a part of a Trex holds: its body's first byte.
enum TrexPartType { line, waypoints, straight }

/// A Trex as the bodies of its packets ([DtpLayout.build]), one part each:
/// the line parts, the waypoint parts, then the straight parts. A reader
/// needs them all ([readTrexBodies]), and skips a part of a type it doesn't
/// know, so a later version can add parts.
///
/// A line part: its type, then a flag byte (bit 0: a segment starts here, a
/// gap before it; bit 1: the Trex's name follows), the name's length and
/// its UTF-8 bytes when flagged (at most 60, a longer name shortened to end
/// with "…"). Where a segment starts: its first point as
/// 3-byte latitude and longitude (TRAX's wire position) and the segment's
/// grid in metres. Then the number of points and those points as TRAX
/// trails code them, each a step from the one before on the segment's grid;
/// a part that doesn't start a segment carries on from the last point of
/// the part before.
///
/// A waypoints part: its type, their count and their grid (8 m, whatever
/// the line's), then each as the index of its line point (2 bytes), a
/// symbol code, its offset from that point (a length byte and one
/// trail-coded step on the grid) and its name (a length byte and up to 24
/// UTF-8 bytes).
///
/// A straight part, for a line with straight edges: its type, their run
/// count, then each run as its first edge and how many (2 bytes each), an
/// edge numbered by its first point's place among all the points sent.
///
/// After a part's content may come the Trex's extras, a [TrexExtrasMessage]
/// ([withSenderName]). A reader of 1.14 reads a part only as far as its
/// content, so it skips them.
class TrexBodies {
  const TrexBodies(this.bodies, {this.waypointsLeftOut = 0});

  final List<Uint8List> bodies;

  /// The last waypoints, which didn't fit in a transfer's packets
  /// ([DtpLayout.maxDataPackets]).
  final int waypointsLeftOut;

  /// The packets it goes as: one a part, and the repair packet.
  int get packets => bodies.length + 1;
}

/// A Trex as it arrives: its name, line and waypoints, and who sent it when
/// it says so.
class TrexShare {
  const TrexShare({
    required this.name,
    required this.line,
    required this.waypoints,
    this.senderName,
  });

  final String name;
  final TrexLine line;
  final List<TrexEditWaypoint> waypoints;

  /// The sender's radio name, from the extras after a part's content
  /// ([withSenderName]); null when none carried one.
  final String? senderName;
}

/// Most a part holds: a packet's body.
const _maxContent = DtpLayout.bodyBytes;
const _maxName = 60;
const _maxWaypointName = 24;

/// The waypoint icons a Trex has, by their code on the wire: none, then
/// these GPX symbol names.
const trexSymbols = [
  '',
  'Flag',
  'Campground',
  'Water Source',
  'Lodge',
  'Mine',
  'Information',
];

/// The one of [trexSymbols] a GPX symbol (`sym`) shows as: "Flag, Blue" is
/// a Flag and "Drinking Water" a Water Source; '' for the rest.
String trexSymbolOf(String symbol) {
  final s = symbol.toLowerCase();
  if (s.contains('flag')) return 'Flag';
  if (s.contains('camp')) return 'Campground';
  if (s.contains('lodge') || s.contains('hut')) return 'Lodge';
  if (s.contains('mine')) return 'Mine';
  if (s.contains('water') || s.contains('spring')) return 'Water Source';
  if (s.contains('info')) return 'Information';
  return '';
}

/// [name], [line] and [waypoints] as the bodies of a Trex's packets. A
/// line of more than [trexMaxLineParts] segments has its shortest gaps
/// joined, straight across. The line is thinned to [trexToleranceM], or to
/// the finest tolerance that fits when it needs more than
/// [trexMaxLineParts] packets at that, on a grid of 0.8 of the tolerance (8
/// to 255 m); where it turns between paths and straight stays, unless it
/// turns too often to fit at all: then it goes as paths all along.
/// Waypoints past a transfer's packets are left out.
TrexBodies trexBodies({
  required String name,
  required TrexLine line,
  required List<TrexEditWaypoint> waypoints,
}) {
  var shape = _joinGaps(line, trexMaxLineParts);
  final cut = _cutTo(name, _maxName);
  var tolerance = trexToleranceM;
  double? tooFine;
  var sized = _sized(cut, shape, tolerance);
  while (!sized.fits) {
    // Thinned to the ends of its runs and still too much: it turns between
    // paths and straight too often to send, so it goes as paths all along,
    // which thin to two points a segment.
    if (shape.straight != null &&
        sized.thinned == shape.runs.length + shape.segments.length) {
      shape = TrexLine(shape.segments);
      tolerance = trexToleranceM;
      tooFine = null;
    } else {
      tooFine = tolerance;
      tolerance *= 1.5;
    }
    sized = _sized(cut, shape, tolerance);
  }
  // The finest that fits lies between the last that didn't and this one.
  if (tooFine != null) {
    var fine = tooFine;
    for (var i = 0; i < 6; i++) {
      final between = (fine + tolerance) / 2;
      final s = _sized(cut, shape, between);
      if (s.fits) {
        tolerance = between;
        sized = s;
      } else {
        fine = between;
      }
    }
  }
  final lineParts = sized.line, straightParts = sized.straight;
  final wp = _waypointContents(
    waypoints,
    sized.points,
    room: DtpLayout.maxDataPackets - lineParts.length - straightParts.length,
  );
  return TrexBodies([
    ...lineParts,
    ...wp.contents,
    ...straightParts,
  ], waypointsLeftOut: waypoints.length - wp.kept);
}

/// [shape] thinned to [tolerance] as it will arrive: its line and straight
/// parts, every point sent as the receiver will decode it, how many points
/// the thinned line has, and whether the parts fit.
({
  List<Uint8List> line,
  List<Uint8List> straight,
  List<TrailPoint> points,
  int thinned,
  bool fits,
})
_sized(Uint8List name, TrexLine shape, double tolerance) {
  final grid = _grid(tolerance);
  final thin = shape.simplified(tolerance, landing: (s) => _landing(s, grid));
  final r = _lineContents(name, thin.segments, grid);
  final straight = _straightContents(thin.straightRanges());
  return (
    line: r.contents,
    straight: straight,
    points: r.points,
    thinned: thin.pointCount,
    fits:
        r.contents.length <= trexMaxLineParts &&
        r.contents.length + straight.length <= DtpLayout.maxDataPackets,
  );
}

/// Metres a point steps by on the wire, which goes as one byte.
int _grid(double tolerance) => (tolerance * 0.8).round().clamp(8, 255);

/// Metres a waypoint steps by from its line point: fine however coarse the
/// line's grid, so a long Trex's waypoints stay where they are.
const _waypointGrid = 8;

/// Where the points of [segment] land when it is sent on a grid of [grid]
/// metres.
List<TrailPoint> _landing(List<TrailPoint> segment, int grid) {
  final anchor = wirePosition(segment.first.lat, segment.first.lon);
  return [
    anchor,
    ...decodeTrail(
      anchor,
      grid,
      segment.length - 1,
      encodeTrail(anchor, grid, segment.sublist(1)),
      0,
    )!.points,
  ];
}

/// [line] with its shortest gaps joined by a straight edge until it has at
/// most [most] segments.
TrexLine _joinGaps(TrexLine line, int most) {
  final all = line.segments;
  if (all.length <= most) return line;
  final gaps = [
    for (var i = 0; i + 1 < all.length; i++)
      distanceM(all[i].last, all[i + 1].first),
  ];
  // The widest gaps stay gaps.
  final widest = [for (var i = 0; i < gaps.length; i++) i]
    ..sort((a, b) => gaps[b].compareTo(gaps[a]));
  final stay = widest.take(most - 1).toSet();
  final segments = [
    [...all[0]],
  ];
  final flags = [
    [...line.straightOf(0)],
  ];
  for (var i = 1; i < all.length; i++) {
    if (stay.contains(i - 1)) {
      segments.add([...all[i]]);
      flags.add([...line.straightOf(i)]);
    } else {
      segments.last.addAll(all[i]);
      flags.last
        ..add(true)
        ..addAll(line.straightOf(i));
    }
  }
  return TrexLine(segments, straight: flags);
}

/// The line parts' contents, each filled with as many points as fit, and
/// every point sent, as the receiver will decode them, in order.
({List<Uint8List> contents, List<TrailPoint> points}) _lineContents(
  Uint8List name,
  List<List<TrailPoint>> segments,
  int grid,
) {
  final contents = <Uint8List>[];
  final sent = <TrailPoint>[];
  for (final seg in segments) {
    final la = lat24(seg.first.lat), lo = lon24(seg.first.lon);
    final anchor = positionOf(la, lo);
    var start = 0;
    while (start < seg.length - 1) {
      final starts = start == 0, withName = contents.isEmpty;
      final b = BytesBuilder()
        ..addByte(TrexPartType.line.index)
        ..addByte((starts ? 1 : 0) | (withName ? 2 : 0));
      if (withName) {
        b
          ..addByte(name.length)
          ..add(name);
      }
      if (starts) {
        b
          ..add([la >> 16 & 0xFF, la >> 8 & 0xFF, la & 0xFF])
          ..add([lo >> 16 & 0xFF, lo >> 8 & 0xFF, lo & 0xFF])
          ..addByte(grid);
        sent.add(anchor);
      }
      final room = _maxContent - b.length - 1;
      final from = sent.last;
      var end = start + 1;
      var bits = encodeTrail(
        anchor,
        grid,
        seg.sublist(start + 1, end + 1),
        from: from,
      );
      while (end + 1 < seg.length && end - start < 255) {
        final more = encodeTrail(
          anchor,
          grid,
          seg.sublist(start + 1, end + 2),
          from: from,
        );
        if (more.length > room) break;
        end++;
        bits = more;
      }
      b
        ..addByte(end - start)
        ..add(bits);
      contents.add(b.toBytes());
      sent.addAll(
        decodeTrail(anchor, grid, end - start, bits, 0, from: from)!.points,
      );
      start = end;
    }
  }
  return (contents: contents, points: sent);
}

/// The waypoint parts, at most [room] of them, and how many waypoints
/// they hold: the first that fit.
({List<Uint8List> contents, int kept}) _waypointContents(
  List<TrexEditWaypoint> waypoints,
  List<TrailPoint> sent, {
  required int room,
}) {
  const grid = _waypointGrid;
  if (waypoints.isEmpty || sent.isEmpty || room <= 0) {
    return (contents: const [], kept: 0);
  }
  final out = <Uint8List>[];
  var b = BytesBuilder();
  var count = 0, kept = 0;
  void flush() {
    if (count == 0) return;
    out.add(
      Uint8List.fromList([
        TrexPartType.waypoints.index,
        count,
        grid,
        ...b.toBytes(),
      ]),
    );
    b = BytesBuilder();
    count = 0;
  }

  for (final w in waypoints) {
    // The nearest sent point, by index.
    var index = 0;
    var best = double.infinity;
    for (var i = 0; i < sent.length; i++) {
      final d = distanceM(sent[i], w.position);
      if (d < best) {
        best = d;
        index = i;
      }
    }
    final step = encodeTrail(sent[index], grid, [w.position]);
    final name = _cutTo(w.name, _maxWaypointName);
    final one = BytesBuilder()
      ..add([index & 0xFF, index >> 8 & 0xFF])
      ..addByte(trexSymbols.indexOf(trexSymbolOf(w.symbol)))
      ..addByte(step.length)
      ..add(step)
      ..addByte(name.length)
      ..add(name);
    final bytes = one.toBytes();
    if (3 + b.length + bytes.length > _maxContent) {
      flush();
      if (out.length == room) break;
    }
    b.add(bytes);
    count++;
    kept++;
  }
  flush();
  return (contents: out, kept: kept);
}

List<Uint8List> _straightContents(List<({int start, int count})> ranges) {
  const perPart = (_maxContent - 2) ~/ 4;
  return [
    for (var i = 0; i < ranges.length; i += perPart)
      Uint8List.fromList([
        TrexPartType.straight.index,
        min(perPart, ranges.length - i),
        for (final r in ranges.skip(i).take(perPart)) ...[
          r.start & 0xFF,
          r.start >> 8 & 0xFF,
          r.count & 0xFF,
          r.count >> 8 & 0xFF,
        ],
      ]),
  ];
}

/// [bodies] with [name], the sender's radio name, as a [TrexExtrasMessage]
/// after the content of the first of them that still fits a packet with
/// it: never a body more, and nothing else changes. [bodies] as they are
/// for no name, or when none has room. Throws [ArgumentError] for a name
/// over [senderNameMaxBytes].
List<Uint8List> withSenderName(List<Uint8List> bodies, String? name) {
  if (name == null || name.isEmpty) return bodies;
  if (utf8.encode(name).length > senderNameMaxBytes) {
    throw ArgumentError.value(name, 'name', 'over $senderNameMaxBytes bytes');
  }
  final extras = TrexExtrasMessage(senderName: name).encode();
  for (var i = 0; i < bodies.length; i++) {
    if (bodies[i].length + extras.length <= _maxContent) {
      return [
        ...bodies.take(i),
        Uint8List.fromList([...bodies[i], ...extras]),
        ...bodies.skip(i + 1),
      ];
    }
  }
  return bodies;
}

/// [s] as it is sent: whole when it fits [maxBytes] of UTF-8, else
/// shortened to end with "…": at the last whole word, or between
/// characters where that would lose more than half of it.
Uint8List _cutTo(String s, int maxBytes) {
  final whole = s.trim();
  final all = utf8.encode(whole);
  if (all.length <= maxBytes) return all;
  const more = '…';
  var cut = cutUtf8(whole, maxBytes - utf8.encode(more).length);
  final space = cut.lastIndexOf(' ');
  if (whole[cut.length] != ' ' && space > cut.length ~/ 2) {
    cut = cut.substring(0, space);
  }
  return utf8.encode('${cut.trimRight()}$more');
}

/// The Trex [bodies] hold ([TrexBodies]), every part of it in order; null
/// when they make no sense, or hold no line: none at all, or segments of a
/// first point and nothing after it.
TrexShare? readTrexBodies(List<Uint8List> bodies) => _readOrNull(bodies)?.share;

/// Where the content of each of [bodies] ends, as [readTrexBodies] reads
/// it: a part's extras follow it ([withSenderName]). A part of a type this
/// version doesn't know is not read at all: null. Null when [bodies] can't
/// be read. For the tests: traxtrex.dart doesn't export it.
List<int?>? trexContentEnds(List<Uint8List> bodies) =>
    _readOrNull(bodies)?.ends;

({TrexShare share, List<int?> ends})? _readOrNull(List<Uint8List> bodies) {
  try {
    return _read(bodies);
  } on RangeError {
    return null;
  }
}

({TrexShare share, List<int?> ends})? _read(List<Uint8List> bodies) {
  var name = '';
  final segments = <List<TrailPoint>>[];
  final waypointParts = <int>[];
  final straight = <({int start, int count})>[];
  final ends = List<int?>.filled(bodies.length, null);
  TrailPoint? anchor;
  var grid = 0;
  for (var i = 0; i < bodies.length; i++) {
    final c = bodies[i];
    if (c.isEmpty) return null;
    if (c[0] == TrexPartType.waypoints.index) {
      waypointParts.add(i);
      continue;
    }
    if (c[0] == TrexPartType.straight.index) {
      for (var k = 0, o = 2; k < c[1]; k++, o += 4) {
        straight.add((
          start: c[o] | c[o + 1] << 8,
          count: c[o + 2] | c[o + 3] << 8,
        ));
      }
      ends[i] = 2 + 4 * c[1];
      continue;
    }
    // A part this version doesn't know: a later one's.
    if (c[0] != TrexPartType.line.index) continue;
    var o = 1;
    final flags = c[o++];
    if (flags & 2 != 0) {
      final n = c[o++];
      name = utf8.decode(c.sublist(o, o + n), allowMalformed: true);
      o += n;
    }
    if (flags & 1 != 0) {
      final la = c[o] << 16 | c[o + 1] << 8 | c[o + 2];
      final lo = c[o + 3] << 16 | c[o + 4] << 8 | c[o + 5];
      o += 6;
      anchor = positionOf(la, lo);
      grid = c[o++];
      segments.add([anchor]);
    } else if (anchor == null) {
      return null;
    }
    final n = c[o++];
    final read = decodeTrail(anchor, grid, n, c, o, from: segments.last.last);
    if (read == null) return null;
    segments.last.addAll(read.points);
    ends[i] = o + read.bytes;
  }
  final sent = [for (final s in segments) ...s];
  final waypoints = <TrexEditWaypoint>[];
  for (final i in waypointParts) {
    final c = bodies[i];
    var o = 1;
    final count = c[o++];
    final grid = c[o++];
    for (var k = 0; k < count; k++) {
      final index = c[o] | c[o + 1] << 8;
      o += 2;
      final symbol = c[o++];
      final stepLength = c[o++];
      if (index >= sent.length) return null;
      final at = decodeTrail(
        sent[index],
        grid,
        1,
        Uint8List.sublistView(c, o, o + stepLength),
        0,
      )?.points.single;
      o += stepLength;
      final n = c[o++];
      final wName = utf8.decode(c.sublist(o, o + n), allowMalformed: true);
      o += n;
      waypoints.add(
        TrexEditWaypoint(
          at ?? sent[index],
          name: wName,
          symbol: symbol < trexSymbols.length ? trexSymbols[symbol] : '',
        ),
      );
    }
    ends[i] = o;
  }
  final line = TrexLine.withRanges(segments, [
    for (final r in straight)
      if (r.start < sent.length)
        (start: r.start, count: min(r.count, sent.length - r.start)),
  ]);
  if (line.isEmpty) return null;
  // The first name the extras after a part's content carry.
  String? senderName;
  for (var i = 0; i < bodies.length && senderName == null; i++) {
    final end = ends[i];
    if (end == null || end == bodies[i].length) continue;
    final extras = TrexExtrasMessage.decode(
      Uint8List.sublistView(bodies[i], end),
    );
    if (extras != null && extras.senderName.isNotEmpty) {
      senderName = extras.senderName;
    }
  }
  return (
    share: TrexShare(
      name: name,
      line: line,
      waypoints: waypoints,
      senderName: senderName,
    ),
    ends: ends,
  );
}
