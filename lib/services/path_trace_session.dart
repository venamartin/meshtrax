
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_graph/path_graph.dart';

import '../helpers/path_helper.dart';
import '../models/contact.dart';
import 'path_trace_run.dart';

/// One repeater picked for a trace, and where the map shows it.
class PathTraceStop {
  /// The repeater tapped or chosen, or null for a code typed that no one
  /// contact has.
  final Contact? contact;

  /// Its code at the radio's width, in hex: what the trace carries.
  final String code;

  /// Where it was tapped, when its place on the map is a guess.
  final LatLng? guessed;

  const PathTraceStop(this.contact, this.code, {this.guessed});

  LatLng? get position =>
      guessed ??
      (contact?.latitude != null && contact?.longitude != null
          ? LatLng(contact!.latitude!, contact!.longitude!)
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

/// Pathfinder's ways to one repeater: up to three out to it and up to three
/// back from it, each in Pathfinder's order, best first. No ways back when
/// none is known: the way back is then the way out reversed.
typedef _Ways = ({List<RouteResult> out, List<RouteResult>? back, int width});

/// One of Pathfinder's ways as the sheet lists it (owner, 2026-12-18: the
/// numbers alone made it "hard to tell what is changing"): the repeaters
/// between this radio and where the trace goes, and how likely Pathfinder
/// rates it, as its own screen does.
typedef PathfinderWay = ({List<String> between, double chance});

/// A path trace being put together on the map (owner, 2026-11-29: "Tap the
/// destination; the way is filled in"). One tap on a node names where the
/// trace goes; with Pathfinder running and a route to it known, the way
/// out and back is Pathfinder's. Otherwise, or once the user chooses the
/// way themselves, each tap adds the next node of the way.
///
/// A trace is passed on by any node that forwards packets: a repeater, and
/// a room server or sensor whose owner turned forwarding on
/// (Mesh.cpp:58; simple_room_server MyMesh.cpp:299-300, off by default
/// :660). So any node but a chat contact may be tapped.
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

  // The user chose to pick the way, rather than Pathfinder having none.
  bool _chosen = false;
  bool _backSameWay = true;
  PathTracePlan? _plan;
  _Ways? _ways;
  int _outPick = 0;
  int _backPick = 0;
  bool _wayPicked = false;
  Contact? _noWayTo;

  /// The nodes tapped, in order. With Pathfinder's way in use there is
  /// one: where the trace goes.
  List<PathTraceStop> get picked => List.unmodifiable(_picked);

  /// The user picks the way, by taps and typed codes; Pathfinder's is not
  /// used. Always so while Pathfinder isn't running.
  bool get ownWay => _ownWay || (_plan == null && !pathfinderRuns);

  /// A way the user chose comes back over the same repeaters.
  bool get backSameWay => _backSameWay;

  bool get pathfinderRuns => graphOf() != null;

  /// Pathfinder's way to the one node picked, when it is in use: the way
  /// out and the way back picked of its ways ([outWays], [backWays]).
  /// Worked out when the node is tapped and kept: what is shown is what is
  /// sent, also when Pathfinder learns more or stops in the meantime.
  PathTracePlan? get plan => _plan;

  /// How many ways out Pathfinder knows to the node picked (up to three),
  /// and which of them the trace goes by.
  int get outWays => _ways?.out.length ?? 0;
  int get outPick => _outPick;

  /// How many ways back from it (up to three; one when none is known and
  /// the way back is the way out reversed), and which.
  int get backWays => _ways == null ? 0 : _ways!.back?.length ?? 1;
  int get backPick => _backPick;

  /// The trace goes out by Pathfinder's way [index] (owner, 2026-12-16:
  /// "Pathfinder has three choices on how to get to a repeater, let people
  /// choose them").
  void pickOut(int index) => _pick(index, _backPick);

  /// It comes back by Pathfinder's way back [index].
  void pickBack(int index) => _pick(_outPick, index);

  void _pick(int out, int back) {
    final ways = _ways;
    if (ways == null ||
        out < 0 ||
        out >= ways.out.length ||
        back < 0 ||
        back >= backWays) {
      return;
    }
    _outPick = out;
    _backPick = back;
    _wayPicked = true;
    _plan = _planOf(ways);
    notifyListeners();
  }

  PathTracePlan _planOf(_Ways ways) => PathTracePlan(
    ways.out[_outPick].pathBytes,
    ways.back?[_backPick].pathBytes,
    ways.width,
  );

  /// Pathfinder's ways out to the node picked, best first.
  List<PathfinderWay> get outWayList => [
    for (final r in _ways?.out ?? const <RouteResult>[])
      (
        between: (PathTracePlan._codes(r.pathBytes, _ways!.width)
          ..removeLast()),
        chance: r.estDelivery,
      ),
  ];

  /// Pathfinder's ways back from it, best first; none when no way back is
  /// known.
  List<PathfinderWay> get backWayList => [
    for (final r in _ways?.back ?? const <RouteResult>[])
      (
        between: PathTracePlan._codes(
          r.pathBytes,
          _ways!.width,
        ).skip(1).toList(),
        chance: r.estDelivery,
      ),
  ];

  /// Which of Pathfinder's ways out and back [way] went by, counted from 1,
  /// or null when it is none of them.
  ({int out, int back})? waysOf(PathTraceWay way) {
    final ways = _ways;
    if (ways == null || way.width != ways.width) return null;
    for (var o = 0; o < ways.out.length; o++) {
      for (var b = 0; b < backWays; b++) {
        final plan = PathTracePlan(
          ways.out[o].pathBytes,
          ways.back?[b].pathBytes,
          ways.width,
        );
        if (listEquals(way.path, plan.roundTrip)) {
          return (out: o + 1, back: b + 1);
        }
      }
    }
    return null;
  }

  /// Pathfinder's [ways] to the node picked, the best of each in use.
  void _useWays(_Ways? ways) {
    _ways = ways;
    _outPick = _backPick = 0;
    _wayPicked = false;
    _plan = ways == null ? null : _planOf(ways);
  }

  /// Each try of the trace this describes, in order. Pathfinder's ways
  /// nobody picked: its best way twice and then its next best way out
  /// when it has one (owner, 2026-11-29: "Up to 3 tries; the third by
  /// Pathfinder's next way"). A way picked: that way every time, so the
  /// answer is about it (owner, 2026-12-16). Or the way the user tapped
  /// three times.
  List<PathTraceWay> get tries {
    final plan = _plan;
    if (plan != null) {
      PathTraceWay way(PathTracePlan p) => PathTraceWay(
        p.roundTrip,
        p.width,
        outHops: p.outHops.length,
      );
      final first = way(plan);
      final ways = _ways!;
      final next = _wayPicked || ways.out.length < 2
          ? first
          : way(
              PathTracePlan(
                ways.out[1].pathBytes,
                ways.back?.first.pathBytes,
                ways.width,
              ),
            );
      return [first, first, next];
    }
    if (!ownWay || _picked.isEmpty) return const [];
    final out = ownPath;
    // Back over the same repeaters, unless it is one repeater or the way
    // tapped comes back already.
    final turns =
        _backSameWay &&
        _picked.length > 1 &&
        !PathHelper.isRoundTrip(out, stride: radioWidth);
    final way = PathTraceWay(
      turns ? PathHelper.roundTripPath(out, stride: radioWidth) : out,
      radioWidth,
      outHops: turns ? _picked.length : null,
    );
    return [way, way, way];
  }

  /// The node just tapped that Pathfinder had no way to, which is why the
  /// taps are the way now. Null once the user has gone on from there.
  Contact? get noWayTo => _noWayTo;

  /// [stop]'s code at [width]: from its key, or as typed when that is
  /// the width it was typed at.
  String? _codeAt(PathTraceStop stop, int width) {
    if (stop.contact case final c?) {
      return PathHelper.hopHex(
        PathHelper.pubKeyPrefix(c.publicKey, stride: width),
      );
    }
    return width == radioWidth ? stop.code : null;
  }

  /// Pathfinder's ways to [stop], as its screen lists them: its best, then
  /// its others, each once, three at most. Null when it has no way out.
  _Ways? _waysTo(PathTraceStop stop) {
    final graph = graphOf();
    if (graph == null) return null;
    final width = graph.hashWidthBytes;
    final hash = _codeAt(stop, width);
    if (hash == null) return null;
    final out = graph.findPathToRepeater(hash);
    if (out is! RouteResult || out.pathBytes.isEmpty) return null;
    List<RouteResult> firstThree(Iterable<RouteResult> ways) {
      final seen = <String>{};
      return [
        for (final w in ways)
          if (seen.add(PathHelper.hopHex(w.pathBytes))) w,
      ].take(3).toList();
    }

    // A way back of one hop is the repeater straight to this radio: only
    // when the way out is one hop too, the repeater this radio's own first
    // hop. Otherwise the trace ends at a repeater this radio may hear only
    // now and then (owner, 2026-12-18: "A277,AA77", no answer three times,
    // where A277,AA77,A277 answered at once).
    bool backOk(RouteResult way) =>
        way.pathBytes.length > width || out.pathBytes.length == width;
    final back = graph.findReturnPathFromRepeater(hash);
    final backs = back is RouteResult
        ? firstThree(
            [
              back,
              ...graph.findReturnAlternativesFromRepeater(hash),
            ].where(backOk),
          )
        : const <RouteResult>[];
    return (
      out: firstThree([
        out,
        for (final r in graph.findAlternativesToRepeater(hash))
          if (r.pathBytes.isNotEmpty) r,
      ]),
      back: backs.isEmpty ? null : backs,
      width: width,
    );
  }

  /// A node tapped on the map. Until the user chooses the way, it is
  /// where the trace goes, in place of the one before: by Pathfinder's
  /// way when it has one, else as the first of a way tapped by hand.
  void tap(Contact node, {LatLng? guessed}) {
    final stop = PathTraceStop(
      node,
      PathHelper.hopHex(
        PathHelper.pubKeyPrefix(node.publicKey, stride: radioWidth),
      ),
      guessed: guessed,
    );
    if (ownWay) {
      _add(stop);
      return;
    }
    _picked
      ..clear()
      ..add(stop);
    _useWays(_waysTo(stop));
    if (_plan == null) {
      _ownWay = true;
      _noWayTo = pathfinderRuns ? node : null;
    }
    notifyListeners();
  }

  /// A repeater typed by its [code], at the radio's width, as the next of
  /// the way: [contact] when the user chose which one has it.
  void addCode(String code, {Contact? contact}) {
    if (!ownWay) return;
    _add(PathTraceStop(contact, code.toUpperCase()));
  }

  void _add(PathTraceStop stop) {
    // Gone on from the one Pathfinder had no way to.
    _noWayTo = null;
    _picked.add(stop);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _picked.length) return;
    final removed = _picked.removeAt(index);
    if (_noWayTo != null &&
        _noWayTo!.publicKeyHex == removed.contact?.publicKeyHex) {
      _noWayTo = null;
    }
    // Nothing left: as when the sheet opened, unless the user chose to
    // pick the way.
    if (_picked.isEmpty) {
      _ownWay = _chosen;
      _useWays(null);
      _noWayTo = null;
    }
    notifyListeners();
  }

