import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxtrex/traxtrex.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/geo_format.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/trex_icon.dart';
import '../helpers/trex_places.dart';
import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../models/channel.dart';
import '../models/map_focus.dart';
import '../models/trex.dart';
import '../screens/map_screen.dart';
import '../screens/trex_preview_screen.dart';
import '../screens/trex_screen.dart';
import '../services/app_settings_service.dart';
import '../services/photo_rules.dart'
    show isOpenChannel, photoLastSentViaRepeaters, photoSendBlocked;
import '../services/photo_store.dart';
import '../services/trex_mesh.dart';
import '../services/trex_store.dart';
import '../services/world_places_service.dart';
import '../storage/prefs_manager.dart';
import 'channel_kind.dart';
import 'dtp_ask.dart';

/// A Trex shared in a chat (docs/technical/trex-plan.md, R5): a picture of
/// its line, its name, the states it passes through, its length and how far
/// it is from me, and how its packets are going while it's sent. Then, for
/// its sender as for those it came to, Follow on the trip channel, Save and
/// Open.
class TrexMessageCard extends StatefulWidget {
  const TrexMessageCard({
    super.key,
    required this.messageId,
    required this.senderName,
    this.tripChannel = false,
  });

  final String messageId;
  final String senderName;

  /// On the TRAX trip channel: a Trex for the trip, offered to follow.
  final bool tripChannel;

  @override
  State<TrexMessageCard> createState() => _TrexMessageCardState();
}

class _TrexMessageCardState extends State<TrexMessageCard> {
  late final Future<TrexShare?> _share = _load(context.read<TrexMesh>().shares);

  /// The Trex of mine this row sent, when it is one I sent.
  String? _sentFrom;

  /// The states its line passes through, worked out once.
  String? _places;

