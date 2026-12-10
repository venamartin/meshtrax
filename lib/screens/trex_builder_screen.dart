import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxlos/traxlos.dart' show Geo;
import 'package:traxmap/traxmap.dart';
import 'package:traxroute/traxroute.dart' show PathType, RouteError;
import 'package:traxtrex/traxtrex.dart' hide distanceM;

import '../helpers/geo_format.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/trex.dart';
import '../services/app_settings_service.dart';
import '../services/line_of_sight.dart';
import '../services/map_packs_service.dart';
import '../services/routing_service.dart';
import '../services/trex_store.dart';
import '../services/ui_view_state_service.dart';
import '../utils/app_logger.dart';
import '../widgets/app_map.dart';
import '../widgets/map_controls.dart';
import '../widgets/map_layers_sheet.dart';
import '../widgets/route_sheet.dart' show pathTypeLabel;
import '../widgets/trex_name_dialog.dart';

/// The Trex builder (docs/technical/trex-plan.md, R4): tap the map stop by
/// stop. Each stretch follows paths with offline routing (Paved, Dirt or
/// Hiking, with the route sheet's options) or runs straight for a wash,
/// dunes or open desert; where there's no routing data it is straight and
/// says so. Back to start closes a loop; Return the same way adds the way
/// back. The length, the climb from the contours and what's off paths
/// show as it grows.
class TrexBuilderScreen extends StatefulWidget {
  const TrexBuilderScreen({super.key});

  @override
  State<TrexBuilderScreen> createState() => _TrexBuilderScreenState();
}

class _TrexBuilderScreenState extends State<TrexBuilderScreen> {
  final _controller = OfflineMapController();
  final _build = TrexBuild();
  final _barKey = GlobalKey();
  final _mapKey = GlobalKey();
  final _covered = ValueNotifier<double>(0);
  LosWorker? _heights;

  /// How the next stretch goes; null for straight.
  PathType? _next;
  var _finding = false;
  var _saving = false;
  double? _climbM;
  var _climbFor = 0;

  @override
  void initState() {
    super.initState();
    final routing = context.read<RoutingService?>();
    _next = routing?.hasRoutingData ?? false
        ? context.read<AppSettingsService>().settings.routePathType
        : null;
  }

  @override
  void dispose() {
    _covered.dispose();
    _heights?.dispose();
    super.dispose();
  }

