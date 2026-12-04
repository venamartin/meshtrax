import 'dart:math';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxtrex/traxtrex.dart' show TrailPoint, TrexLine;

import '../connector/meshcore_connector.dart';
import '../helpers/geo_format.dart';
import '../l10n/l10n.dart';
import '../models/trex.dart';
import '../services/app_settings_service.dart';
import '../services/trex_import.dart';
import '../services/trex_store.dart';
import '../utils/trex_export.dart';
import '../widgets/experimental_title.dart';
import '../widgets/thing_sheet.dart';
import '../widgets/trex_name_dialog.dart';
import 'trex_builder_screen.dart';
import 'trex_editor_screen.dart';
import '../widgets/trex_sheet.dart';

enum TrexSort { nearMe, name, newest, length }

/// Every Trex as cards, nearest first (docs/technical/trex-plan.md, "The
/// Trex screen"). Import GPX files and zips here; tap a card for its
/// sheet, long-press for its menu.
class TrexScreen extends StatefulWidget {
  const TrexScreen({super.key});

  @override
  State<TrexScreen> createState() => _TrexScreenState();
}

class _TrexScreenState extends State<TrexScreen> {
  TrexSort? _sort;
  String _search = '';
  final _selected = <String>{};
  var _importing = false;

  bool get _selecting => _selected.isNotEmpty;

  TrailPoint? _myPosition(MeshCoreConnector c) =>
      c.hasValidLocation(c.selfLatitude, c.selfLongitude)
      ? (lat: c.selfLatitude!, lon: c.selfLongitude!)
      : null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final store = context.watch<TrexStore>();
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    final me = _myPosition(context.watch<MeshCoreConnector>());
    final sort = _sort ?? (me == null ? TrexSort.newest : TrexSort.nearMe);
    final away = <String, double>{
      if (me != null && sort == TrexSort.nearMe)
        for (final t in store.all) t.id: t.distanceTo(me),
    };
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
                    tooltip: l10n.trex_exportGpx,
                    icon: const Icon(Icons.ios_share),
                    onPressed: () => _export(context, [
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
        floatingActionButton: _selecting || store.all.isEmpty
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
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                  for (final t in shown)
                    _TrexCard(
                      trex: t,
                      following: store.active?.id == t.id,
                      selected: _selected.contains(t.id),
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
                            ),
                      onLongPress: () =>
                          _selecting ? _toggle(t.id) : _menu(context, t),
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
            Icon(Icons.route, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(l10n.trex_empty, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(l10n.trex_emptyHint, textAlign: TextAlign.center),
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

  void _showOnMap(BuildContext context, String id) {
    context.read<TrexStore>().show(id);
    final navigator = Navigator.of(context);
    navigator.pop(); // the sheet
    navigator.pop(); // this screen
  }

  Future<void> _import(BuildContext context) async {
    final l10n = context.l10n;
    final store = context.read<TrexStore>();
    final messenger = ScaffoldMessenger.of(context);
    final files = await openFiles(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'GPX',
          extensions: ['gpx', 'zip'],
          mimeTypes: [
            'application/gpx+xml',
            'application/zip',
            'application/xml',
            'text/xml',
            'application/octet-stream',
          ],
          uniformTypeIdentifiers: ['public.data'],
        ),
      ],
    );
    if (files.isEmpty) return;
    setState(() => _importing = true);
    try {
      final read = [
        for (final f in files) (name: f.name, bytes: await f.readAsBytes()),
      ];
      final r = await importTrexFiles(read, store);
      final parts = [
        if (r.added.isNotEmpty) l10n.trex_importAdded(r.added.length),
        if (r.duplicates > 0) l10n.trex_importDuplicates(r.duplicates),
        if (r.empty.isNotEmpty) l10n.trex_importEmpty(r.empty.length),
        if (r.unreadable.isNotEmpty)
          l10n.trex_importUnreadable(r.unreadable.length),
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

  Future<void> _export(BuildContext context, List<Trex> trex) async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.trex_exportFailed;
    if (!await exportTrex(trex, sharePositionOrigin: origin)) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _delete(BuildContext context, List<String> ids) async {
    final l10n = context.l10n;
    final store = context.read<TrexStore>();
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.trex_deleteTitle(ids.length)),
        content: Text(l10n.trex_deleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await store.delete(ids);
    if (mounted) setState(_selected.clear);
  }

  Future<void> _rename(BuildContext context, Trex t) async {
    final store = context.read<TrexStore>();
    final name = await askTrexName(
      context,
      title: context.l10n.trex_rename,
      initial: t.name,
    );
    if (name != null) await store.rename(t.id, name);
  }

  Future<void> _colour(BuildContext context, Trex t) async {
    final store = context.read<TrexStore>();
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final c in trexColours)
                InkResponse(
                  onTap: () => Navigator.pop(sheetContext, c),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(c),
                    child: c == t.colour
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) await store.setColour(t.id, picked);
  }

  /// The long-press menu, in the app's look: the drag handle, the Trex's
  /// header, its rows, and Delete in red after a divider.
  Future<void> _menu(BuildContext context, Trex t) async {
    final l10n = context.l10n;
    final store = context.read<TrexStore>();
    final following = store.active?.id == t.id;
    final red = Theme.of(context).colorScheme.error;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        Widget row(
          IconData icon,
          String label,
          VoidCallback then, {
          Color? color,
        }) => ListTile(
          leading: Icon(icon, color: color),
          title: Text(label, style: TextStyle(color: color)),
          onTap: () {
            Navigator.pop(sheetContext);
            then();
          },
        );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: SheetHeader(
                  color: Color(t.colour),
                  icon: Icons.route,
                  name: t.name,
                ),
              ),
              row(
                following ? Icons.close : Icons.navigation,
                following ? l10n.trex_stopFollowing : l10n.trex_follow,
                () => store.follow(following ? null : t.id),
              ),
              row(
                Icons.edit_location_alt,
                l10n.trex_edit,
                () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => TrexEditorScreen(trexId: t.id),
                  ),
                ),
              ),
              row(Icons.edit, l10n.trex_rename, () => _rename(context, t)),
              row(Icons.palette, l10n.trex_colour, () => _colour(context, t)),
              row(
                Icons.ios_share,
                l10n.trex_exportGpx,
                () => _export(context, [t]),
              ),
              row(
                Icons.check_box_outlined,
                l10n.trex_select,
                () => _toggle(t.id),
              ),
              const Divider(),
              row(
                Icons.delete_outline,
                l10n.common_delete,
                () => _delete(context, [t.id]),
                color: red,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TrexCard extends StatelessWidget {
  const _TrexCard({
    required this.trex,
    required this.facts,
    required this.following,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final Trex trex;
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
                child: CustomPaint(painter: TrexLinePainter(trex.line, colour)),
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
/// works with nothing downloaded), with its start and end marked.
class TrexLinePainter extends CustomPainter {
  TrexLinePainter(this.line, this.colour);

  final TrexLine line;
  final Color colour;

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
    for (final s in line.segments) {
      final path = Path()..moveTo(at(s.first).dx, at(s.first).dy);
      for (final p in s.skip(1)) {
        final o = at(p);
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, paint);
    }
    canvas.drawCircle(
      at(line.start),
      3.5,
      Paint()..color = const Color(0xFF2E7D32),
    );
    canvas.drawCircle(
      at(line.end),
      3.5,
      Paint()..color = const Color(0xFFC62828),
    );
  }

  @override
  bool shouldRepaint(TrexLinePainter old) =>
      old.line != line || old.colour != colour;
}
