import 'package:material_ui/material_ui.dart';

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

/// Why a radio's clock running [ahead] can't be fixed from the app, and
/// what the user can do about it.
Future<void> showRadioClockHelp(BuildContext context, Duration ahead) {
  final l10n = context.l10n;
  final by = describeClockAhead(context, ahead);
  final style = Theme.of(context).textTheme.bodyMedium;
  final paragraphs = [
    l10n.radioClock_why(by),
    l10n.radioClock_stepOff,
    l10n.radioClock_stepOn,
    l10n.radioClock_stillFast,
    l10n.radioClock_rooms(by),
  ];
  return showDialog<void>(
    context: context,
    builder: (_) => ReadingDialog(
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
    ),
  );
}