  Future<TrexShare?> _load(TrexShareStore shares) async {
    _sentFrom = await shares.sentFrom(widget.messageId);
    return shares.load(widget.messageId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    final store = context.watch<TrexStore>();
    final places = context.watch<WorldPlacesService?>()?.places;
    // Only its position: the radio says many other things, many times.
    final me = context.select<MeshCoreConnector?, TrailPoint?>(
      (c) => c != null && c.hasValidLocation(c.selfLatitude, c.selfLongitude)
          ? (lat: c.selfLatitude!, lon: c.selfLongitude!)
          : null,
    );
    return FutureBuilder<TrexShare?>(
      future: _share,
      builder: (context, snap) {
        final share = snap.data;
        if (snap.connectionState != ConnectionState.done) {
          return const SizedBox(height: 72);
        }
        if (share == null) return Text(l10n.trex_cantRead);
        final mine = _sentFrom;
        final kept =
            (mine == null ? null : store.byId(mine)) ??
            store.findSame(_name(share), share.line);
        final following = kept != null && store.active?.id == kept.id;
        final colour = Color(
          trexColours[share.name.runes.fold(0, (sum, r) => sum + r) %
              trexColours.length],
        );
        final where = places == null
            ? ''
            : _places ??= trexPlacesText(places, share.line);
        final away = me == null || share.line.isEmpty
            ? null
            : share.line.nearest(me).offM;
        final quiet = theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomPaint(
                    painter: TrexLinePainter(
                      share.line,
                      colour,
                      finish: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        share.name.isEmpty ? l10n.trex_title : share.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (where.isNotEmpty)
                        Text(
                          where,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: quiet,
                        ),
                      Text(
                        [
                          GeoFormat.distanceText(share.line.lengthM, units),
                          if (away != null)
                            l10n.trex_away(_awayText(away, units)),
                        ].join(' · '),
                        style: quiet,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ValueListenableBuilder(
              valueListenable: TrexMesh.sending,
              builder: (context, sending, _) {
                final s = sending[widget.messageId];
                if (s == null) {
                  return _actions(context, share, kept, following, colour);
                }
                final mesh = context.read<TrexMesh>();
                final text = Text(
                  s.waiting
                      ? l10n.photo_waitingToSend
                      : !s.failed
                      ? l10n.trex_sendingPacket(s.packet, s.packets)
                      : s.error == null
                      ? l10n.trex_notSent
                      : l10n.photo_notSent(s.error!.text(l10n)),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: s.failed
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                );
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: s.failed && mesh.canSendAgain(widget.messageId)
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            text,
                            const SizedBox(height: 6),
                            OutlinedButton.icon(
                              onPressed: () => mesh.sendAgain(widget.messageId),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: Text(l10n.trex_sendAgain),
                            ),
                          ],
                        )
                      : text,
                );
              },
            ),
          ],
        );
      },
    );
  }

  String _name(TrexShare share) =>
      share.name.isEmpty ? context.l10n.trex_title : share.name;

  /// What a Trex that came, or one of mine that has gone, offers.
  Widget _actions(
    BuildContext context,
    TrexShare share,
    Trex? kept,
    bool following,
    Color colour,
  ) {
    final l10n = context.l10n;
    final sender = widget.senderName;
    // Tighter than stock, so Follow, Save and Open fit one row on a phone
    // 360 dp wide (owner, 2026-12-11); they still wrap with larger text.
    const pad = EdgeInsetsDirectional.fromSTEB(8, 0, 12, 0);
    final tonal = FilledButton.styleFrom(padding: pad);
    final outlined = OutlinedButton.styleFrom(padding: pad);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            if (widget.tripChannel && !following)
              FilledButton.tonalIcon(
                style: tonal,
                onPressed: () => _saveShare(
                  context,
                  share,
                  sender,
                  known: kept,
                  follow: true,
                ),
                icon: const Icon(Icons.navigation, size: 18),
                label: Text(l10n.trex_follow),
              ),
            widget.tripChannel && !following
                ? OutlinedButton.icon(
                    style: outlined,
                    onPressed: kept != null
                        ? null
                        : () => _saveShare(context, share, sender),
                    icon: Icon(
                      kept != null ? Icons.check : Icons.save_alt,
                      size: 18,
                    ),
                    label: Text(
                      kept != null ? l10n.trex_saved : l10n.common_save,
                    ),
                  )
                : FilledButton.tonalIcon(
                    style: tonal,
                    onPressed: kept != null
                        ? null
                        : () => _saveShare(context, share, sender),
                    icon: Icon(
                      kept != null ? Icons.check : Icons.save_alt,
                      size: 18,
                    ),
                    label: Text(
                      kept != null ? l10n.trex_saved : l10n.common_save,
                    ),
                  ),
            // One I keep opens on the map itself, under its sheet, where it
            // can be followed; one not kept yet has only a preview to look
            // at before saving (owner, 2026-12-10).
            OutlinedButton.icon(
              style: outlined,
              onPressed: kept != null
                  ? () => MapScreen.show(context, MapFocusTrex(kept.id))
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (preview) => TrexPreviewScreen(
                          name: share.name,
                          line: share.line,
                          waypoints: share.waypoints,
                          colour: colour,
                          onSave: () => _saveShare(preview, share, sender),
                        ),
                      ),
                    ),
              icon: const Icon(Icons.map, size: 18),
              label: Text(l10n.trex_open),
            ),
          ],
        ),
      ],
    );
  }
}

/// How far a Trex is from me, rounded: whole km or miles, and metres or
/// feet when it is closer than one.
String _awayText(double m, UnitSystem units) {
  int round(double v) => v < 100
      ? v.round()
      : v < 1000
      ? (v / 10).round() * 10
      : (v / 100).round() * 100;
  if (units == UnitSystem.imperial) {
    final ft = round(m * 3.28084);
    return ft < 5280 ? '$ft ft' : '${(m / 1609.344).round()} mi';
  }
  final metres = round(m);
  return metres < 1000 ? '$metres m' : '${(m / 1000).round()} km';
}

