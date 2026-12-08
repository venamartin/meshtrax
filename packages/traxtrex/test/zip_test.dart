import 'dart:convert';
import 'dart:io' show ZLibCodec;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:test/test.dart';
import 'package:traxtrex/traxtrex.dart';

Uint8List zipOf(Map<String, String> files) {
  final archive = Archive();
  for (final e in files.entries) {
    archive.add(ArchiveFile.bytes(e.key, utf8.encode(e.value)));
  }
  return Uint8List.fromList(ZipEncoder().encode(archive));
}

const gpx = '<gpx><trk><trkseg><trkpt lat="1" lon="1"/></trkseg></trk></gpx>';

/// A zip of the one file [name], packed, whose headers say it unpacks to
/// [says] bytes, whatever [content] really is. A size that doesn't fit 32
/// bits goes in a zip64 field: -1 there is the largest it can hold, which
/// reads back as a negative number.
Uint8List zipSaying(String name, List<int> content, int says) {
  final packed = ZLibCodec(raw: true).encode(content);
  final file = utf8.encode(name);
  final zip64 = says < 0 || says > 0xFFFFFFFE;
  final extra = BytesBuilder();
  if (zip64) {
    extra.add(
      (ByteData(12)
            ..setUint16(0, 1, Endian.little)
            ..setUint16(2, 8, Endian.little)
            ..setInt64(4, says, Endian.little))
          .buffer
          .asUint8List(),
    );
  }
  final extraBytes = extra.toBytes();

  // What the local and the central header share, from "version needed"
  // to the lengths of the name and the extra field.
  final shared = ByteData(26)
    ..setUint16(0, zip64 ? 45 : 20, Endian.little)
    ..setUint16(4, 8, Endian.little) // deflate
    ..setUint32(10, getCrc32(content), Endian.little)
    ..setUint32(14, packed.length, Endian.little)
    ..setUint32(18, zip64 ? 0xFFFFFFFF : says, Endian.little)
    ..setUint16(22, file.length, Endian.little)
    ..setUint16(24, extraBytes.length, Endian.little);
  final local = BytesBuilder()
    ..add([0x50, 0x4B, 0x03, 0x04])
    ..add(shared.buffer.asUint8List())
    ..add(file)
    ..add(extraBytes)
    ..add(packed);
  final central = BytesBuilder()
    ..add([0x50, 0x4B, 0x01, 0x02, 45, 0])
    ..add(shared.buffer.asUint8List())
    ..add(Uint8List(14)) // no comment, disk 0, no attributes, offset 0
    ..add(file)
    ..add(extraBytes);
  final end = ByteData(22)
    ..setUint32(0, 0x06054B50, Endian.little)
    ..setUint16(8, 1, Endian.little)
    ..setUint16(10, 1, Endian.little)
    ..setUint32(12, central.length, Endian.little)
    ..setUint32(16, local.length, Endian.little);
  return (BytesBuilder()
        ..add(local.toBytes())
        ..add(central.toBytes())
        ..add(end.buffer.asUint8List()))
      .toBytes();
}

final throwsBadZip = throwsA(
  isA<GpxReadException>().having(
    (e) => e.problem,
    'problem',
    GpxProblem.badZip,
  ),
);

