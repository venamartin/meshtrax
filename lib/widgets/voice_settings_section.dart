import 'package:material_ui/material_ui.dart';
import 'package:traxvoice/traxvoice.dart' show voiceFrame;
import 'package:traxvoice_litert/traxvoice_litert.dart'
    show voiceTypicalFramesPerPacket;

import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../screens/model_licences_screen.dart';
import '../services/voice_model_downloads.dart';
import '../services/voice_settings.dart';
import '../utils/format_bytes.dart';
import 'experimental_title.dart';
import 'model_download_section.dart';

/// The makers voice notes credit where their model is. Names, so not
/// translated.
const String kVoiceCredit = 'Kyutai Mimi, Xiph RNNoise';

/// Voice notes, in App settings' Messaging card, under Photos: the switch
/// that turns them on, then the voice model (it downloads through the map
/// downloader, so it also shows in Offline maps), the noise filter and the
/// sound quality. The model stays listed while it is on the phone, so it can
/// be deleted with voice notes off.
class VoiceSettingsSection extends StatelessWidget {
  const VoiceSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final models = VoiceModelDownloads.instance;
    final settings = VoiceSettings.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([?models, settings]),
      builder: (context, _) {
        final enabled = settings.enabled;
        final onPhone =
            models != null && (models.installed || models.active.isNotEmpty);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.mic_none),
              title: ExperimentalTitle(Text(l10n.voice_settingsTitle)),
              subtitle: Text(
                l10n.voice_enableHint(
                  formatBytes(VoiceModelDownloads.totalBytes),
                ),
              ),
              value: enabled,
              onChanged: (on) => settings.enabled = on,
            ),
            if (models != null && (enabled || onPhone))
              ModelDownloadSection(
                models: models,
                title: l10n.voice_modelTitle,
                needed: l10n.voice_modelNeeded,
                downloadLabel: l10n.voice_downloadModel,
                deleteLabel: l10n.voice_deleteModel,
                deleteTitle: l10n.voice_deleteModelTitle,
                deleteBody: l10n.voice_deleteModelBody,
                licencesLink: l10n.voice_licencesLink(kVoiceCredit),
                licences: (context) => ModelLicencesScreen(
                  dir: models.licencesDir,
                  title: context.l10n.voice_licencesTitle,
                  heading: kVoiceCredit,
                  intro: context.l10n.voice_licencesIntro,
                  missing: context.l10n.voice_licencesMissing,
                ),
              ),
            if (enabled) ...[
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.noise_aware),
                title: Text(l10n.voice_noiseFilter),
                subtitle: Text(l10n.voice_noiseFilterHint),
                value: settings.noiseFilter,
                onChanged: (on) => settings.noiseFilter = on,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.graphic_eq),
                title: Text(l10n.voice_quality),
                subtitle: Text(
                  [
                    l10n.voice_qualityPerPacket(
                      _seconds(
                        voiceTypicalFramesPerPacket[settings.codebooks]!,
                      ),
                    ),
                    if (settings.codebooks > 2) l10n.voice_qualityDrops,
                  ].join('\n'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final n in const [2, 3, 4])
                      ButtonSegment(
                        value: n,
                        label: Text(qualityName(l10n, n)),
                      ),
                  ],
                  selected: {settings.codebooks},
                  onSelectionChanged: (s) => settings.codebooks = s.single,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  /// Low, Medium or High: the name of [codebooks] 2, 3 or 4.
  static String qualityName(AppLocalizations l10n, int codebooks) =>
      switch (codebooks) {
        2 => l10n.voice_qualityLow,
        3 => l10n.voice_qualityMedium,
        _ => l10n.voice_qualityHigh,
      };

  static String _seconds(int frames) =>
      (voiceFrame.inMilliseconds * frames / 1000).toStringAsFixed(1);
}
