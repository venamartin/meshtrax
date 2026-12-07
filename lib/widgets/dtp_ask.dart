import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// Ask for the rest of a transfer coming in with packets lost, a photo's or
/// a TREX's ([DtpMesh.askForRest]); once asked, what became of the ask.
/// Nothing when there is nothing to ask for.
class DtpAsk extends StatelessWidget {
  const DtpAsk({
    super.key,
    required this.canAsk,
    required this.asking,
    required this.othersAsked,
    required this.asked,
    required this.onAsk,
  });

  /// As [DtpIncoming] says them.
  final bool canAsk;
  final bool asking;
  final bool othersAsked;
  final int asked;

  /// Asks; false when nothing could be asked for, or the radio didn't take
  /// the ask.
  final Future<bool> Function() onAsk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (canAsk) {
      return FilledButton.tonal(
        onPressed: () => _ask(context),
        style: FilledButton.styleFrom(visualDensity: VisualDensity.compact),
        child: Text(l10n.photo_askForRest),
      );
    }
    if (!asking && !othersAsked && asked == 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        asking
            ? l10n.photo_asking
            : othersAsked
            ? l10n.photo_othersAsked
            : l10n.photo_askedFor(asked),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Future<void> _ask(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.photo_askFailed;
    if (!await onAsk()) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