void main() {
  test('finds GPX files in folders, skipping macOS copies and the rest', () {
    final found = gpxInZip(
      zipOf({
        'ALL-Routes/06-Cleghorn-Bar.gpx': gpx,
        'ALL-Routes/Notes.txt': 'not gpx',
        '__MACOSX/ALL-Routes/._06-Cleghorn-Bar.gpx': 'resource fork',
        'ALL-Routes/.hidden.gpx': gpx,
        'Top.GPX': gpx,
      }),
    );
    expect(found.map((f) => f.name), ['06-Cleghorn-Bar.gpx', 'Top.GPX']);
    expect(utf8.decode(found.first.bytes), gpx);
  });

  test('several Trex export as one GPX each, waypoints kept apart', () {
    // Two Trex on the same road: in one GPX file the waypoints would go
    // back to whichever line came first.
    final road = [(lat: 36.40, lon: -116.80), (lat: 36.41, lon: -116.80)];
    TrexGpx trex(String name, String wpt) => TrexGpx(
      name: name,
      line: TrexLine([road]),
      waypoints: [TrexGpxWaypoint((lat: 36.405, lon: -116.80), name: wpt)],
    );
    final zip = writeGpxZip([
      trex('Up / down', 'one'),
      trex('Up / down', 'two'),
      trex('...', 'three'),
    ], time: DateTime.utc(2026));
    final files = gpxInZip(zip);
    expect(files.map((f) => f.name), [
      'Up _ down.gpx',
      'Up _ down 2.gpx',
      'TREX.gpx',
    ]);
    final back = [
      for (final f in files)
        draftsFrom(readGpxBytes(f.bytes), fileName: f.name).single,
    ];
    expect(back.map((t) => t.waypoints.single.name), ['one', 'two', 'three']);
  });

  test('not a zip', () {
    expect(
      () => gpxInZip(Uint8List.fromList(utf8.encode(gpx))),
      throwsA(
        isA<GpxReadException>().having(
          (e) => e.problem,
          'problem',
          GpxProblem.badZip,
        ),
      ),
    );
  });

  test('over its caps', () {
    final zip = zipOf({'a.gpx': gpx, 'b.gpx': gpx});
    expect(
      () => gpxInZip(zip, maxFileBytes: gpx.length - 1),
      throwsA(isA<GpxReadException>()),
    );
    expect(
      () => gpxInZip(zip, maxTotalBytes: gpx.length + 1),
      throwsA(isA<GpxReadException>()),
    );
    expect(gpxInZip(zip, maxTotalBytes: 2 * gpx.length), hasLength(2));
  });

  // A review, 2026-12-08: the caps were checked against the size a zip
  // gives for a file, which it can make up.
  group('a zip that makes up a file\'s size', () {
    final bytes = utf8.encode(gpx);
    // 4 MB that pack to a few kB.
    final big = utf8.encode(
      '<gpx><trk><trkseg>${'<trkpt lat="1" lon="1"/>\n' * 160000}'
      '</trkseg></trk></gpx>',
    );

    test('the helper writes a zip that is read, when it tells the truth', () {
      final found = gpxInZip(zipSaying('a.gpx', bytes, bytes.length));
      expect(utf8.decode(found.single.bytes), gpx);
      final photos = photosInZip(
        zipSaying('photos/a.jpg', bytes, bytes.length),
      );
      expect(photos.found.keys, ['photos/a.jpg']);
      expect(photos.leftOut, isEmpty);
    });

    test('smaller than it unpacks to: never unpacked past what it says', () {
      expect(() => gpxInZip(zipSaying('a.gpx', big, 100)), throwsBadZip);
      final photos = photosInZip(zipSaying('photos/a.jpg', big, 100));
      expect(photos.found, isEmpty);
      expect(photos.leftOut, {'photos/a.jpg'});
    });

    test('a size below zero, which lifts the limit on unpacking: refused', () {
      expect(() => gpxInZip(zipSaying('a.gpx', bytes, -1)), throwsBadZip);
      expect(() => gpxInZip(zipSaying('a.gpx', big, -1)), throwsBadZip);
      final photos = photosInZip(zipSaying('photos/a.jpg', bytes, -1));
      expect(photos.found, isEmpty);
      expect(photos.leftOut, {'photos/a.jpg'});
    });

    test('larger than the caps: refused unread', () {
      expect(
        () => gpxInZip(zipSaying('a.gpx', bytes, 0x100000000)),
        throwsBadZip,
      );
    });
  });

  group('photos', () {
    Uint8List zipOfBytes(Map<String, int> sizes) {
      final archive = Archive();
      for (final e in sizes.entries) {
        archive.add(ArchiveFile.bytes(e.key, Uint8List(e.value)));
      }
      return Uint8List.fromList(ZipEncoder().encode(archive));
    }

    test('JPEGs by their path, macOS copies and the rest skipped', () {
      final photos = photosInZip(
        zipOfBytes({
          'photos/a.jpg': 10,
          'photos/b.JPEG': 20,
          '__MACOSX/photos/a.jpg': 5,
          'photos/.hidden.jpg': 5,
          'notes.txt': 5,
        }),
      );
      expect(photos.found.keys, ['photos/a.jpg', 'photos/b.JPEG']);
      expect(photos.leftOut, isEmpty);
    });

    test('past the cap for all of them, the rest are named as left out', () {
      final photos = photosInZip(
        zipOfBytes({
          'photos/a.jpg': 60,
          'photos/b.jpg': 60,
          'photos/c.jpg': 30,
        }),
        maxTotalBytes: 100,
      );
      expect(photos.found.keys, ['photos/a.jpg', 'photos/c.jpg']);
      expect(photos.leftOut, {'photos/b.jpg'});
    });

    // A picture picked on a computer is kept as it is, and can be large:
    // its only backup is the zip.
    test('one large photo is read like any other', () {
      final photos = photosInZip(
        zipOfBytes({'photos/a.jpg': 25 * 1024 * 1024}),
      );
      expect(photos.found['photos/a.jpg'], hasLength(25 * 1024 * 1024));
      expect(photos.leftOut, isEmpty);
    });
  });
}
