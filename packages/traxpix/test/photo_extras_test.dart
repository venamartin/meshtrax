import 'dart:convert';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxpix/src/photo_chunks.dart';
import 'package:traxpix/src/photo_extras.dart';
import 'package:traxpix/src/rate_point.dart';
import 'package:traxproto/traxproto.dart'
    show PhotoExtrasMessage, senderNameMaxBytes;

Uint8List bits(int length) =>
    Uint8List.fromList([for (var i = 0; i < length; i++) (i * 31 + 7) & 0xFF]);

Uint8List bytes(List<int> b) => Uint8List.fromList(b);

void main() {
  group('the photo byte', () {
    test('the extras bit round-trips with rate and resolution intact', () {
      for (final extras in [false, true]) {
        final m = ImageStreamMetadata(
          rate: ImageCodecRatePoint.ft8,
          hasExtras: extras,
        );
        final back = ImageStreamMetadata.decode(m.encode());
        expect(back, m);
        expect(back!.squareSize, 512);
      }
    });
  });

  group('the payload', () {
    test('no extras: the payload is the bitstream, not a byte more', () {
      final bitstream = bits(50);
      expect(photoPayload(bitstream, const PhotoExtras()), same(bitstream));
      expect(
        photoPayload(bitstream, const PhotoExtras(tag: '  ')),
        same(bitstream),
      );
      expect(const PhotoExtras(tag: ' ').isEmpty, isTrue);
      final parts = photoPayloadParts(bitstream, hasExtras: false)!;
      expect(parts.extras.tag, isNull);
      expect(parts.extras.position, isNull);
      expect(parts.bitstream, bitstream);
    });

    test('a tag is field 1 of the extras, after their length', () {
      final bitstream = bits(300);
      final payload = photoPayload(
        bitstream,
        const PhotoExtras(tag: ' Spring flowing '),
      );
      expect(payload.sublist(0, 3), [16, 0x0A, 'Spring flowing'.length]);
      expect(utf8.decode(payload.sublist(3, 17)), 'Spring flowing');
      final parts = photoPayloadParts(payload, hasExtras: true)!;
      expect(parts.extras.tag, 'Spring flowing');
      expect(parts.bitstream, bitstream);
    });

    test('a tag and a position: fields 1 and 2', () {
      final bitstream = bits(200);
      final position = PhotoPosition.at(57.64911, 10.40744, bytes: 5);
      final payload = photoPayload(
        bitstream,
        PhotoExtras(tag: 'Camp', position: position),
      );
      expect(payload.sublist(0, 7), [13, 0x0A, 4, ...utf8.encode('Camp')]);
      expect(payload.sublist(7, 9), [0x12, 5]);
      expect(payload.sublist(9, 14), position.encode());
      expect(payload.length, bitstream.length + 1 + 2 + 4 + 2 + 5);
      final parts = photoPayloadParts(payload, hasExtras: true)!;
      expect(parts.extras.tag, 'Camp');
      expect(parts.extras.position!.encode(), position.encode());
      expect(parts.bitstream, bitstream);
    });

    test('Subject only is field 3: two bytes, after the length', () {
      final bitstream = bits(200);
      final payload = photoPayload(
        bitstream,
        const PhotoExtras(subjectOnly: true),
      );
      expect(payload.sublist(0, 3), [2, 0x18, 1]);
      expect(payload.length, bitstream.length + 3);
      final parts = photoPayloadParts(payload, hasExtras: true)!;
      expect(parts.extras.subjectOnly, isTrue);
      expect(parts.extras.tag, isNull);
      expect(parts.bitstream, bitstream);
      expect(const PhotoExtras(subjectOnly: true).isEmpty, isFalse);
      expect(
        photoPayloadParts(bitstream, hasExtras: false)!.extras.subjectOnly,
        isFalse,
      );
    });

    test('takes UTF-8 up to the byte limit, and refuses more', () {
      final camp = photoPayload(bits(10), const PhotoExtras(tag: '⛰️ Camp'));
      expect(photoPayloadParts(camp, hasExtras: true)!.extras.tag, '⛰️ Camp');
      expect(
        () => photoPayload(bits(10), PhotoExtras(tag: '🏕️' * 10)), // 70 bytes
        throwsArgumentError,
      );
      final name = '${'🌲' * 7}abc'; // 31 bytes, the most a name may take
      expect(
        photoPayloadParts(
          photoPayload(bits(10), PhotoExtras(senderName: name)),
          hasExtras: true,
        )!.extras.senderName,
        name,
      );
      expect(
        () => photoPayload(bits(10), PhotoExtras(senderName: '$name!')),
        throwsArgumentError,
      );
    });

    // The sender's radio name, so a receiver that never heard their advert
    // can name them.
    test('a sender name is field 4, after the rest', () {
      final bitstream = bits(100);
      final payload = photoPayload(
        bitstream,
        const PhotoExtras(tag: 'Camp', senderName: 'Base'),
      );
      expect(payload.sublist(0, 13), [
        12, // the extras' length
        0x0A, 4, ...utf8.encode('Camp'),
        0x22, 4, ...utf8.encode('Base'),
      ]);
      expect(payload.length, bitstream.length + 13);
      final parts = photoPayloadParts(payload, hasExtras: true)!;
      expect(parts.extras.senderName, 'Base');
      expect(parts.extras.tag, 'Camp');
      expect(parts.bitstream, bitstream);
      final none = photoPayload(bitstream, const PhotoExtras(tag: 'Camp'));
      expect(
        photoPayloadParts(none, hasExtras: true)!.extras.senderName,
        isNull,
      );
    });

    test('a sender name alone is extras: the photo byte says so, and it pays '
        'for their length', () {
      const extras = PhotoExtras(senderName: 'Base');
      expect(extras.isEmpty, isFalse);
      expect(const PhotoExtras(senderName: '').isEmpty, isTrue);
      final bitstream = bits(100);
      final payload = photoPayload(bitstream, extras);
      expect(payload.sublist(0, 7), [6, 0x22, 4, ...utf8.encode('Base')]);
      final first = buildImageChunks(
        payload: payload,
        metadata: ImageStreamMetadata(
          rate: ImageCodecRatePoint.ft8,
          hasExtras: !extras.isEmpty,
        ),
        senderPrefix: 0x1234,
        imgId: 3,
      ).blobs.first;
      expect(first[kImageChunkHeaderBytes] & 0x80, isNot(0));
      final parts = photoPayloadParts(payload, hasExtras: true)!;
      expect(parts.extras.senderName, 'Base');
      expect(parts.bitstream, bitstream);
    });

    // A photo from a later MeshTrax: extras fields this one has never heard
    // of, of every kind the rules allow. Nothing is must-understand any more:
    // a change an older phone must not misread takes a new photo version.
    test('skips fields it does not know and still finds the picture', () {
      final bitstream = bits(40);
      final extras = [
        0x78, 0x2A, // field 15, a number
        0xA2, 0x01, 2, 9, 9, // field 20, bytes
        0x0A, 4, ...utf8.encode('Camp'), // the tag
        0xAD, 0x01, 1, 2, 3, 4, // field 21, 32 bits
        0xB1, 0x01, 1, 2, 3, 4, 5, 6, 7, 8, // field 22, 64 bits
      ];
      final payload = bytes([extras.length, ...extras, ...bitstream]);
      final parts = photoPayloadParts(payload, hasExtras: true)!;
      expect(parts.extras.tag, 'Camp');
      expect(parts.bitstream, bitstream);
    });

    test('a position of a size it does not know is skipped', () {
      final bitstream = bits(30);
      final parts = photoPayloadParts(
        bytes([9, 0x12, 7, 1, 2, 3, 4, 5, 6, 7, ...bitstream]),
        hasExtras: true,
      )!;
      expect(parts.extras.position, isNull);
      expect(parts.bitstream, bitstream);
    });

    test('extras that run past the end are a damaged photo', () {
      for (final damaged in [
        <int>[],
        [5, 0x0A], // 5 bytes of extras, but 1 came
        [3, 0x0A, 9, 0x41], // a tag of 9 bytes in 3 bytes of extras
        [0x80], // a length that never ends
        [0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 1], // a length too long to be one
      ]) {
        expect(photoPayloadParts(bytes(damaged), hasExtras: true), isNull);
      }
    });

    // The plan Martin approved on 2026-11-27: one byte more than the items
    // these extras replaced, for the length in front of them. The sender's
    // name came later, and costs only where the picture leaves room.
    test('what the extras cost in bytes', () {
      int cost(PhotoExtras extras) =>
          photoPayload(bits(0), extras).length;
      expect(
        cost(
          PhotoExtras(
            tag: 'Spring flowing',
            position: PhotoPosition.at(36.6776, -121.785, bytes: 5),
            subjectOnly: true,
          ),
        ),
        26,
      );
      final position = PhotoPosition.at(36.6776, -121.785, bytes: 6);
      final most = PhotoExtras(
        tag: '😀' * 16, // 64 bytes, the most a tag may take
        position: position,
        subjectOnly: true,
        senderName: '${'🌲' * 7}abc', // 31 bytes, the most a name may take
      );
      expect(utf8.encode(most.tag!), hasLength(kPhotoTagMaxBytes));
      expect(utf8.encode(most.senderName!), hasLength(senderNameMaxBytes));
      expect(
        cost(PhotoExtras(tag: most.tag, position: position, subjectOnly: true)),
        77,
      );
      // With the name, 77 + 33 = 110 bytes, and their length still takes
      // one of them.
      expect(cost(most), 77 + 33);
      expect(photoPayload(bits(0), most)[0], 110 - 1);
    });

    test('a photo with extras arrives whole with them', () {
      final bitstream = bits(500);
      final set = buildImageChunks(
        payload: photoPayload(
          bitstream,
          PhotoExtras(
            tag: 'Road washed out',
            position: PhotoPosition.at(-33.8688, 151.2093, bytes: 6),
          ),
        ),
        metadata: const ImageStreamMetadata(
          rate: ImageCodecRatePoint.ft8,
          hasExtras: true,
        ),
        senderPrefix: 0x1234,
        imgId: 3,
      );
      final packets = ImagePackets(total: set.dataChunkCount);
      for (final b in set.blobs) {
        final header = parseImageChunkHeader(b)!;
        packets.add(header, Uint8List.sublistView(b, header.bodyOffset));
      }
      final got = packets.rebuild();
      expect(got!.metadata!.hasExtras, isTrue);
      final parts = photoPayloadParts(got.data, hasExtras: true)!;
      expect(parts.extras.tag, 'Road washed out');
      expect(parts.extras.position!.lat, closeTo(-33.8688, 1e-5));
      expect(parts.extras.position!.lon, closeTo(151.2093, 1e-5));
      expect(parts.bitstream, bitstream);
    });
  });

  // A photo takes its sender's name only where its last data packet has
  // room for it: never one packet more.
  group("the sender's name", () {
    // Two data packets hold 149 + 150 bytes of payload.
    const two = 149 + 150;

    int packets(Uint8List bitstream, PhotoExtras extras) =>
        imageDataChunkCount(photoPayload(bitstream, extras).length);

    test('goes when the picture leaves room for it, to the byte', () {
      const extras = PhotoExtras(tag: 'Camp', senderName: 'Base');
      // The extras' length (1) and the tag (6), then the name (6).
      final fits = bits(two - 1 - 6 - 6);
      expect(extrasThatFit(fits, extras), same(extras));
      expect(packets(fits, extras), 2);

      final over = bits(two - 1 - 6 - 6 + 1);
      expect(packets(over, extras), 3);
      final fitted = extrasThatFit(over, extras);
      expect(fitted.senderName, isNull);
      expect(fitted.tag, 'Camp');
      expect(packets(over, fitted), 2);
    });

    test('alone, it pays for the extras\' length too', () {
      const extras = PhotoExtras(senderName: 'Base');
      // The extras' length (1) and the name (6).
      final fits = bits(two - 7);
      expect(extrasThatFit(fits, extras), same(extras));
      expect(packets(fits, extras), 2);

      final over = bits(two - 7 + 1);
      final fitted = extrasThatFit(over, extras);
      expect(fitted.isEmpty, isTrue);
      expect(photoPayload(over, fitted), same(over));
      expect(packets(over, fitted), 2);
    });

    test('in a photo of one packet, and one of the most packets', () {
      const extras = PhotoExtras(senderName: 'Base');
      expect(extrasThatFit(bits(149 - 7), extras), same(extras));
      expect(extrasThatFit(bits(149 - 6), extras).senderName, isNull);

      final most = bits(kImageMaxPayloadBytes - 7);
      expect(extrasThatFit(most, extras), same(extras));
      expect(photoPayload(most, extras), hasLength(kImageMaxPayloadBytes));
      final over = bits(kImageMaxPayloadBytes - 6);
      expect(extrasThatFit(over, extras).senderName, isNull);
    });

    test('everything else stays as it was', () {
      final position = PhotoPosition.at(36.6776, -121.785, bytes: 4);
      final extras = PhotoExtras(
        tag: 'Camp',
        position: position,
        subjectOnly: true,
        senderName: 'Base',
      );
      // The extras' length (1), the tag (6), the position (6) and Subject
      // only (2) fill the second packet: no room for the name.
      final fitted = extrasThatFit(bits(two - 15), extras);
      expect(fitted.senderName, isNull);
      expect(fitted.tag, 'Camp');
      expect(fitted.position, same(position));
      expect(fitted.subjectOnly, isTrue);
      const none = PhotoExtras(tag: 'Camp');
      expect(extrasThatFit(bits(two - 1), none).tag, 'Camp');
      expect(extrasThatFit(bits(two - 1), none).senderName, isNull);
    });
  });

  group('PhotoPosition', () {
    // From an independent geohash implementation: 5 bytes are exactly the
    // bits of the 8-character geohash.
    final fiveBytes = {
      (57.64911, 10.40744): [0xd1, 0x2b, 0x7d, 0x79, 0x96], // u4pruydq
      (-33.8688, 151.2093): [0xb8, 0xdf, 0xd1, 0x38, 0xe7], // r3gx2f77
      (-12.0464, -77.0428): [0x34, 0xd6, 0x5b, 0x7c, 0xa0], // 6mc5qz50
      (61.2181, -149.9003): [0x53, 0x37, 0x29, 0x2a, 0x7b], // bdvkkbmv
    };

    test('packs the geohash bits', () {
      fiveBytes.forEach((p, want) {
        expect(PhotoPosition.at(p.$1, p.$2, bytes: 5).encode(), want);
      });
      expect(PhotoPosition.at(57.64911, 10.40744, bytes: 3).encode(), [
        0xd1,
        0x2b,
        0x7d,
      ]);
      expect(PhotoPosition.at(57.64911, 10.40744, bytes: 6).encode(), [
        0xd1,
        0x2b,
        0x7d,
        0x79,
        0x96,
        0xb6,
      ]);
    });

    test('comes back as the middle of its cell, within half a cell', () {
      for (final size in kPhotoPositionSizes) {
        fiveBytes.forEach((p, _) {
          final sent = PhotoPosition.at(p.$1, p.$2, bytes: size);
          final got = PhotoPosition.decode(sent.encode())!;
          expect(got.bytes, size);
          expect(got.encode(), sent.encode());
          expect((got.lat - p.$1).abs(), lessThanOrEqualTo(got.latSpan / 2));
          expect((got.lon - p.$2).abs(), lessThanOrEqualTo(got.lonSpan / 2));
        });
      }
    });

    test('each byte halves the cell four more times', () {
      final spans = [
        for (final size in kPhotoPositionSizes)
          PhotoPosition.at(0, 0, bytes: size).latSpan,
      ];
      for (var i = 1; i < spans.length; i++) {
        expect(spans[i - 1] / spans[i], 16);
      }
      // 3 bytes: about 10 x 5 km at the equator (1 degree is about 111 km).
      final coarse = PhotoPosition.at(0, 0, bytes: 3);
      expect(coarse.lonSpan * 111, closeTo(9.8, 0.1));
      expect(coarse.latSpan * 111, closeTo(4.9, 0.1));
    });

    test('the poles and the date line stay on the globe', () {
      for (final (lat, lon) in [(90.0, 180.0), (-90.0, -180.0)]) {
        final p = PhotoPosition.at(lat, lon, bytes: 4);
        expect(p.lat.abs(), lessThan(90));
        expect(p.lon.abs(), lessThan(180));
      }
    });

    test('refuses a size it does not offer, or a point off the globe', () {
      expect(() => PhotoPosition.at(0, 0, bytes: 2), throwsArgumentError);
      expect(() => PhotoPosition.at(0, 0, bytes: 7), throwsArgumentError);
      expect(() => PhotoPosition.at(91, 0, bytes: 5), throwsArgumentError);
      expect(
        () => PhotoPosition.at(0, double.nan, bytes: 5),
        throwsArgumentError,
      );
      expect(PhotoPosition.decode([1, 2]), isNull);
    });
  });

  // Review, 2026-12-22: a received tag is held to what a sender may send.
  group('a received tag no MeshTrax sends is dropped; the photo stays', () {
    Uint8List received(String tag) {
      final message = PhotoExtrasMessage(tag: tag).encode();
      return Uint8List.fromList([message.length, ...message, ...bits(40)]);
    }

    for (final (name, tag) in [
      ('over the limit', 'x' * (kPhotoTagMaxBytes + 1)),
      ('a new line', 'Camp\nhere'),
      ('a direction mark', 'Camp \u202Eereh'),
      ('a line separator', 'Camp\u2028here'),
      ('a C1 control', 'Camp\u0085here'),
    ]) {
      test(name, () {
        final parts = photoPayloadParts(received(tag), hasExtras: true)!;
        expect(parts.extras.tag, isNull);
        expect(parts.bitstream, bits(40));
      });
    }

    test('one it sends is kept', () {
      final parts = photoPayloadParts(received('Camp'), hasExtras: true)!;
      expect(parts.extras.tag, 'Camp');
    });
  });
}
