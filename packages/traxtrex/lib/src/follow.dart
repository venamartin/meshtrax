import 'dart:math';

import 'package:traxshare/traxshare.dart' show TrailPoint;

import 'line.dart';

/// Where someone is on the Trex they follow, in the way they follow it.
class TrexProgress {
  const TrexProgress({
    required this.alongM,
    required this.offM,
    required this.lengthM,
    required this.point,
  });

  /// The nearest point of the Trex: where to head back to when off it.
  final TrailPoint point;

  /// Metres done: along the line to its point nearest them.
  final double alongM;

  /// Metres from that point.
  final double offM;
  final double lengthM;

  double get leftM => max(0, lengthM - alongM);
}

/// Matches positions to a Trex as they come, in the way it's followed:
/// [reversed] runs from its end. Each match looks near the last one first,
/// up to [aheadM] on and [behindM] back, and keeps going forward unless
/// the way back is clearly nearer. So a switchback, a loop or an
/// out-and-back on one road doesn't jump to where the line passes close
/// again.
class TrexMatcher {
  TrexMatcher(
    TrexLine line, {
    this.reversed = false,
    this.onTrexM = 100,
    this.behindM = 100,
    this.aheadM = 2000,
  }) : line = reversed ? line.reversed() : line;

  /// The line in the way it's followed.
  final TrexLine line;
  final bool reversed;

  /// Nearer than this, a position is on the Trex and moves the match on.
  final double onTrexM;
  final double behindM;
  final double aheadM;
  double? _lastAlongM;

  /// How much nearer the way back must be to take it.
  static const _clearlyNearerM = 25.0;

  TrexProgress match(TrailPoint p) {
    TrexSpot? spot;
    if (_lastAlongM case final last?) {
      final ahead = line.nearest(p, fromM: last, toM: last + aheadM);
      final behind = line.nearest(p, fromM: last - behindM, toM: last);
      final near = behind.offM + _clearlyNearerM < ahead.offM ? behind : ahead;
      if (near.offM <= onTrexM) spot = near;
    }
    spot ??= line.nearest(p);
    if (spot.offM <= onTrexM) _lastAlongM = spot.alongM;
    return TrexProgress(
      alongM: spot.alongM,
      offM: spot.offM,
      lengthM: line.lengthM,
      point: spot.point,
    );
  }
}

/// What the off-Trex warning says.
enum TrexAlert { offTrex, backOnTrex }

/// Says when someone has been more than [offM] from the Trex for [after],
/// and when they're back within [backM] (nearer, so a position wavering
/// at the edge doesn't warn again and again). Only once they have been on
/// it: on the way to its start, they aren't off it.
class OffTrexWatch {
  OffTrexWatch({
    this.offM = 100,
    this.backM = 75,
    this.after = const Duration(seconds: 30),
  });

  final double offM;
  final double backM;
  final Duration after;
  DateTime? _offSince;
  var _warned = false;
  var _beenOn = false;

  /// Off the Trex long enough to have been warned.
  bool get warned => _warned;

  /// How long until [update] warns if they stay off it; null when it isn't
  /// counting. Time alone brings the warning, so whoever stands still off
  /// the Trex is asked again then.
  Duration? dueIn(DateTime now) =>
      _warned || _offSince == null ? null : after - now.difference(_offSince!);

  TrexAlert? update(double metresOff, DateTime now) {
    if (metresOff <= offM) _beenOn = true;
    if (!_beenOn) return null;
    if (metresOff <= backM || (!_warned && metresOff <= offM)) {
      _offSince = null;
      if (_warned) {
        _warned = false;
        return TrexAlert.backOnTrex;
      }
      return null;
    }
    if (_warned) return null;
    if (metresOff <= offM) return null;
    _offSince ??= now;
    if (now.difference(_offSince!) >= after) {
      _warned = true;
      return TrexAlert.offTrex;
    }
    return null;
  }
}
