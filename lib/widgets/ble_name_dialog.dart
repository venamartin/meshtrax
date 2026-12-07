import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';

/// Asks for the name the radio shows over Bluetooth and saves it (firmware
/// 1.19, `set ble.name`). The radio uses it from its next reboot, so the
/// snack bar offers one.
Future<void> showBleNameDialog(
  BuildContext context,
  MeshCoreConnector connector,
) async {
  final name = await showDialog<String>(
    context: context,
    builder: (_) => BleNameDialog(savedName: connector.bleName ?? ''),
  );
  if (name == null || !context.mounted) return;
  final l10n = context.l10n;
  final ok = await connector.setBleName(name);
  if (!context.mounted) return;
  showDismissibleSnackBar(
    context,
    content: Text(ok ? l10n.bleName_saved : l10n.bleName_failed),
    action: ok
        ? SnackBarAction(
            label: l10n.common_reboot,
            onPressed: connector.rebootDevice,
          )
        : null,
  );
}

/// Pops the name to save; empty for the radio's own name.
class BleNameDialog extends StatefulWidget {
  const BleNameDialog({super.key, required this.savedName});

  final String savedName;

  /// The radio keeps 31 bytes of it.
  static const int maxBytes = 31;

  /// What the firmware's name check refuses (AdvertDataParser::isValidName).
  static final RegExp badChars = RegExp(r'[\[\]\\:,?*]');

  @override
  State<BleNameDialog> createState() => _BleNameDialogState();
}

class _BleNameDialogState extends State<BleNameDialog> {
  late final _controller = TextEditingController(text: widget.savedName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final name = _controller.text.trim();
    final problem = BleNameDialog.badChars.hasMatch(name)
        ? l10n.bleName_badChars
        : utf8.encode(name).length > BleNameDialog.maxBytes
        ? l10n.bleName_tooLong
        : null;
    return AlertDialog(
      title: Text(l10n.bleName_title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.bleName_label,
              errorText: problem,
              errorMaxLines: 2,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.bleName_help,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: problem == null
              ? () => Navigator.pop(context, name)
              : null,
          child: Text(l10n.common_save),
        ),
      ],
    );
  }
}
