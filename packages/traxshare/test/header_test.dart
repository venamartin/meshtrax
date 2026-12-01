import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxshare/traxshare.dart';

/// Version 0, kind 1, from B4E1029C, flags 0101, sent 2026-11-21 18:30:05
/// UTC. Every later version starts the same way.
const _v0 = [0x01, 0xB4, 0xE1, 0x50, 0x02, 0x9C, 0x2D, 0xE3, 0x01, 0x6B];

void main() {
  test('the header of version 0, both ways', () {
    final h = TraxHeader.decode(Uint8List.fromList(_v0))!;
    expect(h.version, 0);
    expect(h.kind, 1);
    expect(h.senderPrefix, [0xB4, 0xE1, 0x02, 0x9C]);
    expect(h.flags, 5);
    expect(h.sentAt, DateTime.utc(2026, 11, 21, 18, 30, 5));
    expect(h.encode(), _v0);
  });

  test('a packet from the future reads the same: a later version, another '
      'kind and more bytes after the header', () {
    final h = TraxHeader.decode(
      Uint8List.fromList([0xF9, ..._v0.skip(1), ...List.filled(40, 0xFF)]),
    )!;
    expect(h.version, 15);
    expect(h.kind, 9);
    expect(h.senderPrefix, [0xB4, 0xE1, 0x02, 0x9C]);
    expect(h.sentAt, DateTime.utc(2026, 11, 21, 18, 30, 5));
  });

  test('kind 0 and a short packet have none', () {
    for (final first in [0x00, 0x10, 0x20, 0xF0]) {
      expect(
        TraxHeader.decode(Uint8List.fromList([first, ..._v0.skip(1)])),
        isNull,
        reason: first.toRadixString(16),
      );
    }
    expect(TraxHeader.decode(Uint8List.fromList(_v0.sublist(0, 9))), isNull);
  });

  // Owner, 2026-12-01: 1.12.0 and today's ignore each other's packets.
  test('byte 3 with its low 4 bits set, as a MeshTrax 1.12.0 photo has, is '
      'no header', () {
    for (final third in [0x51, 0x0F, 0x01]) {
      expect(
        TraxHeader.decode(Uint8List.fromList(_v0)..[3] = third),
        isNull,
        reason: third.toRadixString(16),
      );
    }
  });
}
