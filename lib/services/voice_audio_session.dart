import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';

import '../utils/app_logger.dart';

/// Who holds the phone's audio through [VoiceAudioSession].
enum _Holder { none, note, recording }

/// The phone's audio for voice notes: a note takes it as it starts and gives
/// it back when it ends, and a recording gives it back when it ends, so music
/// a note paused plays on (docs/technical/voice-plan.md).
///
/// On Android a note asks for transient focus: other apps pause and resume
/// after it, where permanent focus tells them to stop for good. On iOS a note
/// plays as spoken audio, and other apps are told they may resume when it's
/// given back. Elsewhere it does nothing. Changes go one at a time, in the
/// order asked for.
class VoiceAudioSession {
  /// [platform] makes the session active or not and says whether that
  /// worked; [interruptions] says when something else (a call) takes the
  /// phone's audio (true) and gives it back (false); [unplugged] fires when
  /// headphones go.
  VoiceAudioSession({
    Future<bool> Function(bool active)? platform,
    Stream<bool>? interruptions,
    Stream<void>? unplugged,
  }) : _platform = platform ?? _audioSession,
       unplugged =
           unplugged ??
           (_phone
               ? Stream.fromFuture(AudioSession.instance)
                     .asyncExpand((s) => s.becomingNoisyEventStream)
                     .asBroadcastStream()
               : const Stream<void>.empty()) {
    (interruptions ??
            (_phone
                ? Stream.fromFuture(AudioSession.instance).asyncExpand(
                    (s) => s.interruptionEventStream.map((e) => e.begin),
                  )
                : const Stream<bool>.empty()))
        .listen((begun) => _interrupted = begun);
  }

  /// The one voice notes use.
  static final shared = VoiceAudioSession();

  final Future<bool> Function(bool active) _platform;

  /// Headphones went: a note playing in them stops.
  final Stream<void> unplugged;

  Future<void> _queue = Future<void>.value();

  /// Changes asked for and not done yet.
  int _busy = 0;

  _Holder _holder = _Holder.none;

  /// Something else took the phone's audio since it was last asked for.
  bool _interrupted = false;

  /// Takes the phone's audio for a note. False when the phone won't give it,
  /// as during a call.
  Future<bool> take() => _next(() async {
    // after a call took it, audio_session would take its old request as
    // still granted (AndroidAudioManager.requestAudioFocus): ask again
    if (_interrupted) {
      _interrupted = false;
      await _platform(false);
    }
    final ok = await _platform(true);
    _holder = ok ? _Holder.note : _Holder.none;
    // a refused request is kept too, and the next would pass unasked
    if (!ok) await _platform(false);
    return ok;
  });

  /// Gives the phone's audio back after a note, if one took it.
  Future<void> giveBack() {
    if (_busy == 0 && _holder != _Holder.note) return Future<void>.value();
    return _next(() async {
      if (_holder != _Holder.note) return;
      _holder = _Holder.none;
      await _platform(false);
    });
  }

  /// A recording starts as a note stops: it keeps the phone's audio the note
  /// had, so music the note paused doesn't play into the microphone.
  Future<void> handOver() {
    if (_busy == 0 && _holder != _Holder.note) return Future<void>.value();
    return _next(() async {
      if (_holder == _Holder.note) _holder = _Holder.recording;
    });
  }

  /// Gives the phone's audio back after a recording, or one that didn't
  /// start: on iOS the microphone leaves the session active, which keeps
  /// other apps quiet. A note that took it since keeps it.
  Future<void> afterRecording() => _next(() async {
    if (_holder == _Holder.note) return;
    _holder = _Holder.none;
    _interrupted = false;
    await _platform(false);
  });

  /// Done once every change asked for so far is.
  Future<void> get settled => _busy == 0 ? Future<void>.value() : _queue;

  Future<T> _next<T>(Future<T> Function() step) {
    _busy++;
    final done = _queue.then((_) => step()).whenComplete(() => _busy--);
    _queue = done.then((_) {}, onError: (_) {});
    return done;
  }
}

/// Spoken audio, other apps pausing for it and told to resume after it.
final _voiceNotes = AudioSessionConfiguration.speech().copyWith(
  androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransient,
  avAudioSessionSetActiveOptions:
      AVAudioSessionSetActiveOptions.notifyOthersOnDeactivation,
);

bool get _phone => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

Future<bool> _audioSession(bool active) async {
  if (!_phone) return true;
  // a plugin that never answers mustn't hold up the next note or take; one
  // that answers late makes no change after the wait ended
  var late = false;
  try {
    return await () async {
      final session = await AudioSession.instance;
      // every time: a recording sets iOS's category to its own
      await session.configure(_voiceNotes);
      if (late) return !active;
      return session.setActive(active);
    }().timeout(const Duration(seconds: 5));
  } on Object catch (e) {
    late = true;
    appLogger.warn(
      'Phone audio ${active ? 'not taken' : 'not given back'}: $e',
      tag: 'Voice',
    );
    return !active;
  }
}
