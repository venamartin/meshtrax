import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart' show PackDownloadState;

import '../l10n/l10n.dart';
import '../screens/offline_maps/offline_maps_ui.dart';
import '../services/app_settings_service.dart';
import '../services/model_downloads.dart';
import '../utils/format_bytes.dart';

/// A downloaded model in settings (the photo model, the voice model): where
/// its download is, with its progress, and Download, Cancel or Delete; and
/// the link to its licences ([licences]), which they ask for where the
/// model is. The texts naming the model are its own.
class ModelDownloadSection extends StatelessWidget {
  const ModelDownloadSection({
    super.key,
    required this.models,
    required this.title,
    required this.needed,
    required this.downloadLabel,
    required this.deleteLabel,
    required this.deleteTitle,
    required this.deleteBody,
    required this.licencesLink,
    required this.licences,
  });

  final ModelDownloads models;
  final String title;

  /// Said while the model isn't here, with its size.
  final String Function(String size) needed;
  final String downloadLabel;
  final String deleteLabel;
  final String deleteTitle;
  final String Function(String size) deleteBody;
  final String licencesLink;
  final WidgetBuilder licences;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wifiOnly = context
        .watch<AppSettingsService>()
        .settings
        .mapDownloadsWifiOnly;
    final total = models.modelBytes;
    final active = models.active;
    final failed = models.failed;
    final states = {for (final d in active) d.state};
    final status = active.isNotEmpty
        ? switch (states) {
            _ when states.contains(PackDownloadState.running) =>
              l10n.photo_modelProgress(
                formatBytes(models.bytesDone),
                formatBytes(total),
              ),
            _
                when states.contains(PackDownloadState.verifying) ||
                    states.contains(PackDownloadState.downloaded) =>
              l10n.photo_modelChecking,
            _ when states.contains(PackDownloadState.waitingToRetry) =>
              l10n.photo_modelRetrying,
            _ when states.contains(PackDownloadState.paused) =>
              l10n.photo_modelPaused,
            _ when wifiOnly => l10n.photo_modelWaitingWifi,
            _ => l10n.photo_modelWaiting,
          }
        : models.installed
        ? l10n.photo_modelInstalled(formatBytes(total))
        : failed != null
        ? l10n.photo_modelFailed(
            downloadError(l10n, failed.error) ?? l10n.photo_modelNoReason,
          )
        : needed(formatBytes(total));

    Future<void> download() => models.download(l10n);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          Text(status, style: const TextStyle(fontSize: 12)),
          if (active.isNotEmpty) ...[
            const SizedBox(height: 4),
            LinearProgressIndicator(value: models.bytesDone / total),
          ],
          if (!models.installed)
            Text(l10n.photo_keepOpen, style: const TextStyle(fontSize: 12)),
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: licences)),
            child: Text(licencesLink),
          ),
          const SizedBox(height: 4),
          if (active.isNotEmpty)
            OutlinedButton(
              onPressed: models.cancel,
              child: Text(l10n.photo_cancelDownload),
            )
          else if (models.installed)
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => _confirmDelete(context),
                  child: Text(deleteLabel),
                ),
                if (!models.licencesInstalled)
                  TextButton(
                    onPressed: download,
                    child: Text(l10n.photo_downloadLicences),
                  ),
              ],
            )
          else
            FilledButton(
              onPressed: download,
              child: Text(failed != null ? l10n.photo_tryAgain : downloadLabel),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(deleteTitle),
        content: Text(deleteBody(formatBytes(models.modelBytes))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.photo_keep),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );
    if (yes == true) await models.delete();
  }
}

/// Turns a feature on with its model (photos, voice notes): with the model
/// here it just [enable]s it; otherwise it says how big the model is (and
/// that downloads wait for Wi-Fi, when they do), and once the user says yes,
/// [enable]s it and downloads the model, as App settings, Messaging does.
Future<void> enableWithModel(
  BuildContext context,
  ModelDownloads models, {
  required String title,
  required String Function(String size) body,
  required String downloadLabel,
  required VoidCallback enable,
}) async {
  if (models.installed) {
    enable();
    return;
  }
  final l10n = context.l10n;
  final size = formatBytes(models.modelBytes);
  final wifiOnly = context
      .read<AppSettingsService>()
      .settings
      .mapDownloadsWifiOnly;
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(
        wifiOnly ? '${body(size)} ${l10n.photo_getPhotosWifi}' : body(size),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(downloadLabel),
        ),
      ],
    ),
  );
  if (yes != true || !context.mounted) return;
  enable();
  await models.download(l10n);
}
