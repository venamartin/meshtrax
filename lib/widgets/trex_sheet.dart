import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart' show LatLng, MapType, PackKind;
import 'package:traxtrex/traxtrex.dart' show TrailPoint;

import '../helpers/geo_format.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../models/trex.dart';
import '../screens/offline_maps_screen.dart';
import '../screens/trex_editor_screen.dart';
import '../services/app_settings_service.dart';
import '../services/map_packs_service.dart';
import '../services/trex_follow_service.dart';
import '../services/trex_store.dart';
import '../utils/trex_export.dart';
import 'elevation_profile.dart';
import 'experimental_title.dart';
import 'thing_sheet.dart';
import 'trex_message_card.dart' show shareTrex;

/// Opens the sheet of the Trex [id] over a screen that isn't a map (the
/// Trex list), with Show on map.
Future<void> showTrexSheet(
  BuildContext context,
  String id, {
  VoidCallback? onShowOnMap,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => TrexSheet(trexId: id, onShowOnMap: onShowOnMap),
);

/// A Trex's sheet (docs/technical/trex-plan.md, "A Trex's sheet"): its
/// numbers, the height profile, Follow and Export, then its waypoints in
/// order with their distance from the start.
class TrexSheet extends StatelessWidget {
  const TrexSheet({
    super.key,
    required this.trexId,
    this.onShowOnMap,
    this.onWaypoint,
  });

  final String trexId;
  final VoidCallback? onShowOnMap;

  /// A waypoint tapped in the list: the map shows it.
  final void Function(TrailPoint position)? onWaypoint;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TrexStore>();
    final t = store.byId(trexId);
    if (t == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settingsService = context.watch<AppSettingsService>();
    final settings = settingsService.settings;
    final units = settings.unitSystem;
    final colour = Color(t.colour);
    final following = store.active?.id == t.id;
    final reversed = following && store.activeReversed;
    final progress = following
        ? context.watch<TrexFollowService?>()?.progress
        : null;
    double fromStart(double alongM) => reversed ? t.lengthM - alongM : alongM;
    final climb = trexClimbText(context, t, units);
    String height(double m) => GeoFormat.heightText(m, units);
    final grey = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return ThingSheet(
      color: colour,
      icon: Icons.route,
      name: t.name,
      trailing: const ExperimentalTitle(SizedBox.shrink()),
      facts: [
        GeoFormat.distanceText(t.lengthM, units),
        if (climb != null) l10n.trex_climbFact(climb),
      ],
      body: [
        _profile(
          context,
          t,
          units,
          reversed: reversed,
          markM: progress?.alongM,
        ),
        ?_coverage(context, t, settings),
      ],
      readouts: [
        Readout(
          label: l10n.trex_length,
          icon: Icons.straighten,
          value: GeoFormat.distanceText(t.lengthM, units),
        ),
        if (climb != null)
          Readout(
            label: l10n.trex_climb,
            icon: Icons.trending_up,
            value: climb,
          ),
        if (t.descentM case final d?)
          Readout(
            label: l10n.trex_descent,
            icon: Icons.trending_down,
            value: height(d),
          ),
        if (t.highestM case final h?)
          Readout(
            label: l10n.trex_highest,
            icon: Icons.landscape,
            value: height(h),
          ),
        if (t.lowestM case final h?)
          Readout(label: l10n.trex_lowest, icon: Icons.south, value: height(h)),
      ],
      actions: [
        if (!following) ...[
          SheetAction(
            Icons.navigation,
            l10n.trex_follow,
            () => store.follow(t.id),
          ),
          SheetAction(
            Icons.u_turn_left,
            l10n.trex_followReversed,
            () => store.follow(t.id, reversed: true),
          ),
        ],
        if (onShowOnMap != null)
          SheetAction(Icons.map, l10n.trex_showOnMap, onShowOnMap),
        SheetAction(Icons.share, l10n.trex_share, () => shareTrex(context, t)),
        if (following)
          SheetAction(
            Icons.u_turn_left,
            l10n.trex_turnAround,
            () => _change(
              context,
              store,
              l10n.trex_followingOtherWay(t.name),
              () => store.follow(t.id, reversed: !reversed),
              undo: () => store.follow(t.id, reversed: reversed),
            ),
          ),
        SheetAction(Icons.edit, l10n.trex_edit, () {
          final navigator = Navigator.of(context);
          navigator.pop();
          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => TrexEditorScreen(trexId: t.id),
            ),
          );
        }),
        SheetAction(
          Icons.ios_share,
          l10n.trex_exportGpx,
          () => _export(context, t),
        ),
        if (following)
          SheetAction(
            Icons.close,
            l10n.trex_stopFollowing,
            () => _change(
              context,
              store,
              l10n.trex_stoppedFollowing(t.name),
              () => store.follow(null),
              undo: () => store.follow(t.id, reversed: reversed),
            ),
          ),
      ],
      footer: Padding(
        padding: const EdgeInsets.only(top: 8, right: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (following)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.trex_offWarning),
                subtitle: Text(
                  l10n.trex_offWarningHint(GeoFormat.distanceText(100, units)),
                ),
                value: settings.trexOffWarning,
                onChanged: settingsService.setTrexOffWarning,
              ),
            if (t.waypoints.isNotEmpty) ...[
              Text(l10n.trex_waypoints, style: theme.textTheme.titleSmall),
              for (final w in reversed ? t.waypoints.reversed : t.waypoints)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(trexWaypointIcon(w.symbol), color: colour),
                  title: Text(w.name.isEmpty ? '—' : w.name),
                  subtitle: _waypointNote(context, w, units),
                  trailing: Text(
                    GeoFormat.distanceText(fromStart(w.alongM), units),
                  ),
                  onTap: onWaypoint == null
                      ? null
                      : () => onWaypoint!(w.position),
                ),
              const SizedBox(height: 8),
            ],
            if (t.notes.isNotEmpty) ...[
              SelectableText(t.notes),
              const SizedBox(height: 8),
            ],
            if (t.sourceText.isNotEmpty) ...[
              Text(t.sourceText, style: grey),
              const SizedBox(height: 8),
            ],
            Text(l10n.trex_caveat, style: grey),
          ],
        ),
      ),
    );
  }

  /// The heights from the end it's followed from, with where the radio is
  /// on it ([markM]) while it's followed.
  Widget _profile(
    BuildContext context,
    Trex t,
    UnitSystem units, {
    required bool reversed,
    double? markM,
  }) {
    final l10n = context.l10n;
    final h = t.heights;
    if (h != null && h.heights.any((x) => !x.isNaN)) {
      final n = h.heights.length;
      return SizedBox(
        height: 72,
        child: ElevationProfile(
          elevations: reversed ? h.heights.reversed.toList() : h.heights,
          distances: [
            for (var i = 0; i < n; i++)
              reversed ? t.lengthM - h.alongOf(n - 1 - i) : h.alongOf(i),
          ],
          units: units,
          color: Color(t.colour),
          mark: markM,
        ),
      );
    }
    final contours =
        context.watch<MapPacksService?>()?.hasKind(PackKind.contours) ?? false;
    if (contours && t.heightsFrom.isEmpty) {
      return Text(l10n.trex_workingOutHeights);
    }
    return Row(
      children: [
        Expanded(child: Text(l10n.trex_noContours)),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  const OfflineMapsScreen(initialTab: OfflineMapsTab.maps),
            ),
          ),
          child: Text(l10n.trex_downloadContours),
        ),
      ],
    );
  }

  /// What isn't downloaded along the Trex, checked a point every kilometre:
  /// the map in use, and contours where the heights found none.
  Widget? _coverage(BuildContext context, Trex t, AppSettings settings) {
    final maps = context.watch<MapPacksService?>();
    if (maps == null) return null;
    final l10n = context.l10n;
    String distance(double m) => GeoFormat.distanceText(m, settings.unitSystem);
    final type = MapType.parse(settings.mapType) ?? MapType.osm;
    final steps = max(1, (t.lengthM / 1000).ceil());
    var missing = 0;
    for (var i = 0; i <= steps; i++) {
      final p = t.line.pointAt(t.lengthM * i / steps);
      if (!maps.downloadedAt(type, LatLng(p.lat, p.lon))) missing++;
    }
    final noMapM = t.lengthM * missing / (steps + 1);
    final noContoursM = t.heights == null ? 0.0 : t.heightsUnknownM ?? 0;
    final lines = [
      if (noMapM > 0) l10n.trex_noMap(distance(noMapM)),
      if (noContoursM > 100) l10n.trex_noContoursFor(distance(noContoursM)),
    ];
    if (lines.isEmpty) return null;
    return Row(
      children: [
        Icon(Icons.cloud_off, color: Theme.of(context).colorScheme.error),
        const SizedBox(width: 8),
        Expanded(child: Text(lines.join('\n'))),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  const OfflineMapsScreen(initialTab: OfflineMapsTab.maps),
            ),
          ),
          child: Text(l10n.trex_download),
        ),
      ],
    );
  }

  Widget? _waypointNote(BuildContext context, TrexWaypoint w, UnitSystem u) {
    final off = w.offM > 500
        ? context.l10n.trex_offLine(GeoFormat.distanceText(w.offM, u))
        : null;
    final text = [
      if (w.note.isNotEmpty && w.note != w.name) w.note,
      ?off,
    ].join(' · ');
    return text.isEmpty
        ? null
        : Text(text, maxLines: 2, overflow: TextOverflow.ellipsis);
  }

  /// Stop following or Turn around: done at once, the sheet closed so the
  /// map shows it, and an Undo.
  void _change(
    BuildContext context,
    TrexStore store,
    String said,
    Future<void> Function() change, {
    required Future<void> Function() undo,
  }) {
    change();
    showDismissibleSnackBar(
      context,
      content: Text(said),
      action: SnackBarAction(label: context.l10n.trex_undo, onPressed: undo),
    );
    Navigator.pop(context);
  }

  Future<void> _export(BuildContext context, Trex t) async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = context.l10n.trex_exportFailed;
    if (!await exportTrex([t], sharePositionOrigin: origin)) {
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}

/// The climb in [units], "at least" when it may be more; null before the
/// heights are worked out.
String? trexClimbText(BuildContext context, Trex t, UnitSystem units) {
  final c = t.climbM;
  if (c == null) return null;
  final text = GeoFormat.heightText(c, units);
  return t.heightsAtLeast ? context.l10n.trex_atLeast(text) : text;
}

/// An icon for a GPX waypoint symbol (`sym`).
IconData trexWaypointIcon(String symbol) {
  final s = symbol.toLowerCase();
  if (s.contains('flag')) return Icons.flag;
  if (s.contains('camp')) return Icons.cabin;
  if (s.contains('lodge') || s.contains('hut')) return Icons.cottage;
  if (s.contains('mine')) return Icons.hardware;
  if (s.contains('water') || s.contains('spring')) return Icons.water_drop;
  if (s.contains('info')) return Icons.info_outline;
  return Icons.place;
}
