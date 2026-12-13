import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:path_graph/path_graph.dart';
import 'package:path_provider/path_provider.dart';

import '../../connector/meshcore_connector.dart';
import '../../connector/meshcore_protocol.dart';
import '../../helpers/path_helper.dart';
import '../../models/contact.dart';
import '../../models/path_selection.dart';
import '../../models/radio_settings.dart';
import '../../storage/prefs_manager.dart';
import '../../utils/app_logger.dart';
import '../../utils/platform_info.dart';
import 'frame_adapter.dart';
import 'graph_book.dart';
import 'place_cell.dart';
import 'radio_route_keeper.dart';

/// Most repeaters heard since connecting are new to the open graph: another
/// mesh on the same preset. Offers a new graph, or [other], a graph that
/// knows them (the way back home).
class MeshSuggestion {
  const MeshSuggestion({
    required this.current,
    required this.heard,
    required this.unknown,
    this.other,
  });

  final GraphEntry current;
  final GraphEntry? other;
  final int heard;
  final int unknown;
}

/// Pathfinder: the path graph's hook into the app.
///
/// When enabled it feeds the graph from the radio's raw frame stream (the
/// adapter parses every packet the radio logs), the radio identity, the
/// contact list, every channel packet the connector decrypts (sender name
/// plus the path it arrived on — echoes of this radio's own messages
/// confirm their first hop as a doorstep), every route the firmware
/// learns, and how each direct DM attempt ended. In return it ranks
/// routes for the retry ladder ([candidatesFor]) and keeps its route to
/// each active contact stored on the radio, the route the radio's ACKs
/// go on ([RadioRouteKeeper]).
class PathGraphService extends ChangeNotifier with WidgetsBindingObserver {
  PathGraphService({math.Random? random}) : _random = random ?? math.Random();

  final math.Random _random;

  PathGraph? _graph;
  PathLabAdapter? _adapter;
  RadioRouteKeeper? _keeper;
  bool _radioReady = false;
  MeshCoreConnector? _connector;
  StreamSubscription<Uint8List>? _frames;
  Timer? _sweepTimer;

  // start() and stop() only record what is wanted; the open and close run
  // one at a time on [_op], so a switch flipped during a slow open is
  // never lost and two opens never overlap.
  bool _wantRunning = false;
  Future<void> _op = Future.value();
  Object? _lastError;

  // One database per mesh: a code names different repeaters on different
  // presets, and a doorstep heard on one says nothing on another. The
  // file follows the connected radio's preset; until one connects, the
  // last mesh used; before any mesh was ever seen, the file from the days
  // of one shared graph (adopted by the first mesh that connects).
  MeshId? _mesh;
  GraphEntry? _entry;
  String? _databaseName;
  bool _ownsDatabase = false;
  QueryExecutor Function(String name)? _openDatabase;
  DateTime Function()? _clock;
  static const _lastMeshPref = 'path_graph_last_mesh';
  static const legacyDatabaseName = 'path_graph';

  int _graphDelivered = 0;
  int _graphFailed = 0;

  // The automatic Discover (owner, 2026-10-25, reversing D3 of 2026-10-17:
  // a flood is repeated by every repeater; a Discover and its answers
  // stay in the first ring). Sent only in the gap after a failed step,
  // only when Pathfinder has a doubt about MY side of the air
  // (PathGraph.selfAdvice), and never more than once in ten minutes.
  DateTime? _lastAutoDiscoverAt;
  Timer? _autoDiscoverTimer;
  // Why the Discover [_autoDiscoverTimer] waits to send was asked for.
  DiscoverReason? _autoDiscoverReason;
  bool _inForeground = true;
  static const autoDiscoverEvery = Duration(minutes: 10);
  static const foreignDiscoverQuiet = Duration(seconds: 120);

  /// A random wait before the automatic Discover, so radios that lost the
  /// same repeater do not all ask in the same second; short enough to
  /// stay inside the retry gap so the next rung can use the answers.
  /// Tests set it to zero.
  Duration autoDiscoverJitterMax = const Duration(seconds: 5);

  /// When Pathfinder last sent a Discover of its own.
  DateTime? get lastAutoDiscoverAt => _lastAutoDiscoverAt;

  PathGraph? get graph => _graph;
  PathLabAdapter? get adapter => _adapter;
  bool get isRunning => _graph != null;

  /// The mesh the open graph is for; null until a radio has ever connected.
  MeshId? get mesh => _mesh;
  String? get databaseName => _databaseName;

  /// The open graph, among the graphs kept for its preset ([GraphBook]);
  /// null with no mesh yet, or with a database the caller handed in.
  GraphEntry? get graphEntry => _entry;

  /// What Pathfinder's Backup writes: the graph's checkpoint with the
  /// graph's name and its preset's, so a restore can say what it holds.
  Map<String, dynamic>? backupDocument({bool includePlaces = false}) {
    final graph = _graph;
    if (graph == null) return null;
    final mesh = graph.mesh;
    final preset = mesh == null ? null : _presetName(mesh);
    return {
      ...graph.saveSession(includePlaces: includePlaces),
      'graph_name': ?_entry?.name,
      'preset_name': ?preset,
    };
  }

  /// Why [document] cannot go into the open graph, in words for the user;
  /// null when it can. Repeater codes name other repeaters on another
  /// preset, so a backup from one never restores into another.
  String? restoreRefusal(Map<String, dynamic> document) {
    final from = MeshId.fromJson(document['mesh']);
    final to = _graph?.mesh;
    if (from == null || to == null || from == to) return null;
    return 'This backup is for ${meshText(from, document['preset_name'])}. '
        'The radio is on ${meshText(to)}. Switch the radio to that preset, '
        'then restore.';
  }

  /// The open graph in words: its name, else its preset's.
  String get openGraphName =>
      _graphName(_entry?.name, _graph?.mesh, null) ?? 'this graph';

  /// The graph [document] was saved from, in words.
  static String backupGraphName(Map<String, dynamic> document) =>
      _graphName(document['graph_name'], MeshId.fromJson(document['mesh']),
          document['preset_name']) ??
      'an unnamed graph';

  /// A preset's name and numbers:
  /// `USA/Canada, 910.525 MHz · 62.5 kHz · SF7 · CR5`.
  static String meshText(MeshId mesh, [Object? presetName]) {
    final name = presetName is String ? presetName : _presetName(mesh);
    return name == null ? mesh.label : '$name, ${mesh.label}';
  }

  static String? _graphName(Object? name, MeshId? mesh, Object? presetName) {
    if (name is String) return '“$name”';
    if (mesh == null) return null;
    final preset = presetName is String ? presetName : _presetName(mesh);
    return 'the ${preset ?? mesh.label} graph';
  }

  static String? _presetName(MeshId mesh) => RadioSettings.presetNameFor(
      freqKHz: mesh.freqKHz, bwHz: mesh.bwHz, sf: mesh.sf, cr: mesh.cr);

  // The "a different mesh?" check: repeater keys heard since connecting
  // (8-byte prefixes) and whether the open graph knew each.
  final Map<String, bool> _heardKeys = {};
  bool _meshChecked = false;
  MeshSuggestion? _suggestion;

  /// Repeaters heard before the check looks, and how many of them must be
  /// new to the open graph. A new graph is only offered to an established one,
  /// of at least [meshCheckMinNodes] nodes.
  static const meshCheckSample = 6;
  static const meshCheckUnknownShare = 0.75;
  static const meshCheckMinNodes = 100;

  /// How long "keep this one" quiets the check for that graph.
  static const meshCheckQuiet = Duration(days: 7);

  /// Another mesh on the same preset, by the repeaters heard; null when
  /// there is nothing to suggest.
  MeshSuggestion? get meshSuggestion => _suggestion;

  static MeshId? meshOf(MeshCoreConnector c) {
    final f = c.currentFreqHz, b = c.currentBwHz, sf = c.currentSf, cr = c.currentCr;
    if (f == null || b == null || sf == null || cr == null) return null;
    return MeshId(freqKHz: f, bwHz: b, sf: sf, cr: cr);
  }

  static String databaseNameFor(MeshId? mesh) =>
      mesh == null ? legacyDatabaseName : 'path_graph_${mesh.key}';

  static MeshId? _lastMesh() =>
      MeshId.fromJson(_decode(PrefsManager.instance.getString(_lastMeshPref)));

  static Object? _decode(String? json) {
    if (json == null) return null;
    try {
      return jsonDecode(json);
    } catch (_) {
      return null;
    }
  }

  /// Why the last start failed (the graph database would not open), or
  /// null. The app runs without Pathfinder rather than not at all.
  Object? get lastError => _lastError;

  /// Direct DM attempts sent on a graph route since the service started.
  int get graphDelivered => _graphDelivered;
  int get graphFailed => _graphFailed;

  /// Opens the graph on this mesh's database and starts listening.
  /// Idempotent, and never throws: a database that will not open leaves
  /// Pathfinder off with [lastError] set. The bench passes its own
  /// [database] (in memory) so a run starts from nothing, leaves nothing
  /// behind, and keeps its graph when it retunes the radio. Tests pass
  /// [openDatabase] to see which file each mesh would get, and [now] to
  /// set Pathfinder's clock.
  Future<void> start(MeshCoreConnector connector,
      {QueryExecutor? database,
      QueryExecutor Function(String name)? openDatabase,
      DateTime Function()? now}) {
    _wantRunning = true;
    _openDatabase = openDatabase;
    _clock = now;
    return _op = _op.then((_) => _open(connector, database));
  }

