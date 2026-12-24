import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart';
import 'package:traxtrex/traxtrex.dart' hide distanceM;
import 'package:traxtrex/traxtrex.dart' as trex show distanceM;

import '../helpers/geo_format.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/trex_icon.dart';
import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../models/trex.dart';
import '../services/app_settings_service.dart';
import '../services/trex_store.dart';
import '../utils/app_logger.dart';
import '../widgets/app_map.dart';
import '../widgets/map_controls.dart';
import '../widgets/map_layers_sheet.dart';
import '../widgets/thing_sheet.dart';
import '../widgets/trex_sheet.dart' show trexWaypointIcon;

/// [editor]'s handles at [tolerance] metres, thinned by doubling it until
/// there are no more than 400. Every segment keeps its two ends, so a Trex of
/// over 200 segments has more however far it is thinned: the thinning stops
/// at half the Earth's girth.
@visibleForTesting
List<TrexPointRef> thinnedHandles(TrexEditor editor, double tolerance) {
  var h = editor.handles(toleranceM: tolerance);
  while (h.length > 400 && tolerance < 2e7) {
    tolerance *= 2;
    h = editor.handles(toleranceM: tolerance);
  }
  return h;
}

/// The Trex editor (docs/technical/trex-plan.md, "The editor"): the Trex on
/// a full map with handles on its points. Tap a handle to pick it, then tap
/// the map to move it, or use the bar's buttons; tap the line to add a
/// point; long-press to add a waypoint. Every change can be undone; Save
/// keeps it, and the heights are worked out again.
class TrexEditorScreen extends StatefulWidget {
  const TrexEditorScreen({super.key, required this.trexId});

  final String trexId;

  @override
  State<TrexEditorScreen> createState() => _TrexEditorScreenState();
}

/// GPX symbols a waypoint can take, each with its icon.
class _TrexEditorScreenState extends State<TrexEditorScreen> {
  final _controller = OfflineMapController();
  final _barKey = GlobalKey();

  /// How much of the map's bottom the bar covers, so the map's own cards
  /// stay above it.
  final _covered = ValueNotifier<double>(0);
  late Trex _trex;
  late TrexEditor _editor;
  TrexPointRef? _picked;
  int? _movingWaypoint;
  var _saving = false;

  /// The Trex joined on, each by the edit that joined it: its photos come
  /// along when saved, unless the join was undone.
  final _joined = <TrexEditState, String>{};

  /// The Trex joined on and still joined.
  List<String> get _joinedNow => [
    for (final MapEntry(:key, :value) in _joined.entries)
      if (_editor.reached(key)) value,
  ];

  /// A tap this near the line, in pixels, is on it.
  static const _onLinePx = 24.0;

  /// A tap this near a handle, in pixels, picks it: a glove's near miss.
  static const _onHandlePx = 32.0;

  /// The map's whole zoom level, so the handles thin as it zooms out.
  int? _zoomStep;

  @override
  void initState() {
    super.initState();
    _trex = context.read<TrexStore>().byId(widget.trexId)!;
    _editor = TrexEditor(_trex.line, [
      for (final w in _trex.waypoints)
        TrexEditWaypoint(
          w.position,
          name: w.name,
          note: w.note,
          symbol: w.symbol,
        ),
    ]);
  }

  @override
  void dispose() {
    _covered.dispose();
    super.dispose();
  }

