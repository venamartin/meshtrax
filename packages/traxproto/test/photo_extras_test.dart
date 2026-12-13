import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxproto/traxproto.dart';

Uint8List _hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

// Encoded by hand from proto/meshtrax.proto, field by field, and the same as
// Google's protobuf 5.29.3 (Python) encodes them, for this message and the
// three below. These bytes must never change: a phone on an older MeshTrax
// reads them.
final extrasBytes = _hex(
  '0A0E' // tag, 14 bytes
  '537072696E6720666C6F77696E67' // "Spring flowing"
  '1205123456789A' // position, 5 bytes
  '1801', // subject only
);

void main() {
  test('photo extras, byte for byte', () {
    final extras = PhotoExtrasMessage(
      tag: 'Spring flowing',
      position: _hex('123456789A'),
      subjectOnly: true,
    );
    expect(extras.encode(), extrasBytes);
    expect(extrasBytes, hasLength(25));

    final back = PhotoExtrasMessage.decode(extrasBytes)!;
    expect(back.tag, 'Spring flowing');
    expect(back.position, _hex('123456789A'));
    expect(back.subjectOnly, isTrue);
  });

  test('each field alone', () {
    expect(PhotoExtrasMessage(tag: 'Camp').encode(), _hex('0A0443616D70'));
    expect(
      PhotoExtrasMessage(position: _hex('A27701')).encode(),
      _hex('1203A27701'),
    );
    expect(PhotoExtrasMessage(subjectOnly: true).encode(), _hex('1801'));
    expect(
      PhotoExtrasMessage(senderName: 'Base').encode(),
      _hex('220442617365'),
    );
  });

  // The sender's radio name is field 4, after the rest: the bytes before it
  // are the same as without it.
  test('the sender name, byte for byte', () {
    final withName = Uint8List.fromList([
      ...extrasBytes,
      ..._hex('2209476C656E20F09F8CB2'), // the sender name, "Glen 🌲"
    ]);
    final extras = PhotoExtrasMessage(
      tag: 'Spring flowing',
      position: _hex('123456789A'),
      subjectOnly: true,
      senderName: 'Glen 🌲',
    );
    expect(extras.encode(), withName);

    final back = PhotoExtrasMessage.decode(withName)!;
    expect(back.senderName, 'Glen 🌲');
    expect(PhotoExtrasMessage.decode(extrasBytes)!.senderName, isEmpty);
  });

  test('with a sender name, the tag, position and Subject only read as '
      'before', () {
    final name = PhotoExtrasMessage(senderName: 'Base').encode();
    for (final bytes in [
      [...extrasBytes, ...name],
      [...name, ...extrasBytes],
      [...extrasBytes.sublist(0, 16), ...name, ...extrasBytes.sublist(16)],
    ]) {
      final extras = PhotoExtrasMessage.decode(bytes)!;
      expect(extras.tag, 'Spring flowing');
      expect(extras.position, _hex('123456789A'));
      expect(extras.subjectOnly, isTrue);
      expect(extras.senderName, 'Base');
    }
  });

  test('a tag is UTF-8, emoji and all', () {
    final tag = '⛰️ Camp';
    final bytes = PhotoExtrasMessage(tag: tag).encode();
    expect(bytes.sublist(0, 2), [0x0A, utf8.encode(tag).length]);
    expect(bytes.sublist(2), utf8.encode(tag));
    expect(PhotoExtrasMessage.decode(bytes)!.tag, tag);
  });

  test('nothing set is no bytes, and no bytes is nothing set', () {
    expect(PhotoExtrasMessage().encode(), isEmpty);
    final none = PhotoExtrasMessage.decode(const [])!;
    expect(none.tag, isEmpty);
    expect(none.position, isEmpty);
    expect(none.subjectOnly, isFalse);
    expect(none.senderName, isEmpty);
  });

  // A photo from a later MeshTrax: fields this one has never heard of, of
  // each kind the rules allow, before, between and after the ones it knows.
  test('fields from the future are skipped', () {
    final future = Uint8List.fromList([
      ..._hex('782A'), // field 15, varint
      ...extrasBytes.sublist(0, 16), // the tag
      ..._hex('A20102FFFF'), // field 20, bytes
      ..._hex('AD0101020304'), // field 21, 32-bit
      ...extrasBytes.sublist(16), // the position and subject only
      ..._hex('B1010102030405060708'), // field 22, 64-bit
    ]);
    final extras = PhotoExtrasMessage.decode(future)!;
    expect(extras.tag, 'Spring flowing');
    expect(extras.position, _hex('123456789A'));
    expect(extras.subjectOnly, isTrue);
  });

  test('a known number with another type is skipped, not misread', () {
    // The tag as a number, and Subject only as bytes.
    final extras = PhotoExtrasMessage.decode(
      _hex(
        '0805'
        '1A0101'
        '1203A27701',
      ),
    )!;
    expect(extras.tag, isEmpty);
    expect(extras.subjectOnly, isFalse);
    expect(extras.position, _hex('A27701'));
  });

  test('cut short or not protobuf reads as nothing', () {
    expect(
      PhotoExtrasMessage.decode(extrasBytes.sublist(0, extrasBytes.length - 1)),
      isNull,
    );
    expect(PhotoExtrasMessage.decode(_hex('0A10537072')), isNull);
  });

  // MESHTRAX PI found it in the DM decoder on 2026-11-28: a negative length
  // inside froze the app. A photo's extras come off the air too. In an
  // isolate with a time limit, so a decoder that never ends fails the test
  // and doesn't hang the suite.
  test('a negative length reads as nothing, and ends', () async {
    for (final bad in [
      _hex('7AFAFFFFFF0F'), // a field not known, length -6
      _hex('0AFAFFFFFF0F'), // the tag, length -6
      _hex('12FEFFFFFF0F'), // the position, length -2
      _hex('22FAFFFFFF0F'), // the sender name, length -6
    ]) {
      final none = await Isolate.run(
        () => PhotoExtrasMessage.decode(bad) == null,
      ).timeout(const Duration(seconds: 20));
      expect(none, isTrue, reason: '$bad');
    }
  });

  test('a wire type that does not exist is not a message', () {
    expect(PhotoExtrasMessage.decode(_hex('18017B')), isNull);
  });
}