  Future<void> stop() {
    _wantRunning = false;
    return _op = _op.then((_) => _close());
  }

  Future<void> _open(MeshCoreConnector connector, QueryExecutor? database) async {
    if (!_wantRunning || _graph != null) return;
    final mesh = meshOf(connector) ?? (database == null ? _lastMesh() : null);
    // The graph this preset uses: the one last picked, else its default.
    final entry =
        database == null && mesh != null ? GraphBook.activeFor(mesh) : null;
    final name = database == null
        ? entry?.databaseName ?? databaseNameFor(mesh)
        : null;
    PathGraph? graph;
    try {
      // Only a preset's default graph takes over the old shared file.
      if (name != null &&
          _openDatabase == null &&
          (entry == null || entry.isDefault)) {
        await _adoptLegacyFile(name, mesh);
      }
      graph = PathGraph(
          database ?? _openDatabase?.call(name!) ?? driftDatabase(name: name!),
          now: _clock,
          mesh: mesh);
      await graph.init();
    } catch (e) {
      _lastError = e;
      appLogger.error('path graph did not start: $e', tag: 'PathGraph');
      try {
        await graph?.dispose();
      } catch (_) {}
      notifyListeners();
      return;
    }
    if (!_wantRunning) {
      // Switched off while the database was opening.
      await graph.dispose();
      return;
    }
    _lastError = null;
    _mesh = mesh;
    _entry = entry;
    _heardKeys.clear();
    _meshChecked = false;
    _suggestion = null;
    _databaseName = name;
    _ownsDatabase = database == null;
    if (mesh != null && database == null) {
      unawaited(PrefsManager.instance
          .setString(_lastMeshPref, jsonEncode(mesh.toJson())));
    }
    final live = _graph = graph;
    live.onMovingSign = (hash, reason, check) {
      final name = live.snapshot().nodes[hash]?.name;
      final who = name == null ? hash : '$hash ($name)';
      final watching =
          live.config.mobileAutoTagsRoute ? '' : ' (watching only)';
      final rides = reason == MovingReason.ridesWithMe;
      final counts = 'met ${check.newLinks} repeaters it never had and was '
          'heard with ${check.oldLinks} it had, in ${rides ? 2 : 3} h';
      final shared = check.tagged && !rides
          ? live.movingStatus(hash)?.sharedKeys
          : null;
      appLogger.info(
          !check.tagged
              ? 'Pathfinder: $who $counts, so it stays put'
              : rides
                  ? 'Pathfinder thinks $who rides with me: it keeps proving '
                      'it hears me and $counts$watching'
                  : shared != null
                      ? 'Pathfinder: $who $counts — $shared radios use this '
                          'code, so it seems to be in several places$watching'
                      : 'Pathfinder thinks $who moves: it $counts$watching',
          tag: 'PathGraph');
    };
    _adapter = PathLabAdapter(graph, now: _clock)
      ..onPathDiscovery = notifyListeners
      ..onRepeaterKeyHeard = _onRepeaterKeyHeard
      ..isOwnDm = connector.isOwnDm;
    _connector = connector;
    _frames = connector.receivedFrames.listen(_onFrame);
    connector.addListener(_onConnectorChanged);
    connector.onFirmwarePathLearned = _onFirmwarePath;
    connector.onSendAttemptResult = _onAttemptResult;
    connector.onSendAttemptStarted = _onAttemptStarted;
    connector.onOwnCopyPassedOn = _onPassedOn;
    connector.onPathReplyHeard = _onPathReplyHeard;
    connector.onAckHeard = _onAckHeard;
    connector.beforeFirstDmAttempt = _beforeFirstAttempt;
    connector.graphRouteCandidates = candidatesFor;
    connector.graphOtherStartProvedAgo = (hash) =>
        _onOtherMesh ? null : _graph?.otherStartProvedAgo(hash);
    connector.graphStartProvedAgo =
        (hash) => _onOtherMesh ? null : _graph?.provedAgo(hash);
    connector.isCarRepeater = isCarRepeater;
    connector.graphDistanceTo = distanceTo;
    connector.onChannelPacketHeard = _onChannelPacket;
    connector.onOwnEchoHeard = _onOwnEcho;
    connector.onContactMessageHeard = _onContactMessage;
    connector.onFloodCopyOpened = _onFloodCopyOpened;
    connector.onRoutedCopyOpened = _onRoutedCopyOpened;
    connector.meshTraxBest = _meshTraxBest;
    connector.onMeshTraxEnds = _onMeshTraxEnds;
    connector.onMeshTraxTryArrived = _onMeshTraxTryArrived;
    connector.onDmWentAgainAtOnce = _onWentAgainAtOnce;
    connector.onSendArrivedAfterAll = _onSendArrivedAfterAll;
    connector.onMeshTraxAckLost = _onMeshTraxAckLost;
    connector.onMeshTraxAckArrived = _onMeshTraxAckArrived;
    connector.onMeshTraxFloodEnds = _onMeshTraxFloodEnds;
    connector.onMeshTraxFloodPath = _onMeshTraxFloodPath;
    connector.onOwnMeshTraxFloodEcho = _onOwnMeshTraxFloodEcho;
    connector.onOwnMeshTraxAckEcho = _onOwnMeshTraxAckEcho;
    connector.onMeshTraxRouteTravelled = _onMeshTraxRouteTravelled;
    connector.measureAreaKey = () => _graph?.currentCell;
    // Sightings fade only while the graph is being fed.
    live.setListening(connector.isConnected && !_onOtherMesh);
    final keeper = _keeper = RadioRouteKeeper(
      // Not during a download: a contact the radio dropped is still listed, and
      // writing its route would add it back and evict another.
      contacts: () => connector.isLoadingContacts
          ? const <Contact>[]
          : connector.contacts,
      routesFor: candidatesFor,
      radioWidth: () => connector.pathHashByteWidth,
      budget: () => connector.messageAttemptBudget,
      isSendingTo: connector.isSendingTo,
      recentChats: connector.contactsWithMessagesSince,
      withRouteLock: connector.withPathLock,
      storedStartUnproven: (contact) {
        final graph = _graph;
        final width = contact.pathHashSize;
        if (graph == null ||
            _onOtherMesh ||
            contact.pathLength <= 0 ||
            width != graph.hashWidthBytes ||
            contact.path.length < width) {
          return false;
        }
        return !graph.hasProvedItHearsMe(
            PathHelper.hopHex(contact.path.sublist(0, width)));
      },
      writeRoute: (contact, route) => route.useFlood
          ? connector.clearContactPath(contact)
          : connector.setContactPath(contact,
              Uint8List.fromList(route.pathBytes), route.hopCount,
              hashSize: route.hashSize),
      // The same gates as [_syncPlace], less the fix itself.
      placePending: () =>
          connector.isConnected &&
          connector.hasGps &&
          connector.gpsOn &&
          (connector.firmwareVerCode ?? 0) >= 6 &&
          _graph?.currentCell == null,
    );
    connector.onContactMessageCopy = keeper.onCopy;
    connector.onSendLadderEnded = keeper.onLadderEnded;
    connector.onSendOutcome = _onSendOutcome;
    connector.onFloodAttemptEnded = _onFloodAttempt;
    connector.graphRoomNeedsRelearn = roomNeedsRelearnAfterMove;
    connector.selfGps.addListener(_syncPlace);
    _radioReady = false;
    WidgetsBinding.instance.addObserver(this);
    _onConnectorChanged();
    appLogger.info(
        mesh == null
            ? 'path graph started; the mesh is unknown until a radio connects'
            : 'path graph started for $mesh'
                '${entry == null || entry.isDefault ? "" : ', graph "${entry.label}"'}'
                '${name == null ? "" : " (file $name)"}',
        tag: 'PathGraph');
    _sweep();
    _sweepTimer = Timer.periodic(const Duration(days: 1), (_) => _sweep());
    notifyListeners();
  }

  /// The first time a mesh gets its own file, the graph learned before
  /// meshes were kept apart moves into it: the first mesh to connect is
  /// the one it was learned on for anybody with one radio and one mesh.
  Future<void> _adoptLegacyFile(String name, MeshId? mesh) async {
    if (PlatformInfo.isWeb || name == legacyDatabaseName) return;
    final dir = (await getApplicationDocumentsDirectory()).path;
    final sep = Platform.pathSeparator;
    final target = File('$dir$sep$name.sqlite');
    final legacy = File('$dir$sep$legacyDatabaseName.sqlite');
    if (await target.exists() || !await legacy.exists()) return;
    for (final suffix in const ['', '-journal', '-wal', '-shm']) {
      final f = File('${legacy.path}$suffix');
      if (await f.exists()) await f.rename('${target.path}$suffix');
    }
    appLogger.info(
        'moved the graph learned before meshes were kept apart into the file for $mesh',
        tag: 'PathGraph');
  }

  /// The radio reports another preset than the open graph is for: close
  /// it and open the file of that mesh. Never while the caller owns the
  /// database (the bench retunes mid-run and keeps its graph).
  void _reopenFor(MeshCoreConnector connector, MeshId mesh) {
    appLogger.info('radio is on $mesh; switching to the graph of that mesh',
        tag: 'PathGraph');
    _reopen(connector);
  }

  void _reopen(MeshCoreConnector connector) {
    _op = _op.then((_) async {
      if (!_wantRunning) return;
      await _close();
      await _open(connector, null);
    });
  }

