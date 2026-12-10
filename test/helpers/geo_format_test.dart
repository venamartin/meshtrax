import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:meshtrax/helpers/geo_format.dart';
import 'package:meshtrax/models/app_settings.dart';

void main() {
  test('a heading: its compass point and degrees', () {
    expect(GeoFormat.headingText(269.6), 'W 270°');
    expect(GeoFormat.headingText(359.6), 'N 0°');
    expect(GeoFormat.headingText(44), 'NE 44°');
  });

  test('a speed, and its number and unit apart, in knots on the water', () {
    expect(GeoFormat.speedText(12, UnitSystem.imperial), '27 mph');
    expect(GeoFormat.speedText(12, UnitSystem.metric), '43 km/h');
    expect(GeoFormat.speedParts(12, UnitSystem.metric), ('43', 'km/h'));
    expect(GeoFormat.speedParts(12, UnitSystem.imperial, knots: true), (
      '23',
      'kn',
    ));
  });

  test('compass points, including the edges', () {
    expect(GeoFormat.compass8(0), 'N');
    expect(GeoFormat.compass8(22.4), 'N');
    expect(GeoFormat.compass8(22.6), 'NE');
    expect(GeoFormat.compass8(135), 'SE');
    expect(GeoFormat.compass8(-90), 'W');
    expect(GeoFormat.compass8(-135), 'SW');
    expect(GeoFormat.compass8(359), 'N');
    expect(GeoFormat.compass8(337.6), 'N');
  });

  test('distance text, metric and imperial', () {
    expect(GeoFormat.distanceText(850, UnitSystem.metric), '850 m');
    expect(GeoFormat.distanceText(2100, UnitSystem.metric), '2.1 km');
    expect(GeoFormat.distanceText(374200, UnitSystem.metric), '374 km');
    expect(GeoFormat.distanceText(100, UnitSystem.imperial), '328 ft');
    expect(GeoFormat.distanceText(650, UnitSystem.imperial), '0.4 mi');
    expect(GeoFormat.distanceText(20000, UnitSystem.imperial), '12 mi');
  });

  test('a radio with no position reports 0,0', () {
    expect(GeoFormat.isValidPosition(0, 0), isFalse);
    expect(GeoFormat.isValidPosition(null, 15), isFalse);
    expect(GeoFormat.isValidPosition(91, 15), isFalse);
    expect(GeoFormat.isValidPosition(36.9, -121.7), isTrue);
  });

  test('offset from the radio to a point', () {
    // Watsonville to a spot 2 km north-east, and to the ocean off Point
    // Conception (the mock-up's 374 km SW).
    const me = LatLng(36.91, -121.76);
    final near =
        GeoFormat.offset(me, const LatLng(36.923858, -121.745599), UnitSystem.metric);
    expect(near.text, '2.0 km NE');
    final ocean =
        GeoFormat.offset(me, const LatLng(34.234153, -124.227803), UnitSystem.metric);
    expect(ocean.text, endsWith(' SW'));
    expect(ocean.meters, greaterThan(300000));
  });

  group('units read from a message, each into one unit', () {
    test('metres: m, ft, or none', () {
      expect(Units.metres('35m'), 35);
      expect(Units.metres('35 M'), 35);
      expect(Units.metres('-86'), -86);
      expect(Units.metres('115ft'), closeTo(35.05, 0.01));
      expect(Units.metres('3km'), isNull);
      expect(Units.metres('high'), isNull);
    });

    test('speed: km/h, kmh, mph, kn, kt, m/s, ms, or none for km/h', () {
      expect(Units.metresPerSecond('36km/h'), 10);
      expect(Units.metresPerSecond('36kmh'), 10);
      expect(Units.metresPerSecond('36'), 10);
      expect(Units.metresPerSecond('9mph'), closeTo(4.023, 0.001));
      expect(Units.metresPerSecond('8kn'), closeTo(4.116, 0.001));
      expect(Units.metresPerSecond('8KT'), closeTo(4.116, 0.001));
      expect(Units.metresPerSecond('4.2m/s'), 4.2);
      expect(Units.metresPerSecond('4.2ms'), 4.2);
      expect(Units.metresPerSecond('-3km/h'), isNull);
      expect(Units.metresPerSecond('3 furlongs'), isNull);
    });

    test('degrees: 0 to 360, with or without the sign', () {
      expect(Units.degrees('90°'), 90);
      expect(Units.degrees('360'), 0);
      expect(Units.degrees('400'), isNull);
    });

    test('distance: km, m or mi, never without a unit', () {
      expect(Units.distance('10km'), 10000);
      expect(Units.distance('800 m'), 800);
      expect(Units.distance('2mi'), closeTo(3218.7, 0.1));
      expect(Units.distance('10'), isNull);
    });

    test('temperature: C or F', () {
      expect(Units.celsius('14C'), 14);
      expect(Units.celsius('-3 °c'), -3);
      expect(Units.celsius('212F'), closeTo(100, 1e-9));
      expect(Units.celsius('14'), isNull);
    });

    test('pressure: hPa, mb or inHg', () {
      expect(Units.hectopascals('1012hPa'), 1012);
      expect(Units.hectopascals('1012 mb'), 1012);
      expect(Units.hectopascals('29.92inHg'), closeTo(1013.2, 0.1));
      expect(Units.hectopascals('1012'), isNull);
    });

    test('rain and snow: mm, cm or in', () {
      expect(Units.millimetres('15mm'), 15);
      expect(Units.millimetres('30cm'), 300);
      expect(Units.millimetres('1in'), 25.4);
      expect(Units.millimetres('15'), isNull);
    });
  });

  group('values in the reader\'s units', () {
    const metric = UnitSystem.metric, imperial = UnitSystem.imperial;

    test('temperature', () {
      expect(GeoFormat.temperatureText(14, metric), '14°C');
      expect(GeoFormat.temperatureText(14, imperial), '57°F');
      expect(GeoFormat.temperatureText(40, metric, decimals: 1), '40.0°C');
      expect(GeoFormat.temperatureText(40, imperial, decimals: 1), '104.0°F');
    });

    test('pressure', () {
      expect(GeoFormat.pressureText(1012, metric), '1012 hPa');
      expect(GeoFormat.pressureText(1012, imperial), '29.88 inHg');
    });

    test('rain and snow', () {
      expect(GeoFormat.rainText(15, metric), '15 mm');
      expect(GeoFormat.rainText(2.5, metric), '2.5 mm');
      expect(GeoFormat.rainText(15, imperial), '0.59 in');
      expect(GeoFormat.snowText(300, metric), '30 cm');
      expect(GeoFormat.snowText(25, metric), '2.5 cm');
      expect(GeoFormat.snowText(300, imperial), '11.8 in');
    });

    test('a height in tenths for a wave or a tide', () {
      expect(GeoFormat.heightText(1.5, metric), '2 m');
      expect(GeoFormat.heightText(1.5, metric, fine: true), '1.5 m');
      expect(GeoFormat.heightText(12.4, metric, fine: true), '12 m');
      expect(GeoFormat.heightText(1.5, imperial, fine: true), '4.9 ft');
    });

    test('read and written back', () {
      expect(
        GeoFormat.temperatureText(Units.celsius('57F')!, metric),
        '14°C',
      );
      expect(
        GeoFormat.speedText(Units.metresPerSecond('18kmh')!, imperial),
        '11 mph',
      );
      expect(
        GeoFormat.pressureText(Units.hectopascals('29.88inHg')!, metric),
        '1012 hPa',
      );
      expect(GeoFormat.rainText(Units.millimetres('0.59in')!, metric), '15 mm');
      expect(GeoFormat.distanceText(Units.distance('6.3mi')!, metric), '10 km');
    });
  });
}
