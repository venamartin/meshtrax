import 'dart:typed_data';

import '../connector/meshcore_protocol.dart';
import 'companion_radio_stats.dart';

/// The radio's running totals at one moment, from the three replies to
/// CMD_GET_STATS (core, radio, packets).
class ChannelLoadReading {
  final DateTime at;
  final int uptimeSecs;
  final int txAirSecs;
  final int rxAirSecs;
  final int received;
  final int errors;

  const ChannelLoadReading({
    required this.at,
    required this.uptimeSecs,
    required this.txAirSecs,
    required this.rxAirSecs,
    required this.received,
    required this.errors,
  });

  static ChannelLoadReading? tryParse(
    Uint8List core,
    Uint8List radio,
    Uint8List packets, {
    DateTime? at,
  }) {
    final air = CompanionRadioStats.tryParse(radio);
    if (air == null) return null;
    if (core.length < 11 || core[0] != respCodeStats || core[1] != statsTypeCore) {
      return null;
    }
    if (packets.length < 6 ||
        packets[0] != respCodeStats ||
        packets[1] != statsTypePackets) {
      return null;
    }
    int u32(Uint8List f, int at) =>
        ByteData.sublistView(f, at, at + 4).getUint32(0, Endian.little);
    return ChannelLoadReading(
      at: at ?? DateTime.now(),
      uptimeSecs: u32(core, 4),
      txAirSecs: air.txAirSecs,
      rxAirSecs: air.rxAirSecs,
      received: u32(packets, 2),
      // Older firmware ends the packets reply before the error count.
      errors: packets.length >= 30 ? u32(packets, 26) : 0,
    );
  }
}

/// What the radio sent and heard between two readings. It stands on its
/// own, so a list of them is a history a graph can draw.
class ChannelLoadSample {
  final DateTime end;
  final int seconds;
  final int txAirSecs;
  final int rxAirSecs;
  final int received;
  final int errors;

  const ChannelLoadSample({
    required this.end,
    required this.seconds,
    required this.txAirSecs,
    required this.rxAirSecs,
    required this.received,
    required this.errors,
  });
}

/// The load over one window: the share of the time the channel was in use
/// as this radio heard it, and the share of packets that failed to decode.
class ChannelLoadFigure {
  /// 0..1. Own sends, good packets, and an estimate for the failed ones:
  /// the radio counts those but gives no airtime for them, so each counts
  /// as an average good packet of the same window.
  final double busy;

  /// 0..1 of the packets received.
  final double errors;

  /// The time the figure really covers, which is less than the window
  /// until the window has filled.
  final Duration covered;

  const ChannelLoadFigure({
    required this.busy,
    required this.errors,
    required this.covered,
  });
}

/// The channel's load as one radio hears it, over running windows, from
/// readings of the radio's counters. Kept in memory only.
class ChannelLoad {
  static const keep = Duration(hours: 24);

  ChannelLoadReading? _last;
  final List<ChannelLoadSample> _samples = [];

  /// Oldest first, [keep] at most.
  List<ChannelLoadSample> get samples => List.unmodifiable(_samples);

  /// The radio's counters start again from zero when it restarts, and its
  /// clock with them: a reading that does not follow on from the one
  /// before gives no sample, and counting starts again from it.
  void add(ChannelLoadReading reading) {
    final last = _last;
    _last = reading;
    if (last == null) return;
    final seconds = reading.uptimeSecs - last.uptimeSecs;
    final elapsed = reading.at.difference(last.at).inSeconds;
    final tx = reading.txAirSecs - last.txAirSecs;
    final rx = reading.rxAirSecs - last.rxAirSecs;
    final received = reading.received - last.received;
    final errors = reading.errors - last.errors;
    if (seconds <= 0 || tx < 0 || rx < 0 || received < 0 || errors < 0) return;
    if ((seconds - elapsed).abs() > 10 + elapsed ~/ 100) return;
    _samples.add(
      ChannelLoadSample(
        end: reading.at,
        seconds: seconds,
        txAirSecs: tx,
        rxAirSecs: rx,
        received: received,
        errors: errors,
      ),
    );
    final oldest = reading.at.subtract(keep);
    _samples.removeWhere((s) => !s.end.isAfter(oldest));
  }

  /// Null when no sample ends inside the window. A sample longer than the
  /// window (the first one after a break in the connection) says nothing
  /// about it and is left out.
  ChannelLoadFigure? over(Duration window, {DateTime? now}) {
    final from = (now ?? DateTime.now()).subtract(window);
    var seconds = 0, tx = 0, rx = 0, received = 0, errors = 0;
    for (final s in _samples) {
      if (!s.end.isAfter(from) || s.seconds > window.inSeconds) continue;
      seconds += s.seconds;
      tx += s.txAirSecs;
      rx += s.rxAirSecs;
      received += s.received;
      errors += s.errors;
    }
    if (seconds == 0) return null;
    final failedAir = received == 0 ? 0.0 : errors * rx / received;
    final packets = received + errors;
    return ChannelLoadFigure(
      busy: ((tx + rx + failedAir) / seconds).clamp(0.0, 1.0),
      errors: packets == 0 ? 0 : errors / packets,
      covered: Duration(seconds: seconds),
    );
  }

  void clear() {
    _last = null;
    _samples.clear();
  }
}
