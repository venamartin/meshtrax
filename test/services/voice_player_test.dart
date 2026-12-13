import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:meshtrax/services/voice_player.dart';
import 'package:traxvoice/traxvoice.dart';

/// A player that plays nothing, and counts the files it was given.
class _Audio implements AudioPlayer {
  final files = <String>[];

  @override
  Stream<PlayerState> get playerStateStream => const Stream.empty();
  @override
  Future<Duration?> setFilePath(
    String filePath, {
    Duration? initialPosition,
    bool preload = true,
    dynamic tag,
  }) async {
    files.add(filePath);
    return null;
  }

  @override
  Future<void> play() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// [frames] made-up frames, uncoded.
List<Uint8List?> _note(int frames, [int seed = 0]) => voiceBodies(
  [
    for (var i = 0; i < frames; i++) [(i + seed) * 37 % 2048, i % 2048],
  ],
  codebooks: 2,
  tableId: voiceUncoded,
);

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

  group('playing', () {
    late Directory tmp;
    late _Audio audio;
    late List<Completer<Float32List>> decodes;
    late int running;
    late int most;
    late VoicePlayer player;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('voiceplay');
      audio = _Audio();
      decodes = [];
      running = 0;
      most = 0;
      player = VoicePlayer(
        player: () => audio,
        folder: () async => tmp,
        decode: (dir, bodies) {
          final c = Completer<Float32List>();
          decodes.add(c);
          running++;
          most = running > most ? running : most;
          return c.future.whenComplete(() => running--);
        },
      );
    });

    tearDown(() => tmp.deleteSync(recursive: true));

    /// Lets the decode asked for last finish, with [samples] of audio.
    Future<void> decoded([int samples = 2400]) async {
      await pumpEventQueue();
      decodes.last.complete(Float32List(samples));
      await pumpEventQueue();
    }

    test('the same note plays again without decoding; new packets decode '
        'again', () async {
      final a = _note(60);
      var going = player.play('row', a, dir: '/none');
      await decoded();
      expect(await going, isNull);
      await player.play('row', a, dir: '/none');
      expect(decodes, hasLength(1), reason: 'the file is kept');
      // a draft recorded again, under the same id
      going = player.play('row', _note(60, 5), dir: '/none');
      await decoded();
      await going;
      expect(decodes, hasLength(2));
      expect(audio.files, hasLength(3));
    });

    test(
      'one decode at a time; one asked for meanwhile plays instead',
      () async {
        final first = player.play('a', _note(60), dir: '/none');
        await pumpEventQueue();
        final second = player.play('b', _note(60, 9), dir: '/none');
        await pumpEventQueue();
        expect(decodes, hasLength(1), reason: 'b waits for a');
        await decoded(4800);
        expect(await first, isNull);
        await decoded(2400);
        expect(await second, isNull);
        expect(most, 1);
        expect(audio.files, hasLength(1), reason: 'only b plays');
        expect(
          File(audio.files.single).lengthSync(),
          44 + 2400 * 2,
          reason: "a never wrote over b's file",
        );
        expect(player.playing.value, 'b');
      },
    );
  });
}
