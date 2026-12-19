import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/app_settings_service.dart';
import 'contact_tile.dart';
import 'meshtrax_pill.dart';
import 'thing_sheet.dart';

/// Which contact of a key clash to keep: the one this phone last sent a
/// message, as the one being talked with; else a favourite; else the one
/// heard last.
Contact keyClashKeeper(
  List<Contact> clash,
  Map<String, DateTime> lastSent,
  DateTime Function(Contact) heardAt,
) {
  final never = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime sent(Contact c) => lastSent[c.publicKeyHex] ?? never;
  return clash.reduce((best, c) {
    final bySent = sent(c).compareTo(sent(best));
    if (bySent != 0) return bySent > 0 ? c : best;
    if (c.isFavorite != best.isFavorite) return c.isFavorite ? c : best;
    return heardAt(c).isAfter(heardAt(best)) ? c : best;
  });
}

/// The line a clashing contact's own sheet shows, or null.
String? keyClashWarning(BuildContext context, Contact contact) {
  final others = context.read<MeshCoreConnector>().keyClashWith(contact);
  if (others.isEmpty) return null;
  return context.l10n.keyClash_with(others.map((c) => c.name).join(', '));
}

/// At the top of the contacts list while contacts on the radio share a key
/// start. A tap opens the first clash.
class KeyClashStrip extends StatelessWidget {
  final List<List<Contact>> clashes;

  const KeyClashStrip({super.key, required this.clashes});

  @override
  Widget build(BuildContext context) {
    if (clashes.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final ink = scheme.onErrorContainer;
    final count = clashes.fold(0, (n, clash) => n + clash.length);
    return Material(
      color: scheme.errorContainer,
      child: InkWell(
        onTap: () => showKeyClashSheet(context, clashes.first),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
          child: Row(
            children: [
              Icon(Icons.key, color: scheme.error, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.keyClash_strip(count),
                  style: TextStyle(
                    color: ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: ink, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// The contacts of one clash, the one to keep picked, and a button that
/// removes the others from the radio.
Future<void> showKeyClashSheet(BuildContext context, List<Contact> clash) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _KeyClashSheet(clash: clash),
    );

class _KeyClashSheet extends StatefulWidget {
  final List<Contact> clash;

  const _KeyClashSheet({required this.clash});

  @override
  State<_KeyClashSheet> createState() => _KeyClashSheetState();
}

class _KeyClashSheetState extends State<_KeyClashSheet> {
  Map<String, DateTime>? _lastSent;
  String? _picked;
  bool _removing = false;

  @override
  void initState() {
    super.initState();
    context.read<MeshCoreConnector>().lastSentTo(widget.clash).then((sent) {
      if (mounted) setState(() => _lastSent = sent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final sent = _lastSent;
    final keep =
        _picked ??
        (sent == null
            ? null
            : keyClashKeeper(
                widget.clash,
                sent,
                connector.heardAt,
              ).publicKeyHex);
    return ThingSheet(
      color: Colors.red,
      icon: Icons.key,
      name: l10n.keyClash_title,
      facts: [widget.clash.first.publicKeyHex.substring(0, 12)],
      warning: l10n.keyClash_risk,
      body: [
        RadioGroup<String>(
          groupValue: keep,
          onChanged: (key) => setState(() => _picked = key),
          child: Column(
            children: [
              for (final contact in widget.clash)
                _row(context, connector, contact, sent?[contact.publicKeyHex]),
            ],
          ),
        ),
      ],
      actions: [
        SheetAction(
          Icons.delete_outline,
          l10n.keyClash_removeOthers,
          keep == null || _removing || !connector.isConnected
              ? null
              : () => _removeOthers(keep),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    MeshCoreConnector connector,
    Contact contact,
    DateTime? sent,
  ) {
    final l10n = context.l10n;
    final color = ContactTile.typeColor(contact.type);
    final name = Text(
      contact.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.bold),
    );
    return RadioListTile<String>(
      key: Key('keyClash.${contact.publicKeyHex}'),
      value: contact.publicKeyHex,
      contentPadding: EdgeInsets.zero,
      secondary: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.2),
        child: Icon(ContactTile.typeIcon(contact.type), color: color, size: 20),
      ),
      title: Row(
        children: [
          Flexible(
            child: connector.runsMeshTrax(contact.publicKeyHex)
                ? NameWithMeshTraxPill(name: name)
                : name,
          ),
          if (contact.isFavorite) ...[
            const SizedBox(width: 4),
            Icon(Icons.star, size: 16, color: Colors.amber[700]),
          ],
        ],
      ),
      subtitle: Text(
        [
          if (sent != null)
            l10n.keyClash_messaged(DateTimeHelper.timeWithDay(context, sent))
          else
            l10n.keyClash_neverMessaged,
          contact.pathLabel,
        ].join(' · '),
      ),
    );
  }

  Future<void> _removeOthers(String keep) async {
    final l10n = context.l10n;
    final connector = context.read<MeshCoreConnector>();
    final settings = context.read<AppSettingsService>();
    final others = [
      for (final c in widget.clash)
        if (c.publicKeyHex != keep) c,
    ];
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.keyClash_removeOthers),
            content: Text(
              [
                l10n.keyClash_removeConfirm(
                  others.map((c) => c.name).join(', '),
                ),
                if (others.any((c) => connector.radioAutoAdds(c.type)))
                  l10n.contacts_deleteComesBack,
              ].join('\n\n'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.common_cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.common_remove),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;
    setState(() => _removing = true);
    final failed = <Contact>[];
    for (final contact in others) {
      if (await connector.removeContact(contact)) {
        await settings.forgetChat('contact:${contact.publicKeyHex}');
      } else {
        failed.add(contact);
      }
    }
    if (!mounted) return;
    if (failed.isNotEmpty) {
      showDismissibleSnackBar(
        context,
        content: Text(
          l10n.contacts_contactDeleteFailed(
            failed.map((c) => c.name).join(', '),
          ),
        ),
      );
    }
    Navigator.pop(context);
  }
}
