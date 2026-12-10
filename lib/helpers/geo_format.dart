import 'package:latlong2/latlong.dart';

import '../models/app_settings.dart';

/// Distance and direction from one point to another, worded for a label on
/// a card ("2.1 km NE"), and every value a card shows in the user's units.
/// [Units] reads them from a message.
class GeoFormat {
  const GeoFormat._();

  static const _distance = Distance();
  static const _compass = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];

  /// A radio with no position reports 0,0.
  static bool isValidPosition(double? lat, double? lon) {
    if (lat == null || lon == null) return false;
    const epsilon = 1e-6;
    return (lat.abs() > epsilon || lon.abs() > epsilon) &&
        lat.abs() <= 90 &&
        lon.abs() <= 180;
  }

  /// One of the 8 compass points for a bearing in degrees (any range).
  static String compass8(double bearing) {
    final normalized = (bearing % 360 + 360) % 360;
    return _compass[((normalized + 22.5) ~/ 45) % 8];
  }

  /// "850 m", "2.1 km", "374 km"; "0.4 mi", "12 mi" in imperial.
  static String distanceText(double meters, UnitSystem units) {
    if (units == UnitSystem.imperial) {
      final miles = meters / 1609.344;
      if (miles < 0.1) return '${(meters * 3.28084).round()} ft';
      return miles < 10 ? '${miles.toStringAsFixed(1)} mi' : '${miles.round()} mi';
    }
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000;
    return km < 10 ? '${km.toStringAsFixed(1)} km' : '${km.round()} km';
  }

  /// "W 270°": the compass point and the degrees.
  static String headingText(double degrees) =>
      '${compass8(degrees)} ${degrees.round() % 360}°';

  /// "34 m"; "112 ft" in imperial. [fine]: a tenth under 10, for a wave
  /// or a tide ("1.5 m").
  static String heightText(
    double meters,
    UnitSystem units, {
    bool fine = false,
  }) => units == UnitSystem.imperial
      ? '${_short(meters * 3.28084, fine)} ft'
      : '${_short(meters, fine)} m';

  /// "3 mph"; "5 km/h" in metric.
  static String speedText(double metresPerSecond, UnitSystem units) {
    final (number, unit) = speedParts(metresPerSecond, units);
    return '$number $unit';
  }

  /// [speedText]'s number and unit apart, or in knots: ("12", "kn").
  static (String, String) speedParts(
    double metresPerSecond,
    UnitSystem units, {
    bool knots = false,
  }) => knots
      ? ('${(metresPerSecond * 1.943844).round()}', 'kn')
      : units == UnitSystem.imperial
      ? ('${(metresPerSecond * 2.23694).round()}', 'mph')
      : ('${(metresPerSecond * 3.6).round()}', 'km/h');

  /// "14°C"; "57°F" in imperial. [decimals] for a sensor's reading.
  static String temperatureText(
    double celsius,
    UnitSystem units, {
    int decimals = 0,
  }) => units == UnitSystem.imperial
      ? '${(celsius * 9 / 5 + 32).toStringAsFixed(decimals)}°F'
      : '${celsius.toStringAsFixed(decimals)}°C';

  /// "1012 hPa"; "29.88 inHg" in imperial.
  static String pressureText(double hectopascals, UnitSystem units) =>
      units == UnitSystem.imperial
      ? '${(hectopascals / 33.8639).toStringAsFixed(2)} inHg'
      : '${hectopascals.round()} hPa';

  /// Rain: "2.5 mm", "15 mm"; "0.59 in" in imperial.
  static String rainText(double millimetres, UnitSystem units) =>
      units == UnitSystem.imperial
      ? '${(millimetres / 25.4).toStringAsFixed(2)} in'
      : '${_short(millimetres, true)} mm';

  /// Snow: "30 cm", "2.5 cm"; "11.8 in" in imperial.
  static String snowText(double millimetres, UnitSystem units) =>
      units == UnitSystem.imperial
      ? '${(millimetres / 25.4).toStringAsFixed(1)} in'
      : '${_short(millimetres / 10, true)} cm';

  /// Whole, or with [fine] a tenth under 10 unless it is whole.
  static String _short(double v, bool fine) =>
      !fine || v.abs() >= 10 || v == v.roundToDouble()
      ? '${v.round()}'
      : v.toStringAsFixed(1);

  /// How far [to] is from [from], and which way.
  static GeoOffset offset(LatLng from, LatLng to, UnitSystem units) {
    final meters = _distance.as(LengthUnit.Meter, from, to);
    final bearing = _distance.bearing(from, to);
    return GeoOffset(
      meters: meters,
      bearing: bearing,
      text: '${distanceText(meters, units)} ${compass8(bearing)}',
    );
  }
}

class GeoOffset {
  final double meters;

  /// Degrees clockwise from north, -180 to 180.
  final double bearing;

  /// "2.1 km NE".
  final String text;

  const GeoOffset({
    required this.meters,
    required this.bearing,
    required this.text,
  });
}

/// Values as messages carry them ("35m", "15km/h", "14C"), each read into
/// one unit, in any case and with or without a space before the unit. A
/// unit a reader doesn't know gives null, so the value stays as sent.
abstract final class Units {
  static final _number = RegExp(r'^(-?\d+(?:\.\d+)?)\s*(.*)$');

  static (double, String)? _split(String raw) {
    final m = _number.firstMatch(raw.trim().toLowerCase());
    return m == null ? null : (double.parse(m.group(1)!), m.group(2)!);
  }

  /// Metres from m or ft; no unit is metres.
  static double? metres(String raw) => switch (_split(raw)) {
    (final v, '' || 'm') => v,
    (final v, 'ft') => v * 0.3048,
    _ => null,
  };

  /// Degrees clockwise from north, 0 to 360, with or without °.
  static double? degrees(String raw) => switch (_split(raw)) {
    (final v, '' || '°') when v >= 0 && v <= 360 => v % 360,
    _ => null,
  };

  /// Metres a second from km/h or kmh (or no unit), mph, kn or kt, m/s or
  /// ms. Never below 0.
  static double? metresPerSecond(String raw) => switch (_split(raw)) {
    (final v, _) when v < 0 => null,
    (final v, '' || 'km/h' || 'kmh') => v / 3.6,
    (final v, 'mph') => v * 0.44704,
    (final v, 'kn' || 'kt') => v * 0.514444,
    (final v, 'm/s' || 'ms') => v,
    _ => null,
  };

  /// A distance in metres from km, m or mi.
  static double? distance(String raw) => switch (_split(raw)) {
    (final v, 'km') => v * 1000,
    (final v, 'm') => v,
    (final v, 'mi') => v * 1609.344,
    _ => null,
  };

  /// Degrees Celsius from C or F.
  static double? celsius(String raw) => switch (_split(raw)) {
    (final v, 'c' || '°c') => v,
    (final v, 'f' || '°f') => (v - 32) * 5 / 9,
    _ => null,
  };

  /// Hectopascals from hPa, mb or inHg.
  static double? hectopascals(String raw) => switch (_split(raw)) {
    (final v, 'hpa' || 'mb') => v,
    (final v, 'inhg') => v * 33.8639,
    _ => null,
  };

  /// Millimetres of rain or snow from mm, cm or in.
  static double? millimetres(String raw) => switch (_split(raw)) {
    (final v, 'mm') => v,
    (final v, 'cm') => v * 10,
    (final v, 'in') => v * 25.4,
    _ => null,
  };
}