  void _measureBar() {
    final box = _barKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !mounted) return;
    _covered.value =
        box.size.height + 16 + MediaQuery.paddingOf(context).bottom;
  }

  LatLng _latLng(TrailPoint p) => LatLng(p.lat, p.lon);

  /// The way from [from] to [to] as the next stretch goes: routed, or
  /// straight where it can't be.
  Future<TrexStretch> _stretch(TrailPoint from, TrailPoint to) async {
    final type = _next;
    final routing = context.read<RoutingService?>();
    final TrexAsk asked = (to: to, how: type);
    if (type == null || routing == null || !routing.hasRoutingData) {
      return TrexStretch.straight(from, to, asked: asked);
    }
    final options = context.read<AppSettingsService>().settings.routeOptions;
    try {
      final r = await routing.route(from, to, type, options: options);
      if (r.points.length < 2) {
        return TrexStretch.straight(from, to, asked: asked);
      }
      return TrexStretch(r.points, straight: false, asked: asked);
    } on Object catch (e) {
      // Whatever the router made of it: left to throw, the builder stayed
      // on "Finding the way…" for good.
      if (e is! RouteError) appLogger.warn('Route failed: $e', tag: 'Trex');
      if (mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.trex_noRouteHere),
        );
      }
      return TrexStretch.straight(from, to, asked: asked);
    }
  }

  Future<void> _onTap(LatLng at) async {
    if (_finding) return;
    final p = (lat: at.latitude, lon: at.longitude);
    if (_build.isEmpty) {
      setState(() => _build.start(p));
      return;
    }
    await _addStretchTo(p);
  }

  Future<void> _addStretchTo(TrailPoint p, {bool backToStart = false}) async {
    setState(() => _finding = true);
    final stretch = await _stretch(_build.stops.last, p);
    if (!mounted) return;
    setState(() {
      backToStart ? _build.backToStart(stretch) : _build.add(stretch);
      _finding = false;
    });
    _workOutClimb();
    _keepClear(_build.stops.last);
  }

  /// The last stretch again, as the buttons now say: to the point that was
  /// tapped for it, from the stop before (a user, 2026-12-10: a new path
  /// type did nothing until the end point was removed and added again).
  Future<void> _redoLast(TrailPoint to) async {
    setState(() => _finding = true);
    final stops = _build.stops;
    final stretch = await _stretch(stops[stops.length - 2], to);
    if (!mounted) return;
    setState(() {
      _build.replaceLast(stretch);
      _finding = false;
    });
    _workOutClimb();
    _keepClear(_build.stops.last);
  }

  /// Moves the map when the card, as it stands after this change, covers
  /// [p]: the stop just added stays in view above it.
  void _keepClear(TrailPoint p) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final card = _barKey.currentContext?.findRenderObject() as RenderBox?;
      final map = _mapKey.currentContext?.findRenderObject() as RenderBox?;
      final at = _controller.toScreen(_latLng(p));
      if (card == null || map == null || at == null) return;
      _measureBar();
      final covered = card.localToGlobal(Offset.zero) & card.size;
      if (!covered.inflate(24).contains(map.localToGlobal(at))) return;
      _controller.fitPoints(
        [_latLng(p)],
        padding: EdgeInsets.only(bottom: _covered.value),
        maxZoom: _controller.camera?.zoom,
      );
    });
  }

  /// The climb from the installed contours, worked out in the background
  /// after each change; the newest change wins.
  void _workOutClimb() {
    final maps = context.read<MapPacksService?>();
    final line = _build.line;
    final asked = ++_climbFor;
    if (maps == null || line.isEmpty) {
      setState(() => _climbM = null);
      return;
    }
    final packs = losPacksFrom(
      maps,
      context.read<AppSettingsService>().settings.unitSystem,
    );
    if (packs.isEmpty) return;
    final worker = _heights ??= LosWorker();
    unawaited(
      worker
          .heightsAlong(packs, [
            for (final s in line.segments)
              [for (final p in s) Geo(p.lat, p.lon)],
          ])
          .then((h) {
            if (mounted && asked == _climbFor) {
              setState(() => _climbM = h.climbM);
            }
          }, onError: (_) {}),
    );
  }

  void _step(VoidCallback change) {
    setState(change);
    _workOutClimb();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final store = context.read<TrexStore>();
    final name = await askTrexName(
      context,
      title: l10n.trex_nameTitle,
      initial: l10n.trex_newName,
    );
    if (name == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final Trex? saved;
    try {
      saved = await store.addLine(
        name,
        _build.line,
        const [],
        source: TrexSource.built,
      );
    } on Object catch (e) {
      // The build stays, to be saved again.
      appLogger.warn('Saving a built Trex failed: $e', tag: 'Trex');
      messenger.showSnackBar(SnackBar(content: Text(l10n.trex_saveFailed)));
      if (mounted) setState(() => _saving = false);
      return;
    }
    if (saved == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.trex_alreadyKept)));
    }
    if (mounted) Navigator.pop(context);
  }

  /// Nothing to lose by leaving: nothing built, and nothing undone that
  /// Redo would bring back.
  bool get _nothingToLose => _build.isEmpty && !_build.canRedo;

  Future<bool> _leave() async {
    if (_nothingToLose) return true;
    final l10n = context.l10n;
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.trex_leaveTitle),
        content: Text(l10n.trex_leaveNewText),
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<AppSettingsService>().settings;
    final dark = settings.mapTheme == 'dark';
    final edge = dark ? const Color(0xE6000000) : const Color(0xE6FFFFFF);
    final colour = Color(
      trexColours[context.read<TrexStore>().all.length % trexColours.length],
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureBar());

    final stops = _build.stops;
    final overlays = <MapOverlay>[
      for (var i = 0; i < _build.stretches.length; i++) ...[
        MapLine(
          id: 'build-edge:$i',
          points: [for (final p in _build.stretches[i].points) _latLng(p)],
          color: edge,
          width: 9,
        ),
        MapLine(
          id: 'build-line:$i',
          points: [for (final p in _build.stretches[i].points) _latLng(p)],
          color: colour,
          width: 5,
          pattern: _build.stretches[i].straight
              ? MapLinePattern.dashed
              : MapLinePattern.solid,
        ),
      ],
      // The ends as the map marks a followed Trex's: a flag and the
      // finish, not by colour alone.
      for (var i = 0; i < stops.length; i++)
        MapMarker(
          id: 'build-stop:$i',
          position: _latLng(stops[i]),
          size: Size.square(i == 0 || i == stops.length - 1 ? 28 : 20),
          interactive: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: i == 0 || i == stops.length - 1 ? edge : colour,
              shape: BoxShape.circle,
              border: Border.all(color: edge, width: 3),
            ),
            child: i == 0
                ? const Icon(Icons.flag, size: 16, color: Color(0xFF2E7D32))
                : i == stops.length - 1
                ? Icon(
                    Icons.sports_score,
                    size: 16,
                    color: edge.computeLuminance() > 0.5
                        ? Colors.black
                        : Colors.white,
                  )
                : null,
          ),
        ),
    ];

    // Where the map was last left, as the map without a radio opens.
    final last = context.read<UiViewStateService?>()?.mapCamera;
    return PopScope(
      canPop: _nothingToLose,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _leave() && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(l10n.trex_newTitle),
          actions: [
            IconButton(
              tooltip: l10n.trex_undo,
              icon: const Icon(Icons.undo),
              onPressed: _build.canUndo && !_finding
                  ? () => _step(_build.undo)
                  : null,
            ),
            IconButton(
              tooltip: l10n.trex_redo,
              icon: const Icon(Icons.redo),
              onPressed: _build.canRedo && !_finding
                  ? () => _step(_build.redo)
                  : null,
            ),
            TextButton(
              onPressed: _saving || _finding || _build.stretches.isEmpty
                  ? null
                  : _save,
              child: Text(l10n.common_save),
            ),
          ],
        ),
        body: Stack(
          children: [
            AppMap(
              key: _mapKey,
              controller: _controller,
              controlsWidth: MapControls.width,
              initialCamera:
                  last ?? const MapCamera(center: LatLng(20, 0), zoom: 1),
              initialFit: last == null
                  ? context.read<MapPacksService?>()?.latestMapFit
                  : null,
              onTap: _onTap,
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
                  child: KeyedSubtree(key: _barKey, child: _bar(context)),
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

  /// The bar at the bottom, in the editor's look: how the next stretch
  /// goes, what's built so far, and the loop and return buttons.
  Widget _bar(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    final routing = context.watch<RoutingService?>()?.hasRoutingData ?? false;
    String distance(double m) => GeoFormat.distanceText(m, units);
    final facts = [
      if (_build.stretches.isNotEmpty) distance(_build.lengthM),
      if (_climbM case final c?)
        l10n.trex_climbFact(GeoFormat.heightText(c, units)),
      if (_build.offPathsM > 0) l10n.trex_offPaths(distance(_build.offPathsM)),
    ];
    final hint = _finding
        ? l10n.trex_findingWay
        : _build.isEmpty
        ? l10n.trex_buildFirstHint
        : l10n.trex_buildNextHint;
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (facts.isNotEmpty)
              Text(
                facts.join(' · '),
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            Text(
              [
                hint,
                if (!routing)
                  l10n.trex_noRoutingData
                else if (!_build.isEmpty && !_finding)
                  l10n.trex_buildModeHint,
              ].join(' '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            // Straight is the only way without routing data: no choice.
            if (routing) ...[
              const SizedBox(height: 8),
              SegmentedButton<PathType?>(
                showSelectedIcon: false,
                // Four on a phone's width: tight, and a long word shrinks
                // rather than breaking in two.
                style: SegmentedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                segments: [
                  for (final label in [
                    for (final t in PathType.values)
                      (t as PathType?, pathTypeLabel(context, t)),
                    (null, l10n.trex_straight),
                  ])
                    ButtonSegment(
                      value: label.$1,
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(label.$2, maxLines: 1, softWrap: false),
                      ),
                    ),
                ],
                selected: {_next},
                onSelectionChanged: (s) => setState(() => _next = s.single),
              ),
            ],
            if (_build.stretches.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    onPressed: _finding || !_build.canGoBackToStart
                        ? null
                        : () => _addStretchTo(
                            _build.stops.first,
                            backToStart: true,
                          ),
                    icon: const Icon(Icons.loop, size: 18),
                    label: Text(l10n.trex_backToStart),
                  ),
                  OutlinedButton.icon(
                    onPressed: _finding || !_build.canReturnSameWay
                        ? null
                        : () => _step(_build.returnSameWay),
                    icon: const Icon(Icons.u_turn_left, size: 18),
                    label: Text(l10n.trex_returnSameWay),
                  ),
                  // The buttons above choose the next stretch's way; this
                  // takes the last one that way too.
                  // Not when it would change nothing: a stretch that came
                  // out straight, asked to be straight.
                  if (_build.stretches.last case TrexStretch(
                    :final asked?,
                    :final straight,
                  ) when asked.how != _next && !(straight && _next == null))
                    OutlinedButton.icon(
                      onPressed: _finding ? null : () => _redoLast(asked.to),
                      icon: const Icon(Icons.alt_route, size: 18),
                      label: Text(
                        l10n.trex_redoLastAs(
                          _next == null
                              ? l10n.trex_straight
                              : pathTypeLabel(context, _next!),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
