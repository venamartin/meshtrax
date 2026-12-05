import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:traxtrex/traxtrex.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/geo_format.dart';
import '../models/trex.dart';
import 'app_settings_service.dart';
import 'notification_service.dart';
import 'trex_store.dart';

/// A waypoint of the followed Trex, in the way it's followed.
typedef TrexNext = ({TrexWaypoint waypoint, double inM});

/// Following a Trex (docs/technical/trex-plan.md, R2): where the radio is
/// on it, how far is done and left, the next waypoint, and a vibration and
/// notification after 30 s more than 100 m off it. While a Trex is
/// followed the radio is asked for its position every 10 s, as while a
/// map shows it.
class TrexFollowService extends ChangeNotifier {
  TrexFollowService({
    required this._store,
    required this._connector,
    required this._settings,
    void Function({
      required String name,
      required String distance,
      required String direction,
      required bool back,
    })?
    alert,
    DateTime Function()? clock,
  }) : _alert = alert ?? _notify,
       _clock = clock ?? DateTime.now;

  final TrexStore _store;
  final MeshCoreConnector _connector;
  final AppSettingsService _settings;
  final void Function({
    required String name,
    required String distance,
    required String direction,
    required bool back,
  })
  _alert;
  final DateTime Function() _clock;

  Trex? _trex;
  var _reversed = false;
  TrexMatcher? _matcher;
  var _watch = OffTrexWatch();
  TrexProgress? _progress;
  ({double lat, double lon})? _lastPosition;
  DateTime? _lastAt;
  var _viewing = false;

  /// Where the radio is on the followed Trex; null before a position.
  TrexProgress? get progress => _progress;

  /// More than 100 m off it for 30 s: warned, and not back yet.
  bool get warnedOff => _watch.warned;

  /// The radio's position is live: connected, its GPS on and fresh. Only
  /// then does the off-Trex warning go; otherwise progress is as last known.
  bool get live =>
      _connector.isConnected &&
      _connector.gpsOn &&
      !_connector.selfPositionMayBeOld;

  bool get connected => _connector.isConnected;
  bool get gpsOn => _connector.gpsOn;

  /// When the radio's position last changed; kept from the last progress
  /// once the radio has gone.
  DateTime? get positionAt => _connector.selfGpsChangedAt ?? _lastAt;

  /// The radio's position the progress is for.
  TrailPoint? get here => _lastPosition;

  var _wasLive = false;
  var _wasConnected = false;

  /// Asks again when the 30 s off the Trex are up, should no new position
  /// come: stopped off it.
  Timer? _offTimer;

  void start() {
    _store.addListener(_onStore);
    _connector.addListener(_onPosition);
    _onStore();
  }

  @override
  void dispose() {
    _store.removeListener(_onStore);
    _connector.removeListener(_onPosition);
    _offTimer?.cancel();
    _setViewing(false);
    super.dispose();
  }

  /// The next waypoint ahead, and how far to it.
  TrexNext? get next {
    final t = _trex, p = _progress;
    if (t == null || p == null) return null;
    TrexNext? best;
    for (final w in t.waypoints) {
      final along = _reversed ? t.lengthM - w.alongM : w.alongM;
      final inM = along - p.alongM;
      if (inM > 10 && (best == null || inM < best.inM)) {
        best = (waypoint: w, inM: inM);
      }
    }
    return best;
  }

  void _onStore() {
    final t = _store.active;
    final reversed = _store.activeReversed;
    if (t?.id == _trex?.id &&
        identical(t?.line, _trex?.line) &&
        reversed == _reversed) {
      _trex = t;
      return;
    }
    _trex = t;
    _reversed = reversed;
    _matcher = t == null ? null : TrexMatcher(t.line, reversed: reversed);
    _watch = OffTrexWatch();
    _offTimer?.cancel();
    _offTimer = null;
    _progress = null;
    _lastPosition = null;
    _lastAt = null;
    _setViewing(t != null);
    _onPosition();
    notifyListeners();
  }

  void _setViewing(bool on) {
    if (on == _viewing) return;
    _viewing = on;
    if (on) {
      _connector.addSelfPositionViewer();
    } else {
      _connector.removeSelfPositionViewer();
    }
  }

  void _onPosition() {
    final matcher = _matcher, t = _trex;
    if (matcher == null || t == null) return;
    final liveNow = live;
    // The bar says so when either changes.
    final liveChanged = liveNow != _wasLive || connected != _wasConnected;
    _wasLive = liveNow;
    _wasConnected = connected;
    final lat = _connector.selfLatitude, lon = _connector.selfLongitude;
    final here = _connector.hasValidLocation(lat, lon)
        ? (lat: lat!, lon: lon!)
        : null;
    final moved = here != null && here != _lastPosition;
    if (moved) {
      _lastPosition = here;
      _lastAt = _connector.selfGpsChangedAt ?? _clock();
      _progress = matcher.match(here);
    }
    final p = _progress;
    _offTimer?.cancel();
    _offTimer = null;
    if (here == null || p == null) {
      if (liveChanged) notifyListeners();
      return;
    }
    // A position typed in, or one that may be old, never warns. Standing
    // still off the Trex does: the same position, asked again when the 30 s
    // are up.
    final now = _clock();
    final alert = liveNow ? _watch.update(p.offM, now) : null;
    if (liveNow) {
      if (_watch.dueIn(now) case final due?) {
        _offTimer = Timer(due, _onPosition);
      }
    }
    if (alert != null && _settings.settings.trexOffWarning) {
      unawaited(HapticFeedback.vibrate());
      _alert(
        name: t.name,
        distance: GeoFormat.distanceText(p.offM, _settings.settings.unitSystem),
        direction: GeoFormat.compass8(trexBearing(here, p.point)),
        back: alert == TrexAlert.backOnTrex,
      );
    }
    if (moved || liveChanged || alert != null) notifyListeners();
  }

  static void _notify({
    required String name,
    required String distance,
    required String direction,
    required bool back,
  }) => unawaited(
    NotificationService().showTrexAlert(
      name: name,
      distance: distance,
      direction: direction,
      back: back,
    ),
  );
}

/// Degrees clockwise from north, from [from] to [to].
double trexBearing(TrailPoint from, TrailPoint to) {
  final dx = (to.lon - from.lon) * cos(from.lat * pi / 180);
  final dy = to.lat - from.lat;
  return (atan2(dx, dy) * 180 / pi + 360) % 360;
}
