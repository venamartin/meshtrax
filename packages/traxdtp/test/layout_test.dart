import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';
import 'package:traxproto/traxproto.dart';

/// A kind that isn't the photo's.
const int otherKind = 5;

const DtpLayout photo = DtpLayout(MeshTraxKind.photo);
const DtpLayout other = DtpLayout(otherKind);

Uint8List bytes(int length, {int seed = 7}) => Uint8List.fromList(
  List<int>.generate(length, (i) => (i * 37 + seed * 11) & 0xFF),
);

void main() {
  group('sizes', () {
    test('a blob is 157 bytes at most: 6 of header, 150 of body, and the '
        'repair packet\'s length byte', () {
      expect(DtpLayout.blobBytes, 157);
      expect(DtpLayout.headerBytes, 6);
      expect(DtpLayout.bodyBytes, 150);
      expect(DtpLayout.maxDataPackets, 15);
      expect(DtpLayout.retryByteOffset, 3);
    });
  });

  group('packets from ready-made bodies', () {
    test('every byte is where the layout says, for any kind', () {
      final blobs = other.build(
        bodies: [
          Uint8List.fromList([1, 2, 3]),
          Uint8List.fromList([4]),
        ],
        senderPrefix: 0x1234,
        id: 0x5A,
      );
      expect(blobs, hasLength(3));
      expect(blobs[0], [0x05, 0x12, 0x34, 0x00, 0x5A, 0x02, 1, 2, 3]);
      expect(blobs[1], [0x05, 0x12, 0x34, 0x00, 0x5A, 0x12, 4]);
      // The repair packet: idx == total, the XOR of the lengths (3 ^ 1), then
      // the XOR of the bodies, each padded to 150 bytes.
      expect(blobs[2], [
        0x05, 0x12, 0x34, 0x00, 0x5A, 0x22, 2, //
        1 ^ 4, 2, 3, ...List.filled(147, 0),
      ]);
      expect(blobs[2], hasLength(DtpLayout.blobBytes));
    });

    test('the kind is the only byte two kinds differ in', () {
      final bodies = [bytes(150), bytes(20, seed: 3)];
      final a = photo.build(bodies: bodies, senderPrefix: 0xBEEF, id: 7);
      final b = other.build(bodies: bodies, senderPrefix: 0xBEEF, id: 7);
      expect(a.map((blob) => blob[0]), everyElement(0x03));
      expect(b.map((blob) => blob[0]), everyElement(0x05));
      for (var i = 0; i < a.length; i++) {
        expect(a[i].sublist(1), b[i].sublist(1));
        expect(MeshTraxKind.of(a[i]), MeshTraxKind.photo);
        expect(MeshTraxKind.of(b[i]), otherKind);
      }
    });

    test('bodies keep their own lengths: a short one before the last too',
        () {
      final bodies = [bytes(10), bytes(150, seed: 2), bytes(0), bytes(77)];
      final blobs = other.build(
        bodies: bodies,
        senderPrefix: 1,
        id: 2,
        parity: false,
      );
      expect(blobs, hasLength(4));
      for (var i = 0; i < 4; i++) {
        expect(blobs[i].sublist(DtpLayout.headerBytes), bodies[i]);
      }
    });

    test('no bodies, more than 15, or one past 150 bytes are refused', () {
      List<Uint8List> build(List<Uint8List> bodies) =>
          other.build(bodies: bodies, senderPrefix: 1, id: 2);
      expect(() => build([]), throwsArgumentError);
      expect(() => build(List.filled(16, bytes(1))), throwsArgumentError);
      expect(() => build([bytes(151)]), throwsArgumentError);
      expect(build(List.filled(15, bytes(150))), hasLength(16));
    });
  });

  group('reading a packet\'s header', () {
    test('gives the sender, the id, the index, the count and the retry', () {
      final blobs = other.build(
        bodies: [bytes(5), bytes(6), bytes(7)],
        senderPrefix: 0xBEEF,
        id: 0x3a,
      );
      final header = other.read(other.again(blobs[1], 4))!;
      expect(header.senderPrefix, 0xBEEF);
      expect(header.id, 0x3a);
      expect((header.index, header.total, header.retry), (1, 3, 4));
      expect(header.isParity, isFalse);
      expect(header.bodyOffset, 6);
      expect(other.read(blobs[3])!.isParity, isTrue);
    });

    test('a packet of another kind is none', () {
      final blob = other.build(
        bodies: [bytes(5)],
        senderPrefix: 0xBEEF,
        id: 1,
      ).first;
      expect(other.read(blob), isNotNull);
      expect(photo.read(blob), isNull);
      for (final first in [0x03, 0x04, 0x15, 0x25]) {
        expect(
          other.read(Uint8List.fromList(blob)..[0] = first),
          isNull,
          reason: 'first byte 0x${first.toRadixString(16)}',
        );
      }
    });

    // TREX is at version 1 since 2026-12-07: its bodies changed, and a
    // reader of one version must not take the other's.
    test('the version goes in with the kind, and a reader takes only its '
        'own', () {
      const one = DtpLayout(otherKind, version: 1);
      final blob = one.build(
        bodies: [bytes(5)],
        senderPrefix: 0xBEEF,
        id: 9,
      ).first;
      expect(blob[0], 1 << 4 | otherKind);
      expect(one.firstByte, 1 << 4 | otherKind);
      expect(one.read(blob)!.id, 9);
      expect(other.read(blob), isNull, reason: 'version 0 of the kind');
      expect(
        one.read(
          other.build(bodies: [bytes(5)], senderPrefix: 0xBEEF, id: 9).first,
        ),
        isNull,
      );
      expect(photo.version, 0);
    });

    test('malformed blobs read as null', () {
      final blob = other.build(
        bodies: [bytes(5)],
        senderPrefix: 0xBEEF,
        id: 1,
      ).first;
      expect(other.read(Uint8List(4)), isNull, reason: 'short');
      expect(
        other.read(Uint8List(DtpLayout.blobBytes + 1)..[0] = 0x05),
        isNull,
        reason: 'long',
      );
      expect(other.read(Uint8List.fromList(blob)..[5] = 0x00), isNull);
      expect(other.read(Uint8List.fromList(blob)..[5] = 0x31), isNull);
      // Byte 3's low 4 bits are 0 in every MeshTrax packet.
      expect(other.read(Uint8List.fromList(blob)..[3] = 0x01), isNull);
    });

    test('senderPrefixFromKey needs two bytes', () {
      expect(senderPrefixFromKey(null), isNull);
      expect(senderPrefixFromKey([0x12]), isNull);
      expect(senderPrefixFromKey([0x12, 0x34, 0x56]), 0x1234);
    });
  });

  group('a packet sent again', () {
    final blobs = other.build(
      bodies: [bytes(150), bytes(40, seed: 2)],
      senderPrefix: 0x1234,
      id: 11,
    );

    test('counts its sends before in byte 3\'s high 4 bits', () {
      final again = other.again(blobs[1], 2);
      expect(again[3], 0x20);
      expect(other.read(again)!.retry, 2);
      expect(blobs[1][3], 0, reason: 'the first is untouched');
      expect(other.again(blobs[1], 20)[3], 0xF0);
      expect(other.again(blobs[1], 9)[3] & 0x0F, 0);
    });

    test('is the same packet to a receiver, and nothing else is', () {
      final blob = blobs[0];
      expect(other.same(other.again(blob, 1), blob), isTrue);
      expect(other.same(other.again(blob, 1), other.again(blob, 3)), isTrue);
      expect(other.same(blobs[1], blob), isFalse);
      final changed = Uint8List.fromList(blob)..[blob.length - 1] ^= 1;
      expect(other.same(changed, blob), isFalse);
    });
  });
}
