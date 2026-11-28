import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxshare/traxshare.dart' show TraxMapIcon;

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../helpers/trax_icons.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../models/contact.dart';
import '../models/radio_settings.dart';
import '../models/trax.dart';
import '../services/app_settings_service.dart';
import '../services/trax_service.dart';
import '../services/trip_service.dart';
import '../utils/platform_info.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/trax_dialogs.dart';
import '../widgets/trax_guide.dart';
import '../widgets/trax_repeaters_settings.dart';
import 'app_settings_screen.dart';

/// TRAX settings: the preset, the trip channel, the trip's end, how long
/// my track is kept, Tell the group, and Trip setup: the trip members and
/// what they may do. One set per phone.
class TraxSettingsScreen extends StatelessWidget {
  const TraxSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final trax = context.watch<TraxService>();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final setup = trax.setup;
    // The regular settings the presets start from.
    final regular = trax.isOn ? trax.session?.saved.params : trax.current;
    LoRaParams? preset(TraxPresetKind kind) =>
        regular == null ? null : Trax.presetFor(regular, kind);
    final channel = trax.tripChannel;
    final end = setup.until;
    void save(TraxSetup next) => unawaited(trax.updateSetup(next));
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(
        title: AdaptiveAppBarTitle(l10n.trax_settings),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: l10n.traxGuide_title,
            icon: const Icon(Icons.info_outline),
            onPressed: () => showTraxGuide(context),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            // What the TRAX sheet leaves out, to stay short.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.trax_intro),
                  const SizedBox(height: 8),
                  Text(l10n.trax_savedNote, style: muted),
                  const SizedBox(height: 8),
                  Text(l10n.trax_trailhead, style: muted),
                ],
              ),
            ),
            _header(context, l10n.trax_preset),
            RadioGroup<TraxPresetKind>(
              groupValue: setup.preset,
              onChanged: (kind) {
                if (kind != null) save(setup.copyWith(preset: kind));
              },
              child: Column(
                children: [
                  RadioListTile<TraxPresetKind>(
                    value: TraxPresetKind.mesh,
                    title: Text(l10n.trax_presetMesh),
                    subtitle: _subtitle([preset(TraxPresetKind.mesh)?.label]),
                  ),
                  RadioListTile<TraxPresetKind>(
                    value: TraxPresetKind.longRange,
                    title: Text(l10n.trax_presetLongRange),
                    subtitle: _subtitle([
                      preset(TraxPresetKind.longRange)?.label,
                      l10n.trax_presetLongRangeHint,
                    ]),
                  ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.forum_outlined),
              title: Text(l10n.trax_tripChannel),
              subtitle: Text(
                '${channel?.displayName ?? l10n.trax_none} · '
                '${l10n.trax_tripChannelHint}',
              ),
              onTap: () => _pickChannel(context, trax),
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(l10n.trax_tripEnds),
              subtitle: Text(
                end == null ? l10n.trax_notSet : traxTimeText(context, end),
                style: end != null && !end.isAfter(DateTime.now())
                    ? TextStyle(color: theme.colorScheme.error)
                    : null,
              ),
              onTap: () => _pickEnd(context, trax),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(l10n.trax_keepTrack),
              subtitle: Text(
                '${_keepText(context, setup.keepTrackHours)} · '
                '${l10n.trax_keepTrackHint}',
              ),
              onTap: () => _pickKeep(context, trax),
            ),
            ListTile(
              leading: Icon(traxIconData(setup.icon)),
              title: Text(l10n.trax_icon),
              subtitle: Text(
                '${traxIconName(l10n, setup.icon)} · ${l10n.trax_iconHint}',
              ),
              onTap: () => _pickIcon(context, trax),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.campaign_outlined),
              title: Text(l10n.trax_tellGroup),
              subtitle: Text(l10n.trax_tellGroupHint),
              value: setup.tellGroup,
              onChanged: (on) => save(setup.copyWith(tellGroup: on)),
            ),
            const Divider(),
            ..._tripSetup(context, trax),
            if (trax.repeaters case final repeaters?) ...[
              const Divider(),
              TraxRepeatersSettings(repeaters: repeaters),
            ],
          ],
        ),
      ),
    );
  }

  /// The trip members, found on the trip channel, and what TRAX settings
  /// let them do: nothing else to set up.
  List<Widget> _tripSetup(BuildContext context, TraxService trax) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;
    final trip = context.watch<TripService>();
    final connector = context.watch<MeshCoreConnector>();
    final setup = trax.setup;
    final members = trip.members;
    void save(TraxSetup next) => unawaited(trax.updateSetup(next));
    return [
      _header(context, l10n.trip_members),
      if (trax.tripChannel == null)
        _hint(context, l10n.trip_pickChannel)
      else ...[
        if (members.isEmpty) _hint(context, l10n.trip_noPosts),
        for (final m in members)
          ListTile(
            leading: Icon(
              m.contact == null ? Icons.person_off_outlined : Icons.person,
              color: m.contact == null ? error : null,
            ),
            title: Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: m.contact == null
                ? Text(l10n.trip_notContact, style: TextStyle(color: error))
                : trip.active &&
                      connector.telemetryGrantedTo(m.contact!).location
                ? Text(l10n.trip_canAsk)
                : null,
            trailing: m.contact == null
                ? null
                : IconButton(
                    tooltip: l10n.common_remove,
                    icon: const Icon(Icons.close),
                    onPressed: () => trip.removeMember(m.contact!),
                  ),
          ),
        ListTile(
          leading: const Icon(Icons.person_add_alt),
          title: Text(l10n.trip_addMember),
          onTap: () => _addMember(context, trip),
        ),
      ],
      SwitchListTile(
        secondary: const Icon(Icons.share_location),
        title: Text(l10n.trip_askMyRadio),
        subtitle: Text(
          [
            l10n.trip_askMyRadioHint,
            if (setup.askMyRadio && trip.active && trip.blockedBySharing)
              l10n.trip_shareOff(l10n.locationSharing_share),
          ].join('\n'),
        ),
        value: setup.askMyRadio,
        onChanged: (on) => save(setup.copyWith(askMyRadio: on)),
      ),
      SwitchListTile(
        secondary: const Icon(Icons.cell_tower),
        title: Text(l10n.locationSharing_adverts),
        subtitle: Text(l10n.trip_advertsHint),
        value: setup.advertPosition,
        onChanged: (on) => save(setup.copyWith(advertPosition: on)),
      ),
      if (PlatformInfo.isMobile || PlatformInfo.isMacOS)
        SosAlertsTile(
          enabled: context
              .watch<AppSettingsService>()
              .settings
              .notificationsEnabled,
        ),
    ];
  }

  Widget _hint(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );

  Future<void> _addMember(BuildContext context, TripService trip) async {
    final l10n = context.l10n;
    final taken = {for (final c in trip.memberContacts) c.publicKeyHex};
    final offered = [
      for (final c in context.read<MeshCoreConnector>().contacts)
        if (c.type == advTypeChat && !taken.contains(c.publicKeyHex)) c,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    final picked = await showDialog<Contact>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.trip_addMember),
        contentPadding: const EdgeInsets.only(top: 12),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: offered.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(offered[i].name),
              onTap: () => Navigator.pop(context, offered[i]),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.common_cancel),
          ),
        ],
      ),
    );
    if (picked != null) trip.addMember(picked);
  }

  Widget? _subtitle(List<String?> lines) {
    final shown = lines.whereType<String>().toList();
    return shown.isEmpty ? null : Text(shown.join('\n'));
  }

  Widget _header(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );

  Future<void> _pickChannel(BuildContext context, TraxService trax) async {
    final channels = trax.privateChannels;
    final l10n = context.l10n;
    final picked = await showDialog<(Channel?,)>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.trax_tripChannel),
        children: [
          RadioGroup<String?>(
            groupValue: trax.tripChannel?.idKey,
            onChanged: (key) => Navigator.pop(context, (
              channels.where((c) => c.idKey == key).firstOrNull,
            )),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String?>(
                  value: null,
                  title: Text(l10n.trax_none),
                ),
                for (final c in channels)
                  RadioListTile<String?>(
                    value: c.idKey,
                    title: Text(c.displayName),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Text(
              '${l10n.trax_tripChannelHint}\n'
              '${l10n.trax_tripChannelLocation}',
            ),
          ),
        ],
      ),
    );
    if (picked == null) return;
    await trax.updateSetup(
      trax.setup.copyWith(channelKey: () => picked.$1?.idKey),
    );
    if (picked.$1 != null && context.mounted) {
      await offerSosThroughDnd(context);
    }
  }

  static String _keepText(BuildContext context, int hours) => hours == 168
      ? context.l10n.trax_keepTrackWeek
      : context.l10n.trax_keepTrackHours(hours);

  Future<void> _pickKeep(BuildContext context, TraxService trax) async {
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.trax_keepTrack),
        children: [
          RadioGroup<int>(
            groupValue: trax.setup.keepTrackHours,
            onChanged: (hours) => Navigator.pop(context, hours),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final hours in TraxSetup.keepTrackChoices)
                  RadioListTile<int>(
                    value: hours,
                    title: Text(_keepText(context, hours)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked == null) return;
    await trax.updateSetup(trax.setup.copyWith(keepTrackHours: picked));
  }

  Future<void> _pickIcon(BuildContext context, TraxService trax) async {
    final l10n = context.l10n;
    final picked = await showDialog<TraxMapIcon>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.trax_icon),
        children: [
          RadioGroup<TraxMapIcon>(
            groupValue: trax.setup.icon,
            onChanged: (icon) => Navigator.pop(context, icon),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final icon in TraxMapIcon.values)
                  RadioListTile<TraxMapIcon>(
                    value: icon,
                    title: Text(traxIconName(l10n, icon)),
                    secondary: Icon(traxIconData(icon)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (picked == null) return;
    await trax.updateSetup(trax.setup.copyWith(icon: picked));
  }

  Future<void> _pickEnd(BuildContext context, TraxService trax) async {
    final now = DateTime.now();
    final current = trax.setup.until;
    final start = current != null && current.isAfter(now)
        ? current
        : DateTime(now.year, now.month, now.day + 1, 18);
    final day = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (time == null) return;
    await trax.updateSetup(
      trax.setup.copyWith(
        until: () =>
            DateTime(day.year, day.month, day.day, time.hour, time.minute),
      ),
    );
  }
}
