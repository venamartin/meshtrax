import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

/// A row of mine whose packets go one at a time shows the packet going, its
/// copies, its check and its ear afresh. The next packet often goes the
/// moment a repeater passes the last one on, so the row keeps each packet
/// it showed done with for [time] before it shows the next (owner,
/// 2026-12-18: "With a tiny delay after each so that it isn't cleared
/// immediately"). Steps are shown in order, none skipped.
class PacketHold {
  /// How long a packet done with stays on its row; tests shorten it.
  @visibleForTesting
  static Duration time = const Duration(seconds: 2);

  /// Per row: what waits to be shown, a null where a packet was done with,
  /// and the hold running since the last one was.
  final Map<String, Queue<void Function()?>> _queued = {};
  final Map<String, Timer> _holds = {};

  /// Shows [show], a step of a packet of row [id], once every packet shown
  /// before it was done with [time] ago.
  void show(String id, void Function() show) => _add(id, show);

  /// The packet of row [id] shown last is done with.
  void done(String id) => _add(id, null);

  /// Row [id] is done going, failed or stopped: nothing waits to be shown.
  void end(String id) {
    _holds.remove(id)?.cancel();
    _queued.remove(id);
  }

  /// Nothing waits to be shown, on any row.
  void clear() {
    for (final hold in _holds.values) {
      hold.cancel();
    }
    _holds.clear();
    _queued.clear();
  }

  void _add(String id, void Function()? step) {
    _queued.putIfAbsent(id, Queue.new).add(step);
    _run(id);
  }

  void _run(String id) {
    while (!_holds.containsKey(id)) {
      final queue = _queued[id];
      if (queue == null || queue.isEmpty) return;
      final step = queue.removeFirst();
      if (step != null) {
        step();
      } else if (time > Duration.zero) {
        _holds[id] = Timer(time, () {
          _holds.remove(id);
          _run(id);
        });
      }
    }
  }
}
