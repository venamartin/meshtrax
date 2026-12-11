import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';

Uint8List _hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

void main() {
  test('the zero padding after a room\'s admins is no one', () {
    // A room's answer on 2026-12-11: two admins, then the 14 zero bytes
    // that fill its last 16-byte block. Room users showed the padding as
    // two read-only users "000000000000".
    final entries = parseAccessList(
      _hex(
        'eced248bce2303'
        '3058e0fab64303'
        '0000000000000000000000000000',
      ),
    );
    expect(entries.map((e) => e.prefix), [
      _hex('eced248bce23'),
      _hex('3058e0fab643'),
    ]);
    expect(entries.map((e) => e.permissions), [3, 3]);
  });

  test('an entry with a zero key byte or zero permissions is still one', () {
    final entries = parseAccessList(
      _hex(
        '00ed248bce2303'
        '3058e0fab64300',
      ),
    );
    expect(entries, hasLength(2));
  });

  test('a part entry at the end is left out', () {
    expect(
      parseAccessList(
        _hex(
          'eced248bce2303'
          'eced',
        ),
      ),
      hasLength(1),
    );
  });
}
