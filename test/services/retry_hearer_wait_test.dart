import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/services/message_retry_service.dart';

// A photo's packet no repeater or observer heard waits, as a DM does, for a
// repeater heard hearing this radio (field, 2026-12-02). The radio asks who
// hears it on one clock for both: once a minute at most.
void main() {
  var now = DateTime(2026, 12, 3, 12);
  var othersWait = false;
  var discovers = 0;
  var woken = 0;
  late MessageRetryService svc;

  setUp(() {
    now = DateTime(2026, 12, 3, 12);
    othersWait = false;
    discovers = 0;
    woken = 0;
    svc = MessageRetryService(clock: () => now)
      ..initialize(RetryServiceConfig(
        sendMessage: (_, _, _, _) async {},
        addMessage: (_, _) {},
        updateMessage: (_) {},
        askWhoHearsMe: () => discovers++,
        othersWaitForHearer: () => othersWait,
        onHeardByRepeater: () => woken++,
      ));
  });

  test('with nothing waiting, a repeater heard asks nothing', () {
    svc.noteRepeaterHeard();
    expect(discovers, 0);
  });

  test('while something else waits, a repeater heard asks who hears this '
      'radio, once a minute at most', () {
    othersWait = true;
    svc.noteRepeaterHeard();
    svc.noteRepeaterHeard();
    expect(discovers, 1);
    now = now.add(const Duration(seconds: 59));
    svc.noteRepeaterHeard();
    expect(discovers, 1);
    now = now.add(const Duration(seconds: 2));
    svc.noteRepeaterHeard();
    expect(discovers, 2);
  });

  test('an ask straight away keeps the same clock, and says whether it '
      'asked', () {
    expect(svc.askWhoHearsMe(), isTrue);
    expect(discovers, 1);
    othersWait = true;
    svc.noteRepeaterHeard();
    expect(svc.askWhoHearsMe(), isFalse,
        reason: 'held: asked under a minute ago');
    expect(discovers, 1);
    now = now.add(MessageRetryService.askPace);
    expect(svc.askWhoHearsMe(), isTrue);
    expect(discovers, 2);
  });

  test('a repeater heard hearing this radio tells whatever else waits', () {
    svc.noteHeardByRepeater();
    expect(woken, 1);
  });
}
