import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../services/battery_sleep_service.dart';

var _askedThisStart = false;

@visibleForTesting
void resetBatterySleepWarningForTest() => _askedThisStart = false;

/// Warns when the phone may put MeshTrax to sleep: once each time the app
/// starts, until dismissed. The Chats screen asks as it opens, and it opens
/// anew at every switch back from the map (owner, 2026-12-05: the warning
/// came up each time).
Future<void> showBatterySleepWarningIfNeeded(BuildContext context) async {
  if (_askedThisStart) return;
  _askedThisStart = true;
  final settingsService = context.read<AppSettingsService>();
  if (settingsService.settings.batterySleepWarningDismissed) return;
  if (!await BatterySleepService.shouldWarn()) return;
  final isSamsung = await BatterySleepService.manufacturer() == 'samsung';
  if (!context.mounted) return;

  var dontShowAgain = false;
  final openSettings = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: Text(dialogContext.l10n.batterySleep_title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isSamsung
                  ? dialogContext.l10n.batterySleep_bodySamsung
                  : dialogContext.l10n.batterySleep_bodyGeneric,
            ),
            CheckboxListTile(
              title: Text(dialogContext.l10n.dmChannel_dontShowAgain),
              value: dontShowAgain,
              onChanged: (value) =>
                  setDialogState(() => dontShowAgain = value ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.batterySleep_notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.batterySleep_openSettings),
          ),
        ],
      ),
    ),
  );
  if (dontShowAgain) await settingsService.dismissBatterySleepWarning();
  if (openSettings == true) await BatterySleepService.openSettings();
}
