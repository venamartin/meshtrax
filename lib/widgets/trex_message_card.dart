import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxtrex/traxtrex.dart';

import '../helpers/geo_format.dart';
import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../models/trex.dart';
import '../screens/trex_screen.dart';
import '../services/app_settings_service.dart';
import '../services/photo_rules.dart' show isOpenChannel;
import '../services/trex_mesh.dart';
import '../services/trex_store.dart';

/// A Trex shared in a chat (docs/technical/trex-plan.md, R5): a picture of
/// its line, its name, length and waypoints, how its packets are going
/// while it's sent, and Save for one that came in.
class TrexMessageCard extends StatefulWidget {
  const TrexMessageCard({
    super.key,
    required this.messageId,
    required this.senderName,
    required this.isOutgoing,
  });

  final String messageId;
  final String senderName;
  final bool isOutgoing;

  @override
  State<TrexMessageCard> createState() => _TrexMessageCardState();
}

class _TrexMessageCardState extends State<TrexMessageCard> {
  late final Future<TrexShare?> _share = context.read<TrexMesh>().shares.load(
    widget.messageId,
  );
  var _saved = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    return FutureBuilder<TrexShare?>(
      future: _share,
      builder: (context, snap) {
        final share = snap.data;
        if (snap.connectionState != ConnectionState.done) {
          return const SizedBox(height: 72);
        }
        if (share == null) return Text(l10n.trex_cantRead);
        final colour = Color(trexColours[share.shareId % trexColours.length]);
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
                    painter: TrexLinePainter(share.line, colour),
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
                      Text(
                        [
                          GeoFormat.distanceText(share.line.lengthM, units),
                          if (share.waypoints.isNotEmpty)
                            l10n.trex_waypointCount(share.waypoints.length),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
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
                if (s == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    s.failed
                        ? l10n.trex_notSent
                        : l10n.trex_sendingPacket(s.packet, s.packets),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: s.failed
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
            if (!widget.isOutgoing) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                onPressed: _saved ? null : () => _save(share),
                icon: Icon(_saved ? Icons.check : Icons.save_alt, size: 18),
                label: Text(_saved ? l10n.trex_saved : l10n.common_save),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _save(TrexShare share) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final saved = await context.read<TrexStore>().addLine(
      share.name.isEmpty ? l10n.trex_title : share.name,
      share.line,
      share.waypoints,
      source: TrexSource.radio,
      sourceText: l10n.trex_fromSender(widget.senderName),
    );
    if (!mounted) return;
    setState(() => _saved = true);
    showDismissibleSnackBar(
      context,
      content: Text(l10n.trex_savedAs(saved?.name ?? share.name)),
      action: SnackBarAction(
        label: l10n.trex_open,
        onPressed: () => navigator.push(
          MaterialPageRoute<void>(builder: (_) => const TrexScreen()),
        ),
      ),
    );
  }
}

/// Share in a Trex's sheet: pick a private channel, see what it takes, and
/// send. Trex go on private channels only, not Public or hashtag ones.
Future<void> shareTrex(BuildContext context, Trex t) async {
  final l10n = context.l10n;
  final mesh = context.read<TrexMesh?>();
  final connector = mesh?.connector;
  if (mesh == null || connector == null || !connector.isConnected) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_notConnected));
    return;
  }
  final channels = [
    for (final c in connector.channels)
      if (!c.isEmpty && !isOpenChannel(c)) c,
  ];
  if (channels.isEmpty) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_noPrivateChannel));
    return;
  }
  final channel = await showModalBottomSheet<Channel>(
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
            leading: const Icon(Icons.forum_outlined),
            title: Text(ch.displayName),
            onTap: () => Navigator.pop(c, ch),
          ),
      ],
    ),
  );
  if (channel == null || !context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      icon: const Icon(Icons.route, size: 32),
      title: Text(l10n.trex_shareTitle(t.name, channel.displayName)),
      content: Text(l10n.trex_shareText(TrexMesh.packetsFor(t))),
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
  );
  if (ok == true) await mesh.send(channel, t);
}
