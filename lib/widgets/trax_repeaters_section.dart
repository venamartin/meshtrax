import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/date_time_helper.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../models/trax.dart';
import '../models/trax_repeater.dart';
import '../services/trax_repeaters.dart';
import '../services/trax_service.dart';
import 'trax_dialogs.dart';
import 'trax_sheet.dart';

/// The TRAX sheet's repeaters: while TRAX mode is on, each one taken along
/// and where it is, with Pull now for one left at home; after Leave, each
/// one on its way home until it is heard there.
class TraxRepeatersSection extends StatelessWidget {
  final TraxService trax;

  /// What a Pull now came to, in words; null when it went well.
  final void Function(String? error) onOutcome;

  const TraxRepeatersSection({
    super.key,
    required this.trax,
    required this.onOutcome,
  });

  @override
  Widget build(BuildContext context) {
    final keeper = trax.repeaters;
    if (keeper == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: keeper,
      builder: (context, _) => _build(context, keeper),
    );
  }

  Widget _build(BuildContext context, TraxRepeaters keeper) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final on = trax.isOn || trax.hopUntil != null;
    final radioKey = context.read<MeshCoreConnector>().selfPublicKeyHex;
    final rows = <Widget>[];
    if (on) {
      final loans = {
        for (final l in keeper.loans)
          if (l.radioKey == radioKey) l.key: l,
      };
      for (final t in keeper.taken) {
        rows.add(_row(context, keeper, t.key, t.name, loans.remove(t.key)));
      }
      for (final l in loans.values) {
        rows.add(_row(context, keeper, l.key, l.name, l));
      }
    } else {
      for (final l in keeper.loans) {
        if (l.homeward || l.state == TraxLoanState.home) {
          rows.add(_row(context, keeper, l.key, l.name, l));
        }
      }
      if (rows.isEmpty && keeper.taken.isNotEmpty) {
        final names = keeper.taken.map((t) => t.name).join(', ');
        return _takes(context, l10n.traxRepeaters_takes(names));
      }
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    final settled = !on && keeper.loans.every((l) => !l.homeward && !l.away);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.traxRepeaters_title,
                style: theme.textTheme.titleSmall,
              ),
            ),
            if (!on)
              TextButton(
                onPressed: settled ? keeper.dismiss : null,
                child: Text(l10n.traxRepeaters_done),
              ),
          ],
        ),
        ...rows,
      ],
    );
  }

  Widget _takes(BuildContext context, String text) {
    final theme = Theme.of(context);
    final shade = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cell_tower, size: 18, color: shade),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: shade),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    TraxRepeaters keeper,
    String key,
    String name,
    TraxLoan? loan,
  ) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final state = loan?.state ?? TraxLoanState.stayedHome;
    // Taken, not asked yet: next in line while the others are asked.
    final waiting = loan == null && keeper.work != null;
    final text = loan != null
        ? loanText(context, loan)
        : waiting
        ? l10n.traxRepeaters_waiting
        : l10n.traxRepeaters_stayedSkipped;
    final warn =
        state == TraxLoanState.notHeard || state == TraxLoanState.notHeardHome;
    final withGroup = state == TraxLoanState.withGroup;
    final idle = !trax.busy && keeper.work == null;
    final Widget? action = switch (state) {
      _ when waiting => null,
      TraxLoanState.stayedHome ||
      TraxLoanState.notHeard when trax.isOn => TextButton(
        onPressed: idle ? () => _pullNow(context, key) : null,
        child: Text(l10n.traxRepeaters_pullNow),
      ),
      TraxLoanState.notHeardHome when !trax.isOn => TextButton(
        onPressed: keeper.work == null
            ? () => unawaited(keeper.checkHome(key))
            : null,
        child: Text(l10n.trax_checkAgain),
      ),
      _ => null,
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: const VisualDensity(vertical: -4),
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: withGroup
            ? const Color(Trax.orange)
            : scheme.surfaceContainerHighest,
        child: Icon(
          Icons.cell_tower,
          size: 18,
          color: withGroup ? Colors.white : scheme.onSurfaceVariant,
        ),
      ),
      title: Text(name),
      subtitle: Text(text, style: warn ? TextStyle(color: scheme.error) : null),
      trailing: action,
    );
  }

  Future<void> _pullNow(BuildContext context, String key) async {
    final l10n = context.l10n;
    onOutcome(null);
    final outcome = await trax.pullNow(key);
    onOutcome(traxOutcomeText(l10n, outcome));
  }

  /// Where [loan]'s repeater is, in a few words.
  static String loanText(BuildContext context, TraxLoan loan) {
    final l10n = context.l10n;
    String at(DateTime t) => DateTimeHelper.timeWithDay(context, t);
    return switch (loan.state) {
      TraxLoanState.moving => l10n.traxRepeaters_moving,
      TraxLoanState.withGroup => switch (loan.until) {
        final until? => l10n.traxRepeaters_withGroupUntil(
          traxTimeText(context, until),
        ),
        null => l10n.traxRepeaters_withGroup,
      },
      TraxLoanState.notHeard => l10n.traxRepeaters_notHeard,
      TraxLoanState.stayedHome => _stayed(l10n, loan.why),
      TraxLoanState.goingHome => l10n.traxRepeaters_goingHome,
      TraxLoanState.returnsByItself => switch (loan.latest) {
        final t? => l10n.traxRepeaters_returnsBy(traxTimeText(context, t)),
        null => l10n.traxRepeaters_returns,
      },
      TraxLoanState.home => l10n.traxRepeaters_home(
        at(loan.heardAt ?? DateTime.now()),
      ),
      TraxLoanState.notHeardHome => l10n.traxRepeaters_notHeardHome(
        at(loan.latest ?? DateTime.now()),
      ),
    };
  }

  static String _stayed(AppLocalizations l10n, TraxStayedWhy? why) =>
      switch (why) {
        TraxStayedWhy.noAnswer => l10n.traxRepeaters_stayedNoAnswer,
        TraxStayedWhy.refused => l10n.traxRepeaters_stayedRefused,
        TraxStayedWhy.noPassword => l10n.traxRepeaters_stayedNoPassword,
        TraxStayedWhy.notInContacts => l10n.traxRepeaters_stayedNotInContacts,
        TraxStayedWhy.skipped || null => l10n.traxRepeaters_stayedSkipped,
      };
}

