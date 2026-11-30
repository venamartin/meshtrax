import 'dart:async';
import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:file_selector/file_selector.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_graph/path_graph.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/path_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/app_settings_service.dart';
import '../services/path_graph/frame_adapter.dart';
import '../services/path_graph/graph_book.dart';
import '../services/path_graph/path_graph_service.dart';
import '../utils/contact_search.dart';
import '../widgets/mention_composer.dart';
import '../widgets/pathfinder_help_dialog.dart';
import '../widgets/pathfinder_mesh_banner.dart';
import '../widgets/routing_dialog.dart';
import 'path_graph_diagnostics_screen.dart';
import '../models/map_focus.dart';
import '../services/path_trace_run.dart';
import '../widgets/path_trace_inline.dart';
import 'map_screen.dart';

/// Why Pathfinder has no route, in plain words. [back]: the way back from
/// a contact; [fromRepeater]: the way back from a repeater. Every reason
/// has its text in every case, so a new one cannot reach the screen as a
/// code name.
String floodReasonText(FloodReason reason,
    {bool back = false, bool fromRepeater = false}) {
  if (back && fromRepeater) {
    return switch (reason) {
      FloodReason.noEvidence => 'no repeater this radio hears is known yet',
      FloodReason.noProvenEndpoint =>
        'no repeater this radio hears is confirmed yet',
      FloodReason.noCorridor =>
        'no chain of repeaters joins it to one this radio hears',
      FloodReason.overBudget => 'the way back is too long',
      FloodReason.doorstepsFailing =>
        'the repeaters that hear me have not answered my last sends',
      FloodReason.doorstepsQuiet =>
        'the repeaters that hear me have gone quiet',
      FloodReason.doorstepsMoving =>
        'the repeaters that hear me are moving and none has answered me lately',
      FloodReason.theirDoorstepsFailing =>
        'the repeaters that hear it have not got my last sends through to it',
      FloodReason.doorstepsNotHere =>
        'no repeater has been heard hearing me around here yet',
      FloodReason.movedSinceTheyReachedMe =>
        'I have moved since it last got a packet of mine',
    };
  }
  if (back) {
    return switch (reason) {
      FloodReason.noEvidence =>
        'nothing flooded by them has been heard yet — direct replies carry no path',
      FloodReason.noProvenEndpoint =>
        'no repeater that hears them is confirmed yet',
      FloodReason.noCorridor =>
        'a repeater hears them and one hears me, but no chain of repeaters '
            'joins them',
      FloodReason.overBudget => 'the way back is too long',
      FloodReason.doorstepsFailing =>
        'the repeaters that hear me have not answered my last sends',
      FloodReason.doorstepsQuiet =>
        'the repeaters that hear me have gone quiet',
      FloodReason.doorstepsMoving =>
        'the repeaters that hear me are moving and none has answered me lately',
      FloodReason.theirDoorstepsFailing =>
        'the repeaters that hear it have not got my last sends through to it',
      FloodReason.doorstepsNotHere =>
        'no repeater has been heard hearing me around here yet',
      FloodReason.movedSinceTheyReachedMe =>
        'I have moved since they last got a packet of mine',
    };
  }
  return switch (reason) {
    FloodReason.noEvidence => 'nothing known on one side yet',
    FloodReason.noProvenEndpoint =>
      'no repeater that hears me is confirmed yet — a delivery, trace or '
          'Discover confirms one',
    FloodReason.noCorridor =>
      'no chain of repeaters joins one that hears me to one that hears them',
    FloodReason.overBudget => 'route too long',
    FloodReason.doorstepsFailing =>
      'my repeaters have not answered my last sends — flooding so one can '
          'prove itself again',
    FloodReason.doorstepsQuiet =>
      'every repeater that hears me has gone quiet — flooding to find one',
    FloodReason.doorstepsMoving =>
      'the repeaters that hear me are moving and none has answered me lately '
          '— flooding to find one',
    FloodReason.theirDoorstepsFailing =>
      'the repeaters that hear them have not got my last sends through to them',
    FloodReason.doorstepsNotHere =>
      'no repeater has been heard hearing me around here yet — flooding so '
          'one can',
    FloodReason.movedSinceTheyReachedMe =>
      'I have moved since they last got a packet of mine and their way back '
          'ends where I was — flooding so their radio learns the new one',
  };
}

/// Why Pathfinder treats a repeater as moving, in plain words.
String movingReasonText(MovingStatus status) => switch (status.reason) {
      MovingReason.manual => 'you said it moves',
      MovingReason.manualWithMe => 'you said it moves with you',
      MovingReason.advertMoved => 'its advert showed it somewhere else',
      MovingReason.ridesWithMe =>
        'it keeps hearing me while meeting repeaters it never had, so it '
            'seems to ride with me',
      MovingReason.newLinks => 'it keeps meeting repeaters it never had',
      MovingReason.sharedCode => '${status.sharedKeys} radios use this code, '
          'so it seems to be in several places',
    };

/// Why [first] leads although a later route in [shown] reads a higher %,
/// or null when the order agrees with the %. A route a flood of mine just
/// took leads for [liveRouteMinutes]; otherwise the search weighs the
/// repeaters at each end three times their share of the % and charges a
/// little per hop (field rule 2026-09-25), so the first has the stronger
/// ends or the fewer hops.
String? routeLeadReason(
  RouteResult first,
  List<PathResult> shown, {
  required num liveRouteMinutes,
}) {
  final higher = shown
      .skip(1)
      .whereType<RouteResult>()
      .where((r) => r.estDelivery > first.estDelivery)
      .firstOrNull;
  if (higher == null) return null;
  final live = first.liveAgeMillis;
  if (live != null) {
    final minutes = live ~/ 60000;
    return 'First because a flood of yours reached them this way '
        '${minutes < 1 ? 'just now' : '$minutes min ago'}: that route leads '
        'for ${liveRouteMinutes.round()} minutes';
  }
  // The % without its links: what the two end repeaters contribute.
  double ends(RouteResult r) =>
      r.estDelivery / r.hopProbabilities.fold(1.0, (a, p) => a * p);
  return ends(first) > ends(higher)
      ? 'First because its end repeaters hear better, which counts for more '
          'than the % shows'
      : 'First because it has fewer hops, and each hop counts for more than '
          'the % shows';
}

