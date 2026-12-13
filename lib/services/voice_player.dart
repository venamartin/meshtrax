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
  VoicePlayer({AudioPlayer? player, Future<Directory> Function()? folder})
    : _player = player ?? AudioPlayer(),
      _folder = folder ?? getTemporaryDirectory {
    _state = _player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed) {
        playing.value = null;
      }
    });
  }

  final AudioPlayer _player;
  final Future<Directory> Function() _folder;
  late final StreamSubscription<PlayerState> _state;
  String? _decoded; // the note in the WAV file

  /// The chat row whose note is being decoded or played; null when none.
  final playing = ValueNotifier<String?>(null);

  /// Plays the note of chat row [id], with packet [bodies] (a lost one
  /// null), using the voice files in [dir]. Returns why it didn't play, or
  /// null; it plays on after this returns.
  Future<VoicePlayRefused?> play(
    String id,
    List<Uint8List?> bodies, {
    required String dir,
  }) async {
    await stop();
    if (!voiceNotePlayable(bodies)) return VoicePlayRefused.newer;
    playing.value = id;
    try {
      final file = File('${(await _folder()).path}/voice_note.wav');
      if (_decoded != id || !file.existsSync()) {
        if (!voiceHasRoom()) {
          playing.value = null;
          return VoicePlayRefused.memory;
        }
        _decoded = null;
        final audio = await decodeVoiceNote(dir, bodies);
        await file.writeAsBytes(voiceWav(audio), flush: true);
        _decoded = id;
      }
      // stopped, or another note asked for, while it was decoded
      if (playing.value != id) return null;
      await _player.setFilePath(file.path);
      unawaited(_player.play());
      return null;
    } on Object catch (e) {
      appLogger.warn('Voice note $id not played: $e', tag: 'Voice');
      if (playing.value == id) playing.value = null;
      return VoicePlayRefused.failed;
    }
  }

  Future<void> stop() async {
    playing.value = null;
    await _player.stop();
  }

  Future<void> dispose() async {
    await _state.cancel();
    playing.dispose();
    await _player.dispose();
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
