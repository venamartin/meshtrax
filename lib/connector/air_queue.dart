import 'dart:async';
import 'dart:math' as math;

import '../helpers/timeout_helper.dart';

/// A packet's place in the line to the air ([AirQueue]).
enum Air {
  /// Someone waits on it: a DM try, a Discover or a request.
  waiting,

  /// A channel post or an advert.
  message,

  /// A photo, voice note or TREX packet, or an answer to Ask for the rest.
  bulk,
}

/// Every packet this phone puts on the mesh's air takes a turn here, one at
/// a time: the most urgent first, the oldest first among equals (owner,
/// 2026-12-18: "a background outgoing message scheduler for everything").
///
/// A turn comes once the air has been quiet long enough ([quietIn]), or
/// when it has not gone quiet for [giveUpMs] since the last packet went.
/// A turn that waited then waits a fresh random 0 to 1 airtime of its
/// packet more: every phone that heard the same packet sees the quiet come
/// at the same moment (simulator, 2026-12-17: two phones held by the same
/// packet went 18 ms apart, and the repeater between them heard neither).
/// The next turn waits until the one given has gone ([done]).
class AirQueue {
  AirQueue({
    required this.quietIn,
    required this.heard,
    required this.airtimeMs,
    required this.say,
  });

  /// How long until the air counts as quiet; zero when it is.
  final Duration Function() quietIn;

  /// Moves on whenever the radio hears a packet or sends one: a wait for
  /// quiet that ends with it unmoved found the quiet it waited for.
  final int Function() heard;

  /// One packet's airtime, in ms, for its bytes.
  final int Function(int bytes) airtimeMs;

  /// Says how long a turn was held.
  final void Function(String line) say;

  /// The random spread after a wait; a test sets its own.
  math.Random random = math.Random();

  /// The longest a turn waits for quiet air before its packet goes anyway
  /// (simulator, 2026-12-18).
  static int giveUpMs = TimeoutHelper.radioQuietMaxWaitMs;

  /// How long a turn given may take to go before the next is given.
  static const Duration goesWithin = Duration(seconds: 2);

  final List<(Air, int, Completer<Object>)> _line = [];
  Object? _given;
  Completer<void>? _gone;
  bool _running = false;

  /// Waits for this packet's turn; returns the turn, to hand to [done].
  Future<Object> turn(Air air, int bytes) {
    final go = Completer<Object>();
    _line.add((air, bytes, go));
    unawaited(_run());
    return go.future;
  }

  /// The packet of [turn] went, or will not: the next turn may come.
  void done(Object turn) {
    if (!identical(turn, _given)) return;
    _given = null;
    _gone?.complete();
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    try {
      var waited = 0;
      var quiet = false;
      var quietAt = 0;
      while (_line.isNotEmpty) {
        final wait = quiet ? 0 : quietIn().inMilliseconds;
        final gaveUp = waited >= giveUpMs;
        if (wait > 0 && !gaveUp) {
          final before = heard();
          final sleep = math.min(wait, giveUpMs - waited);
          await Future<void>.delayed(Duration(milliseconds: sleep));
          waited += sleep;
          quiet = sleep == wait && heard() == before;
          quietAt = heard();
          continue;
        }
        final first = _line.map((t) => t.$1.index).reduce(math.min);
        final next = _line.firstWhere((t) => t.$1.index == first);
        _line.remove(next);
        if (waited > 0) {
          final spread = random.nextInt(airtimeMs(next.$2) + 1);
          say(
            gaveUp
                ? 'Send held $waited ms for quiet air and the radio is still '
                      'hearing packets: sending anyway, then $spread ms more, a '
                      'random spread'
                : 'Send held $waited ms for quiet air: the radio was hearing '
                      'packets, then $spread ms more, a random spread',
          );
          await Future<void>.delayed(Duration(milliseconds: spread));
        }
        final given = _given = Object();
        final gone = _gone = Completer<void>();
        next.$3.complete(given);
        await gone.future.timeout(goesWithin, onTimeout: () {});
        _given = null;
        waited = 0;
        // Still quiet for the next, unless a packet was heard or sent since.
        quiet = quiet && heard() == quietAt;
      }
    } finally {
      _running = false;
    }
  }
}
