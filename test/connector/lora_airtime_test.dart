import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';

// A packet's time on air as a MeshCore radio sends it (RadioLib's
// getTimeOnAir, which the firmware's own waits are built on). Field mesh,
// 2026-12-02: 910.525 MHz, 62.5 kHz, SF7, CR 4/5.
void main() {
  int onAir(int bytes, {int sf = 7, int bw = 62500, int cr = 1}) =>
      calculateLoRaAirtime(
          payloadBytes: bytes,
          spreadingFactor: sf,
          bandwidthHz: bw,
          codingRate: cr);

  test('the radio sends a 32-symbol preamble at SF8 and below, 16 above', () {
    expect(radioPreambleSymbols(7), 32);
    expect(radioPreambleSymbols(8), 32);
    expect(radioPreambleSymbols(9), 16);
    expect(radioPreambleSymbols(12), 16);
  });

  // Simulator, 2026-12-02: counted with an 8-symbol preamble, a standard DM
  // came out 124 ms, 49 ms short, and every wait built on it with it.
  test('a standard DM on the field mesh: 173 ms, not 124', () {
    expect(onAir(26), 173);
    expect(calculateLoRaAirtime(
            payloadBytes: 26,
            spreadingFactor: 7,
            bandwidthHz: 62500,
            codingRate: 1,
            preambleSymbols: 8),
        124,
        reason: 'what was counted before');
    expect(onAir(58), 275, reason: 'a MeshTrax DM of 58 bytes');
  });

  test('low data rate optimisation follows how long a symbol lasts', () {
    expect(radioLowDataRate(10, 62500), isTrue, reason: '16.4 ms');
    expect(radioLowDataRate(11, 250000), isFalse, reason: '8.2 ms');
    expect(radioLowDataRate(11, 125000), isTrue, reason: '16.4 ms');
    expect(radioLowDataRate(9, 62500), isFalse, reason: '8.2 ms');
    expect(
        calculateLoRaAirtime(
            payloadBytes: 40,
            spreadingFactor: 10,
            bandwidthHz: 62500,
            codingRate: 1),
        greaterThan(calculateLoRaAirtime(
            payloadBytes: 40,
            spreadingFactor: 10,
            bandwidthHz: 62500,
            codingRate: 1,
            lowDataRateOptimize: false)),
        reason: 'on at SF10, 62.5 kHz: fewer bits a symbol, longer');
  });
}