/// Under the sheet's progress bar: which repeater is being asked, the
/// try, and Go without it while one is being pulled or sent home.
class TraxRepeatersWork extends StatelessWidget {
  final TraxRepeaters repeaters;

  const TraxRepeatersWork({super.key, required this.repeaters});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: repeaters,
    builder: (context, _) {
      final work = repeaters.work;
      if (work == null) return const SizedBox.shrink();
      final l10n = context.l10n;
      final n = '${work.attempt}';
      final text = switch (work.task) {
        TraxRepeaterTask.reading => l10n.traxRepeaters_workReading(
          work.name,
          n,
        ),
        TraxRepeaterTask.pulling => l10n.traxRepeaters_workPulling(
          work.name,
          n,
        ),
        TraxRepeaterTask.checking => l10n.traxRepeaters_workChecking(
          work.name,
          n,
        ),
        TraxRepeaterTask.renewing => l10n.traxRepeaters_workRenewing(
          work.name,
          n,
        ),
        TraxRepeaterTask.sendingHome => l10n.traxRepeaters_workSendingHome(
          work.name,
          n,
        ),
      };
      return Row(
        children: [
          Expanded(child: Text(text)),
          if (repeaters.canSkip)
            TextButton(
              onPressed: repeaters.skip,
              child: Text(l10n.traxRepeaters_skip),
            ),
        ],
      );
    },
  );
}

/// Above the chats while repeaters are back from TRAX mode but not yet
/// heard at home; a tap opens the TRAX sheet.
class TraxRepeatersBanner extends StatelessWidget {
  const TraxRepeatersBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final trax = context.watch<TraxService?>();
    final keeper = trax?.repeaters;
    if (trax == null || keeper == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: keeper,
      builder: (context, _) {
        final homeward = keeper.homeward;
        if (trax.isOn || homeward.isEmpty) return const SizedBox.shrink();
        final l10n = context.l10n;
        final scheme = Theme.of(context).colorScheme;
        final lost = [
          for (final l in homeward)
            if (l.state == TraxLoanState.notHeardHome) l.name,
        ];
        final ink = lost.isEmpty
            ? scheme.onSecondaryContainer
            : scheme.onErrorContainer;
        return Material(
          color: lost.isEmpty
              ? scheme.secondaryContainer
              : scheme.errorContainer,
          child: InkWell(
            onTap: () => showTraxSheet(context),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
              child: Row(
                children: [
                  Icon(Icons.cell_tower, size: 18, color: ink),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lost.isEmpty
                          ? l10n.traxRepeaters_banner(
                              homeward.map((l) => l.name).join(', '),
                            )
                          : l10n.traxRepeaters_bannerNotHeard(lost.join(', ')),
                      style: TextStyle(color: ink),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: ink),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
