import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../connector/meshcore_protocol.dart';
import '../helpers/path_helper.dart';
import '../helpers/timeout_helper.dart';
import '../utils/app_logger.dart';
import 'path_graph/frame_adapter.dart' show parseTraceResponse;
import 'trace_stalls.dart';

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
  /// The way of the try it answers, which need not be the last one tried.
  final PathTraceWay way;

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
    required this.way,
    required this.hops,
    required this.width,
    required this.levels,
    required this.tryNumber,
    required this.took,
    required this.late,
  });
}

enum PathTraceRunState {
  trying,
  reached,
  noAnswer,

  /// No try went out at all: see [PathTraceRun.notSent].
  notSent,
}

/// Why no try of a trace went out.
enum PathTraceNotSent {
  /// A trace has no way to write codes of this width (three bytes).
  width,

  /// The radio could not be handed it: not connected.
  offline,

  /// The radio said no to every try.
  refused,
}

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
    this.stalls,
    this.lateFor = const Duration(minutes: 1),
    this.unansweredSendWait = const Duration(seconds: 30),
    this.refusalGrace = const Duration(milliseconds: 500),
    Random? random,
    this.clock = DateTime.now,
  })  : assert(ways.isNotEmpty),
        _random = random ?? Random() {
    _frames = frames.listen(_onFrame);
    _next();
  }

  /// A trace answered on another screen, to show as it is: nothing is sent
  /// and nothing listened for.
  PathTraceRun.answered(PathTraceAnswer answer)
      : send = _sendNothing,
        ways = [answer.way],
        onTag = null,
        stalls = null,
        lateFor = Duration.zero,
        unansweredSendWait = Duration.zero,
        refusalGrace = Duration.zero,
        clock = DateTime.now,
        _random = Random(),
        _tryNumber = answer.tryNumber,
        _answer = answer,
        _state = PathTraceRunState.reached {
    _frames = const Stream<Uint8List>.empty().listen(null);
  }

  static void _sendNothing(Uint8List frame) {}

  /// Hands a frame to the radio. It may fail later (not connected).
  final FutureOr<void> Function(Uint8List frame) send;

  /// The way each try goes, in order: as many tries as ways.
  final List<PathTraceWay> ways;

  /// Told the tag of each try as it is sent, so the rest of the app knows
  /// the answer for its own.
  final void Function(int tag)? onTag;

  /// This phone's answered traces: with them, a try the radio took waits
  /// [TimeoutHelper.traceTryMs], not just the radio's own wait, and each
  /// answer adds its stall. Without them, the radio's wait.
  final TraceStalls? stalls;

  /// How long after the last try an answer still counts.
  final Duration lateFor;

  /// How long a try waits when the radio never says it took it.
  final Duration unansweredSendWait;

  /// How long after an error from the radio its "taken" may still come.
  /// The radio answers commands in order, and the error may be the answer
  /// to one the app sent just before the trace.
  final Duration refusalGrace;

  /// The time, for how long an answer took.
  final DateTime Function() clock;

  final Random _random;
  late final StreamSubscription<Uint8List> _frames;
  Timer? _wait;
  Timer? _lateEnd;
  Timer? _refusal;
  bool _disposed = false;

  // By tag: which try, and when it was handed over.
  final Map<int, ({int tryNumber, DateTime at, PathTraceWay way})> _tags = {};
  // By tag, once the radio took it: its legs with no stall on the way.
  final Map<int, int> _legsMs = {};
  int? _awaitingSent;
  int _taken = 0;
  PathTraceNotSent? _why;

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

  /// Why nothing went out, while [state] is [PathTraceRunState.notSent].
  PathTraceNotSent? get notSent =>
      _state == PathTraceRunState.notSent ? _why : null;

  bool get _over =>
      _disposed ||
      _state == PathTraceRunState.reached ||
      _state == PathTraceRunState.notSent;

  void _next() {
    _wait?.cancel();
    _refusal?.cancel();
    _refusal = null;
    if (_over) return;
    if (_tryNumber >= ways.length) {
      _awaitingSent = null;
      if (_taken == 0) {
        // Not one try reached the air: there is no answer to wait for.
        _why ??= PathTraceNotSent.refused;
        _state = PathTraceRunState.notSent;
        unawaited(_frames.cancel());
      } else {
        _state = PathTraceRunState.noAnswer;
        appLogger.info('No answer after $_tryNumber tries', tag: 'Trace');
        // An answer may still be on its way.
        _lateEnd = Timer(lateFor, () => unawaited(_frames.cancel()));
      }
      notifyListeners();
      return;
    }
    final next = ways[_tryNumber];
    final flags = PathHelper.traceFlags(next.width);
    if (flags == null) {
      _tryNumber = ways.length;
      _why = PathTraceNotSent.width;
      return _next();
    }
    _tryNumber++;
    var tag = 0;
    while (tag == 0 || _tags.containsKey(tag)) {
      tag = _random.nextInt(0xFFFFFFFF);
    }
    _tags[tag] = (tryNumber: _tryNumber, at: clock(), way: next);
    // Every try's whole way, out and back, answered or not: a trace that
    // never answers says which way it went (owner, 2026-12-18).
    appLogger.info(
      'Try $_tryNumber of ${ways.length}: '
      '${PathHelper.formatPathHex(next.path, stride: next.width)}',
      tag: 'Trace',
    );
    _awaitingSent = tag;
    onTag?.call(tag);
    _wait = Timer(unansweredSendWait, _next);
    notifyListeners();
    // After the state is set: the radio may fail the hand-over at once.
    Future.sync(() => send(buildTraceReq(tag, 0, flags, payload: next.path)))
        .catchError((Object _) {
      if (_awaitingSent != tag || _over) return;
      // Not connected: the next try would fail the same way.
      _why = PathTraceNotSent.offline;
      _tryNumber = ways.length;
      _next();
    });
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
      _taken++;
      _refusal?.cancel();
      _refusal = null;
      _wait?.cancel();
      final radioWaitMs = data.getUint32(6, Endian.little);
      final way = _tags[tag]!.way;
      final codes = way.path.length ~/ way.width;
      final stalls = this.stalls;
      _legsMs[tag] = TimeoutHelper.traceLegsMs(
        TimeoutHelper.airtimeFromDirectWaitMs(radioWaitMs, codes),
        codes,
      );
      final waitMs = stalls == null
          ? radioWaitMs
          : TimeoutHelper.traceTryMs(
              radioWaitMs,
              codes,
              stallMs: stalls.allowanceMs,
            );
      _wait = Timer(Duration(milliseconds: waitMs), _next);
    } else if (code == respCodeErr && _awaitingSent != null) {
      // Perhaps the radio refusing this try (a path too long, no room:
      // companion MyMesh.cpp:1817-1818, :1836); perhaps its answer to a
      // command sent just before. It is this try's only if "taken" does
      // not follow.
      final tag = _awaitingSent;
      _refusal ??= Timer(refusalGrace, () {
        _refusal = null;
        if (_awaitingSent != tag || _over) return;
        _awaitingSent = null;
        _next();
      });
    } else if (code == pushCodeTraceData && frame.length >= 12) {
      final tag = ByteData.sublistView(frame).getUint32(4, Endian.little);
      final sent = _tags[tag];
      if (sent == null || _state == PathTraceRunState.notSent) return;
      final width = 1 << (frame[3] & 0x03);
      final parsed = parseTraceResponse(frame, width);
      if (parsed == null) return;
      _wait?.cancel();
      _lateEnd?.cancel();
      _refusal?.cancel();
      _answer = PathTraceAnswer(
        way: sent.way,
        hops: parsed.hops,
        width: width,
        levels: parsed.snrs,
        tryNumber: sent.tryNumber,
        took: clock().difference(sent.at),
        late: _state == PathTraceRunState.noAnswer,
      );
      final took = _answer!.took.inMilliseconds;
      final legs = _legsMs[tag];
      if (legs != null) stalls?.add(took - legs);
      appLogger.info(
        'Answered: ${sent.way.path.length ~/ sent.way.width} codes, '
        'try ${sent.tryNumber}, $took ms${_answer!.late ? ', late' : ''}',
        tag: 'Trace',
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
    _refusal?.cancel();
    unawaited(_frames.cancel());
    super.dispose();
  }
}
