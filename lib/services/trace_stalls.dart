import 'dart:async';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/timeout_helper.dart';
import '../storage/prefs_manager.dart';

/// How much longer than their legs ([TimeoutHelper.traceLegsMs]) this
/// phone's last [keep] answered traces took, kept across restarts. Each
/// try of a trace allows for a stall as long as most of them needed, so
/// a slow mesh gets longer waits and fewer needless tries.
class TraceStalls {
  TraceStalls([SharedPreferences? prefs])
    : _prefs = prefs ?? PrefsManager.instance;

  final SharedPreferences _prefs;

  static const keep = 20;
  static const _key = 'trace_stalls_ms';

  List<int> get stallsMs => (_prefs.getStringList(_key) ?? const <String>[])
      .map(int.tryParse)
      .whereType<int>()
      .toList();

  void add(int ms) {
    final all = [...stallsMs, math.max(0, ms)];
    final kept = all.skip(math.max(0, all.length - keep));
    unawaited(_prefs.setStringList(_key, [for (final s in kept) '$s']));
  }

  /// The stall 9 in 10 of those answers stayed within (the slowest, while
  /// there are fewer than ten), never under a busy channel's
  /// [TimeoutHelper.cadCeilingMs] nor over [TimeoutHelper.maxTraceStallMs].
  int get allowanceMs {
    final sorted = stallsMs..sort();
    if (sorted.isEmpty) return TimeoutHelper.cadCeilingMs;
    final p90 = sorted[(sorted.length * 0.9).ceil() - 1];
    return p90.clamp(TimeoutHelper.cadCeilingMs, TimeoutHelper.maxTraceStallMs);
  }
}
