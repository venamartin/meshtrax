import 'package:flutter_test/flutter_test.dart';
import 'package:traxvoice_litert/traxvoice_litert.dart';

void main() {
  test('one at a time: the next waits until the turn is given back', () async {
    final order = <String>[];
    final first = await MimiTurn.take();
    final second = MimiTurn.take().then((giveBack) {
      order.add('second');
      return giveBack;
    });
    await pumpEventQueue();
    expect(order, isEmpty, reason: 'the first still has it');
    order.add('first done');
    first();
    first(); // a second give-back does nothing
    (await second)();
    expect(order, ['first done', 'second']);
    // and it is free again
    (await MimiTurn.take().timeout(const Duration(seconds: 1)))();
  });
}
