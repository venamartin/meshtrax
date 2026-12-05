import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

const _perM = 1 / 111195.0;
const _o = (lat: 36.40, lon: -116.80);

TrailPoint at(double east, double north) => (
  lat: _o.lat + north * _perM,
  lon: _o.lon + east * _perM / cos(_o.lat * pi / 180),
);

/// A winding line [km] long going east from [north].
List<TrailPoint> winding(double km, {double north = 0}) => [
  for (var m = 0.0; m <= km * 1000; m += 50)
    at(m, north + 300 * sin(m / 700) + 80 * sin(m / 130)),
];

void main() {
  final line = TrexLine([winding(12), winding(4, north: 3000)]);
  final waypoints = [
    TrexEditWaypoint(at(2000, 300), name: 'Gate', symbol: 'Flag'),
    TrexEditWaypoint(at(7000, -150), name: 'Spring', symbol: 'Water Source'),
    TrexEditWaypoint(at(2000, 3100), name: 'Camp ñ', symbol: 'Campground'),
  ];

  TrexPackets build({String name = 'Ridge road', TrexLine? of}) =>
      buildTrexPackets(
        name: name,
        line: of ?? line,
        waypoints: waypoints,
        senderPrefix: 0xA1B2,
        shareId: 0x1234,
      );

  TrexShare? receive(Iterable<Uint8List> packets) {
    final a = TrexAssembly(0xA1B2, 0x1234);
    for (final p in packets) {
      a.add(p);
    }
    return a.decode();
  }

  test('every packet fits, with the common MeshTrax header', () {
    final p = build();
    for (final b in p.all) {
      expect(b.length, lessThanOrEqualTo(trexPacketBytes));
      expect(b[0], 0x05);
      expect(b[1] << 8 | b[2], 0xA1B2);
      expect(b[3] & 0x0F, 0);
      expect(isTrexPacket(b), isTrue);
      expect(trexPacketKey(b), (sender: 0xA1B2, shareId: 0x1234));
    }
    expect(p.repair[3] >> 4, TrexPartType.repair.index);
    expect(p.parts.length, lessThan(trexMaxLineParts + 2));
  });

  test('arrives as it went: name, segments, line within metres, waypoints', () {
    final share = receive(build().all)!;
    expect(share.name, 'Ridge road');
    expect(share.line.segments, hasLength(2));
    expect(share.line.lengthM, closeTo(line.lengthM, line.lengthM * 0.02));
    for (final s in line.segments) {
      for (final p in s) {
        expect(share.line.nearest(p).offM, lessThan(15));
      }
    }
    expect(share.waypoints.map((w) => w.name), ['Gate', 'Spring', 'Camp ñ']);
    expect(share.waypoints.map((w) => w.symbol), [
      'Flag',
      'Water Source',
      'Campground',
    ]);
    for (var i = 0; i < 3; i++) {
      expect(
        distanceM(share.waypoints[i].position, waypoints[i].position),
        lessThan(10),
      );
    }
  });

  test('straight stretches arrive straight, where they were', () {
    // Winding for 6 km, a straight 2 km across open ground, winding again.
    final wind = winding(6);
    final across = at(8000, 0);
    final rest = [
      for (var m = 0.0; m <= 4000; m += 50)
        at(8000 + m, 300 * sin(m / 700) + 80 * sin(m / 130)),
    ];
    final mixed = TrexLine(
      [
        [...wind, across, ...rest.skip(1)],
      ],
      straight: [
        [
          ...List.filled(wind.length - 1, false),
          true,
          ...List.filled(rest.length - 1, false),
        ],
      ],
    );
    expect(mixed.straightM, greaterThan(1500));
    final p = build(of: mixed);
    expect(p.parts.last[3] >> 4, TrexPartType.straight.index);
    final share = receive(p.all)!;
    expect(share.line.straightM, closeTo(mixed.straightM, 50));
    expect(share.line.straightRanges(), hasLength(1));
    expect(receive(build().all)!.line.straight, isNull);
  });

  test('any one lost part is rebuilt from the repair packet', () {
    final p = build();
    final whole = receive(p.all)!;
    for (var lost = 0; lost < p.parts.length; lost++) {
      final share = receive([
        for (var i = 0; i < p.parts.length; i++)
          if (i != lost) p.parts[i],
        p.repair,
      ]);
      expect(share, isNotNull, reason: 'part $lost lost');
      expect(share!.line.pointCount, whole.line.pointCount);
      expect(share.waypoints, hasLength(3));
    }
  });

  test('two lost parts: not yet, and which ones are missing', () {
    final p = build();
    final a = TrexAssembly(0xA1B2, 0x1234);
    for (var i = 2; i < p.parts.length; i++) {
      a.add(p.parts[i]);
    }
    a.add(p.repair);
    expect(a.complete, isFalse);
    expect(a.missing, [0, 1]);
    expect(a.decode(), isNull);
    a.add(p.parts[0]);
    expect(a.complete, isTrue);
  });

  test('another share, a repeat, or a packet sent again: taken once', () {
    final p = build();
    final a = TrexAssembly(0xA1B2, 0x1234);
    expect(a.add(p.parts[0]), isTrue);
    expect(a.add(p.parts[0]), isFalse);
    final again = trexPacketAgain(p.parts[0], 2);
    expect(again[8], 2);
    expect(trexPacketAgain(again, 0)[8], 0);
    expect(sameTrexPacket(again, p.parts[0]), isTrue);
    expect(sameTrexPacket(p.parts[1], p.parts[0]), isFalse);
    expect(a.add(again), isFalse);
    final other = buildTrexPackets(
      name: 'x',
      line: line,
      waypoints: const [],
      senderPrefix: 0xA1B2,
      shareId: 0x9999,
    );
    expect(a.add(other.parts[0]), isFalse);
    expect(
      isTrexPacket(Uint8List.fromList([0x03, 1, 2, 0x10, 0, 0, 0, 0, 0, 0])),
      isFalse,
    );
  });

  test('a long name is cut to 31 bytes, between characters', () {
    final share = receive(build(name: 'ñ' * 40).all)!;
    expect(share.name, 'ñ' * 15);
  });

  test('a long line is thinned harder to fit 8 packets', () {
    final long = TrexLine([
      [
        for (var m = 0.0; m <= 80000; m += 25)
          at(m, 600 * sin(m / 400) + 200 * sin(m / 90)),
      ],
    ]);
    final p = buildTrexPackets(
      name: 'Long',
      line: long,
      waypoints: const [],
      senderPrefix: 1,
      shareId: 2,
    );
    expect(p.parts.length, lessThanOrEqualTo(trexMaxLineParts));
    final a = TrexAssembly(1, 2);
    for (final b in p.all) {
      a.add(b);
    }
    expect(a.decode()!.line.lengthM, closeTo(long.lengthM, long.lengthM * 0.1));
  });

  test('more than 8 segments: the shortest gaps joined, straight across', () {
    // 800 m segments, 200 m apart, but 600 m before the sixth.
    final many = TrexLine([
      for (var i = 0; i < 12; i++)
        [
          for (var m = 0.0; m <= 800; m += 50)
            at(i * 1000 + (i >= 5 ? 400 : 0) + m, 100 * sin(m / 200)),
        ],
    ]);
    final share = receive(build(of: many).all)!;
    final segments = share.line.segments;
    expect(segments, hasLength(trexMaxLineParts));
    // Four 200 m gaps joined, each a little diagonal (76 m north).
    expect(share.line.straightM, closeTo(4 * 214, 20));
    final gaps = [
      for (var i = 0; i + 1 < segments.length; i++)
        distanceM(segments[i].last, segments[i + 1].first),
    ];
    expect(gaps.where((g) => g > 500), hasLength(1));
  });

  test('hundreds of segments still go: as paths all along', () {
    // Joined straight across, the ends of 300 runs alone don't fit 8
    // packets, so the line goes without its straight stretches.
    final many = TrexLine([
      for (var i = 0; i < 300; i++)
        [
          for (var m = 0.0; m <= 200; m += 50)
            at(i * 250 + (i >= 100 ? 500 : 0) + m, 30 * sin(m / 60)),
        ],
    ]);
    final p = build(of: many);
    // Eight for the line, and the waypoints.
    expect(p.parts, hasLength(trexMaxLineParts + 1));
    final share = receive(p.all)!;
    expect(share.line.segments, hasLength(trexMaxLineParts));
    expect(share.line.straight, isNull);
    expect(
      distanceM(share.line.segments.first.first, many.segments.first.first),
      lessThan(300),
    );
    expect(
      distanceM(share.line.segments.last.last, many.segments.last.last),
      lessThan(300),
    );
  });

  test('a very long line keeps its grid in one byte', () {
    final far = TrexLine([
      [
        for (var m = 0.0; m <= 2400000; m += 50)
          at(m, 300 * sin(m / 700) + 80 * sin(m / 130)),
      ],
    ]);
    final share = receive(build(of: far).all)!;
    expect(
      distanceM(share.line.segments.last.last, far.segments.last.last),
      lessThan(300),
    );
  });

  test("a GPX symbol's own name goes as the icon it shows as", () {
    final p = buildTrexPackets(
      name: 'Icons',
      line: line,
      waypoints: [
        TrexEditWaypoint(at(1000, 0), name: 'Pass', symbol: 'Flag, Blue'),
        TrexEditWaypoint(at(2000, 0), name: 'Tap', symbol: 'Drinking Water'),
        TrexEditWaypoint(at(3000, 0), name: 'Top', symbol: 'Summit'),
      ],
      senderPrefix: 0xA1B2,
      shareId: 0x1234,
    );
    expect(receive(p.all)!.waypoints.map((w) => w.symbol), [
      'Flag',
      'Water Source',
      '',
    ]);
    for (final s in trexSymbols) {
      expect(trexSymbolOf(s), s);
    }
  });

  test('waypoints past 16 parts are left out, and said so', () {
    final many = [
      for (var i = 0; i < 80; i++)
        TrexEditWaypoint(
          at(i * 150.0, 0),
          name: 'Waypoint number $i',
          symbol: 'Flag',
        ),
    ];
    final p = buildTrexPackets(
      name: 'Many',
      line: line,
      waypoints: many,
      senderPrefix: 0xA1B2,
      shareId: 0x1234,
    );
    expect(p.parts, hasLength(trexMaxParts));
    expect(p.waypointsLeftOut, greaterThan(0));
    final share = receive(p.all)!;
    expect(share.waypoints, hasLength(80 - p.waypointsLeftOut));
    expect(share.waypoints.first.name, 'Waypoint number 0');
    expect(build().waypointsLeftOut, 0);
  });

  test('parts that make no sense are turned away, never thrown', () {
    final p = build();
    Uint8List changed(Uint8List b, int at, int to) =>
        Uint8List.fromList(b)..[at] = to;
    final a = TrexAssembly(0xA1B2, 0x1234);
    expect(a.add(changed(p.parts[0], 6, p.parts.length + 3)), isFalse);
    expect(a.add(changed(p.parts[0], 7, p.parts.length + 1)), isTrue);
    expect(a.add(p.parts[1]), isFalse, reason: 'its count differs');
    expect(a.decode(), isNull);

    final b = TrexAssembly(0xA1B2, 0x1234);
    expect(b.add(Uint8List.fromList(p.repair.sublist(0, 9))), isFalse);
    final shortRepair = Uint8List.fromList(p.repair.sublist(0, 11));
    expect(b.add(shortRepair), isTrue);
    for (final part in p.parts.skip(1)) {
      b.add(part);
    }
    expect(b.decode(), isNull);
  });

  test('asking for missing parts: 5 bytes, read back the same', () {
    final body = trexPartsRequest(0x1234, 9, [0, 3, 8]);
    expect(body, hasLength(5));
    final read = readTrexPartsRequest(body)!;
    expect(read.shareId, 0x1234);
    expect(read.count, 9);
    expect(read.missing, [0, 3, 8]);
    expect(readTrexPartsRequest(Uint8List(3)), isNull);
  });
}
