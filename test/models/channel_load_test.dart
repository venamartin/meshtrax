import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/models/channel_load.dart';

final _t0 = DateTime(2026, 11, 29, 12);

/// A reading [secs] after the first, on a radio that has been up 1000 s
/// longer than that.
ChannelLoadReading _reading(
  int secs, {
  int tx = 0,
  int rx = 0,
  int received = 0,
  int errors = 0,
  int? uptime,
}) => ChannelLoadReading(
  at: _t0.add(Duration(seconds: secs)),
  uptimeSecs: uptime ?? 1000 + secs,
  txAirSecs: tx,
  rxAirSecs: rx,
  received: received,
  errors: errors,
);

Uint8List _u32(List<int> values) {
  final d = ByteData(values.length * 4);
  for (var i = 0; i < values.length; i++) {
    d.setUint32(i * 4, values[i], Endian.little);
  }
  return d.buffer.asUint8List();
}

void main() {
  group('the reading', () {
    final core = Uint8List.fromList([
      respCodeStats, statsTypeCore, 0x10, 0x0E, ..._u32([3600]), 0, 0, 2, //
    ]);
    final radio = Uint8List.fromList([
      respCodeStats, statsTypeRadio, 0xA6, 0xFF, 0xBA, 0x08, ..._u32([40, 500]),
    ]);
    // recv, sent, sent flood, sent direct, recv flood, recv direct, errors
    final packets = Uint8List.fromList([
      respCodeStats, statsTypePackets, ..._u32([900, 50, 30, 20, 800, 100, 45]),
    ]);

    test('takes the uptime, both airtimes, packets received and errors', () {
      final r = ChannelLoadReading.tryParse(core, radio, packets, at: _t0)!;
      expect(r.uptimeSecs, 3600);
      expect(r.txAirSecs, 40);
      expect(r.rxAirSecs, 500);
      expect(r.received, 900);
      expect(r.errors, 45);
    });

    test('older firmware, whose packets reply ends before the errors', () {
      final r = ChannelLoadReading.tryParse(
        core,
        radio,
        packets.sublist(0, 26),
        at: _t0,
      )!;
      expect(r.received, 900);
      expect(r.errors, 0);
    });

    test('is refused when a reply is another kind of stats', () {
      expect(ChannelLoadReading.tryParse(radio, radio, packets), isNull);
      expect(ChannelLoadReading.tryParse(core, core, packets), isNull);
      expect(ChannelLoadReading.tryParse(core, radio, core), isNull);
    });
  });

  group('a window', () {
    test('has no figure from one reading: there is nothing to subtract', () {
      final load = ChannelLoad()..add(_reading(0, rx: 50));
      expect(load.over(const Duration(minutes: 5), now: _t0), isNull);
    });

    test('is airtime sent and received over the time between readings', () {
      final load = ChannelLoad()
        ..add(_reading(0, tx: 10, rx: 100, received: 200))
        ..add(_reading(60, tx: 13, rx: 109, received: 230));
      final f = load.over(
        const Duration(minutes: 5),
        now: _t0.add(const Duration(seconds: 61)),
      )!;
      expect(f.busy, closeTo(12 / 60, 1e-9));
      expect(f.errors, 0);
      expect(f.covered, const Duration(seconds: 60));
    });

    test('counts a failed packet as an average good one of that window', () {
      final load = ChannelLoad()
        ..add(_reading(0))
        ..add(_reading(60, rx: 12, received: 30, errors: 10));
      final f = load.over(
        const Duration(minutes: 5),
        now: _t0.add(const Duration(seconds: 61)),
      )!;
      // 12 s over 30 good packets is 0.4 s each: 10 failed add 4 s.
      expect(f.busy, closeTo(16 / 60, 1e-9));
      expect(f.errors, closeTo(10 / 40, 1e-9));
    });

    test('runs: the 5 minutes drop what is older, the hour keeps it', () {
      final load = ChannelLoad();
      // Ten busy minutes (30 s of each), then five quiet ones (6 s of each).
      var rx = 0;
      for (var m = 0; m <= 15; m++) {
        load.add(_reading(m * 60, rx: rx));
        rx += m < 10 ? 30 : 6;
      }
      final now = _t0.add(const Duration(minutes: 15, seconds: 1));
      final five = load.over(const Duration(minutes: 5), now: now)!;
      expect(five.busy, closeTo(0.1, 1e-9));
      expect(five.covered, const Duration(minutes: 5));
      final hour = load.over(const Duration(hours: 1), now: now)!;
      expect(hour.busy, closeTo((10 * 30 + 5 * 6) / 900, 1e-9));
      expect(hour.covered, const Duration(minutes: 15));
    });

    test('goes empty once its samples are older than it', () {
      final load = ChannelLoad()
        ..add(_reading(0))
        ..add(_reading(60, rx: 6));
      final later = _t0.add(const Duration(minutes: 7));
      expect(load.over(const Duration(minutes: 5), now: later), isNull);
      expect(load.over(const Duration(hours: 1), now: later), isNotNull);
    });

    test('never passes 100%', () {
      final load = ChannelLoad()
        ..add(_reading(0))
        ..add(_reading(60, rx: 50, received: 10, errors: 10));
      final f = load.over(
        const Duration(minutes: 5),
        now: _t0.add(const Duration(seconds: 61)),
      )!;
      expect(f.busy, 1.0);
    });
  });

  group('a radio that restarted', () {
    test('its counters back at zero give no sample, and counting starts '
        'again from there', () {
      final load = ChannelLoad()
        ..add(_reading(0, rx: 500, received: 900))
        ..add(_reading(60, rx: 2, received: 3, uptime: 20))
        ..add(_reading(120, rx: 8, received: 12, uptime: 80));
      expect(load.samples, hasLength(1));
      final f = load.over(
        const Duration(minutes: 5),
        now: _t0.add(const Duration(seconds: 121)),
      )!;
      expect(f.busy, closeTo(6 / 60, 1e-9));
    });

    test('is caught by its clock even when its counters have passed the '
        'old ones during a long break', () {
      // Three hours on the phone's clock, but the radio's clock moved
      // only 100 s past the last reading: it restarted in between.
      final load = ChannelLoad()
        ..add(_reading(0, rx: 5, received: 9))
        ..add(_reading(3 * 3600, rx: 300, received: 500, uptime: 1100));
      expect(load.samples, isEmpty);
    });
  });

  group('a break in the connection', () {
    test('gives one long sample, kept for the hour and left out of the '
        '5 minutes it is longer than', () {
      final load = ChannelLoad()
        ..add(_reading(0))
        ..add(_reading(600, rx: 60));
      final now = _t0.add(const Duration(seconds: 601));
      expect(load.over(const Duration(minutes: 5), now: now), isNull);
      final hour = load.over(const Duration(hours: 1), now: now)!;
      expect(hour.busy, closeTo(0.1, 1e-9));
      expect(hour.covered, const Duration(minutes: 10));
    });
  });

  group('the history kept for a graph', () {
    test('is 24 hours of samples, oldest first, each with its own time', () {
      final load = ChannelLoad();
      for (var h = 0; h <= 30; h++) {
        load.add(_reading(h * 3600, rx: h * 100));
      }
      expect(load.samples, hasLength(24));
      expect(load.samples.first.end, _t0.add(const Duration(hours: 7)));
      expect(load.samples.last.end, _t0.add(const Duration(hours: 30)));
      expect(load.samples.last.seconds, 3600);
      expect(load.samples.last.rxAirSecs, 100);
    });

    test('is emptied by clear, and the next reading starts over', () {
      final load = ChannelLoad()
        ..add(_reading(0))
        ..add(_reading(60, rx: 6))
        ..clear()
        ..add(_reading(120, rx: 12));
      expect(load.samples, isEmpty);
    });
  });
}
