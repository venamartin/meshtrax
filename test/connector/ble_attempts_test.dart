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
      final tap = attempts.run(radio, tap: true, start: start);

      expect(started, hasLength(1), reason: 'no second attempt');
      expect(attempts.tapped, isTrue, reason: 'the attempt is now the tap\'s');
      started.single.complete();
      await expectLater(launch, completes);
      await expectLater(tap, completes);
    },
  );

  test('the tap gets the attempt\'s failure', () async {
    final launch = attempts.run(radio, tap: false, start: start);
    final tap = attempts.run(radio, tap: true, start: start);
    started.single.completeError(StateError('133'));
    await expectLater(launch, throwsStateError);
    await expectLater(tap, throwsStateError);
  });

  test('another radio starts its own attempt', () {
    attempts.run(radio, tap: false, start: start).ignore();
    attempts.run(other, tap: true, start: start).ignore();
    expect(started, hasLength(2));
    expect(attempts.tapped, isTrue);
  });

  test('once an attempt ends, the next request starts a new one', () async {
    final first = attempts.run(radio, tap: true, start: start);
    started.single.completeError(StateError('133'));
    await expectLater(first, throwsStateError);

    attempts.run(radio, tap: false, start: start).ignore();
    expect(started, hasLength(2));
    expect(attempts.tapped, isFalse, reason: 'a new attempt starts afresh');
  });

  test('a request that isn\'t a tap leaves a tap\'s attempt the user\'s', () {
    attempts.run(radio, tap: true, start: start).ignore();
    attempts.run(radio, tap: false, start: start).ignore();
    expect(started, hasLength(1));
    expect(attempts.tapped, isTrue);
  });
}
