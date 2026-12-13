import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:traxdtp/traxdtp.dart' show DtpLayout;
import 'package:traxproto/traxproto.dart' show MeshTraxKind;
import 'package:traxvoice/traxvoice.dart';

import 'golden.dart';

void main() {
  test('voice notes are kind 6 of traxdtp', () {
    expect(voiceLayout.kind, MeshTraxKind.voice);
    expect(MeshTraxKind.voice, 6);
  });

  group('metadata byte', () {
    test('round trip', () {
      for (final t in [0, 1, 15]) {
        for (final c in [2, 3, 4]) {
          final m = VoiceMeta(t, c);
          expect(VoiceMeta.read(m.byte), m);
        }
      }
      expect(const VoiceMeta(1, 2).byte, 0x01);
      expect(const VoiceMeta(1, 4).byte, 0x21);
    });

    test('refuses what a newer format would write', () {
      expect(() => VoiceMeta.read(0x41), throwsFormatException);
      expect(() => VoiceMeta.read(0x31), throwsFormatException); // 5 codebooks
      expect(() => const VoiceMeta(16, 2).byte, throwsArgumentError);
      expect(() => const VoiceMeta(1, 1).byte, throwsArgumentError);
    });
  });

  group('uncoded (table id 0)', () {
    final rng = Random(3);
    for (final cbs in [2, 3, 4]) {
      test('$cbs codebooks round trip, each body on its own', () {
        final frames = [
          for (var i = 0; i < 300; i++)
            [for (var k = 0; k < cbs; k++) rng.nextInt(2048)],
        ];
        final bodies = voiceBodies(
          frames,
          codebooks: cbs,
          tableId: voiceUncoded,
        );
        expect(bodies.every((b) => b.length <= DtpLayout.bodyBytes), isTrue);
        final perPacket =
            (DtpLayout.bodyBytes - voiceHeadBytes) * 8 ~/ (11 * cbs);
        expect(bodies.first[1], perPacket);
        expect(bodies.expand((b) => readVoiceBody(b)).toList(), frames);
        expect(voiceLength(bodies), voiceFrame * 300);
        expect(
          voiceLength([null, ...bodies.skip(1)]),
          voiceFrame * (300 - perPacket),
        );
      });
    }
  });

  group('table id 1', () {
    final tablesFile = modelFile('mimi_sparse_v1.bin');
    final tables = tablesFile == null
        ? null
        : VoiceTables.parse(tablesFile.readAsBytesSync());
    final skip = tables == null ? needsModels : null;
    final g = golden('coder_vectors.json');

    test('the table file is the one the vectors were made with', () {
      expect(tablesFile!.lengthSync(), g['tables_bytes']);
      expect(tables!.codebooks, 4);
    }, skip: skip);

    test('same packets as the Python coder, and each decodes on its own', () {
      for (final v in g['model'] as List) {
        final cbs = v['codebooks'] as int;
        final frames = [
          for (final f in v['frames'] as List) List<int>.from(f as List),
        ];
        final want = [for (final p in v['packets'] as List) hex(p as String)];
        if (v['alone'] == true) {
          expect(
            readVoiceBody(want.single, tables: tables),
            frames,
            reason: '${v['clip']}',
          );
          continue;
        }
        final got = voiceBodies(frames, codebooks: cbs, tables: tables);
        expect(got, want, reason: '${v['clip']} at $cbs codebooks');
        var pos = 0;
        for (final b in got) {
          expect(VoiceMeta.read(b[0]), VoiceMeta(voiceTablesV1, cbs));
          expect(
            readVoiceBody(b, tables: tables),
            frames.sublist(pos, pos + b[1]),
          );
          pos += b[1];
        }
        expect(pos, frames.length);
      }
    }, skip: skip);

    test('a packet limit stops the note where the last packet fills', () {
      final v = (g['model'] as List).firstWhere(
        (v) => v['codebooks'] == 2 && (v['packets'] as List).length >= 3,
      );
      final frames = [
        for (final f in v['frames'] as List) List<int>.from(f as List),
      ];
      final packer = VoicePacker(codebooks: 2, tables: tables, maxPackets: 2);
      var taken = 0;
      for (final f in frames) {
        if (!packer.add(f)) break;
        taken++;
      }
      final bodies = packer.finish();
      expect(bodies.length, 2);
      final all = voiceBodies(frames, codebooks: 2, tables: tables);
      expect(bodies, all.sublist(0, 2));
      expect(taken, all[0][1] + all[1][1]);
      expect(packer.add(frames.last), isFalse);
    }, skip: skip);

    test('a body needs the tables its metadata names', () {
      final body = Uint8List.fromList([0x01, 1, 0x80]);
      expect(() => readVoiceBody(body), throwsArgumentError);
    });
  });
}
