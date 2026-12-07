import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/snack_bar_builder.dart';
import '../helpers/trex_icon.dart';
import '../l10n/l10n.dart';
import '../models/trex.dart';
import '../screens/trex_editor_screen.dart';
import '../services/trex_store.dart';
import '../utils/trex_export.dart';
import 'thing_sheet.dart';
import 'trex_name_dialog.dart';

/// A Trex's menu, in the app's long-press look: the drag handle, the
/// Trex's header, its rows, and Delete in red after a divider. A
/// long-press in the Trex list (with Follow and [onSelect]), or ⋮ in a
/// Trex's sheet ([fromSheet]: Edit and Delete close the sheet too).
Future<void> showTrexMenu(
  BuildContext context,
  Trex t, {
  bool fromSheet = false,
  VoidCallback? onSelect,
}) async {
  final l10n = context.l10n;
  final store = context.read<TrexStore>();
  final navigator = Navigator.of(context);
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
                icon: trexIcon,
                name: t.name,
              ),
            ),
            if (!fromSheet)
              row(
                following ? Icons.close : Icons.navigation,
                following ? l10n.trex_stopFollowing : l10n.trex_follow,
                () async {
                  await store.follow(following ? null : t.id);
                  if (!context.mounted || following) return;
                  showDismissibleSnackBar(
                    context,
                    content: Text(l10n.trex_followingName(t.name)),
                  );
                },
              ),
            row(Icons.edit_location_alt, l10n.trex_edit, () {
              if (fromSheet) navigator.pop();
              navigator.push(
                MaterialPageRoute<void>(
                  builder: (_) => TrexEditorScreen(trexId: t.id),
                ),
              );
            }),
            row(Icons.edit, l10n.trex_rename, () => _rename(context, t)),
            row(Icons.palette, l10n.trex_colour, () => _colour(context, t)),
            row(
              Icons.ios_share,
              l10n.trex_exportGpx,
              () => exportTrexFrom(context, [t]),
            ),
            if (onSelect != null)
              row(Icons.check_box_outlined, l10n.trex_select, onSelect),
            const Divider(),
            row(Icons.delete_outline, l10n.common_delete, () async {
              if (await deleteTrexAsked(context, [t.id]) && fromSheet) {
                navigator.pop();
              }
            }, color: red),
          ],
        ),
      );
    },
  );
}

/// Exports [trex] as GPX through the share sheet, saying so when it
/// fails. When any has photos, asks first: GPX only, or with photos.
Future<void> exportTrexFrom(BuildContext context, List<Trex> trex) async {
  final l10n = context.l10n;
  final store = context.read<TrexStore>();
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize
      ? null
      : box.localToGlobal(Offset.zero) & box.size;
  final messenger = ScaffoldMessenger.of(context);
  var photos = false;
  if (trex.any((t) => t.photos.isNotEmpty)) {
    final choice = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(trexIcon),
              title: Text(l10n.trex_exportGpxOnly),
              onTap: () => Navigator.pop(c, false),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.trex_exportWithPhotos),
              subtitle: Text(l10n.trex_photoMissingHint),
              onTap: () => Navigator.pop(c, true),
            ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    photos = choice;
  }
  if (!await exportTrex(
    trex,
    sharePositionOrigin: origin,
    photoFile: photos ? store.photoFile : null,
  )) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.trex_exportFailed)));
  }
}

/// Deletes the Trex [ids] after asking, saying how many photos go with
/// them; true when they went.
Future<bool> deleteTrexAsked(BuildContext context, List<String> ids) async {
  final l10n = context.l10n;
  final store = context.read<TrexStore>();
  final photos = ids.fold(
    0,
    (n, id) => n + (store.byId(id)?.photos.length ?? 0),
  );
  final sure = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.trex_deleteTitle(ids.length)),
      content: Text(
        photos == 0 ? l10n.trex_deleteBody : l10n.trex_deleteBodyPhotos(photos),
      ),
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
  if (sure != true) return false;
  await store.delete(ids);
  return true;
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
  final l10n = context.l10n;
  final names = [
    l10n.trex_colourPurple,
    l10n.trex_colourPink,
    l10n.trex_colourTeal,
    l10n.trex_colourBrown,
    l10n.trex_colourOlive,
    l10n.trex_colourIndigo,
  ];
  final picked = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              color: Color(t.colour),
              icon: trexIcon,
              name: t.name,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.trex_colour,
              style: Theme.of(sheetContext).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (i, c) in trexColours.indexed)
                  Tooltip(
                    message: names[i],
                    child: Semantics(
                      button: true,
                      selected: c == t.colour,
                      label: names[i],
                      child: InkResponse(
                        onTap: () => Navigator.pop(sheetContext, c),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: Color(c),
                          child: c == t.colour
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (picked != null) await store.setColour(t.id, picked);
}
