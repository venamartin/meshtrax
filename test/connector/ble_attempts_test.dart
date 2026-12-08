import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/ble_attempts.dart';

void main() {
  const radio = 'C5:19:38:93:C0:D5';
  const other = '90:70:69:85:22:E5';

  late BleAttempts attempts;
  late List<Completer<void>> started;

  Future<void> start() {
    final c = Completer<void>();
    started.add(c);
    return c.future;
  }

  setUp(() {
    attempts = BleAttempts();
    started = [];
  });

  // The owner's phone, 2026-12-08: the launch auto-connect was at work when
  // a tap started a second attempt, and both failed with 133.
  test(
    'a tap on the radio already being connected waits for that attempt',
    () async {
      final launch = attempts.run(radio, tap: false, start: start);
      expect(attempts.tappedFor(radio), isFalse);
      final tap = attempts.run(radio, tap: true, start: start);

      expect(started, hasLength(1), reason: 'no second attempt');
      expect(attempts.tappedFor(radio), isTrue, reason: 'now the tap\'s');
      started.single.complete();
      await expectLater(launch, completes);
      await expectLater(tap, completes);
      expect(attempts.running, isFalse);
    },
  );

  test('the tap gets the attempt\'s failure', () async {
    final launch = attempts.run(radio, tap: false, start: start);
    final tap = attempts.run(radio, tap: true, start: start);
    started.single.completeError(StateError('133'));
    await expectLater(launch, throwsStateError);
    await expectLater(tap, throwsStateError);
  });

  test('another radio starts its own, and only it is the tap\'s', () {
    attempts.run(radio, tap: false, start: start).ignore();
    attempts.run(other, tap: true, start: start).ignore();
    expect(started, hasLength(2));
    expect(attempts.tappedFor(other), isTrue);
    // The first attempt must not ask to pair a radio nobody tapped.
    expect(attempts.tappedFor(radio), isFalse);
  });

  test('once an attempt ends, the next request starts a new one', () async {
    final first = attempts.run(radio, tap: true, start: start);
    started.single.completeError(StateError('133'));
    await expectLater(first, throwsStateError);

    attempts.run(radio, tap: false, start: start).ignore();
    expect(started, hasLength(2));
    expect(attempts.tappedFor(radio), isFalse, reason: 'it starts afresh');
  });

  test('a request that isn\'t a tap leaves a tap\'s attempt the user\'s', () {
    attempts.run(radio, tap: true, start: start).ignore();
    attempts.run(radio, tap: false, start: start).ignore();
    expect(started, hasLength(1));
    expect(attempts.tappedFor(radio), isTrue);
  });

  test('a cancelled attempt is forgotten: the next tap starts afresh', () {
    attempts.run(radio, tap: false, start: start).ignore();
    attempts.forget();
    expect(attempts.runningFor(radio), isFalse);
    attempts.run(radio, tap: true, start: start).ignore();
    expect(started, hasLength(2));
    expect(attempts.tappedFor(radio), isTrue);

    // What is left of the first ends later: the new one stays.
    started.first.complete();
    expect(attempts.runningFor(radio), isTrue);
  });

  test('one radio, whatever the case of its id', () {
    attempts.run(radio, tap: false, start: start).ignore();
    attempts.run(radio.toLowerCase(), tap: true, start: start).ignore();
    expect(started, hasLength(1));
    expect(attempts.tappedFor(radio.toLowerCase()), isTrue);
  });
}
