import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/timeout_helper.dart';

/// Bench radio reference point: SF7 / 62.5 kHz / max-size frame
/// -> airtime 564 ms. All expectations below follow from the formulas at
/// that airtime so a constant change shows up as a value change here.
const int _airtime = 564;

void main() {
  group('echoWaitMs (a repeater\'s copy of my own flood)', () {
    test('two CAD stalls plus airtime × (2 + 5 × 0.5), floored and capped',
        () {
      // 8000 + 564 × 4.5 = 10538
      expect(TimeoutHelper.echoWaitMs(_airtime, 60000), 10538);
      // A fast preset: 8000 + 100 × 4.5 = 8450 → the 10 s floor.
      expect(TimeoutHelper.echoWaitMs(100, 60000), 10000);
      // A slow preset: 8000 + 2400 × 4.5 = 18800.
      expect(TimeoutHelper.echoWaitMs(2400, 60000), 18800);
      // Never past the attempt's own ACK wait.
      expect(TimeoutHelper.echoWaitMs(2400, 12000), 12000);
      expect(TimeoutHelper.echoWaitMs(100, 6000), 6000);
    });
  });

  group('sendLegMs (firmware send bound)', () {
    test('matches the firmware formula the connector used inline', () {
      // 500 + (airtime*6 + 250) * (hops+1)
      expect(TimeoutHelper.sendLegMs(_airtime, 0), 4134);
      expect(TimeoutHelper.sendLegMs(_airtime, 1), 7768);
      expect(TimeoutHelper.sendLegMs(_airtime, 3), 15036);
    });
  });

  group('roundTripMs (realistic one-shot budget)', () {
    test('two transit legs + reply delay + one CAD stall', () {
      // 2*(hops+1)*(airtime+250) + 600 + 4000
      expect(TimeoutHelper.roundTripMs(_airtime, 0), 6228);
      expect(TimeoutHelper.roundTripMs(_airtime, 1), 7856);
      expect(TimeoutHelper.roundTripMs(_airtime, 2), 9484);
      expect(TimeoutHelper.roundTripMs(_airtime, 4), 12740);
    });

    test('sits well under the tripled send bound it replaced', () {
      // The ~24 s CLI wait at one hop was sendLegMs * 3.
      for (var hops = 0; hops <= 8; hops++) {
        expect(
          TimeoutHelper.roundTripMs(_airtime, hops),
          lessThan(TimeoutHelper.sendLegMs(_airtime, hops) * 3),
          reason: 'hops=$hops',
        );
      }
    });
  });

  group('attemptMs', () {
    test('single attempt: base untripled, floored, capped', () {
      expect(TimeoutHelper.attemptMs(9484, 0, 1), 9484);
      expect(TimeoutHelper.attemptMs(100, 0, 1), TimeoutHelper.minAttemptMs);
      expect(TimeoutHelper.attemptMs(90000, 0, 1), TimeoutHelper.maxMs);
    });

    test('ladder: scales, final rung generous but capped at 60 s', () {
      expect(TimeoutHelper.attemptMs(9484, 0, 3), 9484);
      expect(TimeoutHelper.attemptMs(9484, 1, 3), 18968);
      expect(TimeoutHelper.attemptMs(9484, 2, 3), 28452);
      expect(TimeoutHelper.attemptMs(60000, 2, 3), TimeoutHelper.maxMs);
    });
  });

  group('the wait for RESP_CODE_SENT', () {
    test('a copy that may be held back waits that much longer', () {
      expect(TimeoutHelper.preSentTimeoutMs(0), 15000);
      expect(TimeoutHelper.maxSendHoldMs, 15000);
      expect(TimeoutHelper.preSentTimeoutMs(TimeoutHelper.maxSendHoldMs), 30000);
    });
  });

  // Owner, 2026-11-28: today's wait plus the ACK's way back. A MeshTrax
  // ACK is built by the other phone and is a long packet; in the field one
  // came 100 ms after its try was given up.
  group('the wait for a MeshTrax ACK', () {
    test('adds the phone\x27s turn and the ACK\x27s airtime on each leg back', () {
      expect(TimeoutHelper.meshTraxAckExtraMs(257, 0), 600 + 257);
      expect(TimeoutHelper.meshTraxAckExtraMs(257, 3), 600 + 4 * 257);
      expect(TimeoutHelper.meshTraxAckExtraMs(257, 8), 600 + 9 * 257);
    });
  });

  // Field, 2026-12-01: SF7, 62.5 kHz; the radio suggested 2572 ms for one
  // code and 4884 ms for three (1-byte codes).
  group('the wait for a trace\'s answer', () {
    test('the airtime comes back out of the radio\'s wait', () {
      expect(TimeoutHelper.airtimeFromDirectWaitMs(2572, 1), 131);
      expect(TimeoutHelper.airtimeFromDirectWaitMs(4884, 3), 141);
      expect(TimeoutHelper.airtimeFromDirectWaitMs(100, 1), 0);
    });

    test('covers every answer of the field test, the slowest 3.4 s', () {
      expect(TimeoutHelper.traceTryMs(2572, 1), 5155);
      expect(TimeoutHelper.traceTryMs(4884, 3), 5910);
    });

    test('never shorter than the radio\'s wait', () {
      expect(TimeoutHelper.traceTryMs(7472, 5), 7472);
    });

    test('a longer stall seen makes it longer', () {
      expect(
        TimeoutHelper.traceTryMs(2572, 1, stallMs: 9000),
        5155 - TimeoutHelper.cadCeilingMs + 9000,
      );
    });
  });
}
