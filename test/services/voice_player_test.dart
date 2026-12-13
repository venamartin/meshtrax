import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/voice_player.dart';

void main() {
  test('a note plays as a 16-bit mono WAV at 24 kHz', () {
    final wav = voiceWav(Float32List.fromList([0, 0.5, -1, 2, -2]));
    final b = ByteData.sublistView(wav);
    String ascii(int at) => String.fromCharCodes(wav.sublist(at, at + 4));
    expect(ascii(0), 'RIFF');
    expect(b.getUint32(4, Endian.little), wav.length - 8);
    expect(ascii(8), 'WAVE');
    expect(ascii(12), 'fmt ');
    expect(b.getUint16(20, Endian.little), 1, reason: 'PCM');
    expect(b.getUint16(22, Endian.little), 1, reason: 'mono');
    expect(b.getUint32(24, Endian.little), 24000);
    expect(b.getUint16(34, Endian.little), 16);
    expect(ascii(36), 'data');
    expect(b.getUint32(40, Endian.little), 10);
    expect(
      [for (var i = 0; i < 5; i++) b.getInt16(44 + i * 2, Endian.little)],
      [0, 16384, -32767, 32767, -32768],
    );
  });
}
