import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import 'signal_ui.dart';
import 'snr_indicator.dart' show getSNRfromSF;

/// How well a link was heard, as the rest of the app grades a level for
/// the radio's spreading factor ([getSNRfromSF]): 0 the best, 4 the worst.
int pathTraceLevelTier(double db, int? spreadingFactor) {
  final levels = spreadingFactor == null ? const <double>[] : getSNRfromSF(spreadingFactor);
  // No table for it: SF 7's, the mesh's usual.
  final t = levels.length == 4 ? levels : const [4.0, -2.0, -4.0, -6.0];
  // Graded as it is shown, in whole decibels: -2.25 dB reads "-2 dB" and
  // must not be a grade below a link that reads the same.
  final shown = db.roundToDouble();
  return shown >= t[0]
      ? 0
      : shown >= t[1]
      ? 1
      : shown >= t[2]
      ? 2
      : shown >= t[3]
      ? 3
      : 4;
}

String pathTraceLevelWord(AppLocalizations l10n, int tier) => switch (tier) {
  0 => l10n.pathTrace_levelStrong,
  1 => l10n.pathTrace_levelGood,
  2 => l10n.pathTrace_levelFair,
  3 => l10n.pathTrace_levelWeak,
  _ => l10n.pathTrace_levelVeryWeak,
};

/// "+6 dB", "−2 dB": whole decibels, with a true minus sign.
String pathTraceDb(double db) {
  final whole = db.round();
  return '${whole > 0
      ? '+'
      : whole < 0
      ? '−'
      : ''}${whole.abs()} dB';
}

/// The way of a trace as a line of stops, top to bottom: this radio, each
/// repeater, and this radio again; and on each link how well it was heard,
/// when the trace came back (owner, 2026-11-29: "make the results look
/// more modern. The db levels and such", "the pills should be the same
/// width").
class PathTraceTimeline extends StatelessWidget {
  /// The repeaters' codes, in the order the trace passes them.
  final List<String> hops;

  /// The width [hops] are written at.
  final int width;

  /// One level for each of [hops] and one more for the way home, or null
  /// while there is no answer: the way is then drawn dimmed.
  final List<double>? levels;

  /// How many of [hops] are the way out, the last of them where the trace
  /// goes; the rest are the way back. Null: no such split is known.
  final int? outHops;

  /// A repeater's name by its code, or null when no contact has it.
  final String? Function(String code, int width) nameOf;
  final int? spreadingFactor;

  const PathTraceTimeline({
    super.key,
    required this.hops,
    required this.width,
    required this.nameOf,
    this.levels,
    this.outHops,
    this.spreadingFactor,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final split = outHops != null && outHops! > 0 && outHops! < hops.length
        ? outHops!
        : null;
    final answered = levels != null && levels!.length == hops.length + 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (split != null) _LegLabel(l10n.pathTrace_out),
        _Stop(name: l10n.pathTrace_you, me: true, first: true),
        for (var i = 0; i < hops.length; i++) ...[
          if (split != null && i == split) _LegLabel(l10n.pathTrace_back),
          _Stop(
            name: nameOf(hops[i], width),
            code: hops[i],
            level: answered ? levels![i] : null,
            dimmed: !answered,
            spreadingFactor: spreadingFactor,
          ),
        ],
        _Stop(
          name: l10n.pathTrace_you,
          me: true,
          level: answered ? levels!.last : null,
          dimmed: !answered,
          spreadingFactor: spreadingFactor,
        ),
      ],
    );
  }
}

class _LegLabel extends StatelessWidget {
  final String text;
  const _LegLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall!.copyWith(
          letterSpacing: 1.1,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// One stop, the link that led to it drawn above its dot, and that link's
/// level at the end of the row.
class _Stop extends StatelessWidget {
  final String? name;
  final String? code;
  final double? level;
  final bool me, first, dimmed;
  final int? spreadingFactor;

  const _Stop({
    this.name,
    this.code,
    this.level,
    this.me = false,
    this.first = false,
    this.dimmed = false,
    this.spreadingFactor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quiet = scheme.onSurfaceVariant;
    final tier = level == null
        ? null
        : pathTraceLevelTier(level!, spreadingFactor);
    final color = tier == null
        ? quiet.withValues(alpha: 0.35)
        : signalUiForStrengthTier(tier).color;
    final text = theme.textTheme.bodyLarge!.copyWith(
      fontWeight: FontWeight.w500,
      color: dimmed ? quiet : null,
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 3,
                    color: first ? Colors.transparent : color,
                  ),
                ),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: me && !dimmed ? scheme.primary : null,
                    border: Border.all(
                      color: dimmed
                          ? quiet.withValues(alpha: 0.5)
                          : me
                          ? scheme.primary
                          : scheme.onSurface,
                      width: 2.5,
                    ),
                  ),
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              // The name on a line of its own and its code under it, so a
              // long name never changes the shape of its row.
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name ?? code!.toUpperCase(),
                    style: text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (name != null && code != null)
                    Text(
                      code!.toUpperCase(),
                      style: theme.textTheme.bodySmall!.copyWith(color: quiet),
                    ),
                ],
              ),
            ),
          ),
          if (tier != null)
            Center(child: _LevelPill(level: level!, tier: tier)),
        ],
      ),
    );
  }
}

/// A link's level: four bars, a word, the decibels. One width for every
/// row, so the three line up down the list.
class _LevelPill extends StatelessWidget {
  final double level;
  final int tier;

  const _LevelPill({required this.level, required this.tier});

  static const double width = 156;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = signalUiForStrengthTier(tier).color;
    // Four bars for the best, none for the worst.
    final lit = 4 - tier.clamp(0, 4);
    // Wider with larger type, so the word is not cut.
    final scaled = MediaQuery.textScalerOf(context).scale(width);
    return Semantics(
      label: '${pathTraceLevelWord(context.l10n, tier)}, ${pathTraceDb(level)}',
      excludeSemantics: true,
      child: Container(
        width: scaled.clamp(width, 240),
        constraints: const BoxConstraints(minHeight: 34),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 4; i++)
                  Container(
                    width: 4,
                    height: 6.0 + i * 4,
                    margin: const EdgeInsetsDirectional.only(end: 2),
                    decoration: BoxDecoration(
                      color: i < lit
                          ? color
                          : scheme.onSurfaceVariant.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(1.5),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                pathTraceLevelWord(context.l10n, tier),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge!.copyWith(color: color),
              ),
            ),
            Text(
              pathTraceDb(level),
              style: theme.textTheme.labelMedium!.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
