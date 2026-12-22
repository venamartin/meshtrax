// path_lab — Phase 1 verification harness for the path_graph module.
// Run: flutter run -d windows -t test/path_lab/main.dart
// Zero lib/ modifications: the connector is used as-is; all parsing
// lives in adapter/frame_adapter.dart.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meshtrax/connector/meshcore_connector.dart';
import 'package:meshtrax/connector/meshcore_protocol.dart';
import 'package:meshtrax/helpers/path_helper.dart';
import 'package:meshtrax/models/channel.dart';
import 'package:meshtrax/models/channel_message.dart';
import 'package:meshtrax/services/message_retry_service.dart';
import 'package:meshtrax/storage/prefs_manager.dart';
import 'package:path_graph/path_graph.dart';

import 'adapter/corpus.dart';
import 'package:meshtrax/services/path_graph/frame_adapter.dart';
import 'map_view.dart';

late final MeshCoreConnector connector;
late final PathGraph graph;
late final PathLabAdapter adapter;

/// Session recorder, when armed (REC in the UI). Lives here so the
/// frame subscription in [main] can see it.
CorpusRecorder? recorder;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PrefsManager.initialize();

  connector = MeshCoreConnector();
  connector.initialize(retryService: MessageRetryService());

  graph = PathGraph(NativeDatabase(File('path_lab.db')));
  await graph.init();
  adapter = PathLabAdapter(graph);
  connector.receivedFrames.listen((frame) {
    recorder?.record(frame);
    adapter.handleFrame(frame);
  });

  // Push radio identity into the module once device info arrives.
  connector.addListener(() {
    final pk = connector.selfPublicKeyHex;
    if (pk.isNotEmpty) {
      graph.setRadioIdentity(pk, connector.pathHashByteWidth);
    }
  });

  runApp(const PathLabApp());
}

class PathLabApp extends StatelessWidget {
  const PathLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PathLab',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const PathLabScreen(),
    );
  }
}

class PathLabScreen extends StatefulWidget {
  const PathLabScreen({super.key});

  @override
  State<PathLabScreen> createState() => _PathLabScreenState();
}

class _PathLabScreenState extends State<PathLabScreen> {
  final _exportPath = TextEditingController(text: 'meshtrax-graph.json');
  final _sessionPath = TextEditingController(text: 'path_lab_session.json');
  final _contactPk = TextEditingController();
  String _status = '';
  String _pathResult = '';
  String _traceResult = '';
  List<String> _usbPorts = const [];
  Uint8List? _lastPath;
  List<RouteResult> _routes = const [];
  int _selectedRoute = 0;
  double _beta = 0.95;
  String _discoverPk = '';

  @override
  void initState() {
    super.initState();
    adapter.onPathDiscovery = () {
      if (!mounted) return;
      setState(() => _status = adapter.discoveryStatus[_discoverPk] ?? '');
    };
    adapter.onTrace = () {
      final t = adapter.lastTrace;
      if (t == null || !mounted) return;
      setState(() {
        _traceResult = [
          for (var i = 0; i < t.hops.length; i++)
            '${t.hops[i]}${i < t.snrs.length ? ' ${t.snrs[i].toStringAsFixed(1)}dB' : ''}'
        ].join('  →  ');
        _status = 'trace: ${t.hops.length} hop(s) measured';
      });
    };
  }

  /// Auto-add everything + overwrite oldest. Path discovery needs the
  /// contact to exist in the RADIO's list (ERR_CODE_NOT_FOUND
  /// otherwise), and the graph wants every advert it can get.
  Future<void> _enableAutoAdd() async {
    await connector.sendFrame(buildSetAutoAddConfigFrame(
      autoAddChat: true,
      autoAddRepeater: true,
      autoAddRoomServer: true,
      autoAddSensor: true,
      overwriteOldest: true,
    ));
    setState(() =>
        _status = 'auto-add ON (chat/repeater/room/sensor, overwrite oldest)');
  }

