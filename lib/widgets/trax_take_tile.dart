import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../services/trax_repeaters.dart';
import 'trax_dialogs.dart';

/// "Take on TRAX" on a repeater's admin page: TRAX mode pulls it along to
/// the TRAX frequency and brings it back. Turning it on reads the
/// repeater's firmware and its own settings first.
class TraxTakeTile extends StatefulWidget {
  final TraxRepeaters repeaters;
  final Contact repeater;
  final String password;

  const TraxTakeTile({
    super.key,
    required this.repeaters,
    required this.repeater,
    required this.password,
  });

  @override
  State<TraxTakeTile> createState() => _TraxTakeTileState();
}

class _TraxTakeTileState extends State<TraxTakeTile> {
  bool _reading = false;
  String? _error;

  Future<void> _set(bool on) async {
    final r = widget.repeaters;
    final key = widget.repeater.publicKeyHex;
    if (!on) {
      setState(() => _error = null);
      await r.drop(key);
      return;
    }
    final l10n = context.l10n;
    setState(() {
      _reading = true;
      _error = null;
    });
    final outcome = await r.take(widget.repeater, widget.password);
    if (!mounted) return;
    setState(() {
      _reading = false;
      _error = switch (outcome) {
        TraxTakeOutcome.ok => null,
        TraxTakeOutcome.noAnswer => l10n.traxRepeaters_takeNoAnswer,
        TraxTakeOutcome.oldFirmware => l10n.traxRepeaters_takeOldFirmware,
        TraxTakeOutcome.unreadable => l10n.traxRepeaters_takeUnreadable,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.repeaters,
      builder: (context, _) {
        final key = widget.repeater.publicKeyHex;
        final taken = widget.repeaters.taken
            .where((t) => t.key == key)
            .firstOrNull;
        final work = widget.repeaters.work;
        final subtitle = _error != null
            ? Text(_error!, style: TextStyle(color: scheme.error))
            : _reading && work != null && work.key == key
            ? Text(l10n.traxRepeaters_workReading(work.name, '${work.attempt}'))
            : Text(
                taken == null
                    ? l10n.traxRepeaters_takeSubtitle
                    : l10n.traxRepeaters_taken(
                        taken.home.label,
                        taken.firmware,
                      ),
              );
        return Card(
          child: SwitchListTile(
            secondary: TraxIcon(color: scheme.onSurfaceVariant),
            title: Text(l10n.traxRepeaters_take),
            subtitle: subtitle,
            value: taken != null,
            onChanged: _reading ? null : _set,
          ),
        );
      },
    );
  }
}
