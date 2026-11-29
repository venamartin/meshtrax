import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../services/path_trace_run.dart';
import 'path_trace_timeline.dart';

/// How a trace stands, small enough for a dialog or a row of a screen: a
/// line of words, a bar while it is out, and its way with a level on each
/// link once it came back. The Map's trace sheet shows the same at full
/// size. Build it again when [run] changes.
class PathTraceResult extends StatelessWidget {
  final PathTraceRun run;

  /// A repeater's name by its code, or null when no contact has it.
  final String? Function(String code, int width) nameOf;
  final int? spreadingFactor;

  /// The words while the first try is out; "Tracing…" when null.
  final String? tryingWord;

  const PathTraceResult({
    super.key,
    required this.run,
    required this.nameOf,
    this.spreadingFactor,
    this.tryingWord,
  });

  String _status(BuildContext context) {
    final l10n = context.l10n;
    switch (run.state) {
      case PathTraceRunState.trying:
        return run.tryNumber <= 1
            ? tryingWord ?? l10n.pathTrace_tracing
            : '${l10n.pathTrace_tryingAgain} · '
                  '${l10n.pathTrace_tryOf(run.tryNumber, run.tries)}';
      case PathTraceRunState.reached:
        final a = run.answer!;
        final seconds = (a.took.inMilliseconds / 1000).toStringAsFixed(1);
        return '${l10n.pathTrace_reached} · '
            '${a.tryNumber == 1 ? l10n.pathTrace_tookFirstTry(seconds) : l10n.pathTrace_tookTry(seconds, a.tryNumber)}';
      case PathTraceRunState.noAnswer:
        return '${l10n.pathTrace_noAnswer} · '
            '${l10n.pathTrace_triesCount(run.tries)}';
      case PathTraceRunState.notSent:
        return switch (run.notSent) {
          PathTraceNotSent.width => l10n.pathTrace_notSentWidth(run.way.width),
          PathTraceNotSent.offline => l10n.pathTrace_notSentOffline,
          _ => l10n.pathTrace_notSentRefused,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final answer = run.answer;
    // The way of the try that was answered, which need not be the last.
    final way = answer?.way ?? run.way;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_status(context), style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        // Kept in the layout, so nothing jumps when it ends.
        Visibility(
          visible: run.state == PathTraceRunState.trying,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: const LinearProgressIndicator(minHeight: 3),
        ),
        const SizedBox(height: 8),
        PathTraceTimeline(
          hops: answer?.hops ?? way.hops,
          width: answer?.width ?? way.width,
          levels: answer?.levels,
          outHops: way.outHops,
          nameOf: nameOf,
          spreadingFactor: spreadingFactor,
        ),
      ],
    );
  }
}
