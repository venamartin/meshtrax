import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../screens/photo_licences_screen.dart';
import '../services/photo_model_downloads.dart';
import '../services/photo_mesh.dart' show photoAutoEnlargeAllowed;
import '../services/photo_reports.dart';
import '../services/photo_store.dart';
import '../utils/format_bytes.dart';
import 'experimental_title.dart';
import 'model_download_section.dart';

/// Photos, in App settings' Messaging card: the switch that turns them on,
/// then the photo model (it downloads through the map downloader, so it also
/// shows in Offline maps), automatic rebuilds and enlargements, and photo
/// reports still waiting for the email app. The model stays listed while it
/// is on the phone, so it can be deleted with photos off.
class PhotoSettingsSection extends StatelessWidget {
  const PhotoSettingsSection({super.key});

  /// "Emergency: no wait between photos": on for an hour, after a warning,
  /// counting down, then off by itself.
  Widget _liftWaits(BuildContext context, PhotoStore store) {
    final l10n = context.l10n;
    final left = store.waitsLiftedMinutes;
    return SwitchListTile(
      secondary: const Icon(Icons.timer_off_outlined),
      title: Text(l10n.photo_liftWaits),
      subtitle: Text(
        left == null
            ? l10n.photo_liftWaitsHint
            : l10n.photo_liftWaitsLeft(left),
      ),
      value: left != null,
      onChanged: (on) async {
        if (on) {
          final yes = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.photo_liftWaitsTitle),
              content: Text(l10n.photo_liftWaitsBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.common_cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.photo_liftWaitsOn),
                ),
              ],
            ),
          );
          if (yes != true) return;
        }
        store.waitsLifted = on;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final models = PhotoModelDownloads.instance;
    final store = PhotoStore.instance;
    final reports = PhotoReports.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([?models, store, reports]),
      builder: (context, _) {
        final enabled = store.photosEnabled;
        final onPhone =
            models != null && (models.installed || models.active.isNotEmpty);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.photo_camera_outlined),
              title: ExperimentalTitle(Text(l10n.photo_settingsTitle)),
              subtitle: Text(
                l10n.photo_enableHint(
                  formatBytes(PhotoModelDownloads.totalBytes),
                ),
              ),
              value: enabled,
              onChanged: (on) => store.photosEnabled = on,
            ),
            if (!enabled)
              SwitchListTile(
                secondary: const Icon(Icons.hide_image_outlined),
                title: Text(l10n.photo_hideOthers),
                subtitle: Text(l10n.photo_hideOthersHint),
                value: store.noPhotos,
                onChanged: (on) => store.noPhotos = on,
              ),
            if (models != null && (enabled || onPhone)) _model(context, models),
            if (enabled) ...[
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.auto_fix_high_outlined),
                title: Text(l10n.photo_autoRebuild),
                subtitle: Text(l10n.photo_autoRebuildHint),
                value: store.rebuildAutomatically,
                onChanged: (on) => store.rebuildAutomatically = on,
              ),
              if (photoAutoEnlargeAllowed) ...[
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.open_in_full),
                  title: Text(l10n.photo_enlargeAutomatically),
                  subtitle: Text(l10n.photo_enlargeAutomaticallyHint),
                  value: store.enlargeAutomatically,
                  onChanged: (on) => store.enlargeAutomatically = on,
                ),
              ],
              const Divider(height: 1),
              _liftWaits(context, store),
            ],
            for (final r in reports.all.where((r) => !r.sent)) ...[
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(l10n.photo_reportPending(r.sender)),
                subtitle: Text(l10n.photo_reportPendingHint),
                trailing: TextButton(
                  onPressed: () async {
                    if (!await reports.send(r) && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.photo_reportStillWaiting)),
                      );
                    }
                  },
                  child: Text(l10n.photo_send),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  // The Stability AI Community License asks for the link where the model
  // is.
  Widget _model(BuildContext context, PhotoModelDownloads models) {
    final l10n = context.l10n;
    return ModelDownloadSection(
      models: models,
      title: l10n.photo_modelTitle,
      needed: l10n.photo_modelNeeded,
      downloadLabel: l10n.photo_downloadModel,
      deleteLabel: l10n.photo_deleteModel,
      deleteTitle: l10n.photo_deleteModelTitle,
      deleteBody: l10n.photo_deleteModelBody,
      licencesLink: l10n.photo_licencesLink(kPoweredByStability),
      licences: (_) => PhotoLicencesScreen(dir: models.licencesDir),
    );
  }
}
