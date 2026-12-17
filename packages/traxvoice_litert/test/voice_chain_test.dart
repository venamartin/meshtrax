import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:traxvoice/traxvoice.dart';
import 'package:traxvoice_litert/traxvoice_litert.dart';
import 'package:traxvoice_rnnoise/traxvoice_rnnoise.dart';

/// Mimi stands in here: LiteRT runs only on phones and Macs. It takes the
/// 24 kHz audio it's given, and gives made-up codes per 1920 samples,
/// [codebooks] of them.
class _Mimi implements VoiceEncoder {
  _Mimi([this.codebooks = 2]);

  final int codebooks;
  final audio = <double>[];
  var finished = false;
  var _out = 0;

  List<List<int>> _upTo(int frames) {
    final codes = [
      for (var i = _out; i < frames; i++) _codes(i).sublist(0, codebooks),
    ];
    _out = frames;
    return codes;
  }

  @override
  List<List<int>> add(Float32List samples) {
    audio.addAll(samples);
    return _upTo(audio.length ~/ mimiFrameSamples);
  }

  @override
  List<List<int>> finish() {
    finished = true;
    return _upTo((audio.length + mimiFrameSamples - 1) ~/ mimiFrameSamples);
  }

  @override
  void dispose() {}
}

/// Frame [i]'s made-up codes, all 4 codebooks.
List<int> _codes(int i) => [
  i * 37 % 2048,
  i * 101 % 2048,
  i * 53 % 2048,
  i * 71 % 2048,
];

