import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/date_time_helper.dart';
import '../helpers/geo_format.dart';
import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../services/trex_follow_service.dart';
import '../services/trex_store.dart';

/// A slim bar over the map while a Trex is followed: its name small, then
/// what matters at a glance big ("37 km to go", or "1.4 km off the Trex"),
/// then the next waypoint or the way back. While the radio's position
/// isn't live it says why, the numbers as last known greyed. A tap opens
/// the Trex's sheet.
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
    final scheme = theme.colorScheme;
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    String distance(double m) => GeoFormat.distanceText(m, units);
    final p = follow.progress;
    final here = follow.here;
    final live = follow.live;
    final at = follow.positionAt;
    final next = follow.next;
    // Off the Trex counts only on a live position: an old one shows as
    // last known, never as a warning.
    final off = live && p != null && p.offM > 100;

    // Big: the number that matters; small: what goes with it. Without a
    // position, one plain line says why. A radio gone mid-follow leaves
    // the numbers as last known.
    String? big, small;
    String? why;
    if (!follow.connected && p == null) {
      why = l10n.trex_notConnectedFollow;
    } else if (follow.connected && !follow.gpsOn) {
      why = l10n.trex_gpsOff;
    } else if (p == null) {
      why = l10n.trex_waitingForPosition;
    } else if (p.offM > 100 && here != null) {
      big = l10n.trex_offLine(distance(p.offM));
      small = l10n.trex_itsTo(GeoFormat.compass8(trexBearing(here, p.point)));
    } else {
      big = l10n.trex_toGo(distance(p.leftM));
      small = next == null
          ? l10n.trex_doneSoFar(distance(p.alongM))
          : l10n.trex_nextAt(
              distance(next.inM),
              next.waypoint.name.isEmpty ? '—' : next.waypoint.name,
            );
    }
    if (big != null && !live && at != null) {
      final time = DateTimeHelper.timeWithDay(context, at);
      small = follow.connected
          ? l10n.trex_lastKnown(time)
          : l10n.trex_notConnectedLastKnown(time);
    }

    final quiet = off ? scheme.onErrorContainer : scheme.onSurfaceVariant;
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      color: off ? scheme.errorContainer : scheme.surfaceContainerHigh,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                off ? Icons.wrong_location : Icons.navigation,
                color: off
                    ? scheme.error
                    : live
                    ? Color(t.colour)
                    : scheme.onSurfaceVariant,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      t.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: quiet,
                      ),
                    ),
                    if (big != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          big,
                          maxLines: 1,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: off
                                ? scheme.onErrorContainer
                                : live
                                ? scheme.onSurface
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    if (small ?? why case final line?)
                      Text(
                        line,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (why != null
                                    ? theme.textTheme.bodyMedium
                                    : theme.textTheme.bodySmall)
                                ?.copyWith(
                                  color: why != null ? scheme.onSurface : quiet,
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
