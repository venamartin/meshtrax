import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/trax_repeaters.dart';
import 'repeater_login_dialog.dart';

/// TRAX settings' repeaters: the ones TRAX mode takes along, and Add
/// repeaters for one you are admin of. Nothing else about repeaters shows
/// until one is added.
class TraxRepeatersSettings extends StatefulWidget {
  final TraxRepeaters repeaters;

  const TraxRepeatersSettings({super.key, required this.repeaters});

  @override
  State<TraxRepeatersSettings> createState() => _TraxRepeatersSettingsState();
}

class _TraxRepeatersSettingsState extends State<TraxRepeatersSettings> {
  String? _error;

  Future<void> _add() async {
    final l10n = context.l10n;
    final taken = {for (final t in widget.repeaters.taken) t.key};
    final offered = [
      for (final c in context.read<MeshCoreConnector>().contacts)
        if (c.type == advTypeRepeater && !taken.contains(c.publicKeyHex)) c,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final picked = await showDialog<Contact>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.traxRepeaters_add),
        contentPadding: const EdgeInsets.only(top: 12),
        content: SizedBox(
          width: double.maxFinite,
          child: offered.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(l10n.traxRepeaters_noneInContacts),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: offered.length,
                  itemBuilder: (context, i) => ListTile(
                    leading: const Icon(Icons.cell_tower),
                    title: Text(offered[i].name),
                    onTap: () => Navigator.pop(context, offered[i]),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.common_cancel),
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    // The dialog says whether it is admin just after it closes.
    final admin = Completer<bool>();
    final password = await showDialog<String>(
      context: context,
      builder: (_) => RepeaterLoginDialog(
        repeater: picked,
        onLogin: (_, isAdmin) => admin.complete(isAdmin),
      ),
    );
    if (password == null) return;
    final isAdmin = await admin.future;
    if (!mounted) return;
    if (!isAdmin) {
      setState(() => _error = l10n.traxRepeaters_takeNotAdmin);
      return;
    }
    setState(() => _error = null);
    final outcome = await widget.repeaters.take(picked, password);
    if (!mounted) return;
    setState(
      () => _error = switch (outcome) {
        TraxTakeOutcome.ok => null,
        TraxTakeOutcome.noAnswer => l10n.traxRepeaters_takeNoAnswer,
        TraxTakeOutcome.oldFirmware => l10n.traxRepeaters_takeOldFirmware,
        TraxTakeOutcome.unreadable => l10n.traxRepeaters_takeUnreadable,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final keeper = widget.repeaters;
    return ListenableBuilder(
      listenable: keeper,
      builder: (context, _) {
        final work = keeper.work;
        final reading = work?.task == TraxRepeaterTask.reading ? work : null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                l10n.traxRepeaters_title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            for (final t in keeper.taken)
              ListTile(
                leading: const Icon(Icons.cell_tower),
                title: Text(t.name),
                subtitle: Text(
                  l10n.traxRepeaters_taken(t.home.label, t.firmware),
                ),
                trailing: IconButton(
                  tooltip: l10n.common_remove,
                  icon: const Icon(Icons.close),
                  onPressed: () => keeper.drop(t.key),
                ),
              ),
            if (reading != null)
              ListTile(
                leading: const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                title: Text(reading.name),
                subtitle: Text(
                  l10n.traxRepeaters_workReading(
                    reading.name,
                    '${reading.attempt}',
                  ),
                ),
              ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Text(
                  error,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(l10n.traxRepeaters_add),
              subtitle: keeper.taken.isEmpty
                  ? Text(l10n.traxRepeaters_addHint)
                  : null,
              onTap: reading == null ? _add : null,
            ),
          ],
        );
      },
    );
  }
}
