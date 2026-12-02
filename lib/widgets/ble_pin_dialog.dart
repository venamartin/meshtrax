import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';

/// Asks for the radio's Bluetooth PIN and saves it. The radio uses it from
/// its next reboot, so the snack bar offers one.
Future<void> showBlePinDialog(
  BuildContext context,
  MeshCoreConnector connector,
) async {
  final pin = await showDialog<int>(
    context: context,
    builder: (_) => BlePinDialog(savedPin: connector.blePin ?? 0),
  );
  if (pin == null || !context.mounted) return;
  final l10n = context.l10n;
  final ok = await connector.setBlePin(pin);
  if (!context.mounted) return;
  showDismissibleSnackBar(
    context,
    content: Text(ok ? l10n.blePin_saved : l10n.blePin_failed),
    action: ok
        ? SnackBarAction(
            label: l10n.common_reboot,
            onPressed: connector.rebootDevice,
          )
        : null,
  );
}

/// Pops the PIN to save: 100000–999999, or 0 for the radio's default.
class BlePinDialog extends StatefulWidget {
  const BlePinDialog({super.key, required this.savedPin});

  final int savedPin;

  @override
  State<BlePinDialog> createState() => _BlePinDialogState();
}

class _BlePinDialogState extends State<BlePinDialog> {
  late bool _fixed = widget.savedPin != 0;
  late final _controller = TextEditingController(
    text: widget.savedPin != 0 ? '${widget.savedPin}' : '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? get _typedPin {
    final pin = int.tryParse(_controller.text);
    return pin != null && pin >= 100000 && pin <= 999999 ? pin : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final text = _controller.text;
    final canSave = !_fixed || _typedPin != null;
    return AlertDialog(
      title: Text(l10n.blePin_title),
      content: RadioGroup<bool>(
        groupValue: _fixed,
        onChanged: (fixed) => setState(() => _fixed = fixed ?? false),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RadioListTile<bool>(
              value: false,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.blePin_default),
              subtitle: Text(l10n.blePin_defaultSubtitle),
            ),
            RadioListTile<bool>(
              value: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.blePin_fixed),
            ),
            TextField(
              controller: _controller,
              enabled: _fixed,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.blePin_hint,
                errorText: _fixed && text.startsWith('0')
                    ? l10n.blePin_noLeadingZero
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.blePin_rebootNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: canSave
              ? () => Navigator.pop(context, _fixed ? _typedPin : 0)
              : null,
          child: Text(l10n.common_save),
        ),
      ],
    );
  }
}
