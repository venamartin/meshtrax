import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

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

/// MeshTrax's packet kind for a Trex (packages/traxproto/proto/meshtrax.proto:
/// kinds 5 to 15 were free).
const trexPacketKind = 5;

/// The version of the layout below: a reader takes only its own.
const trexPacketVersion = 1;

/// The finest a line goes: every point of it is within this many metres of
/// the line as it arrives, the rounding to the grid counted.
const trexToleranceM = 10.0;

/// The most a MeshCore channel-data blob holds.
const trexPacketBytes = 157;

/// Most packets a Trex's line takes; past it the line is thinned harder.
const trexMaxLineParts = 8;

/// Most data parts a Trex takes: a parts request asks for them by a 16-bit
/// mask ([trexPartsRequest]).
const trexMaxParts = 16;

/// What a Trex packet carries: byte 3's high 4 bits.
enum TrexPartType { line, waypoints, repair, straight }

/// A Trex's packets, as the sender sends them: the data parts in order,
/// then the repair packet (the XOR of every data part's content), so any
/// one lost part can be rebuilt.
///
/// Every packet starts with MeshTrax's common 4 bytes (byte 0:
/// [trexPacketVersion] << 4 | kind 5; bytes 1-2: the sender's key prefix;
/// byte 3: the part type << 4), then:
///
///     4-5  share id, little-endian
///     6    part index (the repair packet: the part count)
///     7    data parts in all
///     8    retry: 0, then 1, 2, 3 when sent again as a new packet
///
/// Every part's content starts with its type again, so the repair packet
/// rebuilds that too. A part of a type a reader doesn't know is skipped, so
/// a later version can add parts.
///
/// A line part: then a flag byte (bit 0: a segment starts here, a gap
/// before it; bit 1: the Trex's name follows), the name's length and its
/// UTF-8 bytes when flagged. Where a segment starts: its first point as
/// 3-byte latitude and longitude (TRAX's wire position) and the segment's
/// grid in metres. Then the number of points and those points as TRAX
/// trails code them, each a step from the one before on the segment's grid;
/// a part that doesn't start a segment carries on from the last point of
/// the part before.
///
/// A waypoints part: their count and their grid (8 m, whatever the line's),
/// then each as the index of its line point (2 bytes), a symbol code, its
/// offset from that point (a length byte and one trail-coded step on the
/// grid) and its name (a length byte and up to 24 UTF-8 bytes).
///
/// A straight part, after the waypoint parts, for a line with straight
/// edges: their run count, then each run as its first edge and how many (2
/// bytes each), an edge numbered by its first point's place among all the
/// points sent.
///
/// The repair packet: the XOR of the data parts' content lengths, then the
/// XOR of their contents, each padded with zeros to the longest.
class TrexPackets {
  const TrexPackets(this.parts, this.repair, {this.waypointsLeftOut = 0});

  final List<Uint8List> parts;
  final Uint8List repair;

  /// The last waypoints, which didn't fit in [trexMaxParts].
  final int waypointsLeftOut;

  List<Uint8List> get all => [...parts, repair];
}

/// A Trex as it arrives: its name, line and waypoints, from the sender
/// with [senderPrefix].
class TrexShare {
  const TrexShare({
    required this.senderPrefix,
    required this.shareId,
    required this.name,
    required this.line,
    required this.waypoints,
  });

  final int senderPrefix;
  final int shareId;
  final String name;
  final TrexLine line;
  final List<TrexEditWaypoint> waypoints;
}

const _header = 9;

/// Most content a part carries: one byte is left for the repair packet's
/// length, which it carries on top of the longest part.
const _maxContent = trexPacketBytes - _header - 1;
const _maxName = 31;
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

