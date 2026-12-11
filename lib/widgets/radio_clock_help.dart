import 'package:material_ui/material_ui.dart';

import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import 'reading_dialog.dart';

/// How far the radio's clock runs ahead, in words: "7 h 36 min".
String describeClockAhead(BuildContext context, Duration ahead) {
  final l10n = context.l10n;
  if (ahead.inDays >= 2) return l10n.radioClock_aheadDays(ahead.inDays);
  if (ahead.inHours >= 1) {
    return l10n.radioClock_aheadHours(ahead.inHours, ahead.inMinutes % 60);
  }
  return l10n.radioClock_aheadMinutes(ahead.inMinutes);
}

/// Why a radio's clock running [ahead] stays fast, and a button that sets it
/// right: [fix] (`MeshCoreConnector.fixFastRadioClock`), which returns null
/// when it changed nothing.
Future<void> showRadioClockHelp(
  BuildContext context,
  Duration ahead,
  Future<int?> Function() fix,
) {
  final l10n = context.l10n;
  final by = describeClockAhead(context, ahead);
  final style = Theme.of(context).textTheme.bodyMedium;
  final paragraphs = [
    l10n.radioClock_why(by),
    l10n.radioClock_cause,
    l10n.radioClock_fix,
    l10n.radioClock_rooms(by),
  ];
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => ReadingDialog(
      title: l10n.radioClock_title,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in paragraphs) ...[
              Text(p, style: style),
              if (p != paragraphs.last) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
      footer: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                showDismissibleSnackBar(
                  context,
                  content: Text(l10n.radioClock_fixing),
                );
                if (await fix() == null && context.mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  showDismissibleSnackBar(
                    context,
                    content: Text(l10n.radioClock_fixFailed),
                  );
                }
              },
              child: Text(l10n.radioClock_fixButton),
            ),
          ),
        ),
      ],
    ),
  );
}
