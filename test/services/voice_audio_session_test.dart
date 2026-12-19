import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/voice_audio_session.dart';

void main() {
  test('changes go one at a time, in the order asked for', () async {
    final calls = <String>[];
    final gate = Completer<void>();
    final session = VoiceAudioSession(
      platform: (active) async {
        calls.add('start $active');
        if (active) await gate.future;
        calls.add('end $active');
        return true;
      },
      interruptions: const Stream.empty(),
      unplugged: const Stream.empty(),
    );
    final taking = session.take();
    final givingBack = session.giveBack();
    await pumpEventQueue();
    expect(calls, ['start true'], reason: 'giving back waits for taking');
    gate.complete();
    expect(await taking, isTrue);
    await givingBack;
    expect(calls, ['start true', 'end true', 'start false', 'end false']);
  });

  test('after a call took it, the next note asks the phone again', () async {
    final calls = <bool>[];
    final interruptions = StreamController<bool>();
    final session = VoiceAudioSession(
      platform: (active) async {
        calls.add(active);
        return true;
      },
      interruptions: interruptions.stream,
      unplugged: const Stream.empty(),
    );
    await session.take();
    interruptions.add(true);
    await pumpEventQueue();
    expect(await session.take(), isTrue);
    expect(calls, [true, false, true], reason: 'not the old request');
    await session.take();
    expect(calls, [true, false, true, true]);
  });

  test('a note that took it after a recording keeps it', () async {
    final calls = <bool>[];
    final session = VoiceAudioSession(
      platform: (active) async {
        calls.add(active);
        return true;
      },
      interruptions: const Stream.empty(),
      unplugged: const Stream.empty(),
    );
    await session.take();
    await session.afterRecording();
    expect(calls, [true]);
    await session.giveBack();
    expect(calls, [true, false]);
  });

  test('a recording always gives it back; settled waits for that', () async {
    final calls = <bool>[];
    final session = VoiceAudioSession(
      platform: (active) async {
        await pumpEventQueue();
        calls.add(active);
        return true;
      },
      interruptions: const Stream.empty(),
      unplugged: const Stream.empty(),
    );
    unawaited(session.afterRecording());
    await session.settled;
    expect(calls, [false]);
  });
}
