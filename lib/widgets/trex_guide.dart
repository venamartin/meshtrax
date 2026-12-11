import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/geo_format.dart';
import '../l10n/l10n.dart';
import 'reading_dialog.dart';
import '../services/app_settings_service.dart';

/// How Trex works, and how it differs from TRAX: from the info button on
/// the Trex screen. A dialog with an X, as the TRAX guide.
Future<void> showTrexGuide(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const TrexGuide());

class TrexGuide extends StatelessWidget {
  const TrexGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final quiet = theme.colorScheme.onSurfaceVariant;
    final units = context.watch<AppSettingsService>().settings.unitSystem;

    Widget step(IconData icon, String title, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 40, child: Icon(icon, color: quiet)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(text, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );

    final guide = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.trexGuide_lead,
            style: theme.textTheme.bodyMedium?.copyWith(color: quiet),
          ),
          const SizedBox(height: 8),
          step(Icons.file_open, l10n.trexGuide_getTitle, l10n.trexGuide_get),
          step(
            Icons.navigation,
            l10n.trexGuide_followTitle,
            l10n.trexGuide_follow,
          ),
          step(
            Icons.wrong_location,
            l10n.trexGuide_offTitle,
            l10n.trexGuide_off(GeoFormat.distanceText(100, units)),
          ),
          step(
            Icons.more_horiz,
            l10n.trexGuide_straightTitle,
            l10n.trexGuide_straight,
          ),
          step(
            Icons.landscape,
            l10n.trexGuide_heightsTitle,
            l10n.trexGuide_heights,
          ),
          step(
            Icons.photo_camera_outlined,
            l10n.trexGuide_photosTitle,
            l10n.trexGuide_photos,
          ),
          step(Icons.share, l10n.trexGuide_shareTitle, l10n.trexGuide_shareOn),
          const SizedBox(height: 8),
          Text(
            l10n.trex_caveat,
            style: theme.textTheme.bodySmall?.copyWith(color: quiet),
          ),
        ],
      ),
    );

    return ReadingDialog(
      title: l10n.trexGuide_title,
      body: guide,
    );
  }
}
