import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:path_graph/path_graph.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../helpers/path_helper.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/path_trace_run.dart';
import '../services/trace_stalls.dart';
import 'path_trace_result.dart';

/// A Trace button whose answer shows under it, on the screen it is on
/// (owner, 2026-11-29: Pathfinder's traces stay in Pathfinder, with the
/// map as an option). The way is tried up to three times
/// ([PathTraceRun]); once it came back, Show on map opens the Map's trace
/// sheet with the same answer, and nothing is sent again.
class PathTraceInline extends StatefulWidget {
  final MeshCoreConnector connector;
  final Widget icon;
  final String label;

  /// The way to trace, asked for at each press; null sends nothing. With
  /// no function there is no way to trace, and no button.
  final FutureOr<PathTraceWay?> Function()? wayOf;

  /// Buttons shown before this one, on its line.
  final List<Widget> before;

  /// Shown between the buttons and the answer.
  final List<Widget> notes;

  /// Shows an answered trace on the map.
  final void Function(PathTraceAnswer answer) onShowOnMap;

  /// The repeater traced to, by its whole key, when one was chosen: named
  /// for its code before another repeater with the same code.
  final String? chosenKey;

  /// Pathfinder's graph: a code on the way is named for the repeater it
  /// heard advertise with it.
  final PathGraph? graph;

  const PathTraceInline({
    super.key,
    required this.connector,
    required this.icon,
    required this.label,
    required this.wayOf,
    required this.onShowOnMap,
    this.before = const [],
    this.notes = const [],
    this.chosenKey,
    this.graph,
  });

  @override
  State<PathTraceInline> createState() => _PathTraceInlineState();
}

class _PathTraceInlineState extends State<PathTraceInline>
    with AutomaticKeepAliveClientMixin {
  PathTraceRun? _run;

  // In a list: scrolled out of sight, a trace that is out and its answer
  // are kept.
  @override
  bool get wantKeepAlive => _run != null;

  Future<void> _trace() async {
    final way = await widget.wayOf?.call();
    if (way == null || !mounted) return;
    final connector = widget.connector;
    _run?.dispose();
    setState(() {
      _run = PathTraceRun(
        frames: connector.receivedFrames,
        send: connector.sendFrame,
        ways: [way, way, way],
        // So Pathfinder knows each answer for mine and learns from it.
        onTag: (tag) => connector.pendingTraceTag = tag,
        stalls: TraceStalls(),
      );
    });
    updateKeepAlive();
  }

  @override
  void dispose() {
    _run?.dispose();
    super.dispose();
  }

  /// A repeater by its code, among the radio's contacts.
  String? _nameOf(String code, int width) {
    final want = code.toUpperCase();
    bool coded(Contact c) =>
        c.publicKey.length >= width &&
        PathHelper.hopHex(PathHelper.pubKeyPrefix(c.publicKey, stride: width))
                .toUpperCase() ==
            want;
    final contacts = widget.connector.allContacts;
    final chosen = widget.chosenKey?.toLowerCase();
    for (final c in contacts) {
      if (c.publicKeyHex == chosen && coded(c)) return c.name;
    }
    final graph = widget.graph;
    final node = graph != null && graph.hashWidthBytes == width
        ? graph.snapshot().nodes[want]
        : null;
    if (node?.pubkey case final key?) {
      final heard = key.toLowerCase();
      for (final c in contacts) {
        if (c.publicKeyHex == heard) return c.name;
      }
      return node!.name;
    }
    for (final c in contacts) {
      if (c.type == advTypeRepeater && coded(c)) return c.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final run = _run;
    return ListenableBuilder(
      listenable: run ?? const _Still(),
      builder: (context, _) {
        final trying = run?.state == PathTraceRunState.trying;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                ...widget.before,
                if (widget.wayOf != null)
                  OutlinedButton.icon(
                    onPressed: trying ? null : _trace,
                    icon: widget.icon,
                    label: Text(widget.label),
                  ),
              ],
            ),
            ...widget.notes,
            if (run != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: PathTraceResult(
                    run: run,
                    nameOf: _nameOf,
                    spreadingFactor: widget.connector.currentSf,
                  ),
                ),
              ),
            if (run?.answer case final answer?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: OutlinedButton.icon(
                  onPressed: () => widget.onShowOnMap(answer),
                  icon: const Icon(Icons.map_outlined),
                  label: Text(context.l10n.pathTrace_showOnMap),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Nothing to listen to: no trace was sent yet.
class _Still implements Listenable {
  const _Still();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
