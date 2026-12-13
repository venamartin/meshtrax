import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:traxvoice_litert/traxvoice_litert.dart';

import '../utils/app_logger.dart';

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
  VoiceRecorder({AudioRecorder? mic}) : _mic = mic ?? AudioRecorder();

  /// The longest a recording runs, pauses included, if nothing stopped it
  /// before.
  static const longest = Duration(minutes: 5);

  final AudioRecorder _mic;
  VoiceRecording? _recording;
  StreamSubscription<Uint8List>? _audio;
  StreamSubscription<VoiceProgress>? _said;
  Timer? _longest;
  Completer<List<Uint8List>>? _done;

  /// Where the recording is; null when none is.
  final progress = ValueNotifier<VoiceProgress?>(null);

  /// Whether a recording runs.
  bool get recording => _recording != null;

  /// The note's packet bodies, once the recording ended: none when it was
  /// cancelled or heard no speech. Null before the first recording.
  Future<List<Uint8List>>? get done => _done?.future;

  /// Starts a recording with the voice files in [dir]: [codebooks], at most
  /// [maxPackets] data packets, RNNoise's noise [filter] on or off. The
  /// microphone is asked for the first time. Returns why it didn't start,
  /// or null.
  Future<VoiceRecordRefused?> start({
    required String dir,
    required int codebooks,
    required int maxPackets,
    bool filter = true,
  }) async {
    if (_recording != null) throw StateError('already recording');
    if (!await _mic.hasPermission()) return VoiceRecordRefused.microphone;
    if (!voiceHasRoom()) return VoiceRecordRefused.memory;
    final r = await VoiceRecording.start(
      dir: dir,
      codebooks: codebooks,
      maxPackets: maxPackets,
      filter: filter,
    );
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
    _recording = r;
    _done = Completer<List<Uint8List>>();
    _said = r.progress.listen(
      (p) {
        progress.value = p;
        if (p.full || p.left == Duration.zero) unawaited(stop());
      },
      // the worker ended on its own: it failed
      onDone: () {
        if (_recording == r) unawaited(stop());
      },
    );
    _audio = audio.listen(r.add);
    _longest = Timer(longest, () => unawaited(stop()));
    return null;
  }

  /// Ends the recording: Mimi codes what is left, and the note's packet
  /// bodies come back ([done]).
  Future<List<Uint8List>> stop() async {
    final r = _recording;
    final done = _done;
    if (r == null || done == null) return done?.future ?? Future.value([]);
    _recording = null;
    _longest?.cancel();
    try {
      // the microphone's last samples, before the stream ends
      final flushed = _audio?.asFuture<void>();
      await _mic.stop();
      await flushed?.timeout(const Duration(seconds: 1), onTimeout: () {});
      done.complete(await r.finish());
    } on Object catch (e) {
      appLogger.warn('Voice note not recorded: $e', tag: 'Voice');
      if (!done.isCompleted) done.complete(const []);
    } finally {
      _end();
    }
    return done.future;
  }

  /// Drops the recording: nothing is sent.
  Future<void> cancel() async {
    final r = _recording;
    if (r == null) return;
    _recording = null;
    _longest?.cancel();
    r.cancel();
    _done?.complete(const []);
    _end();
    await _mic.cancel();
  }

  void _end() {
    unawaited(_audio?.cancel());
    unawaited(_said?.cancel());
    _audio = null;
    _said = null;
    progress.value = null;
  }

  Future<void> dispose() async {
    await cancel();
    progress.dispose();
    await _mic.dispose();
  }
}