  /// A repeater key heard on the air, and whether the open graph knew that
  /// repeater. Once [meshCheckSample] distinct repeaters are in, it looks
  /// once: most of them new to an established graph means another mesh on
  /// the same preset (Washington on the US preset), and a graph of this
  /// preset that knows most of them is the way back.
  void _onRepeaterKeyHeard(String pubkey, bool known) {
    if (_meshChecked) return;
    _heardKeys.putIfAbsent(GraphBook.keyPrefix(pubkey), () => known);
    if (_heardKeys.length < meshCheckSample) return;
    _meshChecked = true;
    final graph = _graph;
    final entry = _entry;
    if (graph == null || entry == null) return;
    final heard = _heardKeys.length;
    final unknown = _heardKeys.values.where((k) => !k).length;
    if (unknown < heard * meshCheckUnknownShare ||
        GraphBook.isQuiet(entry, DateTime.now())) {
      return;
    }
    GraphEntry? other;
    var best = 0;
    for (final g in GraphBook.graphsFor(entry.mesh)) {
      if (g == entry) continue;
      final keys = GraphBook.keysOf(g);
      final count = _heardKeys.keys.where(keys.contains).length;
      if (count > best) {
        other = g;
        best = count;
      }
    }
    if (best * 2 < heard) other = null;
    // A young graph has only heard part of its own mesh, so it does not ask for
    // a new one. A saved graph that knows these repeaters is still the way back.
    if (other == null && graph.nodeCount < meshCheckMinNodes) return;
    _suggestion = MeshSuggestion(
        current: entry, heard: heard, unknown: unknown, other: other);
    appLogger.info(
        '$unknown of $heard repeaters heard since connecting are new to the '
        'graph "${entry.label}"'
        '${other == null ? '' : '; "${other.label}" knows $best of them'}',
        tag: 'PathGraph');
    notifyListeners();
  }

  /// Opens [entry], which then stays the graph of its preset. A graph for
  /// another preset is only picked: it opens when the radio is on it.
  Future<void> switchGraph(GraphEntry entry) async {
    await GraphBook.setActive(entry);
    _suggestion = null;
    final connector = _connector;
    if (connector == null || !_ownsDatabase || entry.mesh != _mesh) {
      notifyListeners();
      return;
    }
    appLogger.info('switching to the graph "${entry.label}"', tag: 'PathGraph');
    _reopen(connector);
    await _op;
  }

  /// A new, empty graph called [name] for the radio's preset, opened at
  /// once. The graph it replaces stays on the device.
  Future<GraphEntry?> createGraph(String name) async {
    final mesh = _mesh;
    if (mesh == null || name.trim().isEmpty) return null;
    final entry = await GraphBook.add(mesh, name.trim());
    await switchGraph(entry);
    return entry;
  }

  Future<void> renameGraph(GraphEntry entry, String name) async {
    if (name.trim().isEmpty) return;
    final renamed = await GraphBook.rename(entry, name.trim());
    if (_entry == entry) _entry = renamed;
    notifyListeners();
  }

  /// Deletes [entry] and its file. Neither the open graph nor a preset's
  /// default can go; the default is cleared from the Pathfinder screen.
  Future<bool> deleteGraph(GraphEntry entry) async {
    if (entry == _entry || entry.isDefault) return false;
    await GraphBook.remove(entry);
    try {
      if (!PlatformInfo.isWeb) {
        final base = await _filePathOf(entry);
        for (final suffix in const ['', '-journal', '-wal', '-shm']) {
          final f = File('$base$suffix');
          if (await f.exists()) await f.delete();
        }
      }
    } catch (e) {
      appLogger.warn('the file of graph "${entry.label}" stays: $e',
          tag: 'PathGraph');
    }
    appLogger.info('deleted the graph "${entry.label}"', tag: 'PathGraph');
    notifyListeners();
    return true;
  }

  /// The size of [entry]'s file; null before it has one, and on the web.
  Future<int?> graphFileBytes(GraphEntry entry) async {
    if (PlatformInfo.isWeb) return null;
    try {
      final f = File(await _filePathOf(entry));
      return await f.exists() ? await f.length() : null;
    } catch (_) {
      return null;
    }
  }

  static Future<String> _filePathOf(GraphEntry entry) async =>
      '${(await getApplicationDocumentsDirectory()).path}'
      '${Platform.pathSeparator}${entry.databaseName}.sqlite';

  /// The answer to [meshSuggestion]: switch to the graph that knows these
  /// repeaters, or start one called [name].
  Future<void> acceptMeshSuggestion({String? name}) async {
    final suggestion = _suggestion;
    if (suggestion == null) return;
    _suggestion = null;
    final other = suggestion.other;
    if (other != null) {
      await switchGraph(other);
    } else if (name != null) {
      await createGraph(name);
    }
    notifyListeners();
  }

  /// "Keep this one": not asked about this graph again for a week.
  Future<void> dismissMeshSuggestion() async {
    final suggestion = _suggestion;
    if (suggestion == null) return;
    _suggestion = null;
    notifyListeners();
    await GraphBook.quiet(suggestion.current, DateTime.now().add(meshCheckQuiet));
  }

  /// Forget idle hearsay and enforce the growth caps: on every open and
  /// once a day after.
  void _sweep() {
    _saveKnownKeys();
    final report = _graph?.sweepStale();
    if (report == null || report.isEmpty) return;
    appLogger.info('path graph sweep: removed ${report.totalRemoved}',
        tag: 'PathGraph');
  }

  /// The open graph's repeater keys, for the "a different mesh?" check
  /// while another graph is open.
  void _saveKnownKeys() {
    final graph = _graph;
    final entry = _entry;
    if (graph == null || entry == null) return;
    unawaited(GraphBook.saveKeys(entry, graph.repeaterKeys()));
  }

  Future<void> _close() async {
    final graph = _graph;
    if (graph == null) return;
    _saveKnownKeys();
    _entry = null;
    _suggestion = null;
    WidgetsBinding.instance.removeObserver(this);
    _sweepTimer?.cancel();
    _sweepTimer = null;
    _notifyThrottle?.cancel();
    _notifyThrottle = null;
    _autoDiscoverTimer?.cancel();
    _autoDiscoverTimer = null;
    _autoDiscoverReason = null;
    await _frames?.cancel();
    _connector?.removeListener(_onConnectorChanged);
    _connector?.selfGps.removeListener(_syncPlace);
    _connector?.onFirmwarePathLearned = null;
    _connector?.onSendAttemptResult = null;
    _connector?.onOwnCopyPassedOn = null;
    _connector?.onPathReplyHeard = null;
    _pathReplies.clear();
    _connector?.onSendAttemptStarted = null;
    _connector?.onAckHeard = null;
    _connector?.beforeFirstDmAttempt = null;
    _connector?.graphRouteCandidates = null;
    _connector?.graphOtherStartProvedAgo = null;
    _connector?.isCarRepeater = null;
    _connector?.graphDistanceTo = null;
    _connector?.onChannelPacketHeard = null;
    _connector?.onOwnEchoHeard = null;
    _connector?.onContactMessageHeard = null;
    _connector?.onFloodCopyOpened = null;
    _connector?.onRoutedCopyOpened = null;
    _connector?.meshTraxBest = null;
    _connector?.onMeshTraxEnds = null;
    _connector?.onMeshTraxTryArrived = null;
    _connector?.onDmWentAgainAtOnce = null;
    _connector?.onSendArrivedAfterAll = null;
    _connector?.onMeshTraxAckLost = null;
    _connector?.onMeshTraxAckArrived = null;
    _connector?.onMeshTraxFloodEnds = null;
    _connector?.onMeshTraxFloodPath = null;
    _connector?.onOwnMeshTraxFloodEcho = null;
    _connector?.onOwnMeshTraxAckEcho = null;
    _connector?.onMeshTraxRouteTravelled = null;
    _connector?.measureAreaKey = null;
    _connector?.onContactMessageCopy = null;
    _connector?.onSendLadderEnded = null;
    _connector?.onSendOutcome = null;
    _connector?.onFloodAttemptEnded = null;
    _connector?.graphRoomNeedsRelearn = null;
    _keeper?.dispose();
    _keeper = null;
    _connector = null;
    _adapter = null;
    _graph = null;
    try {
      await graph.dispose();
    } catch (e) {
      appLogger.warn('path graph close failed: $e', tag: 'PathGraph');
    }
    appLogger.info('path graph stopped', tag: 'PathGraph');
    notifyListeners();
  }

  /// The user's word on whether repeater [hash] moves; null lets the
  /// detectors decide. Routes change at once; the radio's stored routes
  /// follow on the keeper's next check.
  void setMovingOverride(String hash, MovingOverride? value) {
    final graph = _graph;
    if (graph == null) return;
    graph.setMovingOverride(hash, value);
    final how = switch (value) {
      null => 'left to Pathfinder',
      MovingOverride.moves => 'marked as moving',
      MovingOverride.withMe => 'marked as moving with me',
      MovingOverride.staysPut => 'marked as staying put',
    };
    appLogger.info('repeater $hash $how', tag: 'PathGraph');
    _notifySoon();
  }

  /// Listeners (the debug screen) are told about new observations at
  /// most every couple of seconds; RX-log frames can arrive in bursts.
  Timer? _notifyThrottle;
  void _notifySoon() {
    _keeper?.scheduleSync();
    _notifyThrottle ??= Timer(const Duration(seconds: 2), () {
      _notifyThrottle = null;
      notifyListeners();
    });
  }