  /// The remote probe: one flood pair teaches us BOTH proven paths —
  /// including their doorstep, which passive listening can only learn
  /// if they happen to advertise or message us.
  Future<void> _pathDiscovery() async {
    final pk = _contactPk.text.trim();
    if (pk.length != 64) {
      setState(() => _status = 'path discovery needs a full 64-hex pubkey');
      return;
    }
    final bytes = Uint8List.fromList([
      for (var i = 0; i < 64; i += 2) int.parse(pk.substring(i, i + 2), radix: 16)
    ]);
    final frame = buildPathDiscoveryReq(bytes);
    final answer = connector.sentFor(frame);
    await connector.sendFrame(frame);
    _discoverPk = pk.toLowerCase();
    adapter.beginDiscovery(_discoverPk, 'path discovery sent (flood pair)…');
    unawaited(answer.then(adapter.discoveryAnswered));
    setState(() => _status = adapter.discoveryStatus[_discoverPk]!);
  }

  /// Round-trip so the trace measures BOTH directions of every link.
  Future<void> _trace() async {
    final path = _lastPath;
    if (path == null || path.isEmpty) {
      setState(() => _status = 'find a path first');
      return;
    }
    final stride = connector.pathHashByteWidth;
    final flags = PathHelper.traceFlags(stride);
    if (flags == null) {
      setState(() => _status = 'trace needs a 1- or 2-byte hash width');
      return;
    }
    final roundTrip = PathHelper.roundTripPath(path, stride: stride);
    setState(() {
      _traceResult = '';
      _status = 'tracing ${_fmtPath(roundTrip)}…';
    });
    // Random tag, NOT a seconds timestamp: repeaters drop packets they
    // have already seen (_tables->hasSeen), so two traces of the same
    // route sharing a tag are byte-identical and the second one is
    // silently dropped mid-path. Trace itself has no rate limiter
    // (unlike Discover) — dedup is the only real constraint.
    await connector.sendFrame(buildTraceReq(
      Random().nextInt(0xFFFFFFFF),
      0,
      flags,
      payload: roundTrip,
    ));
  }

  // ── flood-echo egress proof (#mtdebug) ──────────────────────────
  // Sending a channel message and hearing it rebroadcast is PROVEN
  // send-direction evidence: the echo's path[0] heard ME. The connector
  // already merges echoes onto the outgoing row (_mergeChannelRepeat,
  // status → delivered, path variants collected); we watch the row and
  // feed every echoed path to reportSendResult.
  static const _echoChannelName = '#mtdebug';
  Channel? _echoChannel;
  StreamSubscription<List<ChannelMessage>>? _echoSub;
  final Set<String> _echoFed = {};
  final DateTime _launchTime = DateTime.now();
  final _pingText = TextEditingController(text: 'pathlab ping');
  int _pingSeq = 1;
  int _echoProven = 0;

  Channel? _liveEchoChannel(String idKey) {
    for (final c in connector.channels) {
      if (c.idKey == idKey) return c;
    }
    return null;
  }

  Future<void> _joinEchoChannel() async {
    final psk = Channel.derivePskFromHashtag(_echoChannelName);
    final idKey = Channel.formatPskHex(psk);
    var live = _liveEchoChannel(idKey);
    if (live == null) {
      final occupied = connector.channels.map((c) => c.index).toSet();
      int? slot;
      for (var i = 1; i < connector.maxChannels; i++) {
        if (!occupied.contains(i)) {
          slot = i;
          break;
        }
      }
      if (slot == null) {
        setState(() => _status = 'no free channel slot on the radio');
        return;
      }
      setState(() => _status = 'creating $_echoChannelName in slot $slot…');
      await connector.setChannel(slot, _echoChannelName, psk);
      for (var i = 0; i < 60 && _liveEchoChannel(idKey) == null; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
      }
      live = _liveEchoChannel(idKey);
      if (live == null) {
        setState(() => _status = '$_echoChannelName never appeared — resync?');
        return;
      }
    }
    _echoChannel = live;
    _echoSub?.cancel();
    _echoSub = connector.watchChannelMessages(live).listen(_harvestEchoes);
    setState(
        () => _status = '$_echoChannelName live in slot ${live!.index}');
  }

