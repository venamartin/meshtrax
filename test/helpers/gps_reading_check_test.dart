import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/helpers/gps_reading_check.dart';

void main() {
  final start = DateTime(2026, 11, 30, 0, 42);
  late GpsReadingCheck check;
  var minute = 0;

  /// One reading a minute, [northKm] north of the first.
  String? reading(double northKm, double altitude) => check.fault(
    41.83 + northKm / 111.2,
    -71.40,
    altitude,
    start.add(Duration(minutes: minute++)),
  );

  setUp(() {
    check = GpsReadingCheck();
    minute = 0;
  });

  test('an airliner is taken: 900 km/h, climbing 15 m/s to 11,000 m', () {
    var altitude = 30.0;
    for (var i = 0; i < 30; i++) {
      expect(reading(i * 15.0, altitude), isNull);
      if (altitude < 11000) altitude += 900;
    }
    expect(check.refused, 0);
  });

  test('a radio carried with no fix for an hour, then far off, is taken', () {
    expect(reading(0, 30), isNull);
    minute = 60;
    expect(reading(100, 400), isNull);
  });

  // The night of 2026-11-30, as distances: off at up to 117 km/h sinking up
  // to 45 m/s, 15 minutes frozen, then 10 km a minute climbing 100 m/s.
  test('the false run is refused and never taken again', () {
    expect(reading(0, 30), isNull);
    expect(reading(0.02, 120), isNull);
    final run = <String?>[
      reading(0.8, -1140),
      reading(2.4, -3520),
      reading(4.3, -6200),
      reading(6.0, -8120),
      for (var i = 0; i < 15; i++) reading(6.7, -8810),
      for (var i = 1; i <= 120; i++)
        // The radio's altitude wraps at 83,886 m.
        reading(6.7 + i * 10.5, ((-8810 + i * 5900 + 83886) % 167772) - 83886),
    ];
    expect(run, everyElement(isNotNull));
    expect(run.first, 'altitude -1140 m');
  });

  test('after the run, three true readings in a row are taken', () {
    expect(reading(0, 30), isNull);
    expect(reading(0.8, -1140), isNotNull);
    expect(reading(0.01, 31), 'settling 1 of 3');
    expect(reading(0.01, 31), 'unchanged');
    expect(reading(0.02, 33), 'settling 2 of 3');
    expect(reading(0.01, 35), isNull);
    expect(check.refused, 0);
  });
}
