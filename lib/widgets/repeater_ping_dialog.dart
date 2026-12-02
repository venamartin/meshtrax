import 'package:material_ui/material_ui.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/path_trace_run.dart';
import '../services/trace_stalls.dart';
import 'path_trace_result.dart';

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
    // A trace says its own code width and has none for three bytes: a
    // radio on 3-byte codes pings with two (Mesh.cpp:49-50).
    final radio = connector.pathHashByteWidth;
    final width = radio > 2 ? 2 : radio;
    final way = PathTraceWay(widget.repeater.publicKey.sublist(0, width), width);
    return PathTraceRun(
      frames: connector.receivedFrames,
      send: connector.sendFrame,
      ways: [way, way, way],
      onTag: (tag) => connector.pendingTraceTag = tag,
      stalls: TraceStalls(),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: _run,
      builder: (context, _) {
        final run = _run;
        final trying = run.state == PathTraceRunState.trying;
        return AlertDialog(
          title: Text(l10n.contacts_repeaterPing),
          content: SizedBox(
            width: 360,
            child: PathTraceResult(
              run: run,
              nameOf: (_, _) => widget.repeater.name,
              spreadingFactor: widget.connector.currentSf,
              tryingWord: l10n.repeaterPing_pinging,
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
