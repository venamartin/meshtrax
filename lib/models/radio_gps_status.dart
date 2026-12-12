/// What the radio's GPS receiver is doing, in the `gps` reply.
enum GpsActivity {
  /// Running.
  active,

  /// Periodic mode, off until its next fix.
  waiting,

  /// On but not running.
  inactive,

  /// Off by a switch on the radio itself.
  switchedOff,
}

/// The radio's GPS as the radio reports it (firmware 1.19: `gps`,
/// `gps fix` and `gps diag`, CommonGpsPrefs.cpp). Each field is null when
/// the replies do not say.
class RadioGpsStatus {
  final bool on;
  final GpsActivity? activity;
  final int? satellites;

  /// Whether the receiver's replies (`gps fix`, `gps diag`) are in:
  /// without them [fix], [searching] and [fixMode] say nothing.
  final bool detailed;

  /// Whether the receiver has a fix now.
  final bool fix;

  /// The age of the position the radio reports: the fix it kept last (a
  /// 3D fix is kept over a newer 2D one for 5 min), rounded down to whole
  /// seconds, minutes or hours. Null when there was none since the radio
  /// started.
  final Duration? fixAge;

  /// How long the receiver has been looking for a fix.
  final Duration? searching;

  /// Periodic mode: one fix every this long. Null is continuous.
  final Duration? period;

  /// 2 for a 2D fix, 3 for a 3D fix.
  final int? fixMode;

  const RadioGpsStatus({
    required this.on,
    this.activity,
    this.satellites,
    this.detailed = false,
    this.fix = false,
    this.fixAge,
    this.searching,
    this.period,
    this.fixMode,
  });

  /// From the values of the three replies, without their "> ". Null when
  /// [state] is not a `gps` reply.
  static RadioGpsStatus? parse({
    required String state,
    String? fix,
    String? diag,
  }) {
    final parts = state.split(', ');
    if (parts.first != 'on' && parts.first != 'off') return null;
    final on = parts.first == 'on';
    final mode = RegExp(r'periodic \((\d+)s\)').firstMatch(state);
    final sats = RegExp(r'(\d+) sats (\d+[smh]) ago').firstMatch(state);
    final fixSats = RegExp(r'\((\d+) sat\)').firstMatch(fix ?? '');
    final diagSats = RegExp(r'\bsat:(\d+)').firstMatch(diag ?? '');
    final fixMode = RegExp(r'\bfm:([23])').firstMatch(diag ?? '');
    final fixAge = RegExp(r'[Ff]ix (\d+[smh]) ago').firstMatch(fix ?? '');
    final searching = RegExp(r'acq (\d+[smh])').firstMatch(fix ?? '');
    final now = fix?.startsWith('Fix (') ?? false;
    return RadioGpsStatus(
      on: on,
      activity: on && parts.length > 1
          ? switch (parts[1]) {
              'active' => GpsActivity.active,
              'waiting' => GpsActivity.waiting,
              'inactive' => GpsActivity.inactive,
              'off(hw)' => GpsActivity.switchedOff,
              _ => null,
            }
          : null,
      satellites: int.tryParse(
        diagSats?.group(1) ?? fixSats?.group(1) ?? sats?.group(1) ?? '',
      ),
      detailed: fix != null,
      fix: now,
      fixAge: _duration(sats?.group(2) ?? fixAge?.group(1)),
      searching: _duration(searching?.group(1)),
      period: mode == null
          ? null
          : Duration(seconds: int.parse(mode.group(1)!)),
      fixMode: now ? int.tryParse(fixMode?.group(1) ?? '') : null,
    );
  }

  /// "45s", "12m", "3h", as the firmware writes them.
  static Duration? _duration(String? text) {
    if (text == null) return null;
    final n = int.parse(text.substring(0, text.length - 1));
    return switch (text[text.length - 1]) {
      's' => Duration(seconds: n),
      'm' => Duration(minutes: n),
      _ => Duration(hours: n),
    };
  }
}
