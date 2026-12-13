import 'dart:io';

import 'package:test/test.dart';
import 'package:traxvoice/traxvoice.dart';

import 'golden.dart';

void main() {
  final file = modelFile('mimi_sparse_v1.bin');

  test('coding and decoding hundreds of notes does not grow memory', () {
    final tables = VoiceTables.parse(file!.readAsBytesSync());
    final v = (golden('coder_vectors.json')['model'] as List).firstWhere(
      (v) => v['codebooks'] == 4 && (v['packets'] as List).length >= 3,
    );
    final frames = [
      for (final f in v['frames'] as List) List<int>.from(f as List),
    ];
    void note() {
      for (final b in voiceBodies(frames, codebooks: 4, tables: tables)) {
        readVoiceBody(b, tables: tables);
      }
    }

    for (var i = 0; i < 50; i++) {
      note();
    }
    final before = ProcessInfo.currentRss;
    for (var i = 0; i < 400; i++) {
      note();
    }
    final grown = ProcessInfo.currentRss - before;
    expect(grown, lessThan(30 << 20), reason: 'grew ${grown >> 20} MB');
  }, skip: file == null ? needsModels : null);
}
