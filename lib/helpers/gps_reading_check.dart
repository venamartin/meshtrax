import 'package:latlong2/latlong.dart';

typedef _Reading = ({
  double latitude,
  double longitude,
  double altitude,
  DateTime at,
});

/// Tells a radio's GPS readings that cannot be true. A GPS chip has run
/// away while calling its fix valid (2026-11-30: 4,000 km off and 900 km up
/// in two hours, on a desk), and the radio passes on whatever the chip says.
///
/// A reading is refused when no aircraft could have made it since the last
/// one taken. After that the chip is in doubt: parts of a false run look
/// like a flight, so readings are taken again only once [settledAfter] in a
/// row agree at the pace of a car. The limits were tried on the recording
/// of that night: the run is refused from its first or second reading and
/// never taken again, and the five quiet hours before it are untouched.
class GpsReadingCheck {
  /// The Dead Sea shore is about 430 m below sea level; airliners fly below
  /// 14,000 m.
  static const minAltitudeM = -500.0;
  static const maxAltitudeM = 20000.0;

  /// Faster than an airliner goes, climbs or comes down.
  static const maxSpeedMps = 340.0;
  static const maxClimbMps = 30.0;

  /// What a true reading may be off by between two readings: indoors the
  /// position wanders by a few hundred metres and the altitude by more than
  /// a hundred.
  static const slackM = 1000.0;
  static const altitudeSlackM = 300.0;

  /// While in doubt: 250 km/h, and a climb no road has.
  static const settleSpeedMps = 70.0;
  static const settleClimbMps = 10.0;
  static const settleAltitudeSlackM = 100.0;
  static const settledAfter = 3;

  static const _distance = Distance();

  _Reading? _taken;
  _Reading? _doubted;
  int _settled = 0;

  /// Where the last reading taken was.
  ({double latitude, double longitude})? get taken {
    final t = _taken;
    return t == null ? null : (latitude: t.latitude, longitude: t.longitude);
  }

  /// How many readings in a row were refused; 0 while they are taken.
  int get refused => _refused;
  int _refused = 0;

  /// Why the reading is refused, or null when it is taken.
  String? fault(double latitude, double longitude, double altitude, DateTime at) {
    final reading = (
      latitude: latitude,
      longitude: longitude,
      altitude: altitude,
      at: at,
    );
    final why = _fault(reading);
    if (why == null) {
      _taken = reading;
      _doubted = null;
      _settled = 0;
      _refused = 0;
    } else {
      _refused++;
    }
    return why;
  }

  String? _fault(_Reading r) {
    if (r.altitude < minAltitudeM || r.altitude > maxAltitudeM) {
      _doubted = null;
      _settled = 0;
      return 'altitude ${r.altitude.round()} m';
    }
    if (_refused == 0) {
      final taken = _taken;
      if (taken == null) return null;
      final why = _step(
        taken,
        r,
        maxSpeedMps,
        maxClimbMps,
        altitudeSlackM,
      );
      if (why != null) {
        _doubted = r;
        _settled = 1;
      }
      return why;
    }
    final last = _doubted;
    // A radio whose chip has no fix repeats its last reading, true or not.
    if (last != null &&
        last.latitude == r.latitude &&
        last.longitude == r.longitude &&
        last.altitude == r.altitude) {
      return 'unchanged';
    }
    _doubted = r;
    final why = last == null
        ? null
        : _step(last, r, settleSpeedMps, settleClimbMps, settleAltitudeSlackM);
    if (last == null || why != null) {
      _settled = 1;
      return why ?? 'settling 1 of $settledAfter';
    }
    _settled++;
    return _settled >= settledAfter
        ? null
        : 'settling $_settled of $settledAfter';
  }

  static String? _step(
    _Reading from,
    _Reading to,
    double speedMps,
    double climbMps,
    double altitudeSlack,
  ) {
    final ms = to.at.difference(from.at).inMilliseconds;
    final s = ms < 0 ? 0.0 : ms / 1000;
    final moved = _distance.as(
      LengthUnit.Meter,
      LatLng(from.latitude, from.longitude),
      LatLng(to.latitude, to.longitude),
    );
    if (moved > slackM + speedMps * s) {
      return '${(moved / 1000).toStringAsFixed(1)} km in ${s.round()} s';
    }
    final climbed = (to.altitude - from.altitude).abs();
    if (climbed > altitudeSlack + climbMps * s) {
      return 'altitude changed ${climbed.round()} m in ${s.round()} s';
    }
    return null;
  }
}