/// Keeps [share] from [sender] unless it's kept already ([known], or one
/// of the same name and line), and with [follow] follows it, saying so.
/// [from] is the card or the preview over it, which may outlive the card: a
/// busy chat scrolls it away.
Future<void> _saveShare(
  BuildContext from,
  TrexShare share,
  String sender, {
  Trex? known,
  bool follow = false,
}) async {
  final l10n = from.l10n;
  final navigator = Navigator.of(from);
  final messenger = ScaffoldMessenger.of(from);
  final store = from.read<TrexStore>();
  final name = share.name.isEmpty ? l10n.trex_title : share.name;
  final kept = known ?? store.findSame(name, share.line);
  final saved =
      kept ??
      await store.addLine(
        name,
        share.line,
        share.waypoints,
        source: TrexSource.radio,
        sourceText: l10n.trex_fromSender(sender),
      );
  if (follow && saved != null) await store.follow(saved.id);
  void say(String text, {SnackBarAction? action}) => messenger.showSnackBar(
    SnackBar(
      content: GestureDetector(
        onTap: messenger.hideCurrentSnackBar,
        child: Text(text),
      ),
      action: action,
      duration: Duration(seconds: action == null ? 4 : 6),
      persist: false,
    ),
  );
  if (kept != null) {
    say(l10n.trex_followingName(kept.name));
    return;
  }
  // Open goes where the card's Open does: the map, under the Trex's sheet.
  say(
    l10n.trex_savedAs(saved?.name ?? name),
    action: saved == null
        ? null
        : SnackBarAction(
            label: l10n.trex_open,
            onPressed: () =>
                MapScreen.show(navigator.context, MapFocusTrex(saved.id)),
          ),
  );
}

/// Trex in a chat's attach tray: pick one of yours and share it on
/// [channel], a private or hashtag one ([TrexMesh.canShareOn]).
Future<void> shareTrexOn(BuildContext context, Channel channel) async {
  final l10n = context.l10n;
  final all = context.read<TrexStore>().all;
  if (all.isEmpty) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_empty));
    return;
  }
  final units = context.read<AppSettingsService>().settings.unitSystem;
  final t = await showModalBottomSheet<Trex>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (c) => ListView(
      shrinkWrap: true,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            l10n.trex_pickToShare,
            style: Theme.of(c).textTheme.titleLarge,
          ),
        ),
        for (final t in all)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(t.colour),
              child: const Icon(trexIcon, color: Colors.white),
            ),
            title: Text(t.name),
            subtitle: Text(GeoFormat.distanceText(t.lengthM, units)),
            onTap: () => Navigator.pop(c, t),
          ),
      ],
    ),
  );
  if (t != null && context.mounted) {
    await shareTrex(context, t, channel: channel);
  }
}

/// Set once the sender ticks "Don't show this again" under the hashtag
/// channel warning.
const _hashtagWarnedKey = 'trex_hashtag_channel_explained';

