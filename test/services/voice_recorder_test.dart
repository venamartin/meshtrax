import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/voice_audio_session.dart';
import 'package:meshtrax/services/voice_recorder.dart';
import 'package:record/record.dart';
import 'package:traxvoice_litert/traxvoice_litert.dart';

/// A microphone that hears nothing, and counts its starts.
class _Mic implements AudioRecorder {
  var allowed = true;
  var starts = 0;
  StreamController<Uint8List>? _sound;

  /// Whether it's hearing now.
  bool get open => _sound != null && !_sound!.isClosed;

  @override
  Future<bool> hasPermission({bool request = true}) async => allowed;
  @override
  Future<Stream<Uint8List>> startStream(RecordConfig config) async {
    starts++;
    return (_sound = StreamController<Uint8List>()).stream;
  }

  @override
  Future<String?> stop() async {
    await _sound?.close();
    return null;
  }

  @override
  Future<void> cancel() async => _sound?.close();
  @override
  Future<void> dispose() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A recording that codes nothing.
class _Coding implements VoiceRecording {
  final _said = StreamController<VoiceProgress>.broadcast();

  @override
  Stream<VoiceProgress> get progress => _said.stream;
  @override
  void add(Uint8List pcm16) {}
  @override
  Future<List<Uint8List>> finish() async => const [];
  @override
  void cancel() {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Mic mic;
  late VoiceRecorder recorder;
  late VoiceAudioSession session;

  /// The phone's audio asked for (true) and given back (false), in order.
  late List<bool> phone;

  /// Holds the phone's answer to giving its audio back, when set.
  Completer<void>? answer;

  /// Whether the microphone was hearing at each giving back: on iOS that
  /// would fail and cut the take.
  late List<bool> hearing;

  setUp(() {
    mic = _Mic();
    phone = [];
    hearing = [];
    answer = null;
    session = VoiceAudioSession(
      platform: (active) async {
        phone.add(active);
        if (!active) hearing.add(mic.open);
        if (!active) await answer?.future;
        return true;
      },
      interruptions: const Stream.empty(),
      unplugged: const Stream.empty(),
    );
    recorder = VoiceRecorder(
      mic: mic,
      session: session,
      coding: ({
        required String dir,
        required int codebooks,
        required int maxPackets,
        required bool filter,
      }) async => _Coding(),
    );
  });

  Future<void> start() async => expect(
    await recorder.start(dir: '/none', codebooks: 2, maxPackets: 5),
    isNull,
  );

  // Owner, 2026-12-13: release the phone's resources after recording. On iOS
  // the microphone leaves the session active, which keeps music quiet.
  test("a take gives the phone's audio back when it stops", () async {
    await start();
    expect(phone, isEmpty, reason: 'nothing to give back while it records');
    await recorder.stop();
    expect(phone, [false]);
    expect(hearing, [false], reason: 'only once the microphone stopped');
  });

  test('a cancelled take gives it back', () async {
    await start();
    await recorder.cancel();
    expect(phone, [false]);
    expect(hearing, [false], reason: 'only once the microphone stopped');
  });

  test(
    'a take refused the microphone gives back what a note handed it',
    () async {
      mic.allowed = false;
      expect(
        await recorder.start(dir: '/none', codebooks: 2, maxPackets: 5),
        VoiceRecordRefused.microphone,
      );
      expect(phone, [false]);
      expect(mic.starts, 0);
    },
  );

  test(
    "the microphone starts only once a note's audio is given back",
    () async {
      await session.take();
      answer = Completer();
      final givingBack = session.giveBack();
      final starting = start();
      await pumpEventQueue();
      expect(mic.starts, 0, reason: 'the note is still giving it back');
      answer!.complete();
      await givingBack;
      await starting;
      expect(mic.starts, 1);
    },
  );

  test(
    'a take cancelled while it waits for the audio opens no microphone',
    () async {
      await session.take();
      answer = Completer();
      unawaited(session.giveBack());
      final starting = recorder.start(
        dir: '/none',
        codebooks: 2,
        maxPackets: 5,
      );
      await pumpEventQueue();
      await recorder.cancel();
      answer!.complete();
      expect(await starting, isNull);
      expect(mic.starts, 0);
      expect(phone, [
        true,
        false,
        false,
      ], reason: "the note's, then the take that didn't start");
    },
  );
}