  void _measureBar() {
    final box = _barKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !mounted) return;
    _covered.value =
        box.size.height + 16 + MediaQuery.paddingOf(context).bottom;
  }

  TrailPoint _point(LatLng p) => (lat: p.latitude, lon: p.longitude);
  LatLng _latLng(TrailPoint p) => LatLng(p.lat, p.lon);

  /// The handles: thinner as the map zooms out, so they stay a finger
  /// apart, and further until there are no more than 400 ([thinnedHandles]).
  List<TrexPointRef> _handles() {
    final camera = _controller.camera;
    final metresPerPx = camera == null
        ? 0.0
        : 78271.517 *
              cos(camera.center.latitude * pi / 180) /
              pow(2, camera.zoom);
    return thinnedHandles(_editor, max(20.0, metresPerPx * 12));
  }

  /// Whether [p] is within a handle's size of a segment's end, where the
  /// start or finish flag stands.
  bool _atAnEnd(TrailPoint p) {
    final camera = _controller.camera;
    if (camera == null) return false;
    final near =
        24 *
        78271.517 *
        cos(camera.center.latitude * pi / 180) /
        pow(2, camera.zoom);
    return _editor.line.segments.any(
      (s) =>
          trex.distanceM(p, s.first) < near || trex.distanceM(p, s.last) < near,
    );
  }

  /// An edit. It ends a waypoint's move, whose index it may shift.
  void _change(VoidCallback edit) => setState(() {
    edit();
    _movingWaypoint = null;
  });

  void _onTap(LatLng at) {
    final p = _point(at);
    if (_movingWaypoint case final i?) {
      _change(() {
        _editor.updateWaypoint(i, _editor.waypoints[i].copyWith(position: p));
        _movingWaypoint = null;
      });
      return;
    }
    if (_picked case final r?) {
      _change(() => _editor.movePoint(r, p));
      return;
    }
    final a = _controller.toScreen(at);
    if (a == null) return;
    // A near miss on a handle picks it, before a new point is made.
    TrexPointRef? near;
    var nearPx = _onHandlePx;
    for (final r in _handles()) {
      final h = _controller.toScreen(_latLng(_editor.pointOf(r)));
      if (h != null && (a - h).distance <= nearPx) {
        near = r;
        nearPx = (a - h).distance;
      }
    }
    if (near != null) {
      setState(() => _picked = near);
      return;
    }
    final spot = _editor.line.nearest(p);
    final b = _controller.toScreen(_latLng(spot.point));
    if (b != null && (a - b).distance <= _onLinePx) {
      _change(() => _picked = _editor.insertPoint(spot.point));
    }
  }

  Future<void> _onLongPress(LatLng at) async {
    final w = await _waypointForm(context, TrexEditWaypoint(_point(at)));
    if (w != null) _change(() => _editor.addWaypoint(w));
  }

  Future<void> _deletePoint(TrexPointRef r) async {
    if (!_editor.deletePoint(r)) {
      showDismissibleSnackBar(
        context,
        content: Text(context.l10n.trex_keepTwoPoints),
      );
      return;
    }
    _change(() => _picked = null);
  }

  Future<void> _split(TrexPointRef r) async {
    final l10n = context.l10n;
    final store = context.read<TrexStore>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.trex_splitTitle(_trex.name)),
        content: Text(l10n.trex_splitText),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.trex_split),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final joined = _joinedNow;
    final rest = _editor.splitAt(_editor.alongOf(r));
    if (rest == null) return;
    // A split is kept at once: the other part is a Trex of its own.
    final part = await store.split(
      _trex.id,
      _editor.line,
      _editor.waypoints,
      rest,
      l10n.trex_splitPartName(_trex.name),
    );
    // And with it the joins made before: their photos, on the part they
    // are on.
    for (final id in joined) {
      await store.copyJoinedPhotos(id, _trex.id);
      if (part != null) await store.copyJoinedPhotos(id, part.id);
    }
    if (!mounted) return;
    setState(() {
      _trex = store.byId(_trex.id) ?? _trex;
      _editor = TrexEditor(_editor.line, _editor.waypoints);
      _joined.clear();
      _picked = null;
    });
    showDismissibleSnackBar(context, content: Text(l10n.trex_splitDone));
  }

  Future<void> _join() async {
    final l10n = context.l10n;
    final end = _editor.line.end;
    // Nearest this line's end first: the ones worth joining on.
    final others = [
      for (final t in context.read<TrexStore>().all)
        if (t.id != _trex.id)
          (
            trex: t,
            awayM: min(
              trex.distanceM(end, t.line.start),
              trex.distanceM(end, t.line.end),
            ),
          ),
    ]..sort((a, b) => a.awayM.compareTo(b.awayM));
    final units = context.read<AppSettingsService>().settings.unitSystem;
    final other = await showModalBottomSheet<Trex>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (c) => _JoinSheet(others: others, units: units),
    );
    if (other == null || !mounted) return;
    var gap = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setDialogState) => AlertDialog(
          title: Text(l10n.trex_joinTitle(other.name)),
          content: RadioGroup<bool>(
            groupValue: gap,
            onChanged: (v) => setDialogState(() => gap = v ?? gap),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<bool>(
                  value: false,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.trex_joinStraight),
                ),
                RadioListTile<bool>(
                  value: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.trex_joinGap),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(l10n.trex_joinButton),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    _change(() {
      _editor.join(other.line, [
        for (final w in other.waypoints)
          TrexEditWaypoint(
            w.position,
            name: w.name,
            note: w.note,
            symbol: w.symbol,
          ),
      ], gap: gap);
      _joined[_editor.state] = other.id;
    });
    // The part joined on may be far off the screen: the whole line, above
    // the card.
    final b = _editor.line.bounds;
    _controller.fitPoints([
      LatLng(b.minLat, b.minLon),
      LatLng(b.maxLat, b.maxLon),
    ], padding: EdgeInsets.fromLTRB(40, 40, 40, 40 + _covered.value));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final store = context.read<TrexStore>();
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.trex_saveFailed;
    try {
      await store.saveEdit(_trex.id, _editor.line, _editor.waypoints);
    } on Object catch (e) {
      // The edit stays, to be saved again, as a build's does.
      appLogger.warn('Saving an edited Trex failed: $e', tag: 'Trex');
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      if (mounted) setState(() => _saving = false);
      return;
    }
    // A joined Trex's photos on the line now come along. The edit is saved
    // already: a photo that cannot be copied is let go, never copied twice
    // by a second Save.
    for (final id in _joinedNow) {
      try {
        await store.copyJoinedPhotos(id, _trex.id);
      } on Object catch (e) {
        appLogger.warn('Copying a joined Trex\'s photos failed: $e',
            tag: 'Trex');
      }
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<bool> _leave() async {
    if (!_editor.changed) return true;
    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.trex_leaveTitle),
        content: Text(l10n.trex_leaveText(_trex.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.trex_keepEditing),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.trex_leave),
          ),
        ],
      ),
    );
    return leave == true;
  }

  Future<void> _waypointSheet(int i) async {
    final l10n = context.l10n;
    final w = _editor.waypoints[i];
    final colour = Color(_trex.colour);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      barrierColor: Colors.transparent,
      builder: (c) {
        void go(VoidCallback then) {
          Navigator.pop(c);
          then();
        }

        return ThingSheet(
          color: colour,
          icon: trexWaypointIcon(w.symbol),
          name: w.name.isEmpty ? l10n.trex_waypoint : w.name,
          facts: [if (w.note.isNotEmpty) w.note],
          actions: [
            SheetAction(
              Icons.edit,
              l10n.trex_change,
              () => go(() async {
                final changed = await _waypointForm(context, w);
                if (changed != null) {
                  _change(() => _editor.updateWaypoint(i, changed));
                }
              }),
            ),
            SheetAction(
              Icons.open_with,
              l10n.trex_move,
              () => go(
                () => setState(() {
                  _picked = null;
                  _movingWaypoint = i;
                }),
              ),
            ),
            SheetAction(
              Icons.delete_outline,
              l10n.common_delete,
              () => go(() => _change(() => _editor.deleteWaypoint(i))),
              iconColor: Theme.of(c).colorScheme.error,
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dark =
        context.watch<AppSettingsService>().settings.mapTheme == 'dark';
    final colour = Color(_trex.colour);
    final edge = dark ? const Color(0xE6000000) : const Color(0xE6FFFFFF);
    final line = _editor.line;
    final handles = _handles();
    final b = _trex.bounds;

    final overlays = <MapOverlay>[
      for (var s = 0; s < line.segments.length; s++) ...[
        MapLine(
          id: 'edit-edge:$s',
          points: [for (final p in line.segments[s]) _latLng(p)],
          color: edge,
          width: 9,
        ),
      ],
      for (final (i, run) in line.runs.indexed)
        MapLine(
          id: 'edit-line:$i',
          points: [for (final p in run.points) _latLng(p)],
          color: colour,
          width: 5,
          pattern: run.straight ? MapLinePattern.dashed : MapLinePattern.solid,
        ),
      for (final r in handles)
        MapMarker(
          id: 'edit-handle:${r.segment}:${r.index}',
          position: _latLng(_editor.pointOf(r)),
          size: const Size(48, 48),
          onTap: () => setState(() {
            _movingWaypoint = null;
            _picked = _picked == r ? null : r;
          }),
          child: Center(
            key: ValueKey('trex-handle-${r.segment}-${r.index}'),
            child: _handle(r, colour, edge),
          ),
        ),
      for (var i = 0; i < _editor.waypoints.length; i++)
        MapMarker(
          id: 'edit-waypoint:$i',
          position: _latLng(_editor.waypoints[i].position),
          size: const Size(28, 28),
          // On a segment's end, above its flag, not under it.
          anchor: _atAnEnd(_editor.waypoints[i].position)
              ? const Alignment(0, 2.4)
              : Alignment.center,
          label: _editor.waypoints[i].name.isEmpty
              ? null
              : _editor.waypoints[i].name,
          labelMinZoom: 13,
          onTap: () => _waypointSheet(i),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _movingWaypoint == i ? theme.colorScheme.primary : colour,
              shape: BoxShape.circle,
              border: Border.all(color: edge, width: 2),
            ),
            child: Icon(
              trexWaypointIcon(_editor.waypoints[i].symbol),
              size: 16,
              color: Colors.white,
            ),
          ),
        ),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) => _measureBar());
    final picked = _picked;
    final hint = _movingWaypoint != null
        ? l10n.trex_waypointMoveHint
        : picked != null
        ? l10n.trex_pointHint
        : l10n.trex_editHint;

    return PopScope(
      canPop: !_editor.changed,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _leave() && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(l10n.trex_editTitle),
          actions: [
            IconButton(
              tooltip: l10n.trex_undo,
              icon: const Icon(Icons.undo),
              onPressed: _editor.canUndo
                  ? () => _change(() {
                      _editor.undo();
                      _picked = null;
                    })
                  : null,
            ),
            IconButton(
              tooltip: l10n.trex_redo,
              icon: const Icon(Icons.redo),
              onPressed: _editor.canRedo
                  ? () => _change(() {
                      _editor.redo();
                      _picked = null;
                    })
                  : null,
            ),
            PopupMenuButton<void>(
              itemBuilder: (_) => [
                PopupMenuItem(
                  onTap: _join,
                  child: Row(
                    children: [
                      const Icon(Icons.merge),
                      const SizedBox(width: 8),
                      Text(l10n.trex_join),
                    ],
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: _saving || !_editor.changed ? null : _save,
              child: Text(l10n.common_save),
            ),
          ],
        ),
        body: Stack(
          children: [
            AppMap(
              controller: _controller,
              controlsWidth: MapControls.width,
              initialCamera: MapCamera(
                center: LatLng(
                  (b.minLat + b.maxLat) / 2,
                  (b.minLon + b.maxLon) / 2,
                ),
                zoom: 12,
              ),
              initialFit: MapFit.bounds(
                LatLngBounds(
                  south: b.minLat,
                  west: b.minLon,
                  north: b.maxLat,
                  east: b.maxLon,
                ),
                // Room at the top for a waypoint standing above the start.
                padding: const EdgeInsets.fromLTRB(40, 72, 40, 160),
              ),
              onTap: _onTap,
              onLongPress: _onLongPress,
              onCameraChanged: (c) {
                final step = c.zoom.round();
                if (step != _zoomStep) setState(() => _zoomStep = step);
              },
              coveredBottom: _covered,
              overlays: overlays,
            ),
            Positioned(
              left: 16,
              right: 16 + MapControls.width,
              bottom: 16 + MediaQuery.paddingOf(context).bottom,
              // No wider than on a phone held upright: sideways, the map
              // stays in view beside it.
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: KeyedSubtree(
                    key: _barKey,
                    child: _bar(context, picked, hint),
                  ),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: MapControls(
          controller: _controller,
          onLayers: () => showMapLayersSheet(context),
        ),
      ),
    );
  }

  Widget _handle(TrexPointRef r, Color colour, Color edge) {
    final picked = _picked == r;
    final segs = _editor.line.segments;
    final isStart = r.segment == 0 && r.index == 0;
    final isEnd =
        r.segment == segs.length - 1 && r.index == segs.last.length - 1;
    // The ends as the map marks a followed Trex's: a flag and the finish,
    // not by colour alone.
    if (isStart || isEnd) {
      return Container(
        width: picked ? 34 : 28,
        height: picked ? 34 : 28,
        decoration: BoxDecoration(
          color: edge,
          shape: BoxShape.circle,
          border: Border.all(color: picked ? colour : edge, width: 3),
        ),
        child: Icon(
          isStart ? Icons.flag : Icons.sports_score,
          size: 18,
          color: isStart
              ? const Color(0xFF2E7D32)
              : edge.computeLuminance() > 0.5
              ? Colors.black
              : Colors.white,
        ),
      );
    }
    final fill = picked ? colour : edge;
    final size = picked ? 24.0 : 16.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: Border.all(color: picked ? edge : colour, width: 3),
      ),
    );
  }

  /// The bar at the bottom, in the look of the Trex progress bar: what a
  /// tap does now, and the picked point's buttons.
  Widget _bar(BuildContext context, TrexPointRef? picked, String hint) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    hint,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (picked != null || _movingWaypoint != null)
                  IconButton(
                    tooltip: l10n.common_cancel,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _picked = null;
                      _movingWaypoint = null;
                    }),
                  ),
              ],
            ),
            if (picked != null)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _change(() {
                      _editor.trimStart(_editor.alongOf(picked));
                      _picked = null;
                    }),
                    icon: const Icon(Icons.first_page, size: 18),
                    label: Text(l10n.trex_startHere),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _change(() {
                      _editor.trimEnd(_editor.alongOf(picked));
                      _picked = null;
                    }),
                    icon: const Icon(Icons.last_page, size: 18),
                    label: Text(l10n.trex_endHere),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _split(picked),
                    icon: const Icon(Icons.content_cut, size: 18),
                    label: Text(l10n.trex_splitHere),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _deletePoint(picked),
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: theme.colorScheme.error,
                    ),
                    label: Text(l10n.trex_deletePoint),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// A short form for a waypoint: its name, note and icon. Null when
