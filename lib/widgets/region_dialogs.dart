import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/region_helper.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../screens/regions_screen.dart';
import '../services/heard_service.dart';
import '../services/region_service.dart';
import '../services/trax_service.dart';
import 'region_label.dart';

/// Asks for a new region name and adds it. The added name, or null.
Future<String?> showAddRegionDialog(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _AddRegionDialog());

/// Picks [channel]'s own region: none, everywhere (when the radio has a
/// default region to step out of), or one of the user's regions.
Future<void> showChannelRegionSheet(BuildContext context, Channel channel) {
  unawaited(context.read<MeshCoreConnector>().loadRadioDefaultRegion());
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _ChannelRegionSheet(channel: channel),
  );
}

/// Picks the region saved on the radio as its default.
Future<void> showRadioDefaultRegionDialog(BuildContext context) async {
  final connector = context.read<MeshCoreConnector>();
  final regions = context.read<RegionService>();
  final l10n = context.l10n;
  final current = connector.radioDefaultRegion;
  final options = {...regions.regions, ?current}.toList();
  final picked = await showDialog<({String? name})>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.regions_radioDefault),
      content: SingleChildScrollView(
        child: RadioGroup<String?>(
          groupValue: current,
          onChanged: (value) => Navigator.pop(dialogContext, (name: value)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String?>(
                title: Text(l10n.regions_none),
                value: null,
              ),
              for (final region in options)
                RadioListTile<String?>(title: Text(region), value: region),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.common_cancel),
        ),
      ],
    ),
  );
  if (picked == null || picked.name == current) return;
  final ok = await connector.setRadioDefaultRegion(picked.name);
  if (!ok && context.mounted) {
    showDismissibleSnackBar(
      context,
      content: Text(l10n.regions_radioNoAnswer),
      backgroundColor: Colors.red,
    );
  }
}

class _ChannelRegionSheet extends StatelessWidget {
  final Channel channel;

  const _ChannelRegionSheet({required this.channel});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final regions = context.watch<RegionService>();
    final connector = context.watch<MeshCoreConnector>();
    final current = regions.regionOf(channel.idKey);
    final radioDefault = connector.radioDefaultRegion;
    final offerEverywhere =
        (radioDefault != null && connector.supportsRegionEverywhere) ||
        current == RegionHelper.everywhere;
    final offerNearby =
        connector.supportsNearbyOnly || current == RegionHelper.nearbyOnly;
    final isTrip =
        context.watch<TraxService?>()?.tripChannel?.idKey == channel.idKey;

    void pick(String? region) {
      unawaited(regions.setChannelRegion(channel.idKey, region));
      Navigator.pop(context);
    }

    // The radio sits on the sheet's 24 px line, under the title.
    Widget option(String? value, String title, {Widget? subtitle}) =>
        RadioListTile<String?>(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          visualDensity: VisualDensity.compact,
          title: Text(title),
          subtitle: subtitle,
          value: value,
        );

    return SingleChildScrollView(
      // Clear of Android's navigation bar: the sheet runs behind it.
      padding: EdgeInsets.only(
        bottom: 16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.channelRegion_title,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.channelRegion_help,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          RadioGroup<String?>(
            groupValue: current,
            onChanged: pick,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                option(
                  null,
                  radioDefault == null
                      ? l10n.regions_none
                      : l10n.channelRegion_noneWithDefault(radioDefault),
                ),
                if (offerEverywhere)
                  option(
                    RegionHelper.everywhere,
                    l10n.channelRegion_everywhere,
                  ),
                if (offerNearby)
                  option(
                    RegionHelper.nearbyOnly,
                    l10n.channelRegion_nearbyOption,
                    subtitle: Text(
                      isTrip
                          ? '${l10n.channelRegion_nearbyHelp}\n'
                                '${l10n.channelRegion_nearbyTrip}'
                          : l10n.channelRegion_nearbyHelp,
                    ),
                  ),
                for (final region in regions.regions)
                  option(
                    region,
                    region,
                    subtitle: regions.hasRepeaterReports
                        ? RegionCarriers(regions.carriersOf(region))
                        : null,
                  ),
              ],
            ),
          ),
          if (RegionHelper.isRegionName(current)) _ObserverSwitch(current!),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final added = await showAddRegionDialog(context);
                    if (added != null && context.mounted) pick(added);
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.regions_add),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    final navigator = Navigator.of(context)..pop();
                    navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RegionsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.tune, size: 18),
                  label: Text(l10n.channelRegion_manage),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether sends in [region] are checked with observers, while Check sends
