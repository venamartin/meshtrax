import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:meshtrax/services/voice_audio_session.dart';
import 'package:meshtrax/services/voice_player.dart';
import 'package:traxvoice/traxvoice.dart';

/// A player that plays nothing, and counts the files it was given, its
/// plays and its stops. A test says when a note ends ([states]).
class _Audio implements AudioPlayer {
  final files = <String>[];
  final states = StreamController<PlayerState>.broadcast();
  var plays = 0;
  var stops = 0;

  /// Holds a stop until completed, when set.
  Completer<void>? stopGate;

  void end() => states.add(PlayerState(true, ProcessingState.completed));

  @override
  Stream<PlayerState> get playerStateStream => states.stream;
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
  Future<void> play() async => plays++;
  @override
  Future<void> stop() async {
    await stopGate?.future;
    stops++;
  }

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

    /// The phone's audio asked for (true) and given back (false), in order.
    late List<bool> phone;

    /// Whether the phone gives its audio when asked: not during a call.
    late bool gives;

    /// Holds the phone's answer until completed, when set.
    Completer<void>? answer;

    /// Completes when the phone is first asked for its audio.
    late Completer<void> asked;
    late StreamController<void> unplugged;
    late VoiceAudioSession session;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('voiceplay');
      audio = _Audio();
      decodes = [];
      running = 0;
      most = 0;
      phone = [];
      gives = true;
      answer = null;
      asked = Completer();
      unplugged = StreamController<void>.broadcast();
      session = VoiceAudioSession(
        platform: (active) async {
          phone.add(active);
          if (active && !asked.isCompleted) asked.complete();
          await answer?.future;
          return !active || gives;
        },
        interruptions: const Stream.empty(),
        unplugged: unplugged.stream,
      );
      player = VoicePlayer(
        session: session,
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

    // Owner, 2026-12-13: music a note paused must play on after it, and a
    // call must not find MeshTrax holding the phone's audio.
    group("the phone's audio", () {
      test(
        'a note takes it as it starts and gives it back when it ends',
        () async {
          final going = player.play('row', _note(60), dir: '/none');
          await decoded();
          expect(await going, isNull);
          expect(phone, [true]);
          expect(audio.plays, 1);
          audio.end();
          await pumpEventQueue();
          expect(phone, [true, false]);
          expect(player.playing.value, isNull);
          expect(
            audio.stops,
            greaterThan(0),
            reason: 'just_audio stays playing at the end otherwise',
          );
        },
      );

      test('Stop gives it back', () async {
        final going = player.play('row', _note(60), dir: '/none');
        await decoded();
        await going;
        await player.stop();
        expect(phone, [true, false]);
        expect(player.playing.value, isNull);
      });

      test('played again after it ended, a note takes it again', () async {
        final a = _note(60);
        final going = player.play('row', a, dir: '/none');
        await decoded();
        await going;
        audio.end();
        await pumpEventQueue();
        await player.play('row', a, dir: '/none');
        expect(phone, [true, false, true]);
        expect(audio.plays, 2);
      });

      test('going straight on to another note keeps it, so music stays '
          'paused while the next decodes', () async {
        final first = player.play('a', _note(60), dir: '/none');
        await decoded();
        await first;
        final second = player.play('b', _note(60, 9), dir: '/none');
        await pumpEventQueue();
        expect(phone, [true], reason: 'b is decoding');
        await decoded();
        await second;
        expect(phone, [true, true]);
        expect(player.playing.value, 'b');
      });

      test("a late end of the note before gives back nothing of the next "
          "one's", () async {
        final first = player.play('a', _note(60), dir: '/none');
        await decoded();
        await first;
        final second = player.play('b', _note(60, 9), dir: '/none');
        await pumpEventQueue();
        audio.end();
        await pumpEventQueue();
        expect(player.playing.value, 'b');
        expect(phone, [true]);
        await decoded();
        await second;
        expect(phone, [true, true]);
      });

      test('during a call the phone keeps its audio: the note does not play, '
          'and the refused request is cleared', () async {
        gives = false;
        final going = player.play('row', _note(60), dir: '/none');
        await decoded();
        expect(await going, VoicePlayRefused.failed);
        expect(audio.plays, 0);
        expect(audio.stops, 1, reason: 'the player lets the file go');
        expect(phone, [true, false]);
        expect(player.playing.value, isNull);
      });

      // just_audio 0.10 reports a failure by going idle, not as an error
      test('a note the player gives up on ends and gives it back', () async {
        final going = player.play('row', _note(60), dir: '/none');
        await decoded();
        await going;
        audio.states.add(PlayerState(true, ProcessingState.idle));
        await pumpEventQueue();
        expect(player.playing.value, isNull);
        expect(phone, [true, false]);
      });

      test('Stop while the phone is asked for its audio: the note does not '
          'play, and the audio goes back', () async {
        answer = Completer();
        final going = player.play('row', _note(60), dir: '/none');
        await decoded();
        // the WAV is written to the disk first
        await asked.future;
        expect(phone, [true], reason: 'asking');
        final stopping = player.stop();
        answer!.complete();
        expect(await going, isNull);
        await stopping;
        expect(audio.plays, 0);
        expect(player.playing.value, isNull);
        expect(phone, [true, false]);
      });

      test('a recording starting as a note plays keeps the audio, and gives '
          'it back after', () async {
        final going = player.play('row', _note(60), dir: '/none');
        await decoded();
        await going;
        await player.stop(forRecording: true);
        expect(phone, [true], reason: 'music stays paused for the take');
        await session.afterRecording();
        expect(phone, [true, false]);
      });

      test('headphones going end the note and give it back', () async {
        final going = player.play('row', _note(60), dir: '/none');
        await decoded();
        await going;
        unplugged.add(null);
        await pumpEventQueue();
        expect(player.playing.value, isNull);
        expect(phone, [true, false]);
      });

      test("headphones going while the next note decodes: it doesn't play on "
          'the loudspeaker', () async {
        final first = player.play('a', _note(60), dir: '/none');
        await decoded();
        await first;
        final second = player.play('b', _note(60, 9), dir: '/none');
        await pumpEventQueue();
        unplugged.add(null);
        await pumpEventQueue();
        await decoded();
        expect(await second, isNull);
        expect(audio.plays, 1, reason: 'only a played');
        expect(player.playing.value, isNull);
        expect(phone, [true, false]);
      });

      test('a note that just ended keeps the audio for the next one asked '
          'for', () async {
        final first = player.play('a', _note(60), dir: '/none');
        await decoded();
        await first;
        audio.stopGate = Completer();
        audio.end();
        await pumpEventQueue();
        final second = player.play('b', _note(60, 9), dir: '/none');
        await pumpEventQueue();
        audio.stopGate!.complete();
        await pumpEventQueue();
        expect(phone, [true], reason: 'b is decoding: music stays paused');
        await decoded();
        await second;
        expect(phone, [true, true]);
      });

      test('a recording starting while a note asks for the audio still gets '
          "the note's hold", () async {
        answer = Completer();
        final going = player.play('row', _note(60), dir: '/none');
        await decoded();
        await asked.future;
        final stopping = player.stop(forRecording: true);
        answer!.complete();
        await going;
        await stopping;
        expect(phone, [true], reason: 'handed over, not given back');
        await session.afterRecording();
        expect(phone, [true, false]);
      });

      test('a note it never took gives nothing back', () async {
        await player.stop();
        expect(phone, isEmpty);
      });
    });
  });
}
