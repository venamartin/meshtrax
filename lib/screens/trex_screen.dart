import 'dart:math';

import 'package:file_selector/file_selector.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/core.dart' show WorldPlaces;
import 'package:traxtrex/traxtrex.dart' show TrailPoint, TrexLine;

import '../connector/meshcore_connector.dart';
import '../helpers/geo_format.dart';
import '../helpers/trex_icon.dart';
import '../helpers/trex_places.dart';
import '../l10n/l10n.dart';
import '../models/map_focus.dart';
import '../models/trex.dart';
import '../services/app_settings_service.dart';
import '../services/trex_import.dart';
import '../services/trex_store.dart';
import '../services/ui_view_state_service.dart';
import '../services/world_places_service.dart';
import '../utils/platform_info.dart';
import '../widgets/experimental_title.dart';
import '../widgets/trex_guide.dart';
import '../widgets/trex_menu.dart';
import '../widgets/trex_photos.dart';
import 'map_screen.dart';
import 'trex_builder_screen.dart';
import '../widgets/trex_sheet.dart';

enum TrexSort { nearMe, name, newest, length }

Future<List<XFile>> _pickFiles() => openFiles(
  acceptedTypeGroups: trexImportTypes(android: PlatformInfo.isAndroid),
);

/// Every Trex as cards, nearest first (docs/technical/trex-plan.md, "The
/// Trex screen"). Import GPX files and zips here; tap a card for its
/// sheet, long-press for its menu.
class TrexScreen extends StatefulWidget {
  const TrexScreen({super.key, this.pickFiles = _pickFiles});

  /// Opens the file picker for an import: the files picked, none when it
  /// was closed.
  final Future<List<XFile>> Function() pickFiles;

  @override
  State<TrexScreen> createState() => _TrexScreenState();
}

class _TrexScreenState extends State<TrexScreen> {
  TrexSort? _sort;
  String _search = '';
  final _selected = <String>{};
  var _importing = false;
  final _list = ScrollController();

  /// The Trex just imported: the first of them in the list's order is
  /// scrolled to the top ([_bringUpImported]). Its card has [_importedKey],
  /// and [_importedAt] says where it is among how many.
  Set<String> _imported = const {};
  final _importedKey = GlobalKey();
  var _importedAt = (index: 0, of: 1);

  @override
  void dispose() {
    _list.dispose();
    super.dispose();
  }

  bool get _selecting => _selected.isNotEmpty;

  TrailPoint? _myPosition(MeshCoreConnector c) =>
      c.hasValidLocation(c.selfLatitude, c.selfLongitude)
      ? (lat: c.selfLatitude!, lon: c.selfLongitude!)
      : null;

  /// How far each Trex is from [me], worked out again only when the
  /// position or the Trex change: it walks every line.
  Map<String, double> _awayFrom(TrailPoint me, List<Trex> all) {
    if (me != _awayMe || !identical(all, _awayOf)) {
      _awayMe = me;
      _awayOf = all;
      _away = {for (final t in all) t.id: t.distanceTo(me)};
    }
    return _away;
  }

  TrailPoint? _awayMe;
  List<Trex>? _awayOf;
  var _away = const <String, double>{};

  /// By a Trex's id: the line its places were worked out for, and them.
  final _places = <String, (TrexLine, String)>{};