/// [name], [line] and [waypoints] as Trex packets from [senderPrefix],
/// share [shareId]. A line of more than [trexMaxLineParts] segments has
/// its shortest gaps joined, straight across. The line is thinned to
/// [trexToleranceM], or to the finest tolerance that fits when it needs
/// more than [trexMaxLineParts] packets at that, on a grid of 0.8 of the
/// tolerance (8 to 255 m); where it turns between paths and straight
/// stays, unless it turns too often to fit at all: then it goes as paths
/// all along. Waypoints past [trexMaxParts] in all are left out.
TrexPackets buildTrexPackets({
  required String name,
  required TrexLine line,
  required List<TrexEditWaypoint> waypoints,
  required int senderPrefix,
  required int shareId,
}) {
  var shape = _joinGaps(line, trexMaxLineParts);
  final cut = _cutName(name);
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
    room: trexMaxParts - lineParts.length - straightParts.length,
  );
  final contents = [...lineParts, ...wp.contents, ...straightParts];
  final parts = [
    for (var i = 0; i < contents.length; i++)
      _packet(
        TrexPartType.values[contents[i][0]],
        senderPrefix,
        shareId,
        i,
        contents.length,
        contents[i],
      ),
  ];
  return TrexPackets(
    parts,
    _packet(
      TrexPartType.repair,
      senderPrefix,
      shareId,
      contents.length,
      contents.length,
      _xorAll(contents),
    ),
    waypointsLeftOut: waypoints.length - wp.kept,
  );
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
        r.contents.length + straight.length <= trexMaxParts,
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

/// [packet] as its [retry]th sending (0 the first time): the retry byte
/// set, so repeaters that passed an earlier copy on pass this one too.
Uint8List trexPacketAgain(Uint8List packet, int retry) =>
    Uint8List.fromList(packet)..[8] = min(retry, 255);

/// Whether [copy] is [sent] as it went or sent again: every byte but the
/// retry byte the same.
bool sameTrexPacket(Uint8List copy, Uint8List sent) {
  if (copy.length != sent.length) return false;
  for (var i = 0; i < copy.length; i++) {
    if (i != 8 && copy[i] != sent[i]) return false;
  }
  return true;
}

/// Whether [blob] is a Trex packet (of this version).
bool isTrexPacket(Uint8List blob) =>
    blob.length > _header &&
    blob[0] == (trexPacketVersion << 4 | trexPacketKind) &&
    blob[3] & 0x0F == 0;

/// The sender prefix and share id of a Trex packet, which group its parts.
({int sender, int shareId})? trexPacketKey(Uint8List blob) => isTrexPacket(blob)
    ? (sender: blob[1] << 8 | blob[2], shareId: blob[4] | blob[5] << 8)
    : null;

Uint8List _packet(
  TrexPartType type,
  int sender,
  int shareId,
  int index,
  int count,
  Uint8List content,
) {
  final b = BytesBuilder()
    ..add([
      trexPacketVersion << 4 | trexPacketKind,
      sender >> 8 & 0xFF,
      sender & 0xFF,
      type.index << 4,
      shareId & 0xFF,
      shareId >> 8 & 0xFF,
      index,
      count,
      0,
    ])
    ..add(content);
  return b.toBytes();
}

