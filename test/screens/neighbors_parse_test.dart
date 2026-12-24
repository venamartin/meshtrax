import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/screens/neighbors_screen.dart';

// Review, 2026-12-22: one entry cut short threw away every one before it.
void main() {
  test('a reply shorter than its count keeps the entries read whole', () {
    final bytes = BytesBuilder()
      // Two whole entries: a 4-byte key, last heard, SNR x4.
      ..add([0xA2, 0x77, 0x00, 0x01, 10, 0, 0, 0, 20])
      ..add([0xBE, 0xEF, 0x00, 0x02, 30, 0, 0, 0, -8 & 0xFF])
      // A third cut off in its key.
      ..add([0x12, 0x34]);
    final parsed = parseNeighborsData(
      BufferReader(bytes.toBytes()),
      3,
    );
    expect(parsed, hasLength(2));
    expect(parsed[0]['lastHeard'], 10);
    expect(parsed[0]['snr'], 5.0);
    expect(parsed[1]['snr'], -2.0);
  });
}