  /// The radio was just retuned (TRAX mode, a new preset) and the graph of
  /// its new mesh isn't open yet: what it hears now belongs to that mesh,
  /// not to this graph. Never for a database the caller owns.
  bool get _onOtherMesh {
    final connector = _connector, open = _mesh;
    if (!_ownsDatabase || connector == null || open == null) return false;
    final now = meshOf(connector);
    return now != null && now != open;
  }

  void _onFrame(Uint8List frame) {
    final adapter = _adapter;
    if (adapter == null || _onOtherMesh) return;
    final before = adapter.framesSeen;
    adapter.expectedDiscoverTag = _connector?.pendingDiscoverTag;
    adapter.expectedTraceTag = _connector?.pendingTraceTag;
    adapter.expectedTraceTags = _connector?.pendingTraceTags ?? const {};
    adapter.handleFrame(frame);
    if (adapter.framesSeen != before ||
        frame[0] == pushTraceData ||
        frame[0] == pushControlData) {
      _notifySoon();
    }
  }

  void _onConnectorChanged() {
    final graph = _graph;
    final connector = _connector;
    if (graph == null || connector == null) return;
    // A dropped link loses the radio's pending request with it.
    if (!connector.isConnected && _adapter?.pendingDiscoveryPubkey != null) {
      _adapter!.cancelDiscovery('link lost — ask again');
    }
    final ready = connector.isConnected && !connector.isLoadingContacts;
    if (ready && !_radioReady) {
      _keeper?.onConnected();
      // A new connection, maybe somewhere else: listen afresh.
      if (_suggestion == null) {
        _heardKeys.clear();
        _meshChecked = false;
      }
    }
    _radioReady = ready;
    graph.setListening(connector.isConnected && !_onOtherMesh);

    final mesh = meshOf(connector);
    if (mesh != null && mesh != _mesh && _ownsDatabase) {
      _reopenFor(connector, mesh);
      return;
    }

    final self = connector.selfPublicKeyHex;
    // The radio's Path Hash Size can change without a new key; the graph
    // must follow it or my own floods are read at the old width.
    if (self.isNotEmpty &&
        (graph.selfPubkey != self ||
            graph.selfStride != connector.pathHashByteWidth)) {
      graph.setRadioIdentity(self, connector.pathHashByteWidth);
    }

    // Names from everyone the radio knows, saved or merely discovered —
    // a Public sender need not be in the contact list to get a doorstep.
    final sw = Stopwatch()..start();
    final all = connector.allContacts;
    for (final contact in all) {
      graph.ingestContact(contact.publicKeyHex, contact.name);
    }
    appLogger.perf(
      'Pathfinder contact re-ingest',
      sw,
      detail: '${all.length} contacts',
    );
    _syncPlace();
    // Routes are proved only from PATH_UPDATED (_onFirmwarePath), never
    // from the contact list: the list cannot tell a firmware route from
    // one this app wrote in an earlier session (a graph route, a Custom
    // route left behind, a restored backup), and re-proving it on every
    // reconnect broke one-proof-per-event. A route the radio learned while
    // the app was closed waits for its next PATH_UPDATED — a missed proof,
    // never a false one.
  }

  /// A reading outside the area the graph holds, waiting for the next
  /// reading to agree with it ([_syncPlace]).
  ({PlaceCell cell, DateTime at, int count})? _farFix;

  /// How much later than a reading outside the area the one that confirms
  /// it must be: the same reading told twice is one reading. The radio's
  /// position is read once a minute.
  @visibleForTesting
  Duration placeConfirmGap = const Duration(seconds: 30);

  /// The radio's position reaches the graph only as a cell about 500 m
  /// across ([PlaceCell]), and only while it is a live fix: a GPS the
  /// radio has and has on, firmware that reports it, and a reading that
  /// has moved off the position the radio reported at connect (a stored
  /// position after a restart looks like a fix). Nothing here sends a
  /// frame; the connector already polls the position while GPS is on.
  /// The log says that the area is known or changed, never which.
  void _syncPlace() {
    final graph = _graph;
    final c = _connector;
    if (graph == null || c == null) return;
    final fix = c.selfGps.value;
    final live = c.isConnected &&
        c.hasGps &&
        c.gpsOn &&
        (c.firmwareVerCode ?? 0) >= 6 &&
        c.selfPositionIsLive &&
        fix != null;
    if (!live) {
      _farFix = null;
      if (graph.currentCell == null) return;
      graph.setPlace(null, const {});
      appLogger.info('Pathfinder no longer knows the area the radio is in',
          tag: 'PathGraph');
      _notifySoon();
      return;
    }
    final cell = PlaceCell.of(fix.latitude, fix.longitude);
    final current = graph.currentCell;
    // A reading in the area held, or just over its edge, is no move: a
    // radio standing still near the line between two areas wanders across
    // it (field, 2026-12-12: a radio on a desk "moved" 55 times in a
    // morning, always between the same two areas).
    if (cell.key == current ||
        (current != null &&
            PlaceCell.covers(current, fix.latitude, fix.longitude))) {
      _farFix = null;
      return;
    }
    final first = current == null;
    // One reading outside the area the graph holds is not a move: a GPS
    // indoors wanders by more than a cell (field, 2026-11-29: a radio on a
    // desk "moved" 20 times in an afternoon, eight of them a minute apart).
    // A move changes no route: the area files where proofs were made and
    // keys the measure log. The next reading must agree,
    // by falling in the same cell or one beside it; or three in a row are
    // far, each somewhere else, which is a radio on the road.
    if (!first) {
      final held = _farFix;
      if (held == null) {
        _farFix = (cell: cell, at: fix.at, count: 1);
        appLogger.info(
            'Pathfinder: one position outside the area the radio is in; '
            'a move needs the next one to agree',
            tag: 'PathGraph');
        return;
      }
      // The same reading told twice is one reading.
      if (fix.at.difference(held.at) < placeConfirmGap) return;
      final beside =
          held.cell.key == cell.key || held.cell.near.contains(cell.key);
      if (!beside && held.count < 2) {
        _farFix = (cell: cell, at: fix.at, count: held.count + 1);
        return;
      }
    }
    // The next move needs two readings again (second review, 2026-12-12: a
    // reading kept from the move let one reading back across the line
    // move the radio back).
    _farFix = null;
    graph.setPlace(cell.key, cell.near);
    appLogger.info(
        first
            ? 'Pathfinder knows the area the radio is in (about 500 m)'
            : 'Pathfinder: the radio moved to another area',
        tag: 'PathGraph');
    _notifySoon();
  }

