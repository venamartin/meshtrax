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

  group('an ask that names its answer number and a fingerprint', () {
    const named = DtpRequest(
      id: 0x3a,
      total: 4,
      missing: 0x06,
      answerNumber: 9,
      fingerprintIndex: 0,
      fingerprint: 0xABCDEF,
    );

    test('takes 9 bytes: the 4 of 1.15.0, then the number, the index and '
        'the fingerprint low byte first', () {
      expect(named.encode(), [0x3a, 4, 0x06, 0x00, 9, 0, 0xEF, 0xCD, 0xAB]);
      final back = DtpRequest.decode(named.encode())!;
      expect((back.id, back.total, back.missing), (0x3a, 4, 0x06));
      expect(
        (back.answerNumber, back.fingerprintIndex, back.fingerprint),
        (9, 0, 0xABCDEF),
      );
      expect(back.legacy, isFalse);
    });

    test('1.15.0 reads its first 4 bytes as it reads its own asks', () {
      final body = named.encode();
      expect(body.sublist(0, 4), [0x3a, 4, 0x06, 0x00]);
      final read = DtpRequest.decode(Uint8List.sublistView(body, 0, 4))!;
      expect((read.id, read.total, read.missing), (0x3a, 4, 0x06));
    });

    test('the 4 bytes of 1.15.0 read as an ask with no number and no '
        'fingerprint, and are written back as they were', () {
      final body = Uint8List.fromList([0x3a, 4, 0x06, 0x00]);
      final read = DtpRequest.decode(body)!;
      expect(read.legacy, isTrue);
      expect(
        (read.answerNumber, read.fingerprintIndex, read.fingerprint),
        (null, null, null),
      );
      expect(read.encode(), body);
    });

    test('a number outside 8 to 15, a packet past the transfer or too few '
        'bytes read as 1.15.0', () {
      for (final body in [
        [0x3a, 4, 0x06, 0x00, 7, 0, 1, 2, 3],
        [0x3a, 4, 0x06, 0x00, 16, 0, 1, 2, 3],
        [0x3a, 4, 0x06, 0x00, 9, 5, 1, 2, 3],
        [0x3a, 4, 0x06, 0x00, 9, 0, 1, 2],
      ]) {
        final read = DtpRequest.decode(Uint8List.fromList(body))!;
        expect(read.legacy, isTrue, reason: '$body');
        expect(read.missing, 0x06);
      }
      // The repair packet is a packet of the transfer.
      final repair = DtpRequest.decode(
        Uint8List.fromList([0x3a, 4, 0x06, 0x00, 15, 4, 1, 2, 3]),
      )!;
      expect((repair.answerNumber, repair.fingerprintIndex), (15, 4));
    });

    test('an ask from 1.15.0 is answered with 12 to 15 by its request id '
        'and asker; one that names a number, with that', () {
      int legacy(int requestId, int asker) =>
          DtpRequest.legacyAnswerNumber(requestId: requestId, asker: asker);
      expect(legacy(0, 0x0000), 12);
      expect(legacy(1, 0x0000), 13);
      expect(legacy(0, 0x0100), 13);
      expect(legacy(0, 0x0002), 14);
      expect(legacy(255, 0xFFFF), 12 + ((255 + 255 + 255) & 3));
      for (var id = 0; id < 256; id++) {
        expect(DtpLayout.isAnswerNumber(legacy(id, 0xBEEF)), isTrue);
      }
      const old = DtpRequest(id: 1, total: 2, missing: 1);
      expect(
        old.answerNumberFor(requestId: 9, asker: 0xBEEF),
        legacy(9, 0xBEEF),
      );
      expect(named.answerNumberFor(requestId: 9, asker: 0xBEEF), 9);
    });
  });

  test('the fingerprint is 24-bit FNV-1a: 32-bit FNV-1a xor-folded', () {
    // FNV-1a 32 of "", "a" and "foobar": 811c9dc5, e40c292c, bf9cf968.
    expect(dtpChecksum(const []), 0x1C9DC5 ^ 0x81);
    expect(dtpChecksum('a'.codeUnits), 0x0C292C ^ 0xE4);
    expect(dtpChecksum('foobar'.codeUnits), 0x9CF968 ^ 0xBF);
    final body = List<int>.generate(157, (i) => (i * 31) & 0xFF);
    expect(dtpChecksum(body), lessThan(1 << 24));
    expect(dtpChecksum(body), isNot(dtpChecksum([...body]..[100] ^= 1)));
  });
}
