import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/geo_format.dart';
import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../services/trex_follow_service.dart';
import '../services/trex_store.dart';

/// A slim bar over the map while a Trex is followed: "12.4 km done ·
/// 30.3 km to go · Next: V0705 in 1.2 km", or how far off it the radio is.
/// A tap opens the Trex's sheet.
class TrexProgressBar extends StatelessWidget {
  const TrexProgressBar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.watch<TrexStore?>()?.active;
    final follow = context.watch<TrexFollowService?>();
    if (t == null || follow == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    String distance(double m) => GeoFormat.distanceText(m, units);
    final p = follow.progress;
    final off = p != null && p.offM > 100;
    final next = follow.next;
    final line = p == null
        ? l10n.trex_waitingForPosition
        : off
        ? l10n.trex_offBy(distance(p.offM))
        : [
            l10n.trex_progress(distance(p.alongM), distance(p.leftM)),
            if (next != null)
              l10n.trex_next(
                next.waypoint.name.isEmpty ? '—' : next.waypoint.name,
                distance(next.inM),
              ),
          ].join(' · ');
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      color: off
          ? theme.colorScheme.errorContainer
          : theme.colorScheme.surfaceContainerHigh,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                off ? Icons.wrong_location : Icons.navigation,
                color: off ? theme.colorScheme.error : Color(t.colour),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: off
                            ? theme.colorScheme.onErrorContainer
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
