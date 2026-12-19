import 'dart:isolate';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxproto/traxproto.dart';

Uint8List _hex(String s) => Uint8List.fromList([
      for (var i = 0; i < s.length; i += 2)
        int.parse(s.substring(i, i + 2), radix: 16),
    ]);

// Encoded by hand from proto/meshtrax.proto, field by field. These bytes
// must never change: a phone on an older MeshTrax reads them.
final dmBytes = _hex('0805' // number 5
    '1001' // try 1
    '1D78563412' // time 0x12345678, fixed32
    '2204A277BEEF' // route A277, BEEF
    '2A03A27785' // hears A277 at +5 dB
    '4001' // packing: Smaz
    '4A026869'); // text
final ackBytes = _hex('0805' // number 5
    '1001' // try 1
    '1803' // tries 0 and 1 arrived
    '2202A277' // came by A277
    '280D' // level -7 dB, zigzag
    '3202BEEF' // route BEEF
    '3A03A27785' // hears A277 at +5 dB
    '4203BEEF00' // heard by BEEF, level not known
    '4803'); // 3-byte codes

void main() {
  test('a DM, byte for byte', () {
    final dm = DirectMessage(
      number: 5,
      tryNumber: 1,
      time: 0x12345678,
      route: _hex('A277BEEF'),
      hears: _hex('A27785'),
      packing: textSmaz,
      text: 'hi'.codeUnits,
    );
    expect(dm.encode(), dmBytes);

    final back = DirectMessage.decode(dmBytes)!;
    expect(back.number, 5);
    expect(back.tryNumber, 1);
    expect(back.time, 0x12345678);
    expect(back.route, _hex('A277BEEF'));
    expect(back.hears, _hex('A27785'));
    expect(back.heardBy, isEmpty);
    expect(back.codeBytes, 0);
    expect(back.packing, textSmaz);
    expect(back.text, 'hi'.codeUnits);
  });

  // Owner, 2026-11-28: the receiver must learn that its ACK arrived.
  test('the ACK that was heard: two bytes for the message before', () {
    final dm = DirectMessage(
        number: 9, ackHeard: DirectMessage.ackHeardFor(9, 8, 1));
    expect(dm.encode(), _hex('0809' '5021'));
    final back = DirectMessage.decode(dm.encode())!;
    expect(back.ackHeardOf, (number: 8, tryNumber: 1));
    expect(DirectMessage.decode(dmBytes)!.ackHeardOf, isNull);
    expect(DirectMessage.ackHeardFor(9, 9, 0), 0, reason: 'not an earlier one');
    expect(DirectMessage.ackHeardFor(9, 12, 0), 0);
    expect(DirectMessage.ackHeardFor(9, 8, 32), 0);
  });

  // Owner, 2026-11-28: a long route is carried as its ends.
  test('the message of theirs that arrived: seven bytes today', () {
    // A number as the clock gives it in December 2026.
    final with_ = DirectMessage(number: 9, got: 29325538, gotTries: 0x05);
    final plain = DirectMessage(number: 9);
    expect(with_.encode().length - plain.encode().length, 7);
    final back = DirectMessage.decode(with_.encode())!;
    expect(back.got, 29325538);
    expect(back.gotTries, 0x05);
    expect(DirectMessage.decode(plain.encode())!.got, 0);
  });

  test('the count of a route carried as its ends', () {
    final dm = DirectMessage(
        number: 9, route: _hex('A277AA77FE53AF27'), routeHops: 14);
    expect(dm.encode(), _hex('0809' '2208A277AA77FE53AF27' '580E'));
    expect(DirectMessage.decode(dm.encode())!.routeHops, 14);
    expect(DirectMessage.decode(dmBytes)!.routeHops, 0);

    final ack = DirectAck(number: 9, cameByHops: 30, routeHops: 14);
    expect(ack.encode(), _hex('0809' '581E' '600E'));
    final back = DirectAck.decode(ack.encode())!;
    expect(back.cameByHops, 30);
    expect(back.routeHops, 14);
  });

  test('an ACK, byte for byte', () {
    final ack = DirectAck(
      number: 5,
      tryNumber: 1,
      triesArrived: 3,
      cameBy: _hex('A277'),
      level: -7,
      route: _hex('BEEF'),
      hears: _hex('A27785'),
      heardBy: _hex('BEEF00'),
      codeBytes: 3,
    );
    expect(ack.encode(), ackBytes);

    final back = DirectAck.decode(ackBytes)!;
    expect(back.number, 5);
    expect(back.tryNumber, 1);
    expect(back.triesArrived, 3);
    expect(back.cameBy, _hex('A277'));
    expect(back.level, -7);
    expect(back.route, _hex('BEEF'));
    expect(back.hears, _hex('A27785'));
    expect(back.heardBy, _hex('BEEF00'));
    expect(back.codeBytes, 3);
  });

  // Owner, 2026-12-17: the MeshTrax ACK sent back for a standard DM names
  // that DM by the time it carries (dm-rules.md, section 4, "It names the
  // DM"): the radio keeps back which try it got, so its ACK code cannot be
  // rebuilt. A new field, 13, 32 bits.
  test('the standard DM an ACK answers, by its time: field 13, 32 bits', () {
    final ack = DirectAck(tryNumber: 7, dmTime: 0x12345678);
    expect(ack.encode(), _hex('1007' '6D78563412'));
    final back = DirectAck.decode(ack.encode())!;
    expect(back.number, 0, reason: 'number 0: the answer to a standard DM');
    expect(back.tryNumber, 7);
    expect(back.dmTime, 0x12345678);
    expect(DirectAck.decode(ackBytes)!.dmTime, 0, reason: 'not sent: none');
    expect(DirectAck(dmTime: -2).encode(), _hex('6DFEFFFFFF'),
        reason: 'a time below zero is written as 32 bits');
  });

  // Owner, 2026-12-18: no packet goes out twice as the same bytes. An ACK
  // sent again is marked a copy, a new field, 14: older versions skip it.
  test('an ACK sent again is marked a copy: field 14, and its bytes differ',
      () {
    final first = DirectAck(number: 300, tryNumber: 2);
    final again = DirectAck(number: 300, tryNumber: 2, copy: 1);
    expect(again.encode(), [...first.encode(), 0x70, 0x01]);
    expect(DirectAck.decode(again.encode())!.copy, 1);
    expect(DirectAck.decode(first.encode())!.copy, 0, reason: 'not sent');
  });

  // 1.12.1 to 1.15.0 know no field 13 in an ACK, and step over a 32-bit
  // field they do not know (as 'a field this code does not know is
  // stepped over' shows for field 15): the rest of the ACK reads the same.
  test('an ACK naming a standard DM reads as before, the time aside', () {
    final named = Uint8List.fromList([...ackBytes, ..._hex('6D10F70E6B')]);
    final back = DirectAck.decode(named)!;
    expect(back.dmTime, 0x6B0EF710);
    expect(back.number, 5);
    expect(back.tryNumber, 1);
    expect(back.triesArrived, 3);
    expect(back.hears, _hex('A27785'));
    expect(back.codeBytes, 3);
    // Field 15 in its place, which this code does not know either: stepped
    // over the same way.
    final unknown = Uint8List.fromList([...ackBytes, ..._hex('7D10F70E6B')]);
    expect(DirectAck.decode(unknown)!.codeBytes, 3);
    expect(DirectAck.decode(unknown)!.dmTime, 0);
  });

  // The one reader of the layout of `hears` and `heard_by`, for Pathfinder
  // and the log alike (review, 2026-12-17).
  test('the repeaters a list names: each its code and its level', () {
    expect(repeaterLevels(_hex('A27785BEEF00AA'), 0), hasLength(2),
        reason: 'a code cut short is no repeater');
    final r = repeaterLevels(_hex('A27785BEEF00'), 0);
    expect(r[0].code, _hex('A277'));
    expect(r[0].level, 5);
    expect(r[1].code, _hex('BEEF'));
    expect(r[1].level, isNull, reason: 'a level byte of 0: not known');
    expect(repeaterLevels(_hex('A2771060'), 3).single.level, 96 - 128);
  });

  test('nothing set is no bytes, and no bytes is nothing set', () {
    expect(DirectMessage().encode(), isEmpty);
    expect(DirectAck().encode(), isEmpty);
    expect(DirectMessage.decode(const [])!.text, isEmpty);
    expect(DirectAck.decode(const [])!.number, 0);
  });

  // A packet from a later MeshTrax: fields this one has never heard of, of
  // each kind the rules allow, before, between and after the ones it knows.
  test('fields from the future are skipped', () {
    final future = Uint8List.fromList([
      ..._hex('782A'), // field 15, varint
      ...dmBytes.sublist(0, 4),
      ..._hex('A20102FFFF'), // field 20, bytes
      ..._hex('AD0101020304'), // field 21, 32-bit
      ...dmBytes.sublist(4),
      ..._hex('B1010102030405060708'), // field 22, 64-bit
    ]);
    final dm = DirectMessage.decode(future)!;
    expect(dm.number, 5);
    expect(dm.tryNumber, 1);
    expect(dm.route, _hex('A277BEEF'));
    expect(dm.text, 'hi'.codeUnits);
  });

  test('a known number with another type is skipped, not misread', () {
    // Field 1 as bytes where a number is expected.
    final dm = DirectMessage.decode(_hex('0A02FFFF' '1001'))!;
    expect(dm.number, 0);
    expect(dm.tryNumber, 1);
  });

  test('cut short or not protobuf reads as nothing', () {
    expect(DirectMessage.decode(dmBytes.sublist(0, dmBytes.length - 1)), isNull);
    expect(DirectAck.decode(_hex('2210A2')), isNull);
  });

  // MESHTRAX PI, 2026-11-28: a 6-byte packet from any contact froze the app.
  // In an isolate with a time limit, so a decoder that never ends fails the
  // test and does not hang the suite.
  // Second audit: a number below zero (a phone clock before 2026) was
  // written as bytes no decoder read.
  test('a number below zero is written as 32 bits and read back', () {
    final dm = DirectMessage.decode(
        DirectMessage(number: -1, tryNumber: 1, time: -5).encode());
    expect(dm, isNotNull);
    expect(dm!.number, 0xFFFFFFFF);
    expect(dm.tryNumber, 1);
    expect(dm.time, 0xFFFFFFFB);
    expect(DirectAck.decode(DirectAck(number: -1).encode())!.number,
        0xFFFFFFFF);
  });

  test('a negative length reads as nothing, and ends', () async {
    for (final bad in [
      _hex('7AFAFFFFFF0F'), // a field not known, length -6
      _hex('22FAFFFFFF0F'), // field 4 (the route, came_by), length -6
      _hex('4AFEFFFFFF0F'), // field 9, length -2
    ]) {
      final none = await Isolate.run(
        () => DirectMessage.decode(bad) == null && DirectAck.decode(bad) == null,
      ).timeout(const Duration(seconds: 20));
      expect(none, isTrue, reason: '$bad');
    }
  });

  test('a field this code does not know is stepped over, of any kind', () {
    final later = _hex('0805' // number 5
        '7801' // field 15, a varint
        '7A02AABB' // field 15, bytes
        '7D01020304' // field 15, 32 bits
        '790102030405060708' // field 15, 64 bits
        '1001'); // try 1
    expect(DirectMessage.decode(later)!.tryNumber, 1);
    expect(DirectAck.decode(later)!.tryNumber, 1);
    // A wire type that does not exist: not a message.
    expect(DirectMessage.decode(_hex('08057B')), isNull);
  });

  group('the fixed byte', () {
    test('version, side bit, four spare bits', () {
      expect(frameDirect(dmBytes, senderSortsAbove: false).first, 0x00);
      expect(frameDirect(dmBytes, senderSortsAbove: true).first, 0x10);
      final back = unframeDirect(frameDirect(dmBytes, senderSortsAbove: true))!;
      expect(back.senderSortsAbove, isTrue);
      expect(back.message, dmBytes);
    });

    test('spare bits set by a later MeshTrax change nothing', () {
      final blob = [0x1E, ...dmBytes];
      expect(unframeDirect(blob)!.senderSortsAbove, isTrue);
      expect(unframeDirect(blob)!.message, dmBytes);
      expect(unframeDirect(blob)!.readsVersion1, isFalse);
    });

    // 1.12.1 reads a blob only when its top 3 bits are 0, and reads the
    // side bit alone of the rest (master, unframeDirect).
    bool readBy1121(List<int> blob) => blob.isNotEmpty && blob[0] >> 5 == 0;

    test('version 0 of a phone that reads version 1: the lowest spare bit, '
        'which 1.12.1 reads past', () {
      final blob = frameDirect(dmBytes,
          senderSortsAbove: true, readsVersion1: true);
      expect(blob.first, 0x11);
      expect(readBy1121(blob), isTrue);
      expect(blob.first & 0x10, 0x10, reason: "1.12.1's side bit as it was");
      final back = unframeDirect(blob)!;
      expect(back.version, directVersion0);
      expect(back.readsVersion1, isTrue);
      expect(back.senderSortsAbove, isTrue);
      expect(back.message, dmBytes);
    });

    test('version 1: read here, skipped unread by 1.12.1', () {
      final blob =
          frameDirect(dmBytes, senderSortsAbove: false, version: directVersion1);
      expect(blob.first, 0x20);
      expect(readBy1121(blob), isFalse);
      final back = unframeDirect(blob)!;
      expect(back.version, directVersion1);
      expect(back.readsVersion1, isTrue);
      expect(back.senderSortsAbove, isFalse);
      expect(back.message, dmBytes);
    });

    test('a later version is not read', () {
      expect(unframeDirect([0x40, ...dmBytes]), isNull);
      expect(unframeDirect([0xF0, ...dmBytes]), isNull);
      expect(unframeDirect(const []), isNull);
    });
  });
}