  /// From Pathfinder's way to one picked by hand, starting with the node
  /// already picked, if any.
  void chooseOwnWay() {
    if (_ownWay) return;
    _ownWay = true;
    _chosen = true;
    _useWays(null);
    _noWayTo = null;
    notifyListeners();
  }

  /// Back to Pathfinder's way, to the last node picked, or to tapping
  /// where the trace goes when none is. False, and nothing changes, when
  /// Pathfinder has no way to it.
  bool letPathfinderChoose() {
    if (_picked.isEmpty) {
      _ownWay = _chosen = false;
      notifyListeners();
      return true;
    }
    final to = _picked.last;
    final ways = _waysTo(to);
    if (ways == null) return false;
    _picked
      ..clear()
      ..add(to);
    _useWays(ways);
    _ownWay = _chosen = false;
    _noWayTo = null;
    notifyListeners();
    return true;
  }

  set backSameWay(bool value) {
    if (value == _backSameWay) return;
    _backSameWay = value;
    notifyListeners();
  }

  /// The way the user picked, as the codes a trace carries.
  Uint8List get ownPath => PathHelper.parsePathHex(
    _picked.map((s) => s.code).join(','),
    stride: radioWidth,
  ).path;

  /// Whether there is a trace to send.
  bool get ready => _plan != null || (ownWay && _picked.isNotEmpty);

  /// Guessed places of the picked nodes, by public key.
  Map<String, LatLng> get guesses => {
    for (final stop in _picked)
      if (stop.guessed != null && stop.contact != null)
        stop.contact!.publicKeyHex: stop.guessed!,
  };
}
