import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';

const DtpLayout layout = DtpLayout(5);

Uint8List bytes(int length, {int seed = 7}) => Uint8List.fromList(
  List<int>.generate(length, (i) => (i * 37 + seed * 11) & 0xFF),
);

/// Bodies of these lengths, each its own bytes.
List<Uint8List> bodiesOf(List<int> lengths) => [
  for (var i = 0; i < lengths.length; i++) bytes(lengths[i], seed: i + 1),
];

List<Uint8List> blobsOf(List<Uint8List> bodies, {bool parity = true}) =>
    layout.build(bodies: bodies, senderPrefix: 0x1234, id: 11, parity: parity);

/// Adds [blobs] to [packets], or to a new set, in the given order.
(DtpPackets, List<DtpPacketAdded>) collect(
  List<Uint8List> blobs, [
  DtpPackets? into,
]) {
  var packets = into;
  final added = <DtpPacketAdded>[];
  for (final blob in blobs) {
    final header = layout.read(blob)!;
    packets ??= DtpPackets(total: header.total);
    added.add(
      packets.add(header, Uint8List.sublistView(blob, header.bodyOffset)),
    );
  }
  return (packets!, added);
}

DtpRebuilt? rebuild(List<Uint8List> blobs) => collect(blobs).$1.rebuild();

/// Packets whose bodies are all 10 bytes long.
class TenBytePackets extends DtpPackets {
  TenBytePackets({required super.total});

  @override
  bool rebuiltFits(int index, int length) => length == 10;
}

void main() {
  group('packets into bodies', () {
    test('the bodies come back as a list, in order, each as it was sent', () {
      final bodies = bodiesOf([10, 150, 0, 77]);
      final blobs = blobsOf(bodies);
      final back = rebuild(blobs.sublist(0, 4))!;
      expect(back.bodies, bodies);
      expect(back.recoveredWithParity, isFalse);
    });

    test('out-of-order arrival still gives them in order', () {
      final bodies = bodiesOf([10, 20, 30]);
      final blobs = blobsOf(bodies);
      expect(rebuild([blobs[2], blobs[0], blobs[1]])!.bodies, bodies);
    });

    test('a copy is a duplicate, other bytes under its number conflict', () {
      final blobs = blobsOf(bodiesOf([10, 20, 30]));
      final others = blobsOf([bytes(10, seed: 9), bytes(20), bytes(30)]);
      final (packets, added) = collect([
        blobs[0],
        layout.again(blobs[0], 1),
        blobs[3],
        blobs[3],
        others[0],
      ]);
      expect(added, [
        DtpPacketAdded.accepted,
        DtpPacketAdded.duplicate,
        DtpPacketAdded.accepted,
        DtpPacketAdded.duplicate,
        DtpPacketAdded.conflicting,
      ]);
      expect(packets.received, 1);
      expect(packets.hasParity, isTrue);
    });

    test('nothing while packets are missing', () {
      final blobs = blobsOf(bodiesOf([10, 20, 30]), parity: false);
      expect(rebuild([blobs[0], blobs[2]]), isNull);
    });

    test('a body past the cap, or a repair packet with no length byte, '
        'doesn\'t fit', () {
      final packets = DtpPackets(total: 2);
      const data = DtpHeader(senderPrefix: 1, id: 2, index: 0, total: 2);
      const repair = DtpHeader(senderPrefix: 1, id: 2, index: 2, total: 2);
      expect(packets.fits(data, bytes(150)), isTrue);
      expect(packets.fits(data, bytes(151)), isFalse);
      expect(packets.fits(repair, bytes(151)), isTrue);
      expect(packets.fits(repair, bytes(0)), isFalse);
    });
  });

  group('the repair packet', () {
    test('rebuilds any single lost body, whatever its length, and says so',
        () {
      final bodies = bodiesOf([10, 150, 0, 77]);
      final blobs = blobsOf(bodies);
      for (var lost = 0; lost < bodies.length; lost++) {
        final back = rebuild([...blobs]..removeAt(lost));
        expect(back, isNotNull, reason: 'lost $lost');
        expect(back!.bodies, bodies, reason: 'lost $lost');
        expect(back.recoveredWithParity, isTrue);
      }
    });

    test('a transfer of one packet comes back from the repair packet alone',
        () {
      final bodies = bodiesOf([60]);
      expect(rebuild([blobsOf(bodies)[1]])!.bodies, bodies);
    });

    test('the most packets rebuild, and recover a single loss', () {
      final bodies = bodiesOf(List.filled(15, 150));
      final blobs = blobsOf(bodies)..removeAt(7);
      expect(rebuild(blobs)!.bodies, bodies);
    });

    test('losing two packets gives nothing', () {
      final blobs = blobsOf(bodiesOf([10, 20, 30]));
      expect(rebuild([blobs[0], blobs[3]]), isNull);
    });

    test('a length past a body\'s capacity is a corrupt repair packet', () {
      final blobs = blobsOf(bodiesOf([150, 150, 150]));
      final repair = Uint8List.fromList(blobs[3]);
      repair[DtpLayout.headerBytes] ^= 0x01; // 150 -> 151
      expect(rebuild([blobs[0], blobs[2], repair]), isNull);
    });

    test('a kind with set body lengths refuses a rebuilt body of another, '
        'and keeps asking for the packet', () {
      final blobs = blobsOf(bodiesOf([10, 10, 10]));
      final repair = Uint8List.fromList(blobs[3]);
      repair[DtpLayout.headerBytes] ^= 0x02; // 10 -> 8
      final (packets, _) = collect([
        blobs[0],
        blobs[2],
        repair,
      ], TenBytePackets(total: 3));
      expect(packets.rebuild(), isNull);
      expect(missingPacketBits(packets), 0x02);
      // Any body will do for a kind without such a rule.
      expect(rebuild([blobs[0], blobs[2], repair])!.bodies[1], hasLength(8));
    });
  });

  group('a late copy of a transfer already rebuilt', () {
    test('repeats one of its packets, even the repair packet it never had',
        () {
      final blobs = blobsOf(bodiesOf([150, 150, 40]));
      final (packets, _) = collect(blobs.sublist(0, 3));
      expect(packets.rebuild(), isNotNull);
      Uint8List body(Uint8List blob) =>
          Uint8List.sublistView(blob, DtpLayout.headerBytes);
      for (final blob in blobs) {
        expect(packets.repeats(layout.read(blob)!, body(blob)), isTrue);
      }
      final again = layout.again(blobs[1], 1);
      expect(packets.repeats(layout.read(again)!, body(again)), isTrue);
      final changed = Uint8List.fromList(blobs[1])..[20] ^= 0xFF;
      expect(packets.repeats(layout.read(changed)!, body(changed)), isFalse);
    });
  });

  group('packets as bits', () {
    test('the packets a transfer lacks are one bit each', () {
      final blobs = blobsOf(bodiesOf([10, 20, 30, 40]), parity: false);
      final (packets, _) = collect([blobs[0], blobs[2]]);
      expect(missingPacketBits(packets), 0x0A);
    });

    test('counted and listed', () {
      expect(packetCount(0), 0);
      expect(packetCount(0x0A), 2);
      expect(packetCount(0xFFFF), 16);
      expect(packetIndexes(0), isEmpty);
      expect(packetIndexes(0x0A), [1, 3]);
      expect(packetIndexes(0x8001), [0, 15]);
    });
  });
}