  String _placesOf(WorldPlaces places, Trex t) {
    final known = _places[t.id];
    if (known != null && identical(known.$1, t.line)) return known.$2;
    final text = trexPlacesText(places, t.line);
    _places[t.id] = (t.line, text);
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = context.watch<TrexStore>();
    final places = context.watch<WorldPlacesService?>()?.places;
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    // Only its position: the radio says many other things, many times.
    final me = context.select<MeshCoreConnector, TrailPoint?>(_myPosition);
    final sort = _sort ?? (me == null ? TrexSort.newest : TrexSort.nearMe);
    final away = me != null && sort == TrexSort.nearMe
        ? _awayFrom(me, store.all)
        : const <String, double>{};
    final query = _search.trim().toLowerCase();
    final shown = [
      for (final t in store.all)
        if (query.isEmpty || t.name.toLowerCase().contains(query)) t,
    ];
    switch (sort) {
      case TrexSort.nearMe:
        shown.sort((a, b) => (away[a.id] ?? 0).compareTo(away[b.id] ?? 0));
      case TrexSort.name:
        shown.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case TrexSort.newest:
        shown.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case TrexSort.length:
        shown.sort((a, b) => b.lengthM.compareTo(a.lengthM));
    }
    final firstImported = shown.indexWhere((t) => _imported.contains(t.id));
    if (firstImported >= 0) {
      _importedAt = (index: firstImported, of: shown.length);
    }

    return PopScope(
      canPop: !_selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(_selected.clear);
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: _selecting
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(_selected.clear),
                )
              : null,
          title: _selecting
              ? Text(l10n.trex_selected(_selected.length))
              : ExperimentalTitle(Text(l10n.trex_title)),
          actions: _selecting
              ? [
                  IconButton(
                    tooltip: l10n.trex_selectAll,
                    icon: const Icon(Icons.select_all),
                    onPressed: () => setState(
                      () => _selected.addAll([for (final t in shown) t.id]),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.trex_exportGpx,
                    icon: const Icon(Icons.ios_share),
                    onPressed: () => exportTrexFrom(context, [
                      for (final t in store.all)
                        if (_selected.contains(t.id)) t,
                    ]),
                  ),
                  IconButton(
                    tooltip: l10n.common_delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, _selected.toList()),
                  ),
                ]
              : [
                  IconButton(
                    tooltip: l10n.trexGuide_title,
                    icon: const Icon(Icons.info_outline),
                    onPressed: () => showTrexGuide(context),
                  ),
                  IconButton(
                    tooltip: l10n.trex_new,
                    icon: const Icon(Icons.add_road),
                    onPressed: () => _newTrex(context),
                  ),
                  if (store.all.isNotEmpty)
                    PopupMenuButton<TrexSort>(
                      tooltip: l10n.trex_sort,
                      icon: const Icon(Icons.sort),
                      initialValue: sort,
                      onSelected: (s) => setState(() => _sort = s),
                      itemBuilder: (_) => [
                        if (me != null)
                          PopupMenuItem(
                            value: TrexSort.nearMe,
                            child: Text(l10n.trex_sortNearMe),
                          ),
                        PopupMenuItem(
                          value: TrexSort.name,
                          child: Text(l10n.trex_sortName),
                        ),
                        PopupMenuItem(
                          value: TrexSort.newest,
                          child: Text(l10n.trex_sortNewest),
                        ),
                        PopupMenuItem(
                          value: TrexSort.length,
                          child: Text(l10n.trex_sortLength),
                        ),
                      ],
                    ),
                ],
        ),
        // Not over the keyboard: it would sit on what is being searched.
        floatingActionButton:
            _selecting ||
                store.all.isEmpty ||
                MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : FloatingActionButton.extended(
                onPressed: _importing ? null : () => _import(context),
                icon: _importing
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.file_open),
                label: Text(
                  _importing ? l10n.trex_importing : l10n.trex_import,
                ),
              ),
        body: !store.loaded
            ? const Center(child: CircularProgressIndicator())
            : store.all.isEmpty
            ? _empty(context)
            : ListView(
                controller: _list,
                padding: EdgeInsets.fromLTRB(
                  12,
                  4,
                  12,
                  88 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: l10n.trex_search,
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      // A tap on a Trex puts the keyboard away, and it
                      // stays away when its sheet closes.
                      onTapOutside: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  for (final (i, t) in shown.indexed)
                    _TrexCard(
                      key: i == firstImported ? _importedKey : null,
                      trex: t,
                      following: store.active?.id == t.id,
                      selected: _selected.contains(t.id),
                      places: places == null ? '' : _placesOf(places, t),
                      facts: [
                        GeoFormat.distanceText(t.lengthM, units),
                        if (trexClimbText(context, t, units) case final c?)
                          l10n.trex_climbFact(c),
                        if (away[t.id] case final d?)
                          l10n.trex_away(GeoFormat.distanceText(d, units)),
                      ],
                      onTap: () => _selecting
                          ? _toggle(t.id)
                          : showTrexSheet(
                              context,
                              t.id,
                              onShowOnMap: () => _showOnMap(context, t.id),
                              onWaypoint: (p) =>
                                  _showOnMap(context, t.id, waypoint: p),
                            ),
                      onLongPress: () => _selecting
                          ? _toggle(t.id)
                          : showTrexMenu(
                              context,
                              t,
                              onSelect: () => _toggle(t.id),
                            ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(trexIcon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(l10n.trex_empty, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l10n.trex_whatIs, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(l10n.trex_emptyHint, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => showTrexGuide(context),
              child: Text(l10n.trexGuide_title),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _importing ? null : () => _import(context),
              icon: const Icon(Icons.file_open),
              label: Text(l10n.trex_import),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _newTrex(context),
              icon: const Icon(Icons.add_road),
              label: Text(l10n.trex_new),
            ),
          ],
        ),
      ),
    );
  }

  void _newTrex(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => const TrexBuilderScreen()),
  );

  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  /// The Trex's sheet over a map: the map this list was opened over, or a
  /// new one over a chat, as Show on map goes elsewhere. Without a radio,
  /// the map without one under the list shows it.
  void _showOnMap(BuildContext context, String id, {TrailPoint? waypoint}) {
    final navigator = Navigator.of(context);
    final store = context.read<TrexStore>();
    final openMaps = context.read<UiViewStateService>().openMaps;
    final connected = context.read<MeshCoreConnector?>()?.isConnected ?? false;
    navigator.pop(); // the sheet
    navigator.pop(); // this screen
    Route<Object?>? under;
    navigator.popUntil((route) {
      under = route;
      return true;
    });
    // The radio's map shows it even when the radio has gone meanwhile.
    if (connected || openMaps.containsKey(under)) {
      MapScreen.show(
        navigator.context,
        MapFocusTrex(
          id,
          waypoint: waypoint == null
              ? null
              : LatLng(waypoint.lat, waypoint.lon),
        ),
      );
    } else {
      store.show(id, waypoint: waypoint);
    }
  }

  Future<void> _import(BuildContext context) async {
    final l10n = context.l10n;
    final store = context.read<TrexStore>();
    final messenger = ScaffoldMessenger.of(context);
    final files = await widget.pickFiles();
    if (files.isEmpty) return;
    // The screen can go while the picker is open, as when the radio drops:
    // the files picked are imported all the same.
    if (mounted) setState(() => _importing = true);
    try {
      final read = [
        for (final f in files) (name: f.name, bytes: await f.readAsBytes()),
      ];
      final r = await importTrexFiles(read, store);
      if (r.added.isNotEmpty && mounted) {
        setState(() => _imported = {for (final t in r.added) t.id});
        WidgetsBinding.instance.addPostFrameCallback((_) => _bringUpImported());
      }
      final parts = [
        if (r.added.isNotEmpty) l10n.trex_importAdded(r.added.length),
        if (r.duplicates > 0) l10n.trex_importDuplicates(r.duplicates),
        if (r.photos > 0) l10n.trex_importPhotos(r.photos),
        if (r.photosLeftOut > 0) l10n.trex_importPhotosLeftOut(r.photosLeftOut),
        if (r.empty.isNotEmpty) l10n.trex_importEmpty(r.empty.length),
        if (r.unreadable.isNotEmpty)
          r.unreadable.length <= 3
              ? l10n.trex_importCouldntRead(r.unreadable.join(', '))
              : l10n.trex_importUnreadable(r.unreadable.length),
      ];
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            parts.isEmpty ? l10n.trex_importNothing : parts.join(' · '),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  /// Scrolls the first Trex just imported to the top of the list. The list
  /// builds only the cards near the screen, so a card further off is first
  /// jumped near, by the cards' average height, and looked for again.
  void _bringUpImported([int tries = 3]) {
    if (!mounted) return;
    final card = _importedKey.currentContext;
    if (card == null && tries > 0 && _list.hasClients) {
      final p = _list.position;
      // The search field is the list's first child.
      final perCard =
          (p.maxScrollExtent + p.viewportDimension) / (_importedAt.of + 1);
      _list.jumpTo(min((_importedAt.index + 1) * perCard, p.maxScrollExtent));
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _bringUpImported(tries - 1),
      );
      return;
    }
    _imported = const {};
    if (card != null) {
      Scrollable.ensureVisible(
        card,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _delete(BuildContext context, List<String> ids) async {
    if (await deleteTrexAsked(context, ids) && mounted) {
      setState(_selected.clear);
    }
  }
}

class _TrexCard extends StatelessWidget {
  const _TrexCard({
    super.key,
    required this.trex,
    required this.places,
    required this.facts,
    required this.following,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final Trex trex;

  /// The states and countries it passes through, '' when not known.
  final String places;
  final List<String> facts;
  final bool following;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colour = Color(trex.colour);
    return Card(
      clipBehavior: Clip.antiAlias,
      color: selected ? theme.colorScheme.secondaryContainer : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                clipBehavior: Clip.antiAlias,
                // Its line, over its cover photo when it has one.
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (trex.cover case final cover?)
                      TrexPhotoImage(
                        cover,
                        width: 64,
                        placeholder: const SizedBox.shrink(),
                      ),
                    CustomPaint(
                      painter: TrexLinePainter(
                        trex.line,
                        colour,
                        finish: theme.colorScheme.onSurface,
                        edge: trex.cover == null ? null : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (following) ...[
                          Icon(Icons.navigation, size: 16, color: colour),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            trex.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (places.isNotEmpty)
                      Text(
                        places,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      facts.join(' · '),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small picture of a Trex's line, drawn on its own (no map tiles, so it
/// works with nothing downloaded), with its start flagged and its end
/// marked as the finish in [finish], as the map marks them. Over a photo,
/// the line has an [edge] so it shows on any picture.
class TrexLinePainter extends CustomPainter {
  TrexLinePainter(this.line, this.colour, {required this.finish, this.edge});

  final TrexLine line;
  final Color colour;
  final Color finish;
  final Color? edge;

  @override
  void paint(Canvas canvas, Size size) {
    final b = line.bounds;
    final midLat = (b.minLat + b.maxLat) / 2;
    final cosLat = max(cos(midLat * pi / 180), 0.01);
    final w = max((b.maxLon - b.minLon) * cosLat, 1e-9);
    final h = max(b.maxLat - b.minLat, 1e-9);
    const pad = 8.0;
    final scale = min((size.width - 2 * pad) / w, (size.height - 2 * pad) / h);
    final ox = (size.width - w * scale) / 2, oy = (size.height - h * scale) / 2;
    Offset at(TrailPoint p) => Offset(
      ox + (p.lon - b.minLon) * cosLat * scale,
      oy + (b.maxLat - p.lat) * scale,
    );
    final paint = Paint()
      ..color = colour
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final paths = [
      for (final s in line.segments)
        Path()..addPolygon([for (final p in s) at(p)], false),
    ];
    if (edge case final edge?) {
      final under = Paint()
        ..color = edge
        ..strokeWidth = 5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      for (final path in paths) {
        canvas.drawPath(path, under);
      }
    }
    for (final path in paths) {
      canvas.drawPath(path, paint);
    }
    _glyph(canvas, Icons.sports_score, at(line.end), finish, edge);
    _glyph(canvas, Icons.flag, at(line.start), const Color(0xFF2E7D32), edge);
  }

  /// [icon] with its foot at [at], with a glow of [edge] when given.
  static void _glyph(
    Canvas canvas,
    IconData icon,
    Offset at,
    Color color,
    Color? edge,
  ) {
    final text = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 14,
          color: color,
          shadows: edge == null ? null : [Shadow(color: edge, blurRadius: 3)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, at - Offset(text.width * 0.3, text.height * 0.85));
    text.dispose();
  }

  @override
  bool shouldRepaint(TrexLinePainter old) =>
      old.line != line ||
      old.colour != colour ||
      old.finish != finish ||
      old.edge != edge;
}