  /// Observations flush on a 30 s debounce; an Android kill inside that
  /// window would lose them, so flush whenever the app leaves the
  /// foreground.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _inForeground = state != AppLifecycleState.paused &&
        state != AppLifecycleState.hidden &&
        state != AppLifecycleState.detached;
    if (!_inForeground) {
      _graph?.flush();
    }
  }

  /// The radio reported PATH_UPDATED and [snapshot] is the contact as the
  /// radio now holds it: a live PATH reply that arrived right after one of
  /// my floods, naming the path that flood just took. This is the only
  /// thing Pathfinder learns from the firmware side; routes stored on the
  /// radio are never read as evidence and never tried as a route (owner
  /// rule, 2026-10-14).
  void _onFirmwarePath(Contact snapshot) {
    final connector = _connector;
    final named = _pathReplies.remove(snapshot.publicKeyHex);
    if (connector == null || snapshot.pathLength < 0 || _onOtherMesh) return;
    // The reply that carried this route was a flood from them: credit
    // their doorstep from the logged copy before proving the route.
    _adapter?.attributePathReply(snapshot.publicKeyHex);
    final known = connector.contacts
        .where((c) => c.publicKeyHex == snapshot.publicKeyHex)
        .firstOrNull;
    if (known?.pathOverride != null) return;
    if (named != null &&
        DateTime.now().difference(named.at) <= _pathReplyFresh) {
      // The route as their packet named it. The contact read back can
      // hold a route the app wrote since (the keeper writes within
      // 50 ms of an ACK), which named nothing (field 2026-11-24: floods
      // that got through by the usual repeater proved nothing).
      _provePathReply(snapshot, named.path, named.width);
    } else {
      // A ladder write can land between the push and the contact fetch;
      // the snapshot then holds the app's route, not the firmware's.
      if (connector.wroteContactPath(snapshot)) return;
      _provePathReply(snapshot, snapshot.path, snapshot.pathHashSize);
    }
    // The firmware just replaced the stored route the ACKs go on.
    _keeper?.reassert(snapshot.publicKeyHex);
  }

  // The route each contact's last path packet named, read from the packet,
  // until the radio says it stored it.
  final Map<String, ({Uint8List path, int width, DateTime at})> _pathReplies =
      {};
  static const _pathReplyFresh = Duration(seconds: 30);

  void _onPathReplyHeard(Contact contact, Uint8List path, int width) {
    _pathReplies[contact.publicKeyHex] =
        (path: path, width: width, at: DateTime.now());
  }

  /// A PATH reply names the first flood copy that arrived: it proves both
  /// doorsteps, but says nothing about how good its corridor is.
  /// The route keeps the hash width of the packet that built it ([width]),
  /// not the radio's.
  void _provePathReply(Contact contact, Uint8List path, int width) {
    // The flood that earned this route was echoed back first; if that
    // echo already proved the first hop, this is the same proof again.
    // The route's first hop at the graph's width, through PathHelper: a
    // route narrower than the graph has no identity here (and is dropped
    // by the graph below).
    final graphWidth = _graph?.hashWidthBytes ?? width;
    final hop = width >= graphWidth
        ? PathHelper.firstHopHex(path, stride: width)
        : null;
    final firstHop = hop == null ? '' : hop.substring(0, graphWidth * 2);
    final echoed = firstHop.isNotEmpty &&
        (_adapter?.echoAlreadyProved(contact.publicKeyHex, firstHop) ?? false);
    appLogger.info(
        'path reply from ${contact.name}: ${_hops(path, width)} '
        '— ${echoed ? "first hop already proved by its echo" : "first hop credited as hearing me"}',
        tag: 'PathGraph');
    _graph?.reportSendResult(path, true,
        contactPubkey: contact.publicKeyHex,
        stride: width,
        tally: false,
        proveEgress: !echoed);
    // Its first repeater heard this radio: a DM waiting for one goes
    // (field, 2026-12-12: a path reply proved the first repeater while a
    // DM went on waiting for a repeater that hears this radio).
    if (firstHop.isNotEmpty) _connector?.noteRepeaterHeardThisRadio();
    _notifySoon();
  }

  void _onAttemptStarted(Contact contact, PathSelection selection, int attempt) {
    // A direct send never comes back as a flood echo.
    if (!selection.useFlood) return;
    _adapter?.noteAttempt(
        int.parse(contact.publicKeyHex.substring(0, 2), radix: 16), attempt);
  }

  /// The radio confirmed an ACK: if it came back as a flood, its first hop
  /// heard the contact.
  void _onAckHeard(Contact contact, int ackHash) {
    if (_onOtherMesh) return;
    _adapter?.attributeAck(contact.publicKeyHex, ackHash);
    _notifySoon();
  }

  /// How one direct DM attempt ended. A delivery proves the route it went
  /// on; a timeout is the small forward penalty. Floods carry no route.
  /// One message's ladder is over. A ladder that went unanswered with no
  /// repeater heard echoing its floods is a doubt about my side of the
  /// air, which one Discover can settle ([PathGraph.selfAdvice]).
  void _onSendOutcome(String contactKey,
      {required bool delivered, required bool? echoHeard}) {
    final graph = _graph;
    if (graph == null) return;
    graph.reportLadderEnded(contactKey,
        delivered: delivered, echoHeard: echoHeard);
    if (!delivered) _considerDiscover(contactKey);
  }

  /// A send to [contactKey] just failed a step: if Pathfinder has a doubt
  /// about my side of the air that one Discover would settle, and every
  /// gate is open, one goes out after a short random wait.
  void _considerDiscover(String contactKey) {
    final graph = _graph;
    final c = _connector;
    if (graph == null || c == null) return;
    final reason = graph.selfAdvice();
    if (reason == null) return;
    final words = discoverReasonText(reason);
    final held = _discoverHold(c);
    if (held != null) {
      appLogger.info('Pathfinder would like one Discover ($words) but held it: $held',
          tag: 'PathGraph');
      return;
    }
    if (_autoDiscoverTimer != null) return;
    // A silent doorstep is this radio's doubt alone, and the next attempt
    // goes out after the retry gap: asked within a second, the answers
    // are in by then.
    final maxMs = reason == DiscoverReason.doorstepSilent
        ? math.min(1000, autoDiscoverJitterMax.inMilliseconds)
        : autoDiscoverJitterMax.inMilliseconds;
    final wait = Duration(milliseconds: maxMs == 0 ? 0 : _random.nextInt(maxMs));
    _autoDiscoverReason = reason;
    _autoDiscoverTimer = Timer(wait, () {
      _autoDiscoverTimer = null;
      _autoDiscoverReason = null;
      unawaited(_sendAutoDiscover(reason));
    });
  }

  /// How long a DM's first attempt waits for the answers to the Discover
  /// sent before it ([_beforeFirstAttempt]).
  static const discoverFirstWait = Duration(seconds: 5);

  /// Before a DM's first attempt to [contact] (owner, 2026-11-24: "a
  /// discover is super valuable data on what repeaters can hear you").
  /// Where no repeater that may start a route has proved it hears this
  /// radio and failed no send since, no route can start: one Discover
  /// goes out first, and the attempt waits [discoverFirstWait] for its
  /// answers, which then decide the route. One waiting to go for another
  /// reason goes now as this one. Null when there is no such doubt or an
  /// automatic Discover may not go out now: the DM goes at once.
  Future<void>? _beforeFirstAttempt(Contact contact) {
    final graph = _graph;
    final c = _connector;
    if (graph == null || c == null || _onOtherMesh) return null;
    // A repeater in doubt for its silence must not hide that none other
    // proved it hears this radio (rule audit, 2026-12-12).
    if (contact.pathOverride != null || graph.hasSoundStart()) return null;
    final held = _discoverHold(c);
    if (held != null) {
      // Said, as every held Discover is (review, 2026-12-12: a DM went
      // first by a repeater never proven, and nothing said why no Discover
      // had gone before it).
      appLogger.info(
          'Pathfinder would like one Discover before the first try to '
          '${contact.name} '
          '(${discoverReasonText(DiscoverReason.noProvenStart)}) but held '
          'it: '
          '$held',
          tag: 'PathGraph');
      return null;
    }
    _autoDiscoverTimer?.cancel();
    _autoDiscoverTimer = null;
    _autoDiscoverReason = null;
    return _sendAutoDiscover(DiscoverReason.noProvenStart)
        .then((_) => Future<void>.delayed(discoverFirstWait));
  }

  /// Why an automatic Discover may not go out now, or null.
  String? _discoverHold(MeshCoreConnector c) {
    if (!c.isConnected) return 'no radio';
    if (!_inForeground) return 'the app is in the background';
    if (c.isDiscovering) return 'a Discover is already listening';
    if (c.hasChannelSendsQueued) return 'channel messages are queued';
    if (!c.hasDmSendsInFlight) return 'nothing is waiting to be sent';
    final now = DateTime.now();
    final last = _lastAutoDiscoverAt;
    if (last != null && now.difference(last) < autoDiscoverEvery) {
      return 'the last automatic ask was ${now.difference(last).inMinutes} min ago';
    }
    final foreign = c.foreignDiscoverHeardAt;
    if (foreign != null && now.difference(foreign) < foreignDiscoverQuiet) {
      return 'another Discover was heard ${now.difference(foreign).inSeconds} s '
          'ago (repeaters answer 4 per 2 minutes, shared)';
    }
    return null;
  }

  Future<void> _sendAutoDiscover(DiscoverReason reason) async {
    final c = _connector;
    if (c == null || _graph == null) return;
    final held = _discoverHold(c);
    final words = discoverReasonText(reason);
    if (held != null) {
      appLogger.info('Pathfinder would like one Discover ($words) but held it: $held',
          tag: 'PathGraph');
      return;
    }
    _lastAutoDiscoverAt = DateTime.now();
    // A fresh position for the cell the answers are filed under (one
    // frame to the radio, no RF).
    unawaited(c.requestSelfPosition());
    await c.sendRepeaterDiscovery(automatic: true);
    appLogger.info(
        'Pathfinder asked which repeaters hear me: $words; next automatic '
        'ask in ${autoDiscoverEvery.inMinutes} min at the earliest',
        tag: 'PathGraph');
    _notifySoon();
  }

  /// Whether [room]'s way back ends where the radio no longer is
  /// ([PathGraph.findPath]). A flooded post would not fix that (the room
  /// ACKs on its stored route back and sends no PATH); only a flooded
  /// login does, so the connector does one before the post. Pure: nothing
  /// is sent from here.
  bool roomNeedsRelearnAfterMove(Contact room) {
    final graph = _graph;
    if (graph == null || room.type != advTypeRoom) return false;
    final result = graph.findPath(room.publicKeyHex);
    return result is FloodResult &&
        result.reason == FloodReason.wayBackLeftBehind;
  }

  /// Why Pathfinder would like a Discover, in plain words.
  static String discoverReasonText(DiscoverReason reason) => switch (reason) {
        DiscoverReason.doorstepSilent =>
          'a repeater that hears this radio did not pass on a message '
              'sent to it twice',
        DiscoverReason.noProvenStart =>
          'no repeater that may start a route has proved it hears this '
              'radio, or each that did has failed twice since',
        DiscoverReason.ladderUnanswered =>
          'a whole send went unanswered and no repeater echoed it',
      };

  /// A flood attempt ended. Delivered: their radio learned the way back
  /// from where I am now. Not delivered: the step most worth a Discover
  /// after, since the ladder is still running and its next rung can use
  /// the answers (the simulator's deaf-here run, 2026-10-25).
  void _onFloodAttempt(Contact contact, {required bool delivered}) {
    final graph = _graph;
    if (graph == null) return;
    if (delivered) {
      graph.reportFloodDelivered(contact.publicKeyHex);
    } else {
      _considerDiscover(contact.publicKeyHex);
    }
  }

  /// The first repeater of [selection] was heard passing a DM to [contact]
  /// on: it heard this radio, whatever becomes of the DM.
  void _onPassedOn(Contact contact, PathSelection selection) {
    if (_onOtherMesh) return;
    _graph?.observePassedOn(
        Uint8List.fromList(selection.pathBytes), selection.hashSize);
    _notifySoon();
  }

  /// [hopsHeard]: how many hops of the route were heard passing the DM on
  /// (0: the first was listened for and not heard; null: nobody could be
  /// listened for). It places a failure ([PathGraph.reportSendResult]).
  void _onAttemptResult(Contact contact, PathSelection selection,
      bool delivered, int? tripMs, int? hopsHeard) {
    final graph = _graph;
    if (graph == null || selection.useFlood) return;
    if (delivered && hopsHeard == 0) {
      // Their phone opens a packet of mine from any hop it hears, my own
      // radio's too: its first repeater, listened for and heard passing
      // neither copy on, did not carry it (rule audit, 2026-12-12: such a
      // delivery proved that repeater hears this radio).
      appLogger.info(
          'delivered to ${contact.name} via '
          '${_hops(selection.pathBytes, selection.hashSize)} '
          '(${selection.source?.name}), but its first repeater was listened '
          'for and not heard passing it on: they heard this radio another '
          'way, and the route proves nothing',
          tag: 'PathGraph');
      return;
    }
    final heard = (hopsHeard ?? 0) > 0;
    final where = hopsHeard == null
        ? ''
        : hopsHeard == 0
            ? ' — its first repeater was not heard passing it on: only '
                'that repeater is in doubt'
            : ' — heard passed on for $hopsHeard of ${selection.hopCount} '
                'hop${selection.hopCount == 1 ? "" : "s"}: the first '
                'repeater is not in doubt';
    appLogger.info(
        '${delivered ? "delivered" : "failed"} to ${contact.name} via '
        '${_hops(selection.pathBytes, selection.hashSize)} (${selection.source?.name})'
        '${delivered ? " — first hop credited as hearing me" : where}',
        tag: 'PathGraph');
    graph.reportSendResult(Uint8List.fromList(selection.pathBytes), delivered,
        contactPubkey: contact.publicKeyHex,
        tripTimeMs: tripMs,
        stride: selection.hashSize,
        // Heard passing it on, the first hop was credited then.
        proveEgress: !(delivered && heard),
        hopsHeard: hopsHeard);
    final tryKey = _tryKey(contact, selection);
    if (delivered) {
      _failedTries[tryKey]?.removeWhere((f) => f.ack == null);
      if (_failedTries[tryKey]?.isEmpty ?? false) _failedTries.remove(tryKey);
    } else {
      _holdFailure(tryKey, hopsHeard);
    }
    if (selection.source == RouteSource.graph) {
      if (delivered) {
        _graphDelivered++;
        _keeper?.onDelivered(contact.publicKeyHex, selection);
      } else {
        _graphFailed++;
      }
    }
    if (!delivered) _considerDiscover(contact.publicKeyHex);
    _notifySoon();
  }

  /// A silent try's message went again at once on a route from another
  /// start, which proved it hears this radio moments ago: the Discover its
  /// silence asked for is not sent. That start's proof answers it, and its
  /// answers would cross the new try's pass-on and ACK (third review,
  /// 2026-12-12). Only then: a message that waits still asks.
  void _onWentAgainAtOnce(Contact contact) {
    final pending = _autoDiscoverTimer;
    // Another reason's Discover still goes (review, 2026-12-12).
    if (pending == null ||
        _autoDiscoverReason != DiscoverReason.doorstepSilent) {
      return;
    }
    pending.cancel();
    _autoDiscoverTimer = null;
    _autoDiscoverReason = null;
    appLogger.info(
        'Pathfinder held its Discover: the DM to ${contact.name} went again '
        'at once from a repeater that proved it hears this radio',
        tag: 'PathGraph');
  }

  // Sends and ACKs given up as failed, by contact and route, each as the
  // graph was told of it: how many hops it was heard passing on. One per
  // failure: two tries on one route can both be taken back (second review,
  // 2026-12-12: the second of two found nothing held, and its delivery was
  // lost). An ACK's names the try it answered ([ack], "number:try"): only
  // that ACK's arrival takes it back (review, 2026-12-12: a second ACK on
  // the same way, arriving, took back the first one's loss).
  final Map<String, List<({int? hops, String? ack})>> _failedTries = {};

  static const _failuresHeldPerRoute = 16;

  static String _tryKey(Contact contact, PathSelection route) =>
      '${contact.publicKeyHex}|${RadioRouteKeeper.routeKey(route)}';

  void _holdFailure(String key, int? hopsHeard, {String? ack}) {
    final held = (_failedTries[key] ??= [])..add((hops: hopsHeard, ack: ack));
    // The oldest go first: one never taken back is let go (final review,
    // 2026-12-12).
    if (held.length > _failuresHeldPerRoute) held.removeAt(0);
    while (_failedTries.length > 64) {
      _failedTries.remove(_failedTries.keys.first);
    }
  }

  /// Takes one failure held against [key] out. With [ack], that ACK's
  /// loss. Else a send's: the one told with [hopsHeard] when [matching]
  /// and held, else the oldest. Null: none is held.
  ({int? hopsHeard})? _releaseFailure(String key,
      {bool matching = false, int? hopsHeard, String? ack}) {
    final held = _failedTries[key];
    if (held == null) return null;
    var i = ack != null
        ? held.indexWhere((f) => f.ack == ack)
        : matching
            ? held.indexWhere((f) => f.ack == null && f.hops == hopsHeard)
            : -1;
    if (i < 0 && ack == null) i = held.indexWhere((f) => f.ack == null);
    if (i < 0) return null;
    final got = held.removeAt(i);
    if (held.isEmpty) _failedTries.remove(key);
    return (hopsHeard: got.hops);
  }

  /// How many failures are held against [route] to [contact], for a test.
  @visibleForTesting
  int failuresHeld(Contact contact, PathSelection route) =>
      _failedTries[_tryKey(contact, route)]?.length ?? 0;

  /// A try given up as failed reached them after all: their ACK of a later
  /// try, or a DM of theirs, says so. The oldest failure held against its
  /// route is taken back and the try is a delivery.
  void _onMeshTraxTryArrived(Contact contact, PathSelection route) {
    if (_graph == null || _onOtherMesh) return;
    final got = _releaseFailure(_tryKey(contact, route));
    if (got != null) _takeBack(contact, route, got.hopsHeard);
  }

  /// A try told failed at its timeout was acked after all: its ACK came
  /// late. The failure told with [hopsHeard] is taken back; with none held
  /// against the route (an ACK's list took it back, or a delivery on it
  /// since), the try is a delivery.
  void _onSendArrivedAfterAll(
      Contact contact, PathSelection route, int? hopsHeard) {
    if (_graph == null || _onOtherMesh) return;
    final got = _releaseFailure(_tryKey(contact, route),
        matching: true, hopsHeard: hopsHeard);
    if (got == null) {
      _onAttemptResult(contact, route, true, null, hopsHeard);
    } else {
      // As that failure was told (review, 2026-12-12).
      _takeBack(contact, route, got.hopsHeard);
    }
  }

  void _takeBack(Contact contact, PathSelection route, int? hopsHeard) {
    final graph = _graph!;
    if (hopsHeard == 0) {
      // Its first repeater, listened for, passed neither copy on: its
      // silence is taken back, as a repeater that hears this radio often
      // passes a send on unheard; nothing is proved, as they may have heard
      // this radio another way (owner, 2026-12-12).
      appLogger.info(
          'the try to ${contact.name} via '
          '${_hops(route.pathBytes, route.hashSize)} arrived after all '
          '(an ACK of theirs says so): its first repeater was never heard '
          'passing it on, so its silence is taken back and nothing is proved',
          tag: 'PathGraph');
      graph.takeBackSilence(
          Uint8List.fromList(route.pathBytes), route.hashSize);
      if (route.source == RouteSource.graph) {
        _graphFailed--;
        _graphDelivered++;
      }
      _notifySoon();
      return;
    }
    appLogger.info(
        'the try to ${contact.name} via '
        '${_hops(route.pathBytes, route.hashSize)} arrived after all (an '
        'ACK of theirs says so): its failure is taken back, the route '
        'delivered',
        tag: 'PathGraph');
    graph.reportArrivedAfterAll(Uint8List.fromList(route.pathBytes),
        contactPubkey: contact.publicKeyHex,
        stride: route.hashSize,
        hopsHeard: hopsHeard,
        // Heard passing it on, its first repeater was credited then.
        proveEgress: hopsHeard == null);
    if (route.source == RouteSource.graph) {
      _graphFailed--;
      _graphDelivered++;
      _keeper?.onDelivered(contact.publicKeyHex, route);
    }
    _notifySoon();
  }

  /// An ACK of mine on [route] did not reach them: held against the route's
  /// links, never against my doorstep, with nobody listened for along it.
  void _onMeshTraxAckLost(Contact contact, PathSelection route,
      {required int number, required int tryNumber}) {
    final graph = _graph;
    if (graph == null || _onOtherMesh || route.useFlood) return;
    appLogger.info(
        'ACK to ${contact.name} via ${_hops(route.pathBytes, route.hashSize)} '
        'did not reach them: held against the route',
        tag: 'PathGraph');
    graph.reportSendResult(Uint8List.fromList(route.pathBytes), false,
        contactPubkey: contact.publicKeyHex, stride: route.hashSize,
        chargeDoorstep: false);
    _holdFailure(_tryKey(contact, route), null, ack: '$number:$tryNumber');
    _notifySoon();
  }

  /// A flooded MeshTrax DM of mine reached [contact] by [path], their ACK
  /// says: the first repeater heard me and the last reached them, as a
  /// path reply to a firmware DM says. The radio sends no path reply for a
  /// MeshTrax DM, so nothing else says it
  /// (audit, 2026-11-28: a delivered MeshTrax flood proved nothing, and a
  /// doorstep shut by failures stayed shut).
  void _onMeshTraxFloodPath(Contact contact, Uint8List path, int width) {
    if (_graph == null || _onOtherMesh || path.isEmpty) return;
    _provePathReply(contact, path, width);
  }

  /// The echo of a flooded MeshTrax DM of mine: its first repeater heard
  /// me.
  void _onOwnMeshTraxFloodEcho(
      Contact contact, Uint8List pathBytes, int stride) {
    if (_graph == null || _onOtherMesh) return;
    _adapter?.observeOwnMeshTraxEcho(
        contact.publicKey[0], pathBytes, stride);
    _notifySoon();
  }

  /// The echo of a flooded MeshTrax ACK of mine: its first repeater heard
  /// me, whatever DM of theirs it answered (second review, 2026-12-12: an
  /// echo was credited only to a flooded DM of mine in flight to the same
  /// contact, so a phone that only answered proved nothing).
  void _onOwnMeshTraxAckEcho(String ack, Uint8List pathBytes, int stride) {
    if (_graph == null || _onOtherMesh) return;
    _adapter?.observeOwnMeshTraxAckEcho(ack, pathBytes, stride);
    _notifySoon();
  }

  /// A flood of mine reached [contact], who is too far away for their ACK
  /// to name every repeater it passed: [first] heard me and [last] reached
  /// them. Both ends proven; the middle is the graph's to find.
  void _onMeshTraxFloodEnds(
      Contact contact, Uint8List first, Uint8List last, int width) {
    final graph = _graph;
    if (graph == null || _onOtherMesh || width != graph.hashWidthBytes) return;
    appLogger.info(
        'flood to ${contact.name} arrived, by their ACK: '
        '${_hops(first, width)} heard me, ${_hops(last, width)} reached them',
        tag: 'PathGraph');
    // The flood's echo, when it was heard, proved that repeater already.
    final echoed = _adapter?.echoAlreadyProved(contact.publicKeyHex,
            PathHelper.firstHopHex(first, stride: width) ?? '') ??
        false;
    if (!echoed) graph.reportSendResult(first, true, stride: width);
    graph.reportSendResult(last, true,
        contactPubkey: contact.publicKeyHex,
        stride: width,
        proveEgress: false);
    _notifySoon();
  }

  /// An ACK of mine on [route] reached them, their next DM says: a
  /// delivery over it. One taken for lost because they sent the message
  /// again before it got there has that taken back.
  void _onMeshTraxAckArrived(Contact contact, PathSelection route,
      {required int number, required int tryNumber, bool? passedOn}) {
    final graph = _graph;
    if (graph == null || _onOtherMesh || route.useFlood) return;
    final path = Uint8List.fromList(route.pathBytes);
    // Only this ACK's own loss is taken back (review, 2026-12-12).
    final lost =
        _releaseFailure(_tryKey(contact, route), ack: '$number:$tryNumber');
    if (passedOn == false) {
      appLogger.info(
          'ACK to ${contact.name} via '
          '${_hops(route.pathBytes, route.hashSize)} reached them (their '
          'next DM says so), but its first repeater was listened for and '
          'passed neither copy on: they heard this radio another way, and '
          'the route proves nothing',
          tag: 'PathGraph');
      return;
    }
    final wasLost = lost != null;
    appLogger.info(
        'ACK to ${contact.name} via ${_hops(route.pathBytes, route.hashSize)} '
        'reached them (their next DM says so): the route delivered'
        '${wasLost ? ", and the failure held against it is taken back" : ""}',
        tag: 'PathGraph');
    if (wasLost) {
      graph.reportArrivedAfterAll(path,
          contactPubkey: contact.publicKeyHex,
          stride: route.hashSize,
          hopsHeard: lost.hopsHeard,
          proveEgress: passedOn != true);
    } else {
      // Heard passing it on, its first repeater was credited then.
      graph.reportSendResult(path, true,
          contactPubkey: contact.publicKeyHex,
          stride: route.hashSize,
          proveEgress: passedOn != true);
    }
    _notifySoon();
  }

  /// A routed MeshTrax packet of a contact's passed these repeaters: the
  /// links between them, heard carrying a packet as a flood's are.
  void _onMeshTraxRouteTravelled(Uint8List travelled, int width) {
    if (_onOtherMesh) return;
    _graph?.observePath(travelled, width, const ObservationOrigin.anonymous());
    _notifySoon();
  }

  /// Whether repeater code [hop] ([width] bytes) is one the user said moves
  /// ("Does it move?": it moves, or it travels with me). Only the user's
  /// word counts, never a detector's guess. Pathfinder keeps the tag on the
  /// code at the graph's width, so a wider code is cut to it and a narrower
  /// one names nobody. Repeaters sharing a code are one to Pathfinder: a
  /// tag on the code covers them all.
  bool isCarRepeater(List<int> hop, int width) {
    final graph = _graph;
    if (graph == null || width < graph.hashWidthBytes || hop.length != width) {
      return false;
    }
    final code = PathHelper.firstHopHex(hop, stride: width)
        ?.substring(0, graph.hashWidthBytes * 2);
    final reason = code == null ? null : graph.movingStatus(code)?.reason;
    return reason == MovingReason.manual ||
        reason == MovingReason.manualWithMe;
  }

  /// Pathfinder's ranked routes to [contact] for the retry ladder, best
  /// first (the planner drops repeats and weak ones). Empty when the graph
  /// knows nothing about them: the ladder then floods. Null when
  /// Pathfinder cannot route at all — no graph, or a radio sending hashes
  /// narrower than the graph's (it would reject the wider path) — and the
  /// ladder falls back to the firmware one, as if Pathfinder were off.
  List<PathSelection>? candidatesFor(Contact contact) {
    final graph = _graph;
    final connector = _connector;
    if (graph == null || connector == null) return null;
    // Retuned to another mesh, this graph's codes name other repeaters
    // there, none proved to hear this radio: flood (rule audit,
    // 2026-12-12).
    if (_onOtherMesh) return const [];
    final width = graph.hashWidthBytes;
    if (connector.pathHashByteWidth < width) return null;

    PathSelection route(RouteResult r) => PathSelection(
          pathBytes: r.pathBytes,
          hopCount: r.pathBytes.length ~/ width,
          hashSize: width,
          useFlood: false,
          source: RouteSource.graph,
          estDelivery: r.estDelivery,
        );
    // Their MeshTrax picks the way their ACK comes back; their radio's own
    // ACK takes the way it stored. So this follows what the DM goes as
    // now, not that they run MeshTrax: to a contact the user set to
    // Standard, or from a radio that cannot send a MeshTrax DM, it is a
    // standard DM, and after a move the flood must go first (first audit,
    // 2026-11-28).
    graph.setPicksOwnWayBack(
        contact.publicKeyHex,
        connector.canSendMeshTraxDms &&
            connector.sendsMeshTrax(contact.publicKeyHex));
    final found = graph.findRoutes(contact.publicKeyHex, count: 3);
    _sayChoice(contact, found.best, found.alternatives);
    return [
      switch (found.best) {
        DirectResult() => PathSelection(
            pathBytes: const [],
            hopCount: 0,
            hashSize: width,
            useFlood: false,
            source: RouteSource.graph),
        RouteResult r => route(r),
        FloodResult() => null,
      },
      for (final r in found.alternatives) route(r),
    ].nonNulls.toList();
  }

  // What was last said in the log about the way to each contact.
  final Map<String, String> _choiceSaid = {};

  /// One log line for each choice of a way to [contact]: `choice[rule]`,
  /// the way, why, and what would be tried after it (owner, 2026-11-30: a
  /// field log is read for these, to compare with what he would have
  /// picked). Routes are asked for once a minute as well as for a send;
  /// the same answer is said once.
  void _sayChoice(
      Contact contact, PathResult best, List<RouteResult> alternatives) {
    final width = _graph?.hashWidthBytes ?? 2;
    final said = switch (best) {
      DirectResult() => 'choice[direct] no repeater: they were heard with '
          'none between us',
      RouteResult(:final pathBytes, :final egressProven, :final ingressProven) =>
        'choice[graph] ${_hops(pathBytes, width)}: starts at a repeater '
            '${egressProven ? "that has proved it hears this radio" : "that has not proved it hears this radio"}'
            ', ends at one ${ingressProven ? "that has delivered to them" : "heard carrying their packets"}',
      FloodResult(:final reason) =>
        'choice[flood] ${floodReasonWords(reason)}',
    };
    final then = alternatives.isEmpty
        ? ''
        : '; then ${alternatives.map((r) => _hops(r.pathBytes, width)).join(' / ')}';
    final key = contact.publicKeyHex;
    final line = '$said$then';
    if (_choiceSaid[key] == line) return;
    _choiceSaid[key] = line;
    appLogger.info('way to ${contact.name}: $line', tag: 'PathGraph');
  }

  /// Why the chooser floods, for the log.
  static String floodReasonWords(FloodReason reason) => switch (reason) {
        FloodReason.noEvidence => 'nothing is known of one end',
        FloodReason.noProvenEndpoint =>
          'no repeater has proved it hears this radio, or none is known to '
              'reach them',
        FloodReason.noCorridor =>
          'no chain of repeaters joins my end to theirs',
        FloodReason.overBudget => 'the route would be too long',
        FloodReason.doorstepsMoving =>
          'the repeaters that hear this radio are moving ones not heard lately',
        FloodReason.notHeardNow => 'no repeater heard now starts a route',
        FloodReason.wayBackLeftBehind =>
          'their radio answers by a way back that ends at a repeater this '
              'radio no longer hears: it has moved',
      };

  /// The freshest distance to [contact] in hops: the route their last PATH
  /// reply named while it is live, else the hops their last flood took to
  /// reach me (within the hour), else null. The connector sizes a flood's
  /// ACK wait from it instead of assuming 8 hops.
  int? distanceTo(Contact contact) {
    final key = contact.publicKeyHex;
    return _graph?.liveRouteHops(key) ?? _adapter?.lastFloodHopsFor(key);
  }

  /// A channel message names its sender; if that name belongs to exactly
  /// one contact, the packet is theirs: its first hop is a repeater that
  /// heard them, and it is their latest packet.
  void _onChannelPacket(
      String senderName, Uint8List pathBytes, int stride, String packetKey) {
    final graph = _graph;
    if (graph == null || _onOtherMesh) return;
    if (graph.observeChannelSender(senderName, pathBytes, stride,
        messageId: 'channel:$packetKey')) {
      appLogger.info(
          'channel message from $senderName via '
          '${PathHelper.formatPathHex(pathBytes, stride: stride)} — the name '
          'belongs to one contact: counted as a packet of theirs, heard by '
          '${PathHelper.firstHopHex(pathBytes, stride: stride)}',
          tag: 'PathGraph');
    }
    _notifySoon();
  }

  /// A DM or room post names its sender by key; the adapter matches it to
  /// the raw packet it came from and credits the sender's doorstep.
  void _onContactMessage(String pubkeyHex, int pathLenRaw, int? snrByte) {
    if (_onOtherMesh) return;
    _adapter?.attributeContactMessage(pubkeyHex, pathLenRaw, snrByte);
    // Their flood came with repeater codes narrower than the graph's: the
    // graph drops such paths, so it can never learn where they are.
    final graph = _graph;
    if (graph != null &&
        PathHelper.pathLenHops(pathLenRaw) > 0 &&
        PathHelper.pathLenWidth(pathLenRaw) < graph.hashWidthBytes &&
        _narrowSenders.add(pubkeyHex.toLowerCase())) {
      notifyListeners();
    }
    _notifySoon();
  }

  /// The app opened a flooded DM or room post itself, ahead of the radio's
  /// decoded message: the sender's doorstep is credited now, so the second
  /// ACK, whose route is chosen next, goes by the repeater that just heard
  /// them.
  void _onFloodCopyOpened(String pubkeyHex, Uint8List pathBytes, int width,
      int snrByte, Uint8List payload) {
    if (_onOtherMesh) return;
    _adapter?.attributeOpenedCopy(pubkeyHex, pathBytes, width, snrByte, payload);
    _notifySoon();
  }

  /// A routed MeshTrax packet of a contact's: the first repeater of its
  /// route heard them, and nothing is said of their other doorsteps.
  /// [wholeWay]: the packet names every repeater it passed; a long route
  /// carried as its ends only does not, and is no way back to them.
  void _onRoutedCopyOpened(String pubkeyHex, Uint8List pathBytes, int width,
      int snrByte, Uint8List payload, {required bool wholeWay}) {
    if (_onOtherMesh) return;
    _adapter?.attributeOpenedCopy(pubkeyHex, pathBytes, width, snrByte, payload,
        routed: true, wholeWay: wholeWay);
    _notifySoon();
  }

  /// How many repeaters the list in a MeshTrax DM or ACK names: three
  /// bytes each on the air.
  static const _endsPerList = 3;

  /// A repeater counts as heard where the radio is now for this long.
  static const _heardNow = Duration(minutes: 30);

  /// The repeaters this radio hears best where it is now, for the other
  /// phone's Pathfinder: the end of every route to me, which only I know
  /// (owner, 2026-12-01). Heard in the last [_heardNow], the best first, at
  /// most [_endsPerList]; one heard no better than
  /// [PathGraphConfig.snrZeroQualityDb], which a link is rated useless at,
  /// is left off. The repeaters that hear me go in no packet: I keep those.
  Uint8List _meshTraxBest(int width) {
    final graph = _graph;
    if (graph == null || _onOtherMesh || width != graph.hashWidthBytes) {
      return Uint8List(0);
    }
    final floor = graph.config.snrZeroQualityDb;
    final since = (_clock?.call() ?? DateTime.now())
        .subtract(_heardNow)
        .millisecondsSinceEpoch;
    final heard = [
      // However faded its proof: this list is of hearing alone (review,
      // 2026-12-12: AA77, heard at +12 dB, was left off it).
      for (final c in graph.egressCandidates(heardSince: since))
        if (c.repeaterHash != directHash &&
            c.heard &&
            c.lastSeen >= since &&
            (c.downlinkSnr == null || c.downlinkSnr! > floor))
          c,
    ]..sort((a, b) => (b.downlinkSnr ?? -99).compareTo(a.downlinkSnr ?? -99));
    final out = BytesBuilder();
    for (final c in heard.take(_endsPerList)) {
      final level = c.downlinkSnr;
      out
        ..add(PathHelper.parsePathHex(c.repeaterHash, stride: width).path)
        ..addByte(level == null ? 0 : level.round().clamp(-127, 127) + 128);
    }
    return out.toBytes();
  }

  /// [contact]'s phone said which repeaters it hears, the best first, and
  /// (1.12.1 only) which hear it. A repeater that hears them is their
  /// doorstep, as when it is seen first on a packet of theirs; one they
  /// hear is where a route to them ends, the best first while the list is
  /// fresh ([PathGraph.observeContactBest]).
  void _onMeshTraxEnds(
      Contact contact, Uint8List hears, Uint8List heardBy, int width) {
    final graph = _graph;
    if (graph == null || _onOtherMesh || width != graph.hashWidthBytes) return;
    final key = contact.publicKeyHex;
    final entry = width + 1;
    // One sighting, however many repeaters it names: none pushes another
    // down.
    final sighting = 'ends:$key:${DateTime.now().millisecondsSinceEpoch}';
    for (var i = 0; i + entry <= heardBy.length; i += entry) {
      graph.observeContactSender(
          key, Uint8List.sublistView(heardBy, i, i + width), width,
          confirmed: true, messageId: sighting);
    }
    final best = <String>[];
    for (var i = 0; i + entry <= hears.length; i += entry) {
      final level = hears[i + width];
      final code = PathHelper.hopHex(hears.sublist(i, i + width));
      best.add(code);
      graph.observeContactHears(key, code,
          snr: level == 0 ? null : (level - 128).toDouble());
    }
    if (best.isNotEmpty) graph.observeContactBest(key, best);
    _notifySoon();
  }

  // Contacts whose floods arrived with 1-byte repeater codes this session.
  final Set<String> _narrowSenders = {};
  static const _narrowNoticeDismissedKey =
      'pathfinder_narrow_notice_dismissed';

  /// False when this radio's repeater codes are too short for the graph, so
  /// Pathfinder cannot route at all and the firmware's route is used instead.
  bool get radioCanRoute {
    final graph = _graph, connector = _connector;
    return graph == null ||
        connector == null ||
        connector.pathHashByteWidth >= graph.hashWidthBytes;
  }

  /// Whether to tell the user, once, that [contactPubkeyHex]'s radio sends
  /// short repeater codes so Pathfinder cannot learn routes to them.
  bool showNarrowNotice(String contactPubkeyHex) {
    final key = contactPubkeyHex.toLowerCase();
    if (!isRunning || !_narrowSenders.contains(key)) return false;
    // A radio that is narrower itself is the reason, whatever they send.
    final graph = _graph, connector = _connector;
    if (graph != null &&
        connector != null &&
        connector.pathHashByteWidth < graph.hashWidthBytes) {
      return false;
    }
    final dismissed =
        PrefsManager.instance.getStringList(_narrowNoticeDismissedKey) ??
            const [];
    return !dismissed.contains(key);
  }

  /// The user has read the notice for this contact: never show it again.
  Future<void> dismissNarrowNotice(String contactPubkeyHex) async {
    final key = contactPubkeyHex.toLowerCase();
    final dismissed = {
      ...?PrefsManager.instance.getStringList(_narrowNoticeDismissedKey),
      key,
    };
    await PrefsManager.instance
        .setStringList(_narrowNoticeDismissedKey, dismissed.toList());
    notifyListeners();
  }

  /// My own channel message came back through the mesh: its first hop
  /// heard me directly. Every echo counts — two echoes with different
  /// first hops confirm two doorsteps from one message.
  void _onOwnEcho(Uint8List pathBytes, int stride) {
    final graph = _graph;
    if (graph == null || _onOtherMesh) return;
    appLogger.info(
        'own echo via ${_hops(pathBytes, stride)} — first hop credited as hearing me',
        tag: 'PathGraph');
    graph.observeOwnEcho(pathBytes, stride);
    _notifySoon();
  }

  static String _hops(List<int> bytes, int stride) =>
      PathHelper.formatPathHex(bytes, stride: stride);


  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
