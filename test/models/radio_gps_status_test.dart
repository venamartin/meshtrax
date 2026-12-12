import 'package:flutter_test/flutter_test.dart';

import 'package:meshtrax/helpers/firmware_version.dart';
import 'package:meshtrax/models/radio_gps_status.dart';

// The replies of firmware 1.19's gps commands (CommonGpsPrefs.cpp), as the
// CLI gives them after "> ".
void main() {
  test('a fix now: 3D, satellites from diag', () {
    final s = RadioGpsStatus.parse(
      state: 'on, active, 9 sats 1s ago, continuous',
      fix: 'Fix (9 sat): 36.457001, -116.866001',
      diag:
          'req:1 en:1 ub:5120 ua:0 ok:310 bad:0 na:0 sat:10 fix:1 '
          'fa:812 bc:0 sc:1 fm:3',
    )!;
    expect(s.on, isTrue);
    expect(s.activity, GpsActivity.active);
    expect(s.fix, isTrue);
    expect(s.fixAge, const Duration(seconds: 1));
    expect(s.fixMode, 3);
    expect(s.satellites, 10);
    expect(s.searching, isNull);
    expect(s.period, isNull);
  });

  // MicroNMEALocationProvider.saveFix: a 2D fix now doesn't replace a 3D
  // fix under 5 min old, so the position stays where that one was.
  test("a 2D fix now, with the kept 3D fix's position and age", () {
    final s = RadioGpsStatus.parse(
      state: 'on, active, 7 sats 3m ago, continuous',
      fix: 'Fix (5 sat): 36.457001, -116.866001',
      diag: 'sat:5 fix:1 fm:2',
    )!;
    expect(s.fix, isTrue);
    expect(s.fixMode, 2);
    expect(s.fixAge, const Duration(minutes: 3));
  });

  test('searching after a lost fix', () {
    final s = RadioGpsStatus.parse(
      state: 'on, active, 4 sats 12m ago, continuous',
      fix: 'Fix 12m ago (4 sat), acq 3m: 36.457001, -116.866001',
      diag: 'req:1 en:1 sat:3 fix:0 fa:720000 fm:1',
    )!;
    expect(s.fix, isFalse);
    expect(s.fixAge, const Duration(minutes: 12));
    expect(s.searching, const Duration(minutes: 3));
    expect(s.satellites, 3);
    expect(s.fixMode, isNull);
  });

  test('no fix since the radio started; the docs say "Last fix"', () {
    final none = RadioGpsStatus.parse(
      state: 'on, active, no fix, continuous',
      fix: 'No fix, acq 45s',
    )!;
    expect(none.fix, isFalse);
    expect(none.fixAge, isNull);
    expect(none.searching, const Duration(seconds: 45));
    expect(none.satellites, isNull);

    final last = RadioGpsStatus.parse(
      state: 'on, active, 6 sats 2h ago, continuous',
      fix: 'Last fix 2h ago (6 sat), acq 10s: 1.0, 2.0',
    )!;
    expect(last.fixAge, const Duration(hours: 2));
    expect(last.satellites, 6);
  });

  test('periodic, waiting, the switch on the radio, off', () {
    final waiting = RadioGpsStatus.parse(
      state: 'on, waiting, 8 sats 6m ago, periodic (900s)',
      fix: 'Fix 6m ago (8 sat): 1.0, 2.0',
    )!;
    expect(waiting.activity, GpsActivity.waiting);
    expect(waiting.period, const Duration(minutes: 15));
    expect(waiting.fixAge, const Duration(minutes: 6));

    expect(
      RadioGpsStatus.parse(state: 'on, off(hw), no fix, continuous')!.activity,
      GpsActivity.switchedOff,
    );
    final off = RadioGpsStatus.parse(state: 'off, periodic (60s)')!;
    expect(off.on, isFalse);
    expect(off.period, const Duration(minutes: 1));
  });

  test('not a gps reply', () {
    expect(RadioGpsStatus.parse(state: 'Unknown command'), isNull);
    expect(
      RadioGpsStatus.parse(state: 'Error, gps provider not found'),
      isNull,
    );
  });

  test('firmware versions', () {
    expect(firmwareAtLeast('v1.19.0', 1, 19), isTrue);
    expect(firmwareAtLeast('v1.20.1-abc', 1, 19), isTrue);
    expect(firmwareAtLeast('v2.0.0', 1, 19), isTrue);
    expect(firmwareAtLeast('v1.18.0', 1, 19), isFalse);
    expect(firmwareAtLeast(null, 1, 19), isFalse);
    expect(firmwareAtLeast('custom', 1, 19), isFalse);
  });
}
