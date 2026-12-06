import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxshare/traxshare.dart' show simplify;
import 'package:traxtrex/traxtrex.dart';

import '../helpers/date_time_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/trex_icon.dart';
import '../l10n/l10n.dart';
import '../models/trex.dart';
import '../screens/trex_screen.dart';
import '../services/trax_beacon_service.dart';
import '../services/trax_service.dart';
import '../services/trex_store.dart';

/// Save my track as a Trex (docs/technical/trex-plan.md, R3): asks how
/// much of the TRAX track, in TRAX's way (a question, then Not now or the
/// answer), and keeps it as a Trex: simplified at 5 m, breaks left as gaps.
Future<void> saveTraxTrackAsTrex(BuildContext context) async {
  final l10n = context.l10n;
  final store = context.read<TrexStore?>();
  final track = context.read<TraxBeaconService>().track;
  final began = context.read<TraxService>().heardSince;
  if (store == null) return;
  final now = DateTime.now();
  final choices = <(String, DateTime?)>[
    if (began != null) (l10n.trex_sinceTrax, began),
    (l10n.trex_lastHours(2), now.subtract(const Duration(hours: 2))),
    (l10n.trex_allKept(track.keepHours), null),
  ];
  var picked = 0;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setState) => AlertDialog(
        icon: const Icon(trexIcon, size: 32),
        title: Text(l10n.trex_saveTrackTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.trex_saveTrackText,
              style: Theme.of(dialogContext).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            RadioGroup<int>(
              groupValue: picked,
              onChanged: (i) => setState(() => picked = i ?? picked),
              child: Column(
                children: [
                  for (var i = 0; i < choices.length; i++)
                    RadioListTile<int>(
                      value: i,
                      contentPadding: EdgeInsets.zero,
                      title: Text(choices[i].$1),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.trax_notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.common_save),
          ),
        ],
      ),
    ),
  );
  if (ok != true || !context.mounted) return;
  final line = TrexLine([
    for (final s in track.lines(since: choices[picked].$2))
      if (s.length >= 2) simplify(s, importToleranceM),
  ]);
  if (line.isEmpty) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_noTrackYet));
    return;
  }
  final name = l10n.trex_trackName(
    '${DateTimeHelper.dayMonth(context, now)} ${DateTimeHelper.time(context, now)}',
  );
  final saved = await store.addLine(
    name,
    line,
    const [],
    source: TrexSource.trax,
    sourceText: l10n.trex_fromTrax,
  );
  if (!context.mounted) return;
  if (saved == null) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_alreadyKept));
    return;
  }
  final navigator = Navigator.of(context);
  showDismissibleSnackBar(
    context,
    content: Text(l10n.trex_savedAs(saved.name)),
    action: SnackBarAction(
      label: l10n.trex_open,
      onPressed: () => navigator.push(
        MaterialPageRoute<void>(builder: (_) => const TrexScreen()),
      ),
    ),
    duration: const Duration(seconds: 6),
    persist: false,
  );
}