/// cancelled.
Future<TrexEditWaypoint?> _waypointForm(
  BuildContext context,
  TrexEditWaypoint w,
) => showDialog<TrexEditWaypoint>(
  context: context,
  builder: (_) => _WaypointForm(waypoint: w),
);

/// Owns its text fields, so they outlive the dialog's closing.
class _WaypointForm extends StatefulWidget {
  const _WaypointForm({required this.waypoint});

  final TrexEditWaypoint waypoint;

  @override
  State<_WaypointForm> createState() => _WaypointFormState();
}

class _WaypointFormState extends State<_WaypointForm> {
  late final _name = TextEditingController(text: widget.waypoint.name);
  late final _note = TextEditingController(text: widget.waypoint.note);

  /// The GPX symbol, kept as it came unless another is picked.
  late var _symbol = widget.waypoint.symbol;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = trexWaypointIcon(_symbol);
    return AlertDialog(
      title: Text(l10n.trex_waypoint),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.trex_waypointName),
          ),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.trex_waypointNote),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            children: [
              for (final s in trexSymbols)
                IconButton(
                  tooltip: switch (s) {
                    'Flag' => l10n.trex_symbolFlag,
                    'Campground' => l10n.trex_symbolCamp,
                    'Water Source' => l10n.trex_symbolWater,
                    'Lodge' => l10n.trex_symbolLodge,
                    'Mine' => l10n.trex_symbolMine,
                    'Information' => l10n.trex_symbolInfo,
                    _ => l10n.trex_symbolPlace,
                  },
                  isSelected: trexWaypointIcon(s) == shown,
                  style: trexWaypointIcon(s) == shown
                      ? IconButton.styleFrom(
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                        )
                      : null,
                  icon: Icon(trexWaypointIcon(s)),
                  onPressed: () => setState(() => _symbol = s),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            widget.waypoint.copyWith(
              name: _name.text.trim(),
              note: _note.text.trim(),
              symbol: _symbol,
            ),
          ),
          child: Text(l10n.common_save),
        ),
      ],
    );
  }
}

/// The Trex to join on: nearest the edited line's end first, each with how
/// far off it is, and a search once the list is long.
class _JoinSheet extends StatefulWidget {
  const _JoinSheet({required this.others, required this.units});

  final List<({Trex trex, double awayM})> others;
  final UnitSystem units;

  @override
  State<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends State<_JoinSheet> {
  var _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _search.trim().toLowerCase();
    final shown = [
      for (final o in widget.others)
        if (query.isEmpty || o.trex.name.toLowerCase().contains(query)) o,
    ];
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.trex_join,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (widget.others.length > 8)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.trex_search,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
            ),
          for (final o in shown)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(o.trex.colour),
                child: const Icon(trexIcon, color: Colors.white),
              ),
              title: Text(o.trex.name),
              subtitle: Text(
                [
                  GeoFormat.distanceText(o.trex.lengthM, widget.units),
                  l10n.trex_away(GeoFormat.distanceText(o.awayM, widget.units)),
                ].join(' · '),
              ),
              onTap: () => Navigator.pop(context, o.trex),
            ),
        ],
      ),
    );
  }
}
