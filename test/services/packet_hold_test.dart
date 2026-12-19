import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/packet_hold.dart';

void main() {
  test('the next packet shows once the one before was done with 2 s ago', () {
    fakeAsync((async) {
      final hold = PacketHold();
      final shown = <String>[];
      hold.show('row', () => shown.add('1'));
      expect(shown, ['1'], reason: 'the first shows at once');
      hold.done('row');
      hold.show('row', () => shown.add('2'));
      async.elapse(const Duration(milliseconds: 1999));
      expect(shown, ['1'], reason: 'packet 1 stays a moment');
      async.elapse(const Duration(milliseconds: 1));
      expect(shown, ['1', '2']);
    });
  });

  test('a packet done with within the hold still gets its own moment, in '
      'order', () {
    fakeAsync((async) {
      final hold = PacketHold();
      final shown = <String>[];
      hold.show('row', () => shown.add('1'));
      hold.done('row');
      hold.show('row', () => shown.add('2'));
      hold.show('row', () => shown.add('2 again'));
      hold.done('row');
      hold.show('row', () => shown.add('3'));
      async.elapse(const Duration(seconds: 2));
      expect(shown, ['1', '2', '2 again']);
      async.elapse(const Duration(seconds: 2));
      expect(shown, ['1', '2', '2 again', '3']);
    });
  });

  test('once the gap since a packet was done with is longer, the next shows '
      'at once', () {
    fakeAsync((async) {
      final hold = PacketHold();
      final shown = <String>[];
      hold.show('row', () => shown.add('1'));
      hold.done('row');
      async.elapse(const Duration(seconds: 5));
      hold.show('row', () => shown.add('2'));
      expect(shown, ['1', '2']);
    });
  });

  test('a row that ends shows nothing more, and rows wait on their own', () {
    fakeAsync((async) {
      final hold = PacketHold();
      final shown = <String>[];
      hold.show('a', () => shown.add('a1'));
      hold.done('a');
      hold.show('a', () => shown.add('a2'));
      hold.show('b', () => shown.add('b1'));
      hold.end('a');
      async.elapse(const Duration(seconds: 3));
      expect(shown, ['a1', 'b1']);
    });
  });
}
