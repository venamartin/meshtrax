import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../services/repair_settings.dart';

/// "Help others get the rest", in App settings' Messaging card: local
/// repair's switch (docs/technical/local-repair.md). Touching it counts as
/// its owner asked, so the question isn't put ([RepairOffers]).
class RepairSettingsTile extends StatelessWidget {
  const RepairSettingsTile({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = RepairSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => SwitchListTile(
        secondary: const Icon(Icons.volunteer_activism_outlined),
        title: Text(context.l10n.repair_settingsTitle),
        subtitle: Text(context.l10n.repair_settingsHint),
        value: settings.enabled,
        onChanged: settings.setEnabled,
      ),
    );
  }
}