  /// Every echoed path on an outgoing row from THIS session is proven:
  /// path[0] heard me, each forward pair heard each other.
  void _harvestEchoes(List<ChannelMessage> messages) {
    var newProofs = 0;
    String? lastPath;
    for (final m in messages) {
      if (!m.isOutgoing || m.timestamp.isBefore(_launchTime)) continue;
      if (m.pathHashSize != graph.selfStride) continue;
      for (final variant in [m.pathBytes, ...m.pathVariants]) {
        if (variant.isEmpty) continue;
        final key = '${m.messageId}|${_fmtPath(variant)}';
        if (!_echoFed.add(key)) continue;
        graph.reportSendResult(variant, true);
        newProofs++;
        lastPath = _fmtPath(variant);
      }
    }
    if (newProofs > 0 && mounted) {
      setState(() {
        _echoProven += newProofs;
        _status = 'echo proven: $lastPath heard us '
            '($_echoProven path(s) total)';
      });
    }
  }

  Future<void> _sendPing() async {
    final ch = _echoChannel;
    if (ch == null) return;
    final text = '${_pingText.text.trim()} ${_pingSeq++}';
    setState(() => _status = 'sending "$text" — listening for the echo…');
    await connector.sendChannelMessage(ch, text);
  }

  static const _benchKhz = 920000;
  static const _liveKhz = 910525; // US/Canada preset

  /// Retune keeping the radio's own BW/SF/CR (same rule as the bench
  /// harness). CMD_SET_RADIO_PARAMS applies live — no reboot.
  Future<void> _setFrequency(int khz) async {
    final c = connector;
    if (c.currentFreqHz == null ||
        c.currentBwHz == null ||
        c.currentSf == null ||
        c.currentCr == null) {
      setState(() => _status = 'radio params not known yet — wait a moment');
      return;
    }
    final mhz = (khz / 1000).toStringAsFixed(3);
    final cr = c.currentCr! >= 5 ? c.currentCr! : c.currentCr! + 4;
    setState(() => _status = 'retuning to $mhz MHz…');
    await c.sendFrame(
        buildSetRadioParamsFrame(khz, c.currentBwHz!, c.currentSf!, cr));
    await Future<void>.delayed(const Duration(seconds: 1));
    await c.refreshDeviceInfo();
    if (!mounted) return;
    setState(() => _status = c.currentFreqHz == khz
        ? 'radio on $mhz MHz'
        : 'retune NOT confirmed — freq reads ${c.currentFreqHz}');
  }

  /// Corpus recording: every raw frame with its arrival time, JSONL.
  /// A recorded session replays deterministically (replayCorpus) — the
  /// campaign's regression suite is made of these.
  Future<void> _toggleRecord() async {
    final active = recorder;
    if (active != null) {
      recorder = null;
      await active.close();
      setState(() =>
          _status = 'REC stopped — ${active.frames} frames in the corpus');
      return;
    }
    final stamp = DateTime.now()
        .toIso8601String()
        .substring(0, 19)
        .replaceAll(':', '-');
    recorder = CorpusRecorder(File('path_lab_corpus_$stamp.jsonl'),
        selfPubkey: connector.selfPublicKeyHex,
        stride: connector.pathHashByteWidth);
    setState(() => _status = 'REC → path_lab_corpus_$stamp.jsonl');
  }

  Future<void> _listPorts() async {
    final ports = await connector.listUsbPorts();
    setState(() {
      _usbPorts = ports;
      _status = ports.isEmpty ? 'no USB ports found' : '';
    });
  }

  Future<void> _export() async {
    try {
      final doc = graph.exportGraph(collector: 'meshtrax path_lab');
      await File(_exportPath.text).writeAsString(
          const JsonEncoder.withIndent(' ').convert(doc));
      final links = (doc['links'] as List).length;
      final nodes = (doc['nodes'] as List).length;
      setState(() => _status =
          'exported $nodes nodes / $links directed links → ${_exportPath.text}');
    } catch (e) {
      setState(() => _status = 'export failed: $e');
    }
  }