/// Share in a Trex's sheet: pick a channel (unless [channel] is given),
/// see what it takes, and send. Trex go on private and hashtag channels,
/// never Public; on a hashtag channel the sender reads first that anyone
/// can join it.
Future<void> shareTrex(BuildContext context, Trex t, {Channel? channel}) async {
  final l10n = context.l10n;
  final mesh = context.read<TrexMesh?>();
  final connector = mesh?.connector;
  if (mesh == null || connector == null || !connector.isConnected) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_notConnected));
    return;
  }
  if (!mesh.radioSupported) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_radioTooOld));
    return;
  }
  // Private channels first, then hashtag ones, each in the radio's order.
  final channels = [
    for (final open in [false, true])
      for (final c in connector.channels)
        if (TrexMesh.canShareOn(c) && isOpenChannel(c) == open) c,
  ];
  if (channels.isEmpty) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_noChannel));
    return;
  }
  final picked =
      channel ??
      await showModalBottomSheet<Channel>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (c) => ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.trex_shareOn,
                style: Theme.of(c).textTheme.titleLarge,
              ),
            ),
            for (final ch in channels)
              ListTile(
                leading: Icon(ch.kind.icon),
                title: Text(ch.displayName),
                onTap: () => Navigator.pop(c, ch),
              ),
          ],
        ),
      );
  if (picked == null || !context.mounted) return;
  final blocked =
      PhotoStore.instance.waitsLifted ||
          connector.isNearbyOnlyChannel(picked.index)
      ? null
      : photoSendBlocked(
          freqKhz: connector.currentFreqHz,
          last: photoLastSentViaRepeaters(connector.selfPublicKeyHex),
          now: DateTime.now(),
        );
  if (blocked != null) {
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.trex_waitTitle),
        content: Text(l10n.trex_waitText(blocked.minutes)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(c),
            child: Text(l10n.common_ok),
          ),
        ],
      ),
    );
    return;
  }
  final bodies = TrexMesh.bodiesFor(t);
  final warn =
      isOpenChannel(picked) &&
      !(PrefsManager.instance.getBool(_hashtagWarnedKey) ?? false);
  var dontShowAgain = false;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setDialogState) => AlertDialog(
        icon: const Icon(trexIcon, size: 32),
        title: Text(l10n.trex_shareTitle(t.name, picked.displayName)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                [
                  l10n.trex_shareText(bodies.packets),
                  if (bodies.waypointsLeftOut > 0)
                    l10n.trex_shareWaypointsLeftOut(bodies.waypointsLeftOut),
                  if (warn) l10n.trex_shareHashtagChannel(picked.displayName),
                ].join('\n\n'),
              ),
              if (warn)
                CheckboxListTile(
                  title: Text(l10n.photo_dontShowAgain),
                  value: dontShowAgain,
                  onChanged: (v) =>
                      setDialogState(() => dontShowAgain = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.trex_share),
          ),
        ],
      ),
    ),
  );
  if (ok == true && dontShowAgain) {
    await PrefsManager.instance.setBool(_hashtagWarnedKey, true);
  }
  if (ok == true) await mesh.send(picked, t);
}

/// The Trex coming in on [channelIndex], each a slim bar above the
/// composer: who from, how many parts are here, and for one with parts
/// lost, Ask for the rest, as a photo's strip has it ([DtpAsk]). One that
/// didn't all arrive in its time says so, and can be put away.
class TrexReceivingStrip extends StatelessWidget {
  const TrexReceivingStrip({super.key, required this.channelIndex});

  final int channelIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final mesh = context.read<TrexMesh?>();
    return ValueListenableBuilder(
      valueListenable: TrexMesh.receiving,
      builder: (context, incoming, _) {
        final here = [
          for (final i in incoming)
            if (i.key.channelIndex == channelIndex) i,
        ];
        if (here.isEmpty || mesh == null) return const SizedBox.shrink();
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final i in here)
              Material(
                color: theme.colorScheme.surfaceContainerHigh,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          value: i.received / i.total,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: i.incompleteSince == null
                                ? l10n.trex_incoming(
                                    i.senderName,
                                    i.received,
                                    i.total,
                                  )
                                : l10n.trex_incomingLost(
                                    i.senderName,
                                    i.received,
                                    i.total,
                                  ),
                            children: [
                              if (i.lost > 0 && i.incompleteSince == null)
                                TextSpan(
                                  text:
                                      ' · ${l10n.photo_receivingLost(i.lost)}',
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      DtpAsk(
                        canAsk: i.canAsk,
                        askableAt: i.askableAt,
                        asking: i.asking,
                        othersAsked: i.othersAsked,
                        asked: i.asked,
                        onAsk: () => mesh.askForRest(i),
                      ),
                      if (i.incompleteSince != null)
                        IconButton(
                          tooltip: l10n.common_close,
                          icon: const Icon(Icons.close),
                          onPressed: () => mesh.dismiss(i),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
