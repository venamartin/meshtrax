import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../connector/meshcore_protocol.dart';
import '../helpers/path_helper.dart';
import 'path_graph/frame_adapter.dart' show parseTraceResponse;

/// A path as a trace carries it: every repeater there and back, in order.
class PathTraceWay {
  final Uint8List path;

  /// The width its codes are written at.
  final int width;

  /// How many of its repeaters are the way out, the last of them where
  /// the trace goes; the rest are the way back. Null when it is not known
  /// (a path typed by hand, a way with no coming back).
  final int? outHops;

  const PathTraceWay(this.path, this.width, {this.outHops});

  List<String> get hops => [
        for (final hop in PathHelper.getHops(path, stride: width))
          PathHelper.hopHex(hop),
      ];
}

/// A trace that came back.
class PathTraceAnswer {
  /// The repeaters it passed, in order.
  final List<String> hops;

  /// The width [hops] are written at.
  final int width;

  /// How well each link was heard, in dB: one for each of [hops] (that
  /// repeater hearing the one before, the first hearing this radio), and
  /// a last one for this radio hearing the last repeater.
  final List<double> levels;

  /// Which try it answers, from 1.
  final int tryNumber;

  /// From that try being handed to the radio to its answer.
  final Duration took;

  /// It came after the tries were given up.
  final bool late;

  const PathTraceAnswer({
    required this.hops,
    required this.width,
    required this.levels,
    required this.tryNumber,
    required this.took,
    required this.late,
  });
}

enum PathTraceRunState { trying, reached, noAnswer }

/// One trace asked for by the user: sent, sent again when no answer comes,
/// and listened for after it is given up.
///
/// A trace is sent once at each repeater, with no ACK and nothing resent
/// (Mesh.cpp:58-64), at the lowest priority of all a repeater sends
/// (:64, :702), and the wait the radio allows for no queueing (companion
/// MyMesh.cpp:891-896): it often fails once and works the next time
/// (owner, 2026-11-29: "Many many times the trace route does not work on
/// the first try"). So each of [ways] is tried in turn. Each try is a new
/// packet, with a tag drawn anew: a repeater drops one it has passed on
/// already (Packet.cpp:41-50, SimpleMeshTables.h:9). An answer to ANY of
/// the tries ends it, also one that comes during a later try or within
/// [lateFor] of giving up: a trace held in a busy repeater's queue comes
/// back after its wait ran out.
class PathTraceRun extends ChangeNotifier {
  PathTraceRun({
    required Stream<Uint8List> frames,
    required this.send,
    required this.ways,
    this.onTag,
    this.lateFor = const Duration(minutes: 1),
    this.unansweredSendWait = const Duration(seconds: 30),
    Random? random,
    this.clock = DateTime.now,
  })  : assert(ways.isNotEmpty),
        _random = random ?? Random() {
    _frames = frames.listen(_onFrame);
    _next();
  }

  /// Hands a frame to the radio.
  final void Function(Uint8List frame) send;

  /// The way each try goes, in order: as many tries as ways.
  final List<PathTraceWay> ways;

  /// Told the tag of each try as it is sent, so the rest of the app knows
  /// the answer for its own.
  final void Function(int tag)? onTag;

  /// How long after the last try an answer still counts.
  final Duration lateFor;

  /// How long a try waits when the radio never says it took it.
  final Duration unansweredSendWait;

  final Random _random;
  /// The time, for how long an answer took.
  final DateTime Function() clock;
  late final StreamSubscription<Uint8List> _frames;
  Timer? _wait;
  Timer? _lateEnd;
  bool _disposed = false;

  // By tag: which try, and when it was handed over.
  final Map<int, ({int tryNumber, DateTime at})> _tags = {};
  int? _awaitingSent;

  PathTraceRunState _state = PathTraceRunState.trying;
  int _tryNumber = 0;
  PathTraceAnswer? _answer;

  PathTraceRunState get state => _state;

  /// The try in the air, from 1; the last one tried once it is over.
  int get tryNumber => _tryNumber;
  int get tries => ways.length;

  /// The way of the try in the air (or the last one tried).
  PathTraceWay get way => ways[(_tryNumber - 1).clamp(0, ways.length - 1)];

  PathTraceAnswer? get answer => _answer;

  void _next() {
    _wait?.cancel();
    if (_disposed || _state == PathTraceRunState.reached) return;
    if (_tryNumber >= ways.length) {
      _awaitingSent = null;
      _state = PathTraceRunState.noAnswer;
      // An answer may still be on its way.
      _lateEnd = Timer(lateFor, () => unawaited(_frames.cancel()));
      notifyListeners();
      return;
    }
    final next = ways[_tryNumber];
    _tryNumber++;
    final flags = PathHelper.traceFlags(next.width);
    if (flags == null) {
      // No trace is written at this width: nothing to try.
      _tryNumber = ways.length;
      return _next();
    }
    var tag = 0;
    while (tag == 0 || _tags.containsKey(tag)) {
      tag = _random.nextInt(0xFFFFFFFF);
    }
    _tags[tag] = (tryNumber: _tryNumber, at: clock());
    _awaitingSent = tag;
    onTag?.call(tag);
    _wait = Timer(unansweredSendWait, _next);
    send(buildTraceReq(tag, 0, flags, payload: next.path));
    notifyListeners();
  }

  void _onFrame(Uint8List frame) {
    if (_disposed || frame.isEmpty) return;
    final code = frame[0];
    if (code == respCodeSent && frame.length >= 10) {
      // The radio took a try: its own wait for the answer takes over.
      final data = ByteData.sublistView(frame);
      final tag = data.getUint32(2, Endian.little);
      if (tag != _awaitingSent) return;
      _awaitingSent = null;
      _wait?.cancel();
      _wait = Timer(
        Duration(milliseconds: data.getUint32(6, Endian.little)),
        _next,
      );
    } else if (code == respCodeErr && _awaitingSent != null) {
      // The radio refused the try.
      _awaitingSent = null;
      _next();
    } else if (code == pushCodeTraceData && frame.length >= 12) {
      final tag = ByteData.sublistView(frame).getUint32(4, Endian.little);
      final sent = _tags[tag];
      if (sent == null) return;
      final width = 1 << (frame[3] & 0x03);
      final parsed = parseTraceResponse(frame, width);
      if (parsed == null) return;
      _wait?.cancel();
      _lateEnd?.cancel();
      _answer = PathTraceAnswer(
        hops: parsed.hops,
        width: width,
        levels: parsed.snrs,
        tryNumber: sent.tryNumber,
        took: clock().difference(sent.at),
        late: _state == PathTraceRunState.noAnswer,
      );
      _state = PathTraceRunState.reached;
      unawaited(_frames.cancel());
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _wait?.cancel();
    _lateEnd?.cancel();
    unawaited(_frames.cancel());
    super.dispose();
  }
}
