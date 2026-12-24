import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart' show LatLng, MapType, PackKind;
import 'package:traxtrex/traxtrex.dart' show TrailPoint, trexSymbolOf;

import '../helpers/geo_format.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/trex_icon.dart';
import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../models/trex.dart';
import '../screens/offline_maps_screen.dart';
import '../services/app_settings_service.dart';
import '../services/map_packs_service.dart';
import '../services/trex_follow_service.dart';
import '../services/trex_store.dart';
import 'elevation_profile.dart';
import 'experimental_title.dart';
import 'thing_sheet.dart';
import 'trex_menu.dart';
import 'trex_message_card.dart' show shareTrex;
import 'trex_photos.dart';

/// Opens the sheet of the Trex [id] over a screen that isn't a map (the
/// Trex list), with Show on map.
Future<void> showTrexSheet(
  BuildContext context,
  String id, {
  VoidCallback? onShowOnMap,
  void Function(TrailPoint position)? onWaypoint,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => TrexSheet(
    trexId: id,
    onShowOnMap: onShowOnMap,
    onWaypoint: onWaypoint == null ? null : (p, _) => onWaypoint(p),
  ),
);

/// A Trex's sheet (docs/technical/trex-plan.md, "A Trex's sheet"): its
/// numbers, the height profile, Follow and Share, then its waypoints in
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

  /// A waypoint tapped in the list, and how much of the screen's bottom
  /// the sheet covers: the map shows it above.
  final void Function(TrailPoint position, double sheetHeight)? onWaypoint;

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
      icon: trexIcon,
      name: t.name,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ExperimentalTitle(SizedBox.shrink()),
          IconButton(
            tooltip: l10n.common_more,
            icon: const Icon(Icons.more_vert),
            onPressed: () => showTrexMenu(context, t, fromSheet: true),
          ),
        ],
      ),
      facts: [
        GeoFormat.distanceText(t.lengthM, units),
        if (climb != null) l10n.trex_climbFact(climb),
        if (t.line.straightM > 0)
          l10n.trex_offPaths(GeoFormat.distanceText(t.line.straightM, units)),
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
      // Length and climb are in the facts line, the highest and lowest on
      // the profile: only the descent is new here.
      readouts: [
        if (t.descentM case final d?)
          Readout(
            label: l10n.trex_descent,
            icon: Icons.trending_down,
            value: height(d),
          ),
      ],
      actions: [
        if (!following) ...[
          SheetAction(
            Icons.navigation,
            l10n.trex_follow,
            () => _follow(store, t),
          ),
          SheetAction(
            Icons.u_turn_left,
            l10n.trex_followReversed,
            () => _follow(store, t, reversed: true),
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
            Text(l10n.trex_caveat, style: grey),
            const SizedBox(height: 8),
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
                  subtitle: _waypointNote(context, t, w, units),
                  trailing: Text(
                    GeoFormat.distanceText(fromStart(w.alongM), units),
                  ),
                  onTap: onWaypoint == null
                      ? null
                      : () => onWaypoint!(
                          w.position,
                          // The drag handle sits above the sheet's content.
                          (context.size?.height ?? 0) +
                              kMinInteractiveDimension,
                        ),
                ),
              const SizedBox(height: 8),
            ],
            TrexPhotoStrip(trex: t),
            const SizedBox(height: 12),
            if (t.notes.isNotEmpty) ...[
              SelectableText(t.notes),
              const SizedBox(height: 8),
            ],
            if (t.sourceText.isNotEmpty) Text(t.sourceText, style: grey),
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
          onPressed: () => _openOfflineMaps(context, t.line.start),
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
    final points = t.line.evenly(steps).toList();
    final along = maps.missingAlong(type, (t.id, t.line), () => [
      for (final p in points) LatLng(p.lat, p.lon),
    ]);
    final missing = along.missing;
    final firstMissing = along.first == null ? null : points[along.first!];
    final noMapM = t.lengthM * missing / (steps + 1);
    // With no height known at all, the line above has said so already.
    final noContoursM = t.highestM == null ? 0.0 : t.heightsUnknownM ?? 0;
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
          onPressed: () =>
              _openOfflineMaps(context, firstMissing ?? t.line.start),
          child: Text(l10n.trex_download),
        ),
      ],
    );
  }

  /// Offline maps, on the region [at] is in: where the Trex needs a map,
  /// not the list of the whole world.
  void _openOfflineMaps(BuildContext context, TrailPoint at) {
    final region = context
        .read<MapPacksService?>()
        ?.regions
        ?.regionAt(LatLng(at.lat, at.lon))
        ?.path;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OfflineMapsScreen(
          initialTab: OfflineMapsTab.maps,
          initialRegionPath: region,
        ),
      ),
    );
  }

  Widget? _waypointNote(
    BuildContext context,
    Trex t,
    TrexWaypoint w,
    UnitSystem u,
  ) {
    final note = t.noteOf(w);
    final off = w.offM > 500
        ? context.l10n.trex_offLine(GeoFormat.distanceText(w.offM, u))
        : null;
    final text = [if (note.isNotEmpty) note, ?off].join(' · ');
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
      duration: const Duration(seconds: 6),
      persist: false,
    );
    Navigator.pop(context);
  }

  /// Follow; from the Trex list, then to the map, where its bar shows.
  Future<void> _follow(TrexStore store, Trex t, {bool reversed = false}) async {
    await store.follow(t.id, reversed: reversed);
    onShowOnMap?.call();
  }
}

/// The climb in [units], "at least" when it may be more; null before the
/// heights are worked out.
String? trexClimbText(BuildContext context, Trex t, UnitSystem units) {
  final c = t.climbM;
  // Nothing known of its heights: no climb to say, not "at least 0 m".
  if (c == null || (c == 0 && t.heightsAtLeast)) return null;
  final text = GeoFormat.heightText(c, units);
  return t.heightsAtLeast ? context.l10n.trex_atLeast(text) : text;
}

/// A Trex's waypoint tapped on the map: its icon and name, how far along
/// the Trex it is (from the end it's followed from) and its note, with
/// Open the Trex.
class TrexWaypointSheet extends StatelessWidget {
  const TrexWaypointSheet({
    super.key,
    required this.trexId,
    required this.waypoint,
    required this.onOpenTrex,
  });

  final String trexId;
  final TrexWaypoint waypoint;
  final VoidCallback onOpenTrex;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TrexStore>();
    final t = store.byId(trexId);
    if (t == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    final w = waypoint;
    final note = t.noteOf(w);
    final reversed = store.active?.id == t.id && store.activeReversed;
    return ThingSheet(
      color: Color(t.colour),
      icon: trexWaypointIcon(w.symbol),
      name: w.name.isEmpty ? '—' : w.name,
      facts: [
        l10n.trex_waypointAlong(
          GeoFormat.distanceText(
            reversed ? t.lengthM - w.alongM : w.alongM,
            units,
          ),
          t.name,
        ),
        if (w.offM > 500)
          l10n.trex_offLine(GeoFormat.distanceText(w.offM, units)),
      ],
      body: [if (note.isNotEmpty) SelectableText(note)],
      actions: [SheetAction(trexIcon, l10n.trex_openTrex, onOpenTrex)],
    );
  }
}

/// An icon for a GPX waypoint symbol (`sym`).
IconData trexWaypointIcon(String symbol) => switch (trexSymbolOf(symbol)) {
  'Flag' => Icons.flag,
  'Campground' => Icons.festival,
  'Lodge' => Icons.cottage,
  'Mine' => Icons.hardware,
  'Water Source' => Icons.water_drop,
  'Information' => Icons.info_outline,
  _ => Icons.place,
};