/// Pathfinder: the repeaters around this radio, and how it would reach
/// whoever is picked. Laid out like the room server screen. While the
/// switch is on, the routes shown here are the ones DMs, logins and
/// repeater commands try first; the screen itself only reads the graph
/// (Discover and the backup tools aside). Strings are deliberately not
/// localized; this is a lab screen.
class PathGraphScreen extends StatefulWidget {
  const PathGraphScreen({super.key, this.initialTargetKey});

  /// Open with this contact (pubkey hex) already picked — the routing
  /// dialog's "What Pathfinder knows" link.
  final String? initialTargetKey;

  @override
  State<PathGraphScreen> createState() => _PathGraphScreenState();
}

/// Read-only view of the graph, taken once per build.
typedef GraphSnapshot = ({
  Map<String, NodeState> nodes,
  Map<(String, String), EdgeState> edges
});

/// What the search box resolved to: a contact, or a bare repeater hash
/// the graph met only as a hop. [isNode] says the search routes TO it
/// (a repeater) rather than through its doorsteps (a person or room).
/// [alsoHop]: a chat contact whose hash the graph also met as a hop.
typedef _Target = ({
  Contact? contact,
  String? hash,
  bool isNode,
  bool alsoHop,
});

class _PathGraphScreenState extends State<PathGraphScreen> {
  /// A contact's pubkey hex, or a bare repeater hash the graph knows.
  /// Resolved on every build so a refreshed contact list or a cleared
  /// graph never leaves the picker pointing at a vanished object.
  String? _targetKey;

  /// A chat contact also seen as a hop, shown in the repeater view on
  /// request (the contact view is what DMs use, so it is the default).
  String? _repeaterViewKey;
  String _query = '';
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _targetKey = widget.initialTargetKey;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _fmtPath(List<int> bytes, int width) => PathHelper.getHops(bytes,
          stride: width)
      .map(PathHelper.hopHex)
      .join(' › ');

  static String _pct(double p) => '${(p * 100).toStringAsFixed(0)}%';

  static String _db(double? v) => v == null ? '—' : v.toStringAsFixed(1);

  static String _timeOf(BuildContext context, int millis) {
    if (millis == 0) return '—';
    final t = DateTime.fromMillisecondsSinceEpoch(millis);
    return '${DateTimeHelper.dayMonth(context, t)} '
        '${DateTimeHelper.time(context, t, seconds: true)}';
  }

  String _hashOf(PathGraph graph, Contact c) => PathHelper.hopHex(
      PathHelper.pubKeyPrefix(c.publicKey, stride: graph.hashWidthBytes));

