import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../services/trax_service.dart';

/// GPS sleep (`gps period`, firmware 1.19), as Settings and My location
/// both offer it: the choices in seconds, 0 always on, with [current]
/// among them when the radio has another.
List<int> gpsSleepChoices(int current) =>
    {0, 60, 300, 600, 1800, 3600, current}.toList()..sort();

String gpsSleepText(AppLocalizations l10n, int seconds) {
  if (seconds == 0) return l10n.settings_gpsSleepAlwaysOn;
  if (seconds % 3600 == 0) {
    return l10n.settings_gpsSleepHours(seconds ~/ 3600);
  }
  return l10n.settings_gpsSleepMinutes((seconds / 60).ceil());
}

/// TRAX keeps the GPS always on until you leave: its sleep can't be
/// changed then.
bool gpsSleepHeldByTrax(BuildContext context, int seconds) =>
    seconds == 0 && (context.read<TraxService?>()?.isOn ?? false);