void main() {
  final dir = Platform.environment['TRAXVOICE_MODELS'];
  File? file(String name) {
    final f = dir == null ? null : File('$dir/$name');
    return f != null && f.existsSync() ? f : null;
  }

  final weightsFile = file(kRnnoiseWeightsFile);
  final tablesFile = file(kVoiceTablesV1File);
  final skip = weightsFile == null || tablesFile == null
      ? 'set TRAXVOICE_MODELS to a folder with $kRnnoiseWeightsFile and '
            '$kVoiceTablesV1File'
      : null;
  late RnnoiseWeights weights;
  late VoiceTables tables;
  setUpAll(() {
    if (skip != null) return;
    weights = RnnoiseWeights.fromBytes(weightsFile!.readAsBytesSync());
    tables = VoiceTables.parse(tablesFile!.readAsBytesSync());
  });
  tearDownAll(() {
    if (skip == null) weights.dispose();
  });

  // 1 s of speech with a short pause inside (traxvoice_rnnoise's golden
  // input), 48 kHz 16-bit
  final speech = base64Decode(
    (jsonDecode(
              File(
                '../traxvoice_rnnoise/test/golden/rnnoise_vectors.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>)['input_int16']
        as String,
  );
  Uint8List quiet(double seconds) => Uint8List((seconds * 48000).round() * 2);
  // quiet at the start, a long pause and a short one inside, quiet at the end
  final pcm = Uint8List.fromList([
    ...quiet(0.5),
    ...speech,
    ...quiet(1.2),
    ...speech,
    ...quiet(0.3),
    ...speech,
    ...quiet(1),
  ]);
  final x = Float32List.fromList([
    for (var i = 0; i < pcm.length; i += 2)
      ByteData.sublistView(pcm, i, i + 2).getInt16(0, Endian.little) / 32768,
  ]);

  ({VoiceChain chain, _Mimi mimi, RnnoiseDenoiser rn}) chain({
    bool filter = true,
    int maxPackets = 15,
    int codebooks = 2,
  }) {
    final mimi = _Mimi(codebooks);
    final rn = RnnoiseDenoiser(weights);
    return (
      chain: VoiceChain(
        denoiser: rn,
        encoder: mimi,
        tables: tables,
        codebooks: codebooks,
        maxPackets: maxPackets,
        filter: filter,
      ),
      mimi: mimi,
      rn: rn,
    );
  }

  // in chunks of every size, odd ones too, as a microphone may give them
  List<Uint8List> chunks(Uint8List bytes, int seed) {
    final rng = Random(seed);
    return [
      for (var i = 0; i < bytes.length;)
        Uint8List.sublistView(
          bytes,
          i,
          i = min(bytes.length, i + 1 + rng.nextInt(5000)),
        ),
    ];
  }

  // pauses.py's sender_chain, offline, then halved
  Float32List offline({required bool filter}) {
    final rn = RnnoiseDenoiser(weights);
    final r = rn.process(x);
    rn.dispose();
    final audio = filter
        ? r.audio
        : (Float32List(x.length)..setRange(rnnoiseDelay, x.length, x));
    return voiceHalve(voiceShorten(audio, voicePauses(r.probs, rnnoiseFrame)));
  }

  for (final filter in [true, false]) {
    test(
      'filter ${filter ? 'on' : 'off'}: the same audio as the offline chain, '
      'and packets of all its codes',
      () {
        final c = chain(filter: filter);
        for (final chunk in chunks(pcm, filter ? 1 : 2)) {
          c.chain.add(chunk);
        }
        final bodies = c.chain.finish();
        c.rn.dispose();
        final want = offline(filter: filter);
        expect(want.length, lessThan(x.length ~/ 2 - 24000));
        expect(c.mimi.audio, want);
        final frames = (want.length + 1919) ~/ 1920;
        final codes = [
          for (final b in bodies) ...readVoiceBody(b, tables: tables),
        ];
        expect(codes, hasLength(frames));
        expect(codes.last, [
          (frames - 1) * 37 % 2048,
          (frames - 1) * 101 % 2048,
        ]);
        expect(voiceLength(bodies), voiceFrame * frames);
      },
      skip: skip,
    );
  }

  test('a full note takes no more, and says so', () {
    final c = chain(maxPackets: 1);
    VoiceProgress? p;
    for (var i = 0; i < 20 && !(p?.full ?? false); i++) {
      p = c.chain.add(speech);
    }
    expect(p!.full, isTrue);
    expect(p.left, Duration.zero);
    final heard = c.mimi.audio.length;
    c.chain.add(speech);
    expect(c.mimi.audio.length, heard, reason: 'the rest is dropped');
    final bodies = c.chain.finish();
    c.rn.dispose();
    expect(bodies, hasLength(1));
    expect(c.mimi.finished, isFalse);
  }, skip: skip);

  test('what is left shrinks as speech comes', () {
    final c = chain(maxPackets: 5);
    final first = c.chain.progress;
    expect(first.speech, Duration.zero);
    expect(first.left, voiceFrame * 92 * 5);
    final p = c.chain.add(Uint8List.fromList([...speech, ...speech]));
    expect(p.speech, greaterThan(const Duration(milliseconds: 1500)));
    expect((p.left + p.speech - first.left).inMicroseconds.abs(), lessThan(2));
    c.chain.finish();
    c.rn.dispose();
  }, skip: skip);

  test('no speech: no packets, and Mimi never runs', () {
    final c = chain();
    c.chain.add(quiet(2));
    expect(c.chain.finish(), isEmpty);
    c.rn.dispose();
    expect(c.mimi.audio, isEmpty);
    expect(c.mimi.finished, isFalse);
  }, skip: skip);

  test('a note too long for its packets drops codebooks to fit, 4 to 3 to '
      '2, and keeps all its frames while it fits', () {
    final ended = <int>[];
    for (var seconds = 1; seconds <= 15; seconds++) {
      final c = chain(codebooks: 4, maxPackets: 3);
      for (var i = 0; i < seconds; i++) {
        c.chain.add(speech);
      }
      final bodies = c.chain.finish();
      c.rn.dispose();
      final cbs = {for (final b in bodies) VoiceMeta.read(b[0]).codebooks};
      expect(cbs, hasLength(1), reason: '$seconds s: one level for the note');
      final codes = [
        for (final b in bodies) ...readVoiceBody(b, tables: tables),
      ];
      expect(codes, [
        for (var i = 0; i < codes.length; i++) _codes(i).sublist(0, cbs.single),
      ], reason: '$seconds s: the first codebooks of the same frames');
      final frames = (c.mimi.audio.length + 1919) ~/ 1920;
      ended.add(cbs.single);
      if (cbs.single > 2) {
        expect(codes, hasLength(frames), reason: '$seconds s: all of it');
      } else if (codes.length < frames) {
        break; // full at 2
      }
    }
    expect(ended, containsAllInOrder([4, 3, 2]));
    for (var i = 1; i < ended.length; i++) {
      expect(ended[i], lessThanOrEqualTo(ended[i - 1]), reason: '$ended');
    }
  }, skip: skip);

  test('at 4 codebooks, what is left is what 2 still hold', () {
    final c = chain(codebooks: 4, maxPackets: 5);
    expect(c.chain.progress.left, voiceFrame * 92 * 5);
    c.chain.finish();
    c.rn.dispose();
  }, skip: skip);
}