  Future<void> _saveSession() async {
    try {
      await graph.flush();
      final doc = graph.saveSession();
      await File(_sessionPath.text).writeAsString(
          const JsonEncoder.withIndent(' ').convert(doc));
      setState(() => _status =
          'saved ${(doc['nodes'] as List).length}n/'
          '${(doc['edges'] as List).length}e/'
          '${(doc['ingress'] as List).length}i → ${_sessionPath.text}');
    } catch (e) {
      setState(() => _status = 'save failed: $e');
    }
  }

  Future<void> _loadSession() async {
    final snap = graph.snapshot();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace current graph?'),
        content: Text('Loading discards everything collected so far '
            '(${snap.nodes.length} nodes, ${snap.edges.length} links) and '
            'restores ${_sessionPath.text}.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Load')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final doc = jsonDecode(await File(_sessionPath.text).readAsString())
          as Map<String, dynamic>;
      await graph.loadSession(doc);
      final now = graph.snapshot();
      setState(() => _status = 'loaded ${_sessionPath.text} — '
          '${now.nodes.length} nodes, ${now.edges.length} links, '
          'saved ${doc['saved_at']}');
    } catch (e) {
      setState(() => _status = 'load failed: $e');
    }
  }

  Future<void> _discover() async {
    adapter.pendingDiscover.clear();
    // Use the connector's own discovery: random uint32 tag + the 30 s
    // window the firmware's anti-collision delay actually needs.
    await connector.sendRepeaterDiscovery();
    setState(() => _status = 'discover sent, 30 s window…');
    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!mounted) return;
      setState(() => _status =
          'discover: ${adapter.pendingDiscover.length} so far (${29 - i}s)');
    }
    final n = adapter.pendingDiscover.length;
    adapter.commitDiscover();
    setState(() => _status = n == 0
        ? 'discover: no responders (rate-limited? out of range?)'
        : 'discover: $n responder(s) committed as proven egress');
  }

  void _findPath() {
    final pk = _contactPk.text.trim();
    final hashLen = graph.hashWidthBytes * 2;
    if (pk.length != hashLen && pk.length != 64) {
      setState(() {
        _pathResult = '';
        _routes = const [];
        _status = pk.isEmpty
            ? 'findPath needs a target — repeater hash ($hashLen hex) or '
                'contact pubkey (64 hex). Tap a node on the map to get its '
                'hash.'
            : 'not a target: "$pk" is ${pk.length} chars — need $hashLen '
                '(repeater hash) or 64 (contact pubkey)';
      });
      return;
    }
    // Bucket-width hex = repeater hash; otherwise a contact pubkey.
    final isRepeater = pk.length == hashLen;
    final result =
        isRepeater ? graph.findPathToRepeater(pk) : graph.findPath(pk);
    final alternatives = isRepeater
        ? graph.findAlternativesToRepeater(pk, count: 4)
        : graph.findAlternatives(pk, count: 4);
    setState(() {
      _routes = alternatives.isNotEmpty
          ? alternatives
          : (result is RouteResult ? [result] : const []);
      _selectedRoute = 0;
      _lastPath = _routes.isNotEmpty ? _routes.first.pathBytes : null;
      _traceResult = '';
      _pathResult = switch (result) {
        DirectResult() => 'DIRECT (zero-hop)',
        RouteResult() => '${_routes.length} route(s) — pick one to trace',
        FloodResult(:final reason) => 'FLOOD (${reason.name})\n${_why(pk, isRepeater)}',
      };
    });
  }

  /// Turns a flood verdict into an actionable diagnosis.
  String _why(String target, bool isRepeater) {
    final self = graph.selfPubkey;
    if (self == null || self.isEmpty) {
      return '· no radio identity yet — connect first';
    }
    final egress = graph.egressCandidates();
    final ingress =
        isRepeater ? const <Candidate>[] : graph.ingressCandidates(target);
    final lines = <String>[];
    if (egress.isEmpty) {
      lines.add('· egress EMPTY — nobody known to hear me. '
          'Run Discover, or wait for multi-hop traffic.');
    } else {
      lines.add('· egress ${egress.length}: '
          '${egress.take(3).map((c) => c.repeaterHash).join(",")}');
    }
    if (!isRepeater) {
      if (ingress.isEmpty) {
        lines.add('· ingress EMPTY for this contact — no attributed '
            'traffic from them yet (adverts/DMs attribute; channel '
            'chatter is anonymous).');
      } else {
        lines.add('· ingress ${ingress.length}: '
            '${ingress.take(3).map((c) => c.repeaterHash).join(",")}');
      }
    }
    final snap = graph.snapshot();
    final bidi = snap.edges.keys
        .where((k) => snap.edges.containsKey((k.$2, k.$1)))
        .length;
    lines.add('· graph ${snap.nodes.length}n/${snap.edges.length}e '
        '($bidi directed edges have a reverse twin)');
    return lines.join('\n');
  }

  String _fmtPath(List<int> bytes) => [
        for (var i = 0; i + 1 < bytes.length; i += 2)
          '${bytes[i].toRadixString(16).padLeft(2, '0')}${bytes[i + 1].toRadixString(16).padLeft(2, '0')}'.toUpperCase()
      ].join(',');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PathLab — path_graph harness'),
        actions: [
          IconButton(
            tooltip: 'topology map',
            icon: const Icon(Icons.hub_outlined),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MapScreen())),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: connector,
        builder: (context, _) {
          final snap = graph.snapshot();
          final counters = graph.counters;
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // ── connection (USB serial — bench transport) ─────────
              Row(children: [
                FilledButton(
                  onPressed: _listPorts,
                  child: const Text('USB Ports'),
                ),
                const SizedBox(width: 12),
                Text('state: ${connector.state.name}'
                    '${connector.selfPublicKeyHex.length >= 8 ? ' · ${connector.selfPublicKeyHex.substring(0, 8)}…' : ''}'),
              ]),
              for (final port in _usbPorts)
                ListTile(
                  dense: true,
                  title: Text(port),
                  onTap: () async {
                    setState(() => _status = 'connecting $port…');
                    try {
                      await connector.connectUsb(portName: port);
                      setState(() => _status = 'connected $port');
                    } catch (e) {
                      setState(() => _status = 'USB connect failed: $e');
                    }
                  },
                ),
              // ── frequency (bench 920 ↔ live US mesh) ──────────────
              Row(children: [
                Text(
                  'freq: ${connector.currentFreqHz != null ? '${(connector.currentFreqHz! / 1000).toStringAsFixed(3)} MHz' : '—'}',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: connector.currentFreqHz == _liveKhz
                          ? Colors.red
                          : null),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                    onPressed:
                        connector.state == MeshCoreConnectionState.connected
                            ? () => _setFrequency(_benchKhz)
                            : null,
                    child: const Text('920 bench')),
                const SizedBox(width: 8),
                OutlinedButton(
                    onPressed:
                        connector.state == MeshCoreConnectionState.connected
                            ? () => _setFrequency(_liveKhz)
                            : null,
                    child: const Text('910.525 LIVE')),
              ]),
              const Divider(),
              // ── live feed ─────────────────────────────────────────
              Text('frames: ${adapter.framesSeen} · '
                  'observed: ${counters.observationsApplied} · '
                  'dropped narrow: ${counters.droppedNarrow} · '
                  'traces skipped: ${adapter.tracesSkipped}'),
              Text('graph: ${snap.nodes.length} nodes · '
                  '${snap.edges.length} edges'),
              Text('egress: ${graph.egressCandidates().take(5).map((c) {
                final snr = c.uplinkSnr != null
                    ? ' ↑${c.uplinkSnr!.toStringAsFixed(0)}'
                        '${c.downlinkSnr != null ? '/↓${c.downlinkSnr!.toStringAsFixed(0)}dB' : 'dB'}'
                    : '';
                return '${c.repeaterHash}(${c.weight.toStringAsFixed(1)}'
                    '${c.tier == EvidenceTier.proven ? '✓' : '?'}$snr)';
              }).join(' ')}'),
              // Targets that actually have ingress evidence — tap to load.
              Builder(builder: (context) {
                final targets = graph.contactsWithIngress();
                if (targets.isEmpty) {
                  return const Text(
                      'no contact has ingress yet — adverts/DMs attribute; '
                      'try a repeater hash (4 hex) instead',
                      style: TextStyle(fontSize: 11, color: Colors.orange));
                }
                return Wrap(
                  spacing: 6,
                  children: [
                    for (final t in targets.take(8))
                      ActionChip(
                        label: Text(t.length > 8 ? '${t.substring(0, 8)}…' : t,
                            style: const TextStyle(fontSize: 11)),
                        onPressed: () {
                          _contactPk.text = t;
                          _findPath();
                        },
                      ),
                  ],
                );
              }),
              const Divider(),
              // ── controls ──────────────────────────────────────────
              Row(children: [
                Expanded(
                    child: TextField(
                        controller: _exportPath,
                        decoration:
                            const InputDecoration(labelText: 'export file'))),
                TextButton(onPressed: _export, child: const Text('Export')),
              ]),
              // Full private checkpoint — everything, not the shareable
              // export. Save before an experiment, load to undo it.
              Row(children: [
                Expanded(
                    child: TextField(
                        controller: _sessionPath,
                        decoration: const InputDecoration(
                            labelText: 'session checkpoint (private)'))),
                TextButton(
                    onPressed: _saveSession, child: const Text('Save')),
                TextButton(
                    onPressed: _loadSession, child: const Text('Load')),
              ]),
              Row(children: [
                FilledButton.tonal(
                    onPressed:
                        connector.state == MeshCoreConnectionState.connected
                            ? _discover
                            : null,
                    child: const Text('Discover')),
                const SizedBox(width: 8),
                OutlinedButton(
                    onPressed:
                        connector.state == MeshCoreConnectionState.connected
                            ? _enableAutoAdd
                            : null,
                    child: const Text('Auto-add ON')),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                    onPressed: _toggleRecord,
                    icon: Icon(
                        recorder != null
                            ? Icons.stop_circle
                            : Icons.fiber_manual_record,
                        size: 16,
                        color: recorder != null ? Colors.red : null),
                    label: Text(recorder != null
                        ? 'REC ${recorder!.frames}'
                        : 'REC')),
                const SizedBox(width: 8),
                Expanded(child: Text(_status)),
              ]),
              // Pick a target from the radio's own contact list.
              if (connector.contacts.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: connector.contacts
                          .any((c) => c.publicKeyHex == _contactPk.text)
                      ? _contactPk.text
                      : null,
                  decoration: const InputDecoration(
                      labelText: 'contact on the radio', isDense: true),
                  items: [
                    for (final c in connector.contacts)
                      DropdownMenuItem(
                        value: c.publicKeyHex,
                        child: Text(
                            '${c.name}  ·  ${c.publicKeyHex.substring(0, 4).toUpperCase()}'
                            '  ·  ${c.typeLabel}',
                            overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    _contactPk.text = v;
                    _findPath();
                  },
                ),
              Row(children: [
                Expanded(
                    child: TextField(
                        controller: _contactPk,
                        decoration: InputDecoration(
                            labelText: 'contact pubkey (64 hex) or repeater '
                                'hash (${graph.hashWidthBytes * 2} hex)'))),
                FilledButton.tonal(
                    onPressed: _findPath, child: const Text('Find Path')),
              ]),
              Row(children: [
                FilledButton.tonal(
                  onPressed:
                      connector.state == MeshCoreConnectionState.connected
                          ? _pathDiscovery
                          : null,
                  child: const Text('Path Discovery'),
                ),
                const SizedBox(width: 8),
                const Expanded(
                    child: Text(
                        'flood pair → their doorstep + both proven paths',
                        style: TextStyle(fontSize: 11, color: Colors.grey))),
              ]),
              if (_pathResult.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_pathResult,
                      style: const TextStyle(fontFamily: 'monospace')),
                ),
              // ── alternatives: pick which route to use/trace ───────
              for (var i = 0; i < _routes.length; i++)
                ListTile(
                  dense: true,
                  selected: i == _selectedRoute,
                  leading: Icon(i == _selectedRoute
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked),
                  onTap: () => setState(() {
                    _selectedRoute = i;
                    _lastPath = _routes[i].pathBytes;
                    _traceResult = '';
                  }),
                  title: Text('#${i + 1}  ${_fmtPath(_routes[i].pathBytes)}',
                      style: const TextStyle(fontFamily: 'monospace')),
                  subtitle: Text(
                      '${_routes[i].pathBytes.length ~/ 2} hop(s) · est '
                      '${(_routes[i].estDelivery * 100).toStringAsFixed(0)}%'
                      '${_routes[i].egressProven ? '' : ' · doorstep UNPROVEN'}'
                      '${_routes[i].ingressProven ? '' : ' · far side UNPROVEN'}'
                      '${_routes[i].hopProbabilities.isEmpty ? '' : ' · p ${_routes[i].hopProbabilities.map((p) => p.toStringAsFixed(2)).join(' ')}'}'),
                ),
              if (_routes.length == 1)
                Builder(builder: (context) {
                  final snap = graph.snapshot();
                  final bidi = snap.edges.keys
                      .where((k) => snap.edges.containsKey((k.$2, k.$1)))
                      .length;
                  return Text(
                      'only one bidirectional corridor known '
                      '($bidi of ${snap.edges.length} edges have a reverse '
                      'twin) — trace more, or wait for two-way traffic',
                      style: const TextStyle(
                          fontSize: 11, color: Colors.orange));
                }),
              // ── hop tax β ─────────────────────────────────────────
              Row(children: [
                Text('hop tax β: ${_beta.toStringAsFixed(2)}'),
                Expanded(
                  child: Slider(
                    value: _beta,
                    min: 0.5,
                    max: 1.0,
                    divisions: 50,
                    label: _beta.toStringAsFixed(2),
                    onChanged: (v) => setState(() {
                      _beta = v;
                      graph.updateConfig(graph.config.copyWith(beta: v));
                    }),
                    onChangeEnd: (_) => _findPath(),
                  ),
                ),
              ]),
              const Text(
                  'β→1: hops free, route by signal · β→0.5: min-hop',
                  style: TextStyle(fontSize: 11, color: Colors.grey)),
              Row(children: [
                FilledButton.tonal(
                  onPressed: _lastPath != null &&
                          connector.state == MeshCoreConnectionState.connected
                      ? _trace
                      : null,
                  child: const Text('Trace (round-trip)'),
                ),
                const SizedBox(width: 8),
                const Expanded(
                    child: Text('measures per-hop SNR both ways',
                        style: TextStyle(fontSize: 11, color: Colors.grey))),
              ]),
              if (_traceResult.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_traceResult,
                      style: const TextStyle(
                          fontFamily: 'monospace', color: Colors.teal)),
                ),
              const Divider(),
              // ── flood-echo proof: send on #mtdebug, harvest the echo ─
              Row(children: [
                OutlinedButton(
                    onPressed: connector.state ==
                                MeshCoreConnectionState.connected &&
                            _echoChannel == null
                        ? _joinEchoChannel
                        : null,
                    child: Text(_echoChannel == null
                        ? 'Join $_echoChannelName'
                        : '$_echoChannelName ✓ slot ${_echoChannel!.index}')),
                const SizedBox(width: 8),
                Expanded(
                    child: TextField(
                        controller: _pingText,
                        decoration: const InputDecoration(
                            labelText: 'channel ping text', isDense: true))),
                const SizedBox(width: 8),
                FilledButton.tonal(
                    onPressed: _echoChannel != null &&
                            connector.state ==
                                MeshCoreConnectionState.connected
                        ? _sendPing
                        : null,
                    child: const Text('Send')),
              ]),
              Text(
                  'each echo heard = proven egress: its path[0] heard US '
                  '($_echoProven proven so far)',
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _echoSub?.cancel();
    super.dispose();
  }
}
