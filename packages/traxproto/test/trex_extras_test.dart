import 'dart:isolate';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxproto/traxproto.dart';

Uint8List _hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

// Encoded by hand from proto/meshtrax.proto. These bytes must never change:
// a phone on an older MeshTrax reads them.
final nameBytes = _hex(
  '0A09' // the sender name, 9 bytes
  '476C656E20F09F8CB2', // "Glen 🌲"
);

void main() {
  test('a Trex\'s extras, byte for byte', () {
    expect(TrexExtrasMessage(senderName: 'Glen 🌲').encode(), nameBytes);
    expect(TrexExtrasMessage.decode(nameBytes)!.senderName, 'Glen 🌲');
  });

  test('nothing set is no bytes, and no bytes is nothing set', () {
    expect(TrexExtrasMessage().encode(), isEmpty);
    expect(TrexExtrasMessage.decode(const [])!.senderName, isEmpty);
  });

  // From a later MeshTrax: fields this one has never heard of, of each kind
  // the rules allow, before and after the one it knows.
  test('fields from the future are skipped', () {
    final extras = TrexExtrasMessage.decode([
      ..._hex('102A'), // field 2, varint
      ..._hex('1A02FFFF'), // field 3, bytes
      ...nameBytes,
      ..._hex('2501020304'), // field 4, 32-bit
      ..._hex('290102030405060708'), // field 5, 64-bit
    ])!;
    expect(extras.senderName, 'Glen 🌲');
  });

  test('the name\'s number with another type is skipped, not misread', () {
    expect(TrexExtrasMessage.decode(_hex('0805'))!.senderName, isEmpty);
  });

  test('cut short, or not protobuf, reads as nothing', () {
    expect(
      TrexExtrasMessage.decode(nameBytes.sublist(0, nameBytes.length - 1)),
      isNull,
    );
    expect(TrexExtrasMessage.decode(_hex('0A10476C')), isNull);
    // A wire type that does not exist after the name.
    expect(TrexExtrasMessage.decode(_hex('0A01417B')), isNull);
    expect(TrexExtrasMessage.decode(_hex('FF')), isNull);
  });

  // As for a photo's extras: a negative length must not freeze the app. In
  // an isolate with a time limit, so a decoder that never ends fails the
  // test and doesn't hang the suite.
  test('a negative length reads as nothing, and ends', () async {
    for (final bad in [
      _hex('1AFAFFFFFF0F'), // a field not known, length -6
      _hex('0AFAFFFFFF0F'), // the name, length -6
    ]) {
      final none = await Isolate.run(
        () => TrexExtrasMessage.decode(bad) == null,
      ).timeout(const Duration(seconds: 20));
      expect(none, isTrue, reason: '$bad');
    }
  });
}