Uint8List _cutName(String name) {
  var bytes = utf8.encode(name.trim());
  var runes = name.trim().runes.toList();
  while (bytes.length > _maxName && runes.isNotEmpty) {
    runes = runes.sublist(0, runes.length - 1);
    bytes = utf8.encode(String.fromCharCodes(runes));
  }
  return Uint8List.fromList(bytes);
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

Uint8List _cutTo(String s, int maxBytes) {
  var runes = s.trim().runes.toList();
  var bytes = utf8.encode(String.fromCharCodes(runes));
  while (bytes.length > maxBytes && runes.isNotEmpty) {
    runes = runes.sublist(0, runes.length - 1);
    bytes = utf8.encode(String.fromCharCodes(runes));
  }
  return Uint8List.fromList(bytes);
}

Uint8List _xorAll(List<Uint8List> contents) {
  final longest = contents.fold(0, (m, c) => max(m, c.length));
  final out = Uint8List(1 + longest);
  for (final c in contents) {
    out[0] ^= c.length;
    for (var i = 0; i < c.length; i++) {
      out[1 + i] ^= c[i];
    }
  }
  return out;
}

/// Collects the packets of one share and decodes the Trex once enough have
/// come: every data part, or all but one and the repair packet.
class TrexAssembly {
  TrexAssembly(this.sender, this.shareId);

  final int sender;
  final int shareId;
  final _contents = <int, Uint8List>{};
  Uint8List? _repair;
  int? _count;

  /// Data parts in all, once any packet has said.
  int? get count => _count;

  /// Data parts here, the rebuilt one included.
  int get have => _contents.length;

  /// The data parts not here yet.
  List<int> get missing => [
    for (var i = 0; i < (_count ?? 0); i++)
      if (!_contents.containsKey(i)) i,
  ];

  /// Takes [blob] if it belongs here; true when it was new.
  bool add(Uint8List blob) {
    final key = trexPacketKey(blob);
    if (key == null || key.sender != sender || key.shareId != shareId) {
      return false;
    }
    final count = blob[7];
    if (count == 0 || count != (_count ?? count)) return false;
    final content = Uint8List.sublistView(blob, _header);
    if (blob[3] >> 4 == TrexPartType.repair.index) {
      if (_repair != null || content.isEmpty) return false;
      _repair = Uint8List.fromList(content);
    } else {
      if (blob[6] >= count || _contents.containsKey(blob[6])) return false;
      _contents[blob[6]] = Uint8List.fromList(content);
    }
    _count = count;
    _rebuild();
    return true;
  }

  void _rebuild() {
    final count = _count, repair = _repair;
    if (count == null || repair == null || _contents.length != count - 1) {
      return;
    }
    final lost = missing.single;
    var length = repair[0];
    final bytes = Uint8List.fromList(repair.sublist(1));
    if (_contents.values.any((c) => c.length > bytes.length)) return;
    for (final c in _contents.values) {
      length ^= c.length;
      for (var i = 0; i < c.length; i++) {
        bytes[i] ^= c[i];
      }
    }
    if (length > bytes.length) return;
    _contents[lost] = Uint8List.sublistView(bytes, 0, length);
  }

  bool get complete => _count != null && _contents.length == _count;

  /// The Trex, once [complete]; null before, or when the packets make no
  /// sense.
  TrexShare? decode() {
    if (!complete) return null;
    try {
      return _decode();
    } on RangeError {
      return null;
    }
  }

  TrexShare? _decode() {
    var name = '';
    final segments = <List<TrailPoint>>[];
    final waypointParts = <Uint8List>[];
    final straight = <({int start, int count})>[];
    TrailPoint? anchor;
    var grid = 0;
    for (var i = 0; i < _count!; i++) {
      final c = _contents[i]!;
      if (c.isEmpty) return null;
      if (c[0] == TrexPartType.waypoints.index) {
        waypointParts.add(c);
        continue;
      }
      if (c[0] == TrexPartType.straight.index) {
        for (var k = 0, o = 2; k < c[1]; k++, o += 4) {
          straight.add((
            start: c[o] | c[o + 1] << 8,
            count: c[o + 2] | c[o + 3] << 8,
          ));
        }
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
      final points = decodeTrail(
        anchor,
        grid,
        n,
        c,
        o,
        from: segments.last.last,
      )?.points;
      if (points == null) return null;
      segments.last.addAll(points);
    }
    final sent = [for (final s in segments) ...s];
    final waypoints = <TrexEditWaypoint>[];
    for (final c in waypointParts) {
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
    }
    return TrexShare(
      senderPrefix: sender,
      shareId: shareId,
      name: name,
      line: TrexLine.withRanges(segments, [
        for (final r in straight)
          if (r.start < sent.length)
            (start: r.start, count: min(r.count, sent.length - r.start)),
      ]),
      waypoints: waypoints,
    );
  }
}

/// A request for the parts of share [shareId] (of [count] data parts) the
/// asker is missing, for a channel request: the share id, the count and a
/// 16-bit mask of [missing], little-endian. 5 bytes, so the request stays
/// one cipher block.
Uint8List trexPartsRequest(int shareId, int count, Iterable<int> missing) {
  var mask = 0;
  for (final i in missing) {
    if (i < 16) mask |= 1 << i;
  }
  return Uint8List.fromList([
    shareId & 0xFF,
    shareId >> 8 & 0xFF,
    count,
    mask & 0xFF,
    mask >> 8 & 0xFF,
  ]);
}

/// [trexPartsRequest] read back; null when [body] isn't one.
({int shareId, int count, List<int> missing})? readTrexPartsRequest(
  Uint8List body,
) {
  if (body.length < 5) return null;
  final mask = body[3] | body[4] << 8;
  return (
    shareId: body[0] | body[1] << 8,
    count: body[2],
    missing: [
      for (var i = 0; i < 16; i++)
        if (mask & 1 << i != 0) i,
    ],
  );
}
