
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_graph/path_graph.dart';

import '../helpers/path_helper.dart';
import '../models/contact.dart';

/// One repeater picked for a trace, and where the map shows it.
class PathTraceStop {
  final Contact contact;

  /// Where it was tapped, when its place on the map is a guess.
  final LatLng? guessed;

  const PathTraceStop(this.contact, {this.guessed});

  LatLng? get position =>
      guessed ??
      (contact.latitude != null && contact.longitude != null
          ? LatLng(contact.latitude!, contact.longitude!)
          : null);
}

/// The way Pathfinder suggests to a repeater: out to it, and back from it
/// when a way back is known (else the way out reversed).
class PathTracePlan {
  final Uint8List out;
  final Uint8List? back;

  /// The width Pathfinder's codes are written at.
  final int width;

  const PathTracePlan(this.out, this.back, this.width);

  /// Out and back as one path to trace.
  Uint8List get roundTrip =>
      PathHelper.outAndBackPath(out, back, stride: width);

  static List<String> _codes(Uint8List path, int width) => [
        for (final hop in PathHelper.getHops(path, stride: width))
          PathHelper.hopHex(hop),
      ];

  /// The repeaters on the way out, the last being where the trace goes.
  List<String> get outHops => _codes(out, width);

  /// The repeaters on the way back after that one.
  List<String> get backHops => back == null
      ? outHops.reversed.skip(1).toList()
      : _codes(back!, width).skip(1).toList();
}

/// A path trace being put together on the map (owner, 2026-11-29: "Tap the
/// destination; the way is filled in"). One tap on a repeater names where
/// the trace goes; with Pathfinder running and a route to it known, the
/// way out and back is Pathfinder's. Otherwise, or once the user chooses
/// the way themselves, each tap adds the next repeater of the way.
class PathTraceSession extends ChangeNotifier {
  PathTraceSession({
    required this.radioWidth,
    required this.graphOf,
  });

  /// The width this radio writes repeater codes at: a way the user taps is
  /// traced at it.
  final int radioWidth;
  /// Pathfinder's graph while it runs, else null.
  final PathGraph? Function() graphOf;

  final List<PathTraceStop> _picked = [];
  bool _ownWay = false;
  bool _backSameWay = true;

  /// The repeaters tapped, in order. With Pathfinder's way in use there is
  /// one: where the trace goes.
  List<PathTraceStop> get picked => List.unmodifiable(_picked);

  /// The user is choosing the way; Pathfinder's is not used.
  bool get ownWay => _ownWay;

  /// A way the user chose comes back over the same repeaters.
  bool get backSameWay => _backSameWay;

  bool get pathfinderRuns => graphOf() != null;

  /// Pathfinder's way to the one repeater picked, when it is in use and
  /// has one.
  PathTracePlan? get plan {
    if (_ownWay || _picked.length != 1) return null;
    return _planFor(_picked.single.contact);
  }

  PathTracePlan? _planFor(Contact repeater) {
    final graph = graphOf();
    if (graph == null) return null;
    final width = graph.hashWidthBytes;
    final hash = PathHelper.hopHex(
      PathHelper.pubKeyPrefix(repeater.publicKey, stride: width),
    );
    final out = graph.findPathToRepeater(hash);
    if (out is! RouteResult) return null;
    final back = graph.findReturnPathFromRepeater(hash);
    return PathTracePlan(
      out.pathBytes,
      back is RouteResult ? back.pathBytes : null,
      width,
    );
  }

  /// A repeater tapped on the map. While Pathfinder's way is in use it is
  /// where the trace goes, in place of the one before; a repeater
  /// Pathfinder has no way to starts a way of the user's own.
  void tap(Contact repeater, {LatLng? guessed}) {
    final stop = PathTraceStop(repeater, guessed: guessed);
    if (!_ownWay) {
      if (_planFor(repeater) != null) {
        _picked
          ..clear()
          ..add(stop);
        notifyListeners();
        return;
      }
      // No way of Pathfinder's to it: the taps are the way from here on.
      _ownWay = true;
    }
    _picked.add(stop);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _picked.length) return;
    _picked.removeAt(index);
    notifyListeners();
  }

  /// From Pathfinder's way to one tapped by hand, starting with the
  /// repeater already picked.
  void chooseOwnWay() {
    if (_ownWay) return;
    _ownWay = true;
    notifyListeners();
  }

  /// Back to Pathfinder's way, to the last repeater tapped. False, and
  /// nothing changes, when Pathfinder has no way to it.
  bool letPathfinderChoose() {
    if (_picked.isEmpty || _planFor(_picked.last.contact) == null) {
      return false;
    }
    final to = _picked.last;
    _picked
      ..clear()
      ..add(to);
    _ownWay = false;
    notifyListeners();
    return true;
  }

  set backSameWay(bool value) {
    if (value == _backSameWay) return;
    _backSameWay = value;
    notifyListeners();
  }

  /// The way the user tapped, as the codes a trace carries.
  Uint8List get ownPath => Uint8List.fromList([
        for (final stop in _picked)
          ...PathHelper.pubKeyPrefix(stop.contact.publicKey,
              stride: radioWidth),
      ]);

  /// Whether there is a trace to send.
  bool get ready => plan != null || (_ownWay && _picked.isNotEmpty);

  /// Guessed places of the picked repeaters, by public key.
  Map<String, LatLng> get guesses => {
        for (final stop in _picked)
          if (stop.guessed != null) stop.contact.publicKeyHex: stop.guessed!,
      };
}
