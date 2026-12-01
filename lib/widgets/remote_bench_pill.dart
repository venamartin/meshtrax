import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'quick_switch_bar.dart';

/// Marks a developer's build with the remote bench built in
/// (DevRemoteService): such a build must never reach anyone else, and this
/// says so on every screen and in Settings → About.
class RemoteBenchPill extends StatelessWidget {
  const RemoteBenchPill({super.key});

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ink.withValues(alpha: 0.55), width: 0.8),
      ),
      child: Text(
        context.l10n.remoteBench_pill,
        maxLines: 1,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: ink,
          height: 1.25,
        ),
      ),
    );
  }
}

/// [child] with the [RemoteBenchPill] near its bottom-left corner, above
/// Android's navigation bar and the height of the app's bottom navigation
/// bar, whose labels it covered (owner, 2026-12-01: raised). Taps go
/// through the pill to what is under it.
class RemoteBenchCorner extends StatelessWidget {
  const RemoteBenchCorner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          left: 8,
          bottom: MediaQuery.paddingOf(context).bottom +
              QuickSwitchBar.height +
              4,
          // Over every route, so above any Material: give it the theme's text.
          child: const IgnorePointer(
            child: Material(
              type: MaterialType.transparency,
              child: RemoteBenchPill(),
            ),
          ),
        ),
      ],
    );
  }
}
