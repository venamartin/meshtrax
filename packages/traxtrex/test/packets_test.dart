import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';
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

  TrexBodies build({String name = 'Ridge road', TrexLine? of}) =>
      trexBodies(name: name, line: of ?? line, waypoints: waypoints);

  /// [b] as traxdtp sends it: a packet a part, and the repair packet.
  List<Uint8List> packets(TrexBodies b) =>
      trexLayout.build(bodies: b.bodies, senderPrefix: 0xA1B2, id: 0x34);

  /// What traxdtp makes of [packets], read as a Trex.
  TrexShare? receive(Iterable<Uint8List> packets) {
    final r = DtpReassembler(
      layout: trexLayout,
      ttl: const Duration(minutes: 20),
      keepFor: const Duration(hours: 1),
    );
    DtpReceived? got;
    for (final p in packets) {
      got = r.add(p).result ?? got;
    }
    return got == null ? null : readTrexBodies(got.rebuilt.bodies);
  }

  test("every part fits a packet of traxdtp's, of kind 5 at its version", () {
    final b = build();
    final all = packets(b);
    expect(all, hasLength(b.packets));
    for (final p in all) {
      expect(p.length, lessThanOrEqualTo(DtpLayout.blobBytes));
      expect(p[0], trexPacketVersion << 4 | 0x05);
      expect(trexLayout.read(p)!.senderPrefix, 0xA1B2);
      // Another version's packets aren't read as this one's, nor a photo's.
      expect(trexLayout.read(Uint8List.fromList(p)..[0] = 0x05), isNull);
      expect(trexLayout.read(Uint8List.fromList(p)..[0] = 0x13), isNull);
    }
    expect(b.bodies.length, lessThan(trexMaxLineParts + 2));
  });

  test('arrives as it went: name, segments, line within 10 m, waypoints', () {
    final share = receive(packets(build()))!;
    expect(share.name, 'Ridge road');
    expect(share.line.segments, hasLength(2));
    expect(share.line.lengthM, closeTo(line.lengthM, line.lengthM * 0.02));
    for (final s in line.segments) {
      for (final p in s) {
        expect(share.line.nearest(p).offM, lessThan(trexToleranceM + 0.1));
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
    expect(p.bodies.last[0], TrexPartType.straight.index);
    final share = receive(packets(p))!;
    expect(share.line.straightM, closeTo(mixed.straightM, 50));
    expect(share.line.straightRanges(), hasLength(1));
    expect(receive(packets(build()))!.line.straight, isNull);
  });

  test('any one lost part is rebuilt from the repair packet', () {
    final all = packets(build());
    final parts = all.length - 1;
    final whole = receive(all)!;
    for (var lost = 0; lost < parts; lost++) {
      final share = receive([
        for (var i = 0; i < all.length; i++)
          if (i != lost) all[i],
      ]);
      expect(share, isNotNull, reason: 'part $lost lost');
      expect(share!.line.pointCount, whole.line.pointCount);
      expect(share.waypoints, hasLength(3));
    }
    expect(receive(all.skip(2)), isNull, reason: 'two lost: not yet');
  });

  test('a name of up to 60 bytes goes whole', () {
    const name = 'Point Lobos hike (OSM public trails, south shore loop)';
    expect(receive(packets(build(name: name)))!.name, name);
    expect(receive(packets(build(name: 'ñ' * 30)))!.name, 'ñ' * 30);
  });

  test('a longer name is shortened at a whole word, ending with "…"', () {
    final share = receive(
      packets(
        build(
          name:
              'Point Lobos State Natural Reserve hike with the south '
              'shore and Bird Island trails',
        ),
      ),
    )!;
    expect(
      share.name,
      'Point Lobos State Natural Reserve hike with the south…',
    );
    expect(utf8.encode(share.name).length, lessThanOrEqualTo(60));
  });

  test('a long name with no space to cut at is cut between characters', () {
    final share = receive(packets(build(name: 'ñ' * 40)))!;
    expect(share.name, '${'ñ' * 28}…');
    expect(utf8.encode(share.name).length, lessThanOrEqualTo(60));
  });

  test('a long waypoint name is shortened the same way', () {
    final p = trexBodies(
      name: 'W',
      line: line,
      waypoints: [
        TrexEditWaypoint(at(2000, 300), name: 'Old ranger station water tank'),
      ],
    );
    final share = receive(packets(p))!;
    expect(share.waypoints.single.name, 'Old ranger station…');
    expect(
      utf8.encode(share.waypoints.single.name).length,
      lessThanOrEqualTo(24),
    );
  });

  test('a long line goes at the finest tolerance that fits 8 packets', () {
    final long = TrexLine([
      [
        for (var m = 0.0; m <= 80000; m += 25)
          at(m, 600 * sin(m / 400) + 200 * sin(m / 90)),
      ],
    ]);
    final p = trexBodies(name: 'Long', line: long, waypoints: const []);
    // Thinned no harder than it takes: every packet used, and nearly full.
    expect(p.bodies, hasLength(trexMaxLineParts));
    expect(
      p.bodies.fold(0, (n, b) => n + b.length),
      greaterThan(trexMaxLineParts * DtpLayout.bodyBytes * 0.95),
    );
    // A part that carries on a segment starts no segment of its own.
    expect(p.bodies[1][1] & 1, 0);
    final got = receive(packets(p))!.line;
    expect(got.segments, hasLength(1));
    expect(got.lengthM, closeTo(long.lengthM, long.lengthM * 0.1));
    for (final q in long.segments.single) {
      expect(got.nearest(q).offM, lessThan(25));
    }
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
    final share = receive(packets(build(of: many)))!;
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
    expect(p.bodies, hasLength(trexMaxLineParts + 1));
    final share = receive(packets(p))!;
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
    final share = receive(packets(build(of: far)))!;
    expect(
      distanceM(share.line.segments.last.last, far.segments.last.last),
      lessThan(300),
    );
  });

  test('a waypoint keeps its place on a line thinned hard', () {
    final far = TrexLine([
      [
        for (var m = 0.0; m <= 600000; m += 50)
          at(m, 300 * sin(m / 700) + 80 * sin(m / 130)),
      ],
    ]);
    final hut = TrexEditWaypoint(at(300010, 290), name: 'Hut');
    final p = trexBodies(name: 'Far', line: far, waypoints: [hut]);
    final share = receive(packets(p))!;
    // The line's own grid, after the name and the first point: coarse.
    expect(p.bodies[0][3 + 'Far'.length + 6], greaterThan(50));
    expect(
      distanceM(share.waypoints.single.position, hut.position),
      lessThan(6),
    );
  });

  test("a part of a type this version doesn't know is skipped", () {
    final p = build();
    final share = readTrexBodies([
      ...p.bodies,
      Uint8List.fromList([9, 1, 2, 3]),
    ])!;
    final plain = readTrexBodies(p.bodies)!;
    expect(share.name, plain.name);
    expect(share.line.segments, plain.line.segments);
    expect(share.waypoints.map((w) => w.name), ['Gate', 'Spring', 'Camp ñ']);
  });

  test("a GPX symbol's own name goes as the icon it shows as", () {
    final p = trexBodies(
      name: 'Icons',
      line: line,
      waypoints: [
        TrexEditWaypoint(at(1000, 0), name: 'Pass', symbol: 'Flag, Blue'),
        TrexEditWaypoint(at(2000, 0), name: 'Tap', symbol: 'Drinking Water'),
        TrexEditWaypoint(at(3000, 0), name: 'Top', symbol: 'Summit'),
      ],
    );
    expect(readTrexBodies(p.bodies)!.waypoints.map((w) => w.symbol), [
      'Flag',
      'Water Source',
      '',
    ]);
    for (final s in trexSymbols) {
      expect(trexSymbolOf(s), s);
    }
  });

  test('waypoints past 15 parts are left out, and said so', () {
    final many = [
      for (var i = 0; i < 80; i++)
        TrexEditWaypoint(
          at(i * 150.0, 0),
          name: 'Waypoint number $i',
          symbol: 'Flag',
        ),
    ];
    final p = trexBodies(name: 'Many', line: line, waypoints: many);
    expect(p.bodies, hasLength(DtpLayout.maxDataPackets));
    expect(p.waypointsLeftOut, greaterThan(0));
    final share = receive(packets(p))!;
    expect(share.waypoints, hasLength(80 - p.waypointsLeftOut));
    expect(share.waypoints.first.name, 'Waypoint number 0');
    expect(build().waypointsLeftOut, 0);
  });

  test('parts that make no sense are turned away, never thrown', () {
    final p = build();
    expect(readTrexBodies(const []), isNull);
    expect(readTrexBodies([Uint8List(0)]), isNull);
    // Its waypoints alone: no line to put them on.
    expect(
      readTrexBodies([
        for (final b in p.bodies)
          if (b[0] == TrexPartType.waypoints.index) b,
      ]),
      isNull,
    );
    // Without the part its line starts in.
    expect(readTrexBodies(p.bodies.sublist(1)), isNull);
    // A line of a first point and nothing after it: no line.
    expect(
      readTrexBodies([
        Uint8List.fromList([0, 3, 1, 0x78, 0x80, 0, 0, 0x80, 0, 0, 8, 0]),
      ]),
      isNull,
    );
    // Each part cut short anywhere, and each byte of it changed.
    final random = Random(7);
    for (var i = 0; i < p.bodies.length; i++) {
      for (var n = 0; n < p.bodies[i].length; n++) {
        readTrexBodies([
          for (var k = 0; k < p.bodies.length; k++)
            k == i ? Uint8List.sublistView(p.bodies[k], 0, n) : p.bodies[k],
        ]);
        readTrexBodies([
          for (var k = 0; k < p.bodies.length; k++)
            k == i
                ? (Uint8List.fromList(p.bodies[k])..[n] = random.nextInt(256))
                : p.bodies[k],
        ]);
      }
    }
  });
}
