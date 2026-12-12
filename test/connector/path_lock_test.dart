import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';

// Review, 2026-12-12: a retry's timer, set inside one route write, ran in
// that write's zone after it was over and skipped the lock while another
// contact's send held it. The end of that send put back the route the
// retry's DM needed, and it went as a standard DM.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a timer set inside a route write waits its turn once that write is '
      'over', () async {
    final c = MeshCoreConnector();
    addTearDown(c.dispose);
    final order = <String>[];
    await c.withPathLock(() async {
      Timer(const Duration(milliseconds: 20), () {
        unawaited(c.withPathLock(() async => order.add('timer')));
      });
    });
    final hold = Completer<void>();
    final second = c.withPathLock(() async {
      order.add('second starts');
      await hold.future;
      order.add('second ends');
    });
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(order, ['second starts'], reason: 'the timer waits for the lock');
    hold.complete();
    await second;
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(order, ['second starts', 'second ends', 'timer']);
  });

  test('a route write inside a route write runs at once', () async {
    final c = MeshCoreConnector();
    addTearDown(c.dispose);
    final order = <String>[];
    await c.withPathLock(() async {
      await c.withPathLock(() async => order.add('inner'));
      order.add('outer');
    });
    expect(order, ['inner', 'outer']);
  });
}