/// with observers is on (owner, 2026-12-04: observers at the edge of "vena"
/// heard a text now and then and no photo). Under it, what the app has
/// learned of the region, or that the user turned it off.
class _ObserverSwitch extends StatelessWidget {
  const _ObserverSwitch(this.region);

  final String region;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: HeardService.instance,
      builder: (context, _) {
        final heard = HeardService.instance;
        if (!heard.enabled) return const SizedBox.shrink();
        final on = heard.checksRegion(region);
        final quietUntil = heard.regionQuietUntil(region);
        return SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 24),
          title: Text(l10n.channelRegion_observers(region)),
          subtitle: Text(
            !on
                ? l10n.channelRegion_observersOff
                : quietUntil != null
                ? l10n.channelRegion_observersQuiet(
                    HeardService.regionMissesBeforeQuiet,
                    DateTimeHelper.dayAndTime(context, quietUntil),
                  )
                : l10n.channelRegion_observersOn,
          ),
          value: on,
          onChanged: (value) =>
              unawaited(heard.setChecksRegion(region, value)),
        );
      },
    );
  }
}

class _AddRegionDialog extends StatefulWidget {
  const _AddRegionDialog();

  @override
  State<_AddRegionDialog> createState() => _AddRegionDialogState();
}

class _AddRegionDialogState extends State<_AddRegionDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _problem(RegionService regions) {
    final l10n = context.l10n;
    final text = _controller.text;
    return switch (RegionHelper.check(text)) {
      RegionNameProblem.empty => null,
      RegionNameProblem.tooLong => l10n.regions_nameTooLong,
      RegionNameProblem.badCharacter => l10n.regions_nameBadCharacter,
      null =>
        regions.regions.contains(RegionHelper.normalize(text))
            ? l10n.regions_nameExists
            : null,
    };
  }

  Future<void> _save(RegionService regions) async {
    final name = RegionHelper.normalize(_controller.text);
    if (await regions.add(name) && mounted) Navigator.pop(context, name);
  }

  /// A name nearby repeaters use that differs from the typed one only in
  /// capitals: offered, since the firmware tells them apart.
  String? _repeaterSpelling(RegionService regions) {
    final typed = RegionHelper.normalize(_controller.text);
    if (typed.isEmpty || regions.heardFromRepeaters.contains(typed)) {
      return null;
    }
    final lower = typed.toLowerCase();
    return regions.heardFromRepeaters
        .where((n) => n.toLowerCase() == lower)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final regions = context.watch<RegionService>();
    final problem = _problem(regions);
    final canSave =
        problem == null && RegionHelper.check(_controller.text) == null;
    final spelling = _repeaterSpelling(regions);
    return AlertDialog(
      title: Text(l10n.regions_add),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _field(context, regions, problem, canSave),
          if (spelling != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.regions_nearbySpelling(spelling))),
                  TextButton(
                    onPressed: () => setState(() => _controller.text = spelling),
                    child: Text(l10n.regions_useSpelling),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: canSave ? () => _save(regions) : null,
          child: Text(l10n.common_add),
        ),
      ],
    );
  }

  Widget _field(
    BuildContext context,
    RegionService regions,
    String? problem,
    bool canSave,
  ) {
    final l10n = context.l10n;
    return TextField(
      controller: _controller,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      textCapitalization: TextCapitalization.none,
      decoration: InputDecoration(
        labelText: l10n.regions_nameLabel,
        helperText: l10n.regions_nameHelp,
        helperMaxLines: 3,
        errorText: problem,
        errorMaxLines: 3,
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: canSave ? (_) => _save(regions) : null,
    );
  }
}
