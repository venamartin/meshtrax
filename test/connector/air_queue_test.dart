import 'dart:async';
import 'dart:math' as math;

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/air_queue.dart';

void main() {
  late int quietIn;
  late int heard;
  late List<String> said;
  late AirQueue q;

  setUp(() {
    quietIn = 0;
    heard = 0;
    said = [];
    q = AirQueue(
      quietIn: () => Duration(milliseconds: quietIn),
      heard: () => heard,
      airtimeMs: (_) => 100,
      say: said.add,
    )..random = math.Random(1);
  });

  test('quiet air: a turn comes at once, with no spread', () {
    fakeAsync((async) {
      Object? got;
      q.turn(Air.bulk, 50).then((t) => got = t);
      async.flushMicrotasks();
      expect(got, isNotNull);
      expect(said, isEmpty);
    });
  });

  test('the most urgent goes first, the oldest first among equals; one at '
      'a time', () {
    fakeAsync((async) {
      quietIn = 1000;
      final order = <String>[];
      for (final (name, air) in [
        ('photo', Air.bulk),
        ('post', Air.message),
        ('dm', Air.waiting),
        ('ask', Air.waiting),
      ]) {
        q.turn(air, 50).then((t) {
          order.add(name);
          quietIn = 0;
          q.done(t);
        });
      }
      async.elapse(const Duration(seconds: 2));
      expect(order, ['dm', 'ask', 'post', 'photo']);
    });
  });

  test('a packet heard during the wait starts it again; it gives up after '
      'giveUpMs and says so', () {
    fakeAsync((async) {
      quietIn = 3000;
      Object? got;
      q.turn(Air.waiting, 50).then((t) => got = t);
      // A packet heard every second: the air never goes quiet.
      Timer.periodic(const Duration(seconds: 1), (_) => heard++);
      async.elapse(const Duration(milliseconds: 3100));
      expect(got, isNull, reason: 'heard a packet: still waiting');
      async.elapse(Duration(milliseconds: AirQueue.giveUpMs));
      expect(got, isNotNull);
      expect(said.single, contains('still hearing packets: sending anyway'));
    });
  });

  test('a turn given waits for its packet to go, at most goesWithin', () {
    fakeAsync((async) {
      final got = <Object>[];
      q.turn(Air.waiting, 50).then(got.add);
      q.turn(Air.waiting, 50).then(got.add);
      async.flushMicrotasks();
      expect(got, hasLength(1));
      async.elapse(AirQueue.goesWithin);
      expect(got, hasLength(2));
    });
  });
}
