import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:traxvoice_litert/traxvoice_litert.dart';

import '../utils/app_logger.dart';

/// Why a note didn't play.
enum VoicePlayRefused {
  /// It came from a newer MeshTrax, with tables this build lacks
  /// ([voiceNotePlayable]).
  newer,

  /// Not enough memory for Mimi's decoder ([voiceHasRoom]).
  memory,

  /// Decoding or playing it failed.
  failed,
}

/// Plays voice notes, one at a time: a note is decoded each time it plays
/// ([decodeVoiceNote], in a worker that frees Mimi's decoder straight
/// after), into a WAV file in the temporary folder that just_audio plays.
/// The last note's file is kept, so playing it again needs no decoding.
class VoicePlayer {
  VoicePlayer({
    AudioPlayer Function()? player,
    Future<Directory> Function()? folder,
    Future<Float32List> Function(String dir, List<Uint8List?> bodies)? decode,
  }) : _make = player ?? AudioPlayer.new,
       _folder = folder ?? getTemporaryDirectory,
       _decode = decode ?? decodeVoiceNote;

  /// The one that plays notes, made when the first plays.
  static VoicePlayer get shared => _shared ??= VoicePlayer();
  static VoicePlayer? _shared;

  final AudioPlayer Function() _make;
  final Future<Directory> Function() _folder;
  final Future<Float32List> Function(String dir, List<Uint8List?> bodies)
  _decode;

  /// The note in the WAV file: its row and its packets ([_keyOf]).
  String? _decoded;

  /// The play before, which the next waits for: one at a time.
  Future<void> _last = Future<void>.value();

  // made when the first note plays
  AudioPlayer? _audio;
  StreamSubscription<PlayerState>? _state;

  AudioPlayer get _player {
    if (_audio case final made?) return made;
    final made = _audio = _make();
    _state = made.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed) {
        playing.value = null;
      }
    });
    return made;
  }

  /// The chat row whose note is being decoded or played; null when none.
  final playing = ValueNotifier<String?>(null);

  /// A note is being decoded: Mimi's decoder is loaded.
  final decoding = ValueNotifier<bool>(false);

  /// Plays the note of chat row [id], with packet [bodies] (a lost one
  /// null), using the voice files in [dir]. Returns why it didn't play, or
  /// null; it plays on after this returns. Plays go one at a time: one asked
  /// for while another is decoded waits for it, and plays only if nothing
  /// else was asked for meanwhile.
  Future<VoicePlayRefused?> play(
    String id,
    List<Uint8List?> bodies, {
    required String dir,
  }) async {
    await stop();
    if (!voiceNotePlayable(bodies)) return VoicePlayRefused.newer;
    playing.value = id;
    final before = _last;
    final mine = Completer<void>();
    _last = mine.future;
    try {
      await before;
      if (playing.value != id) return null;
      final file = File('${(await _folder()).path}/voice_note.wav');
      final key = _keyOf(id, bodies);
      if (_decoded != key || !file.existsSync()) {
        if (!voiceHasRoom()) {
          playing.value = null;
          return VoicePlayRefused.memory;
        }
        decoding.value = true;
        final Float32List audio;
        try {
          audio = await _decode(dir, bodies);
        } finally {
          decoding.value = false;
        }
        // stopped, or another asked for: it waits for this one and decodes
        // its own
        if (playing.value != id) return null;
        _decoded = null;
        await file.writeAsBytes(voiceWav(audio), flush: true);
        _decoded = key;
      }
      if (playing.value != id) return null;
      await _player.setFilePath(file.path);
      unawaited(_player.play());
      return null;
    } on Object catch (e) {
      appLogger.warn('Voice note $id not played: $e', tag: 'Voice');
      if (playing.value == id) playing.value = null;
      return VoicePlayRefused.failed;
    } finally {
      mine.complete();
    }
  }

  /// A row's note as it is now: a draft recorded again, or a note whose
  /// rest came, is decoded again.
  static String _keyOf(String id, List<Uint8List?> bodies) =>
      '$id#${Object.hashAll([for (final b in bodies) b == null ? null : Object.hashAll(b)])}';

  /// How far the note playing is, and how long it is.
  Stream<Duration> get position =>
      _audio?.positionStream ?? const Stream.empty();
  Duration? get duration => _audio?.duration;

  Future<void> stop() async {
    playing.value = null;
    await _audio?.stop();
  }

  Future<void> dispose() async {
    await _state?.cancel();
    playing.dispose();
    decoding.dispose();
    await _audio?.dispose();
  }
}

/// [audio] (24 kHz, -1..1) as a 16-bit mono WAV file.
@visibleForTesting
Uint8List voiceWav(Float32List audio) {
  const rate = mimiSampleRate;
  final data = audio.length * 2;
  final b = ByteData(44 + data);
  void ascii(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      b.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  b.setUint32(4, 36 + data, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  b
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  b.setUint32(40, data, Endian.little);
  for (var i = 0; i < audio.length; i++) {
    final v = (audio[i] * 32767).round();
    b.setInt16(44 + i * 2, v.clamp(-32768, 32767), Endian.little);
  }
  return b.buffer.asUint8List();
}
