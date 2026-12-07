import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart';

void main() {
  test('a request names the transfer, its data packets and the ones lacked',
      () {
    final body = const DtpRequest(id: 0x3a, total: 4, missing: 0x06).encode();
    expect(body, [0x3a, 4, 0x06, 0x00]);
    final back = DtpRequest.decode(body)!;
    expect((back.id, back.total, back.missing), (0x3a, 4, 0x06));
  });

  test('the repair packet is the bit after the data packets', () {
    final body = const DtpRequest(id: 1, total: 15, missing: 0x8001).encode();
    expect(body, [1, 15, 0x01, 0x80]);
    expect(DtpRequest.decode(body)!.missing, 0x8001);
  });

  test('bytes past the 4 it knows are left for later kinds of the body', () {
    final body = Uint8List.fromList([0x3a, 4, 0x06, 0x00, 0xEE, 0xFF]);
    expect(DtpRequest.decode(body)?.missing, 0x06);
  });

  test('a short body or an impossible count is no request', () {
    expect(DtpRequest.decode(Uint8List.fromList([0x3a, 4, 0])), isNull);
    expect(DtpRequest.decode(Uint8List.fromList([0x3a, 0, 0, 1])), isNull);
    expect(DtpRequest.decode(Uint8List.fromList([0x3a, 16, 0, 1])), isNull);
  });

  test('bits past the repair packet are dropped', () {
    final body = Uint8List.fromList([0x3a, 4, 0xFF, 0xFF]);
    expect(DtpRequest.decode(body)?.missing, 0x1F);
  });
}
