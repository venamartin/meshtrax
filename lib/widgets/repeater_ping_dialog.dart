import 'package:material_ui/material_ui.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/path_trace_run.dart';
import 'path_trace_timeline.dart';

/// Ping of a repeater heard directly: a trace straight to it and back,
/// answered in a small dialog (owner, 2026-11-29: "I think the Ping is
/// different. Let's not bring it to the new trace route."). It is tried
/// up to three times, as a trace is ([PathTraceRun]), and its two levels
/// are shown as the trace sheet shows them.
class RepeaterPingDialog extends StatefulWidget {
  final MeshCoreConnector connector;
  final Contact repeater;

  const RepeaterPingDialog({
    super.key,
    required this.connector,
    required this.repeater,
  });

  @override
  State<RepeaterPingDialog> createState() => _RepeaterPingDialogState();
}

class _RepeaterPingDialogState extends State<RepeaterPingDialog> {
  late PathTraceRun _run = _ping();

  PathTraceRun _ping() {
    final connector = widget.connector;
    final width = connector.pathHashByteWidth;
    final way = PathTraceWay(widget.repeater.publicKey.sublist(0, width), width);
    return PathTraceRun(
      frames: connector.receivedFrames,
      send: connector.sendFrame,
      ways: [way, way, way],
      onTag: (tag) => connector.pendingTraceTag = tag,
    );
  }

  void _again() {
    _run.dispose();
    setState(() => _run = _ping());
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  String _status(PathTraceRun run) {
    final l10n = context.l10n;
    switch (run.state) {
      case PathTraceRunState.trying:
        return run.tryNumber <= 1
            ? l10n.repeaterPing_pinging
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
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: _run,
      builder: (context, _) {
        final run = _run;
        final answer = run.answer;
        final trying = run.state == PathTraceRunState.trying;
        return AlertDialog(
          title: Text(l10n.contacts_repeaterPing),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _status(run),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                // Kept in the layout, so the dialog does not jump.
                Visibility(
                  visible: trying,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: const LinearProgressIndicator(minHeight: 3),
                ),
                const SizedBox(height: 8),
                PathTraceTimeline(
                  hops: answer?.hops ?? run.way.hops,
                  width: answer?.width ?? run.way.width,
                  levels: answer?.levels,
                  nameOf: (_, _) => widget.repeater.name,
                  spreadingFactor: widget.connector.currentSf,
                ),
              ],
            ),
          ),
          actions: [
            if (!trying)
              TextButton(
                onPressed: _again,
                child: Text(l10n.repeaterPing_again),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.common_close),
            ),
          ],
        );
      },
    );
  }
}
