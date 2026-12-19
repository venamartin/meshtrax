import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:traxvoice_litert/traxvoice_litert.dart';

import '../utils/app_logger.dart';
import 'voice_audio_session.dart';

/// Why a recording didn't start.
enum VoiceRecordRefused {
  /// The microphone wasn't allowed.
  microphone,

  /// Not enough memory for Mimi's encoder ([voiceHasRoom]).
  memory,
}

/// Records one voice note at a time (docs/technical/voice-plan.md): the
/// microphone at 48 kHz into a [VoiceRecording], which codes the note as it
/// comes. The recording stops by itself when the note's packets are full,
/// or after [longest]; the note's packet bodies then wait in [done].
class VoiceRecorder {
  VoiceRecorder({
    AudioRecorder? mic,
    VoiceAudioSession? session,
    Future<VoiceRecording> Function({
      required String dir,
      required int codebooks,
      required int maxPackets,
      required bool filter,
    })?
    coding,
  }) : _mic = mic ?? AudioRecorder(),
       _session = session ?? VoiceAudioSession.shared,
       _coding = coding ?? VoiceRecording.start;

  /// The longest a recording runs, pauses included, if nothing stopped it
  /// before.
  static const longest = Duration(minutes: 5);

  final AudioRecorder _mic;
  final VoiceAudioSession _session;
  final Future<VoiceRecording> Function({
    required String dir,
    required int codebooks,
    required int maxPackets,
    required bool filter,
  })
  _coding;
  VoiceRecording? _recording;
  StreamSubscription<Uint8List>? _audio;
  StreamSubscription<VoiceProgress>? _said;
  Timer? _longest;
  Completer<List<Uint8List>>? _done;

  /// Bumped by [cancel]: a [start] still under way drops what it started.
  int _run = 0;
  bool _starting = false;
  bool _disposed = false;

  /// Where the recording is; null when none is.
  final progress = ValueNotifier<VoiceProgress?>(null);

  /// Whether a recording runs.
  bool get recording => _recording != null;

  /// The note's packet bodies, once the recording ended: none when it was
  /// cancelled or heard no speech; an error when it failed. Null before the
  /// first recording.
  Future<List<Uint8List>>? get done => _done?.future;

  /// Starts a recording with the voice files in [dir]: [codebooks], at most
  /// [maxPackets] data packets, RNNoise's noise [filter] on or off. The
  /// microphone is asked for the first time. Returns why it didn't start,
  /// or null. Throws when the recording's worker can't start.
  Future<VoiceRecordRefused?> start({
    required String dir,
    required int codebooks,
    required int maxPackets,
    bool filter = true,
  }) async {
    if (_recording != null || _starting) throw StateError('already recording');
    final run = ++_run;
    _starting = true;
    var began = false;
    try {
      if (!await _mic.hasPermission()) return VoiceRecordRefused.microphone;
      if (!voiceHasRoom()) return VoiceRecordRefused.memory;
      final r = await _coding(
        dir: dir,
        codebooks: codebooks,
        maxPackets: maxPackets,
        filter: filter,
      );
      if (run != _run) {
        r.cancel();
        return null;
      }
      // a note giving the phone's audio back mustn't land on the take
      await _session.settled;
      if (run != _run) {
        r.cancel();
        return null;
      }
      final Stream<Uint8List> audio;
      try {
        audio = await _mic.startStream(
          const RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: 48000,
            numChannels: 1,
          ),
        );
      } catch (_) {
        r.cancel();
        rethrow;
      }
      // cancelled while the microphone started
      if (run != _run) {
        r.cancel();
        await _quietly(_mic.cancel);
        return null;
      }
      _recording = r;
      final done = _done = Completer<List<Uint8List>>();
      // nobody may be waiting for a failure
      unawaited(done.future.then((_) {}, onError: (_) {}));
      _said = r.progress.listen(
        (p) {
          if (!_disposed) progress.value = p;
          if (p.full || p.left == Duration.zero) unawaited(stop());
        },
        // the worker ended on its own: it failed
        onDone: () {
          if (_recording == r) unawaited(stop());
        },
      );
      _audio = audio.listen(r.add);
      _longest = Timer(longest, () => unawaited(stop()));
      began = true;
      return null;
    } finally {
      _starting = false;
      // a take that didn't start gives back what a note handed it
      if (!began) await _session.afterRecording();
    }
  }

  /// Ends the recording: Mimi codes what is left, and the note's packet
  /// bodies come in [done]. A microphone that doesn't stop cleanly loses
  /// only its last samples.
  Future<void> stop() async {
    final r = _recording;
    final done = _done;
    if (r == null || done == null) return;
    _recording = null;
    _longest?.cancel();
    try {
      // the microphone's last samples, before the stream ends
      final flushed = _audio?.asFuture<void>();
      await _mic.stop();
      await flushed?.timeout(const Duration(seconds: 1), onTimeout: () {});
    } on Object catch (e) {
      appLogger.warn('Microphone did not stop cleanly: $e', tag: 'Voice');
    }
    await _session.afterRecording();
    try {
      done.complete(await r.finish());
    } on Object catch (e) {
      appLogger.warn('Voice note not recorded: $e', tag: 'Voice');
      r.cancel();
      if (!done.isCompleted) done.completeError(e);
    } finally {
      _end();
    }
  }

  /// Drops the recording, or the one still starting: nothing is sent.
  Future<void> cancel() async {
    _run++;
    final r = _recording;
    if (r == null) return;
    _recording = null;
    _longest?.cancel();
    r.cancel();
    if (_done case final done? when !done.isCompleted) done.complete(const []);
    _end();
    await _quietly(_mic.cancel);
    await _session.afterRecording();
  }

  void _end() {
    unawaited(_audio?.cancel());
    unawaited(_said?.cancel());
    _audio = null;
    _said = null;
    if (!_disposed) progress.value = null;
  }

  static Future<void> _quietly(Future<void> Function() step) async {
    try {
      await step();
    } on Object catch (e) {
      appLogger.warn('Microphone: $e', tag: 'Voice');
    }
  }

  Future<void> dispose() async {
    await cancel();
    _disposed = true;
    progress.dispose();
    await _quietly(_mic.dispose);
  }
}