  Future<void> _backup(PathGraph graph) async {
    // The areas the radio has been heard in are a coarse history of
    // where it went (about 500 m, by the day): the user decides whether
    // a file carries them (owner, 2026-10-25).
    var includePlaces = false;
    if (graph.hasPlaces) {
      final choice = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Include where you have been?'),
          content: const Text(
              'This backup can include which repeaters heard this radio in '
              'each area of about 500 m over the last 30 days. It never '
              'holds your exact position. Include it?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Leave it out'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Include'),
            ),
          ],
        ),
      );
      if (choice == null || !mounted) return;
      includePlaces = choice;
    }
    final document = context
        .read<PathGraphService>()
        .backupDocument(includePlaces: includePlaces);
    if (document == null) return;
    final doc = const JsonEncoder.withIndent(' ').convert(document);
    // The system save dialog, like the log export: the silent save lands
    // in the app's private folder where nobody can find it.
    final String? saved;
    try {
      saved = await FileSaver.instance.saveAs(
        name: 'path-graph-${DateTime.now().toIso8601String().substring(0, 10)}',
        bytes: utf8.encode(doc),
        fileExtension: 'json',
        mimeType: MimeType.json,
      );
    } catch (e) {
      if (mounted) {
        showDismissibleSnackBar(context, content: Text('Backup failed: $e'));
      }
      return;
    }
    if (mounted && saved != null && saved.isNotEmpty) {
      showDismissibleSnackBar(context, content: Text('Backup saved to $saved'));
    }
  }

  Future<void> _restore(PathGraph graph) async {
    final file = await openFile(acceptedTypeGroups: const [
      XTypeGroup(
          label: 'Path graph backup',
          extensions: ['json'],
          uniformTypeIdentifiers: ['public.json'])
    ]);
    if (file == null) return;
    final Map<String, dynamic> doc;
    try {
      doc = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    } catch (_) {
      if (mounted) {
        showDismissibleSnackBar(context,
            content: const Text(
                'Restore failed: this file is not a Pathfinder backup'));
      }
      return;
    }
    if (!mounted || !await confirmRestore(context, doc)) return;
    try {
      await graph.loadSession(doc);
      if (mounted) {
        showDismissibleSnackBar(context,
            content: const Text('Backup restored'));
        setState(() {});
      }
    } on FormatException catch (e) {
      if (mounted) {
        showDismissibleSnackBar(context,
            content: Text('Restore failed: ${e.message}'));
      }
    } catch (e) {
      if (mounted) {
        showDismissibleSnackBar(context, content: Text('Restore failed: $e'));
      }
    }
  }

  /// The remote probe: a flooded request the contact answers with a
  /// flooded reply, so one exchange teaches both routes — including their
  /// doorstep, which listening only learns when they happen to flood.
  Future<void> _discover(Contact target) async {
    final adapter = context.read<PathGraphService>().adapter;
    final connector = context.read<MeshCoreConnector>();
    if (adapter == null) return;
    final key = target.publicKeyHex.toLowerCase();
    // The radio drops a pending request's answer when another request or
    // send starts, and a send's SENT could be read as this one's.
    if (!connector.isConnected || connector.hasSendsInFlight) {
      setState(() => adapter.discoveryStatus[key] =
          'busy — wait for messages in flight to finish, then ask again');
      return;
    }
    try {
      await connector.sendFrame(buildPathDiscoveryReq(target.publicKey));
      adapter.beginDiscovery(key, 'asking ${target.name} for both routes…');
    } catch (e) {
      adapter.cancelDiscovery();
      adapter.discoveryStatus[key] = 'could not send: $e';
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsService>();
    final service = context.watch<PathGraphService>();
    final connector = context.watch<MeshCoreConnector>();
    final graph = service.graph;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.settings_pathGraph),
            const Text('Routes learned from what the radio hears',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal)),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: context.l10n.pathfinderHelp_title,
            onPressed: () =>
                PathfinderHelpDialog.show(context, offerDontShowAgain: false),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: Text(context.l10n.settings_pathGraph),
              subtitle: Text(context.l10n.settings_pathGraphSubtitle),
              value: settings.settings.pathGraphEnabled,
              onChanged: (v) async {
                await settings.setPathGraphEnabled(v);
                // Switched on: say what it does and that it needs time to
                // learn, once, unless the user asked not to see it again.
                if (v && context.mounted) {
                  await PathfinderHelpDialog.showIfNotSeen(context);
                }
              },
            ),
            const SizedBox(height: 16),
            if (graph == null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(service.lastError == null
                      ? 'Graph is off. Turn it on and connect a radio.'
                      : 'Pathfinder could not open its database, so it is '
                          'off. Messages still send the normal way. '
                          'Details: ${service.lastError}'),
                ),
              )
            else
              ..._body(context, graph, service, connector),
          ],
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, PathGraph graph,
      PathGraphService service, MeshCoreConnector connector) {
    final snap = graph.snapshot();
    final contacts = connector.allContacts.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final contactByHash = <String, Contact>{
      for (final c in contacts.reversed) _hashOf(graph, c): c,
    };
    final target = _resolveTarget(contacts, graph, snap);
    final contact = target.contact;
    final throughDoorsteps = contact != null && !target.isNode;
    final mine = _ranked(graph, graph.egressCandidates());

    return [
      if (service.graphEntry case final entry?) ...[
        _graphCard(context, service, entry),
        const SizedBox(height: 16),
      ],
      _headerCard(context, connector, snap, service, mine),
      const SizedBox(height: 24),
      _sectionTitle('Direct repeaters (${mine.length})',
          subtitle: _tableSummary(mine)),
      const SizedBox(height: 8),
      _doorstepTable(graph, snap, contactByHash, mine, isSelf: true),
      const SizedBox(height: 24),
      _sectionTitle('Find a route'),
      const SizedBox(height: 8),
      TextField(
        controller: _search,
        decoration: InputDecoration(
          hintText: 'Contact, room or repeater — name or hash',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          isDense: true,
        ),
        onChanged: (v) => setState(() => _query = v),
      ),
      if (_query.trim().isNotEmpty)
        _picker(context, graph, snap, contacts, contactByHash)
      else if (target.hash == null)
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
          child: Text('Pick someone to see how Pathfinder would reach them.',
              style: TextStyle(color: Colors.grey[600])),
        ),
      if (target.hash != null) ...[
        const SizedBox(height: 16),
        _targetHeader(target),
        if (throughDoorsteps) ...[
          const SizedBox(height: 16),
          ...() {
            final theirs =
                _ranked(graph, graph.ingressCandidates(contact.publicKeyHex));
            return [
              _sectionTitle('Repeaters that hear ${contact.name} (${theirs.length})',
                  subtitle: _tableSummary(theirs)),
              const SizedBox(height: 8),
              _doorstepTable(graph, snap, contactByHash, theirs,
                  isSelf: false, who: contact.name),
            ];
          }(),
        ],
        const SizedBox(height: 24),
        _sectionTitle('Routes to ${contact?.name ?? target.hash}',
            subtitle: 'In the order Pathfinder ranks them'),
        const SizedBox(height: 8),
        _routeList(graph, _forwardRoutes(graph, target), back: false),
        // A repeater, known as a contact or only as a hop: a trace needs its
        // path and no more.
        if (!throughDoorsteps &&
            (contact == null || contact.type == advTypeRepeater)) ...[
          const SizedBox(height: 8),
          _repeaterTrace(
            graph,
            target.hash!,
            contact?.name,
            chosenKey: contact?.publicKeyHex,
          ),
        ],
        if (throughDoorsteps) ...[
          const SizedBox(height: 8),
          _probeButtons(graph, contact, service.adapter),
          const SizedBox(height: 24),
          _sectionTitle('Routes back from ${contact.name}'),
          const SizedBox(height: 8),
          _routeList(graph, _backRoutes(graph, contact), back: true),
        ] else ...[
          const SizedBox(height: 24),
          _sectionTitle('Routes back from ${contact?.name ?? target.hash}'),
          const SizedBox(height: 8),
          _routeList(graph, _backRoutesFromRepeater(graph, target.hash!),
              back: true, fromRepeater: true),
        ],
      ],
      ..._movingList(graph, snap, contactByHash, mine),
      const SizedBox(height: 24),
      const Text('More',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      _navCard(
        icon: Icons.monitor_heart,
        title: 'Diagnostics',
        subtitle: 'Packets heard, counters and every repeater the graph knows',
        color: Colors.teal,
        onTap: () async {
          final hash = await Navigator.push<String>(
            context,
            MaterialPageRoute(
                builder: (_) => const PathGraphDiagnosticsScreen()),
          );
          if (hash != null && mounted) setState(() => _targetKey = hash);
        },
      ),
      const SizedBox(height: 12),
      _navCard(
        icon: Icons.save_alt,
        title: 'Backup & restore',
        subtitle: 'Save, restore or clear what Pathfinder learned',
        color: Colors.indigo,
        onTap: () => _showBackupSheet(graph),
      ),
    ];
  }

  _Target _resolveTarget(
      List<Contact> contacts, PathGraph graph, GraphSnapshot snap) {
    final key = _targetKey?.toLowerCase();
    Contact? byKey(String? pk) => pk == null
        ? null
        : contacts.cast<Contact?>().firstWhere(
            (c) => c!.publicKeyHex.toLowerCase() == pk.toLowerCase(),
            orElse: () => null);
    var contact = byKey(key);
    String? bareHash;
    if (contact == null && key != null) {
      // A hash picked from the graph's own list: back to its contact by
      // the key the graph stored for it, else by a hash only one contact
      // has.
      final nodeKey = snap.nodes.keys.cast<String?>().firstWhere(
          (k) => k!.toLowerCase() == key, orElse: () => null);
      if (nodeKey != null) {
        contact = byKey(snap.nodes[nodeKey]!.pubkey);
        if (contact == null) {
          final same = contacts
              .where((c) => _hashOf(graph, c).toLowerCase() == key)
              .toList();
          if (same.length == 1) contact = same.single;
        }
        if (contact == null) bareHash = nodeKey;
      }
    }
    // Only a repeater forwards packets, so only a repeater is a node the
    // search can route TO. A room or sensor is reached through its
    // doorsteps like a chat contact (it never appears as a hop). A chat
    // contact the graph has also met as a hop opens as a contact too,
    // since that is how DMs reach it; the repeater view is one tap away.
    final hash = contact != null ? _hashOf(graph, contact) : bareHash;
    final alsoHop = contact != null &&
        contact.type == advTypeChat &&
        snap.nodes.containsKey(hash);
    final isNode = contact == null ||
        contact.type == advTypeRepeater ||
        (alsoHop && _repeaterViewKey == contact.publicKeyHex);
    return (contact: contact, hash: hash, isNode: isNode, alsoHop: alsoHop);
  }

  // ---------------------------------------------------------------- header

  Widget _headerCard(BuildContext context, MeshCoreConnector connector,
      GraphSnapshot snap,
      PathGraphService service, List<Candidate> mine) {
    final hearMe = mine.where((c) => c.proven).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: RoutingIcon.pathfinderColor(context),
              child: const Icon(RoutingIcon.icon, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(connector.selfName ?? 'Pathfinder',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
                '$hearMe repeaters hear me · ${snap.nodes.length} repeaters known',
                style: TextStyle(fontSize: 14, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(RoutingIcon.icon,
                    size: 16, color: RoutingIcon.pathfinderColor(context)),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                      'Pathfinder sends: ${service.graphDelivered} delivered · '
                      '${service.graphFailed} failed',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Which graph is open, out of those this preset keeps, and the way to
  /// another (owner, 2026-10-26: Washington runs the same preset as
  /// Monterey Bay, so the preset alone cannot keep them apart).
  Widget _graphCard(
      BuildContext context, PathGraphService service, GraphEntry entry) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.hub_outlined),
        title: Text('Graph: ${entry.label}'),
        subtitle: Text(entry.name == null
            ? 'One for each mesh; this preset can keep several'
            : entry.mesh.label),
        trailing: TextButton(
          onPressed: () => _pickGraph(context, service, entry),
          child: const Text('Change'),
        ),
      ),
    );
  }

  Future<void> _pickGraph(
      BuildContext context, PathGraphService service, GraphEntry open) async {
    String size(int? bytes) => bytes == null
        ? 'Nothing learned yet'
        : bytes < 1024 * 1024
            ? '${(bytes / 1024).ceil()} KB'
            : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setDialogState) {
          final graphs = GraphBook.graphsFor(open.mesh);
          final current = service.graphEntry;
          return AlertDialog(
            title: const Text('Pathfinder graphs'),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('For ${open.mesh.label}. Keep one for each mesh on '
                        'this preset: home, and where you travel. The one you '
                        'pick stays until you change it.'),
                    const SizedBox(height: 8),
                    for (final g in graphs)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(g == current
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked),
                        title: Text(g.label),
                        subtitle: FutureBuilder<int?>(
                          future: service.graphFileBytes(g),
                          builder: (_, snap) => Text(size(snap.data)),
                        ),
                        onTap: g == current
                            ? null
                            : () async {
                                Navigator.pop(dialog);
                                await service.switchGraph(g);
                              },
                        trailing: PopupMenuButton<String>(
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                                value: 'rename', child: Text('Rename')),
                            if (g != current && !g.isDefault)
                              const PopupMenuItem(
                                  value: 'delete', child: Text('Delete')),
                          ],
                          onSelected: (action) async {
                            if (action == 'rename') {
                              final name = await showGraphNameDialog(dialog,
                                  title: 'Rename graph', initial: g.label);
                              if (name == null) return;
                              await service.renameGraph(g, name);
                            } else {
                              if (!await _confirmDeleteGraph(dialog, g)) {
                                return;
                              }
                              await service.deleteGraph(g);
                            }
                            if (dialog.mounted) setDialogState(() {});
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  final name = await showGraphNameDialog(dialog);
                  if (name == null || !dialog.mounted) return;
                  Navigator.pop(dialog);
                  await service.createGraph(name);
                },
                child: const Text('New graph'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<bool> _confirmDeleteGraph(BuildContext context, GraphEntry g) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text('Delete "${g.label}"?'),
          content: const Text(
              'Everything Pathfinder learned on that mesh is gone for good.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  Widget _sectionTitle(String title, {String? subtitle}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (subtitle != null)
            Text(subtitle,
                style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        ],
      );

  /// The hub screen's navigation card (second copy in the app).
  Widget _navCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style:
                            TextStyle(fontSize: 14, color: Colors.grey[600])),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- moving

  /// Repeaters tagged as moving, whether their tag acts on routes yet or
  /// is still only watched. Tap one for its sheet and its switch.
  List<Widget> _movingList(PathGraph graph, GraphSnapshot snap,
      Map<String, Contact> contactByHash, List<Candidate> mine) {
    final moving = graph.movingRepeaters().entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    if (moving.isEmpty) return const [];
    final minutes = graph.config.mobileFreshMinutes.round();
    return [
      const SizedBox(height: 24),
      _sectionTitle('Moving repeaters (${moving.length})',
          subtitle: 'Their links count for $minutes minutes after they were '
              'last heard'),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            for (final e in moving)
              ListTile(
                leading: Icon(Icons.directions_car,
                    color: e.value.acts ? Colors.orange : Colors.grey),
                title: Text(snap.nodes[e.key]?.name ?? e.key),
                subtitle: Text('${e.key} · ${movingReasonText(e.value)}'
                    '${e.value.acts ? '' : ' (watching only)'}'),
                onTap: () => _showRepeaterSheet(
                    graph, snap, contactByHash, e.key,
                    row: mine.where((c) => c.repeaterHash == e.key).firstOrNull),
              ),
          ],
        ),
      ),
    ];
  }

  /// Whether [hash] moves and why, as one line of its sheet; tapping it
  /// opens the switch.
  Widget _movingTile(PathGraph graph, String hash, VoidCallback onChanged) {
    final status = graph.movingStatus(hash);
    final minutes = graph.config.mobileFreshMinutes.round();
    final summary = switch (status) {
      null => 'Pathfinder treats it as a fixed repeater.',
      MovingStatus(acts: false) =>
        'Pathfinder thinks it moves: ${movingReasonText(status)}. Watching '
            'only — routes still treat it as fixed.',
      MovingStatus(withMe: true) =>
        'Moves with me: ${movingReasonText(status)}. It counts as hearing me '
            'any time; its links count for $minutes minutes after they were '
            'last heard.',
      _ => 'Moves: ${movingReasonText(status)}. Everything about it counts '
          'for $minutes minutes after it was last heard.',
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.directions_car,
          color: (status?.acts ?? false) ? Colors.orange : Colors.grey),
      title: const Text('Does it move?'),
      subtitle: Text(summary),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _pickMoving(graph, hash, onChanged),
    );
  }

  /// The user's word on [hash], in a dialog like the language picker:
  /// picking one closes it.
  Future<void> _pickMoving(
          PathGraph graph, String hash, VoidCallback onChanged) =>
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Does it move?'),
          contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
          content: SingleChildScrollView(
            child: RadioGroup<MovingOverride?>(
              groupValue: graph.snapshot().nodes[hash]?.movingOverride,
              onChanged: (value) {
                context.read<PathGraphService>().setMovingOverride(hash, value);
                Navigator.pop(dialog);
                onChanged();
              },
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<MovingOverride?>(
                    title: Text('Let Pathfinder decide'),
                    value: null,
                  ),
                  RadioListTile<MovingOverride?>(
                    title: Text('Moves'),
                    subtitle: Text("Someone else's, in a car or carried"),
                    value: MovingOverride.moves,
                  ),
                  RadioListTile<MovingOverride?>(
                    title: Text('Moves with me'),
                    subtitle: Text('In my car: it always hears me'),
                    value: MovingOverride.withMe,
                  ),
                  RadioListTile<MovingOverride?>(
                    title: Text('Stays put'),
                    value: MovingOverride.staysPut,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(context.l10n.common_cancel),
            ),
          ],
        ),
      );

  // ---------------------------------------------------------------- tables

  /// Doorstep rows in the router's own order (confidence: tally blended
  /// with the measured link). DIRECT is a zero-hop link, not a repeater.
  List<Candidate> _ranked(PathGraph graph, List<Candidate> list) =>
      list.where((c) => c.repeaterHash != directHash).toList()
        ..sort((a, b) => graph
            .doorstepConfidence(b)
            .compareTo(graph.doorstepConfidence(a)));

  String? _tableSummary(List<Candidate> ranked) {
    if (ranked.isEmpty) return null;
    final twoWay = ranked.where((c) => c.proven && c.heard).length;
    return '$twoWay two-way · best ${ranked.first.repeaterHash}';
  }

  /// One table of doorsteps: who, the link both ways, and the score the
  /// router prices it at. My own rows are a guess until confirmed (I may
  /// hear a mountaintop that cannot hear me); a contact's heard-from row
  /// is already a route end (a repeater that hears a handheld reaches it).
  Widget _doorstepTable(PathGraph graph, GraphSnapshot snap,
      Map<String, Contact> contactByHash, List<Candidate> ranked,
      {required bool isSelf, String who = 'them'}) {
    final small = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: Colors.grey[600], fontWeight: FontWeight.w500);
    Widget cell(String text, {double width = 64, TextAlign align = TextAlign.center,
            TextStyle? style}) =>
        SizedBox(width: width, child: Text(text, textAlign: align, style: style));

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          children: [
            Row(children: [
              const SizedBox(width: 28),
              Expanded(child: Text('Repeater', style: small)),
              cell('Heard me', style: small),
              cell('I heard', style: small),
              cell('Score', width: 56, align: TextAlign.right, style: small),
            ]),
            const Divider(),
            if (ranked.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('nothing yet'),
              ),
            for (final c in ranked)
              InkWell(
                onTap: () => _showRepeaterSheet(
                    graph, snap, contactByHash, c.repeaterHash,
                    row: c, isSelf: isSelf, who: who),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    SizedBox(
                      width: 28,
                      child: Icon(
                        c.proven ? Icons.verified : Icons.hearing,
                        size: 18,
                        color: c.proven ? Colors.green : Colors.grey,
                      ),
                    ),
                    Expanded(
                      child: Text(c.repeaterHash,
                          style: const TextStyle(fontFamily: 'monospace')),
                    ),
                    cell(_db(c.uplinkSnr)),
                    cell(_db(c.downlinkSnr)),
                    cell(_pct(graph.doorstepConfidence(c)),
                        width: 56, align: TextAlign.right),
                  ]),
                ),
              ),
            const Divider(),
            Wrap(spacing: 12, runSpacing: 4, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.verified, size: 14, color: Colors.green),
                Flexible(
                  child: Text(isSelf ? ' they hear me' : ' reaches $who',
                      style: small),
                ),
              ]),
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.hearing, size: 14, color: Colors.grey),
                Flexible(
                  child: Text(isSelf ? ' heard only' : ' hears $who',
                      style: small),
                ),
              ]),
              Text('signal in dB', style: small),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150,
              child: Text(label,
                  style: TextStyle(
                      color: Colors.grey[600], fontWeight: FontWeight.w500)),
            ),
            Expanded(child: Text(value)),
          ],
        ),
      );

  /// A repeater's sheet: what this table row knows about it, when opened
  /// from one ([row]: one of mine when [isSelf], else one of [who]'s), and
  /// whether it moves (tap for the switch).
  void _showRepeaterSheet(PathGraph graph, GraphSnapshot snap,
      Map<String, Contact> contactByHash, String hash,
      {Candidate? row, bool isSelf = true, String who = 'them'}) {
    final node = snap.nodes[hash];
    final known = contactByHash[hash];
    final name = node?.name ?? known?.name ?? hash;
    final pubkey = node?.pubkey ?? known?.publicKeyHex;
    // Draggable: a swipe down from the top of a long sheet closes it
    // instead of only scrolling it.
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.25,
        maxChildSize: 0.9,
        builder: (context, scroll) => StatefulBuilder(
          builder: (context, setSheetState) => ListView(
            controller: scroll,
            padding: EdgeInsets.fromLTRB(
                16, 0, 16, 16 + MediaQuery.paddingOf(context).bottom),
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              Text(hash,
                  style: TextStyle(
                      fontFamily: 'monospace', color: Colors.grey[600])),
              const Divider(),
              _infoRow('Public key',
                  pubkey == null ? '—' : '${pubkey.substring(0, 12).toUpperCase()}…'),
              if (row case final c?) ...[
                _infoRow('Confidence', _pct(graph.doorstepConfidence(c))),
                _infoRow('Weight', c.weight.toStringAsFixed(2)),
                _infoRow(
                    isSelf ? 'Times I heard it' : 'Times it carried their packets',
                    '${c.finalCount}'),
                _infoRow(isSelf ? 'Times it heard me' : 'Times it reached $who',
                    '${c.provenCount}'),
                _infoRow('How it heard me', '${_db(c.uplinkSnr)} dB'),
                _infoRow('How I heard it', '${_db(c.downlinkSnr)} dB'),
                _infoRow('Last seen', _timeOf(context, c.lastSeen)),
                _infoRow('Last proof',
                    c.provenAt == null ? 'never' : _timeOf(context, c.provenAt!)),
                _infoRow('Evidence', switch (c.tier) {
                  EvidenceTier.inferred => 'heard only',
                  EvidenceTier.proven => 'confirmed',
                  EvidenceTier.direct => 'direct',
                }),
              ],
              const Divider(),
              _repeaterTrace(
                graph,
                hash,
                node?.name ?? known?.name,
                chosenKey: pubkey,
              ),
              const Divider(),
              _movingTile(graph, hash, () {
                setSheetState(() {});
                setState(() {});
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- picker

  /// The same icon and colour the contact list uses for a type.
  Widget _typeIcon(int type) {
    final (icon, color) = switch (type) {
      advTypeChat => (Icons.person, Colors.blue),
      advTypeRepeater => (Icons.cell_tower, Colors.orange),
      advTypeRoom => (Icons.meeting_room, Colors.purple),
      advTypeSensor => (Icons.sensors, Colors.green),
      _ => (Icons.device_unknown, Colors.grey),
    };
    return Icon(icon, color: color, size: 20);
  }

  void _pick(String key) {
    setState(() {
      _targetKey = key;
      _query = '';
      _search.clear();
    });
    FocusScope.of(context).unfocus();
  }

  Widget _picker(BuildContext context, PathGraph graph, GraphSnapshot snap,
      List<Contact> contacts, Map<String, Contact> contactByHash) {
    final query = _query.trim();
    final matches = contacts.where((c) => matchesContactQuery(c, query)).toList();
    // Repeaters the graph met only as hops: no contact record at all.
    final hashMatches = snap.nodes.keys
        .where((h) =>
            !contactByHash.containsKey(h) && h.startsWith(query.toUpperCase()))
        .toList()
      ..sort();
    const shown = 12;
    final total = matches.length + hashMatches.length;
    final rows = <Widget>[
      for (final c in matches.take(shown))
        ListTile(
          leading: c.type == advTypeRoom
              ? CircleAvatar(child: _typeIcon(c.type))
              : mentionAvatar(c, Theme.of(context).colorScheme),
          title: Text(c.name,
              style: const TextStyle(fontWeight: FontWeight.w500)),
          subtitle: Text(_hashOf(graph, c),
              style: const TextStyle(fontFamily: 'monospace')),
          onTap: () => _pick(c.publicKeyHex),
        ),
      for (final h in hashMatches.take(shown - matches.length.clamp(0, shown)))
        ListTile(
          leading: const CircleAvatar(
              radius: 16, child: Icon(Icons.alt_route, size: 16)),
          title: Text(h, style: const TextStyle(fontFamily: 'monospace')),
          subtitle: Text(snap.nodes[h]?.name ?? 'heard as a hop'),
          onTap: () => _pick(h),
        ),
      if (total == 0)
        const ListTile(title: Text('no match'))
      else if (total > shown)
        ListTile(
            title: Text('+${total - shown} more — keep typing',
                style: TextStyle(color: Colors.grey[600]))),
    ];
    return MentionsPanel(
        itemCount: rows.length, itemBuilder: (_, i) => rows[i]);
  }

  Widget _targetHeader(_Target t) {
    final contact = t.contact;
    final notes = [
      if (t.alsoHop) 'also seen as a repeater hop',
      if (contact == null)
        'known only as a hop in other people\'s paths — no contact record',
    ];
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: contact != null
                ? _typeIcon(contact.type)
                : const Icon(Icons.alt_route, size: 20),
            title: Text(contact?.name ?? t.hash!,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text([t.hash!, ...notes].join('\n'),
                style: const TextStyle(fontFamily: 'monospace')),
            trailing: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () => setState(() => _targetKey = null),
            ),
          ),
          if (t.alsoHop)
            Padding(
              padding: const EdgeInsets.only(left: 16, bottom: 8),
              child: TextButton.icon(
                icon: Icon(t.isNode ? Icons.person : Icons.cell_tower),
                label: Text(t.isNode
                    ? 'Show as a contact'
                    : 'Show as a repeater'),
                onPressed: () => setState(() => _repeaterViewKey =
                    t.isNode ? null : contact!.publicKeyHex),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- routes

  List<PathResult> _forwardRoutes(PathGraph graph, _Target t) {
    final contact = t.contact;
    if (t.isNode || contact == null) {
      return [
        graph.findPathToRepeater(t.hash!),
        ...graph.findAlternativesToRepeater(t.hash!, count: 3),
      ];
    }
    return [
      graph.findPath(contact.publicKeyHex),
      ...graph.findAlternatives(contact.publicKeyHex, count: 3),
    ];
  }

  List<PathResult> _backRoutes(PathGraph graph, Contact contact) => [
        graph.findReturnPath(contact.publicKeyHex),
        ...graph.findReturnAlternatives(contact.publicKeyHex, count: 3),
      ];

  List<PathResult> _backRoutesFromRepeater(PathGraph graph, String hash) => [
        graph.findReturnPathFromRepeater(hash),
        ...graph.findReturnAlternativesFromRepeater(hash, count: 3),
      ];

  /// Up to three distinct routes, numbered in Pathfinder's order (the retry
  /// ladder tries the routes in it the same way); a direct or flood answer
  /// appears once. The order is Pathfinder's ranking, not
  /// the % shown, and when a later route shows a higher % the first says
  /// why it still leads (owner, 2026-10-26).
  Widget _routeList(PathGraph graph, List<PathResult> results,
      {required bool back, bool fromRepeater = false}) {
    final width = graph.hashWidthBytes;
    final seen = <String>{};
    final shown = [
      for (final r in results)
        if (seen.add(switch (r) {
          RouteResult(:final pathBytes) => PathHelper.hopHex(pathBytes),
          DirectResult() => 'direct',
          FloodResult() => 'flood',
        }))
          r,
    ].take(3).toList();
    final rows = <Widget>[];
    for (final (i, r) in shown.indexed) {
      final number = Text('${i + 1}',
          style: const TextStyle(fontWeight: FontWeight.bold));
      switch (r) {
        case RouteResult(:final pathBytes, :final estDelivery):
          final why = i == 0
              ? routeLeadReason(r, shown,
                  liveRouteMinutes: graph.config.liveRouteMinutes)
              : null;
          rows.add(ListTile(
            dense: true,
            leading: number,
            title: Text(_fmtPath(pathBytes, width),
                style: const TextStyle(fontFamily: 'monospace')),
            subtitle: why == null ? null : Text(why),
            trailing: Text('${_pct(estDelivery)} likely'),
          ));
        case DirectResult():
          rows.add(ListTile(
            dense: true,
            leading: number,
            title: const Text('Direct — no repeater needed'),
          ));
        case FloodResult(:final reason):
          rows.add(ListTile(
            dense: true,
            leading: number,
            title: Text('Flood — ${floodReasonText(reason, back: back, fromRepeater: fromRepeater)}'),
          ));
      }
    }
    return Card(
      child: rows.isEmpty
          ? const Padding(padding: EdgeInsets.all(16), child: Text('nothing yet'))
          : Column(children: rows),
    );
  }

  /// The Trace button for a repeater chosen in Pathfinder (owner,
  /// 2026-11-29: "when a repeater is chosen, can we add a trace route
  /// button for it. Then we use our own information to create the
  /// route"). Out on Pathfinder's best route to the repeater itself and
  /// back on its best route back from there, or the same way reversed
  /// when none is known, as for a contact ([_probeButtons]). With no route
  /// to it a trace cannot go, a trace being routed: the button then opens
  /// the Map's trace sheet to pick the way by hand (owner, 2026-11-30: the
  /// old box for a path typed was "clunky"; typing belongs in the sheet).
  Widget _repeaterTrace(
    PathGraph graph,
    String hash,
    String? name, {
    String? chosenKey,
  }) {
    final width = graph.hashWidthBytes;
    final out = graph.findPathToRepeater(hash);
    final small = Theme.of(context).textTheme.bodySmall;
    if (out is! RouteResult) {
      final node = graph.snapshot().nodes[hash.toUpperCase()];
      final place = node?.lat != null && node?.lon != null
          ? LatLng(node!.lat!, node.lon!)
          : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: () =>
                MapScreen.show(context, MapFocusPickTrace(place: place)),
            icon: const Icon(Icons.edit_road),
            label: const Text('Pick the way on the map'),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Pathfinder has no route to $hash'
              '${out is FloodResult ? " (${floodReasonText(out.reason)})" : ""}. '
              'Tap or type the repeaters in order on the map.',
              style: small,
            ),
          ),
        ],
      );
    }
    final back = graph.findReturnPathFromRepeater(hash);
    final backBytes = back is RouteResult ? back.pathBytes : null;
    final note = backBytes == null
        ? "Trace goes out on Pathfinder's best route "
              '${_fmtPath(out.pathBytes, width)} and back the same way '
              'reversed. No way back from $hash is known yet, so the way '
              'back is a guess.'
        : "Trace goes out on Pathfinder's best route "
              '${_fmtPath(out.pathBytes, width)} and back on its best '
              'route back ${_fmtPath(backBytes, width)}.';
    // The answer shows here, under the button (owner, 2026-11-29: "In
    // Pathfinder, with Show on map").
    return PathTraceInline(
      key: ValueKey('trace:$hash'),
      connector: context.read<MeshCoreConnector>(),
      icon: const Icon(Icons.radar),
      label: 'Trace',
      wayOf: () => PathTraceWay(
        PathHelper.outAndBackPath(out.pathBytes, backBytes, stride: width),
        width,
        outHops: out.pathBytes.length ~/ width,
      ),
      chosenKey: chosenKey,
      graph: graph,
      onShowOnMap: (answer) => _showTraceOnMap(answer, chosenKey: chosenKey),
      notes: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(note, style: small),
        ),
      ],
    );
  }

  /// The Map's trace sheet with an answer got here: nothing is sent again.
  void _showTraceOnMap(PathTraceAnswer answer, {String? chosenKey}) =>
      MapScreen.show(context, MapFocusTrace(answer, chosenKey: chosenKey));

  Widget _probeButtons(
      PathGraph graph, Contact contact, PathLabAdapter? adapter) {
    // A trace goes out on Pathfinder's best route, turns around at its last
    // repeater (a companion never forwards a trace) and comes back on
    // Pathfinder's best route back from there, or the same way reversed
    // when none is known. The radio's own route is never traced: Pathfinder
    // exists because it does not work.
    final width = graph.hashWidthBytes;
    final out = graph.findPath(contact.publicKeyHex);
    final turn = out is RouteResult
        ? PathHelper.lastHopHex(out.pathBytes, stride: width)
        : null;
    final back = turn == null ? null : graph.findReturnPathFromRepeater(turn);
    final backBytes = back is RouteResult ? back.pathBytes : null;
    final String note;
    if (out is! RouteResult || turn == null) {
      note = out is FloodResult
          ? 'No trace: ${floodReasonText(out.reason)}.'
          : 'No trace: they are heard directly, with no repeater between.';
    } else if (backBytes == null) {
      note = "Trace goes out on Pathfinder's best route "
          '${_fmtPath(out.pathBytes, width)} and back the same way reversed. '
          'No way back from $turn is known yet, so the way back is a guess.';
    } else {
      note = "Trace goes out on Pathfinder's best route "
          '${_fmtPath(out.pathBytes, width)} and back on its best route back '
          '${_fmtPath(backBytes, width)}.';
    }
    return PathTraceInline(
      key: ValueKey('trace:${contact.publicKeyHex}'),
      connector: context.read<MeshCoreConnector>(),
      icon: const Icon(Icons.radar),
      label: 'Trace',
      wayOf: out is RouteResult && turn != null
          ? () => PathTraceWay(
                PathHelper.outAndBackPath(out.pathBytes, backBytes,
                    stride: width),
                width,
                outHops: out.pathBytes.length ~/ width,
              )
          : null,
      onShowOnMap: _showTraceOnMap,
      graph: graph,
      before: [
        OutlinedButton.icon(
          onPressed: adapter?.pendingDiscoveryPubkey == null
              ? () => _discover(contact)
              : null,
          icon: const Icon(Icons.travel_explore),
          label: const Text('Discover'),
        ),
      ],
      notes: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(note, style: Theme.of(context).textTheme.bodySmall),
        ),
        if (adapter?.discoveryStatus[contact.publicKeyHex.toLowerCase()]
            case final status?)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(status, style: Theme.of(context).textTheme.bodySmall),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------- tools

  void _showBackupSheet(PathGraph graph) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.save_alt),
              title: const Text('Backup'),
              subtitle: const Text('Save what Pathfinder learned to a file'),
              onTap: () {
                Navigator.pop(sheet);
                _backup(graph);
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_open),
              title: const Text('Restore'),
              subtitle: const Text('Replace it with a saved file'),
              onTap: () {
                Navigator.pop(sheet);
                _restore(graph);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Clear learned data'),
              subtitle: const Text('Start again from nothing'),
              onTap: () async {
                Navigator.pop(sheet);
                final sure = await showDialog<bool>(
                  context: context,
                  builder: (dialog) => AlertDialog(
                    title: const Text('Clear learned data?'),
                    content: const Text(
                        'Everything Pathfinder learned about the repeaters '
                        'around this radio is deleted. It starts learning '
                        'again from the next packet. This cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialog, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                            foregroundColor:
                                Theme.of(dialog).colorScheme.error),
                        onPressed: () => Navigator.pop(dialog, true),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                );
                if (sure != true) return;
                await graph.clearLearnedData();
                if (mounted) setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Before a restore replaces the open graph: a backup for another preset is
/// refused in words, any other is restored only after the user has seen
/// which graph it came from and which it replaces.
@visibleForTesting
Future<bool> confirmRestore(
    BuildContext context, Map<String, dynamic> document) async {
  final service = context.read<PathGraphService>();
  final refusal = service.restoreRefusal(document);
  if (refusal != null) {
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Backup for another mesh'),
        content: Text(refusal),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('OK'),
          ),
        ],
      ),
    );
    return false;
  }
  final saved = DateTime.tryParse('${document['saved_at']}')?.toLocal();
  final when = saved == null
      ? ''
      : ', saved ${DateTimeHelper.date(context, saved)} '
          '${DateTimeHelper.time(context, saved)}';
  final sure = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Replace this graph?'),
      content: Text(
          'Restoring replaces everything Pathfinder knows in '
          '${service.openGraphName} with the backup of '
          '${PathGraphService.backupGraphName(document)}$when. What it '
          'learned since then is lost.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialog).colorScheme.error),
          onPressed: () => Navigator.pop(dialog, true),
          child: const Text('Replace'),
        ),
      ],
    ),
  );
  return sure == true;
}
