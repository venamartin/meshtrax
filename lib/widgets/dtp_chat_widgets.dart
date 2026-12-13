import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../services/dtp_chat.dart';
import '../services/photo_rules.dart'
    show photoLastSentViaRepeaters, photoSendBlocked;
import '../services/photo_store.dart';
import 'dtp_ask.dart';

/// Whether one of mine through repeaters on [channel] (a TREX, a voice note)
/// must wait after this radio's last photo, TREX or note: on MeshCore
/// frequencies they share the air (photo_rules.dart). When it must, a
/// dialog says so with [title] and [text] of the minutes left. Zero hop and
/// "Emergency: no wait between photos" never wait.
Future<bool> mustWaitForRepeaters(
  BuildContext context,
  MeshCoreConnector connector,
  Channel channel, {
  required String title,
  required String Function(int minutes) text,
}) async {
  final blocked =
      PhotoStore.instance.waitsLifted ||
          connector.isNearbyOnlyChannel(channel.index)
      ? null
      : photoSendBlocked(
          freqKhz: connector.currentFreqHz,
          last: photoLastSentViaRepeaters(connector.selfPublicKeyHex),
          now: DateTime.now(),
        );
  if (blocked == null) return false;
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Text(text(blocked.minutes)),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(c),
          child: Text(context.l10n.common_ok),
        ),
      ],
    ),
  );
  return true;
}

/// What comes in on [channelIndex] of one kind shared in chats (TREX, voice
/// notes; [DtpChat]), each a slim bar above the composer: who from, how many
/// packets are here ([text], or [lostText] once its time ran out), and for
/// one with packets lost, Ask for the rest, as a photo's strip has it
/// ([DtpAsk]). One that didn't all arrive in its time says so, and can be
/// put away.
class DtpReceivingStrip extends StatelessWidget {
  const DtpReceivingStrip({
    super.key,
    required this.channelIndex,
    required this.incoming,
    required this.text,
    required this.lostText,
    required this.onAsk,
    required this.onDismiss,
  });

  final int channelIndex;
  final ValueListenable<List<DtpChatIncoming>> incoming;
  final String Function(DtpChatIncoming i) text;
  final String Function(DtpChatIncoming i) lostText;
  final Future<bool> Function(DtpChatIncoming i) onAsk;
  final void Function(DtpChatIncoming i) onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: incoming,
      builder: (context, all, _) {
        final here = [
          for (final i in all)
            if (i.key.channelIndex == channelIndex) i,
        ];
        if (here.isEmpty) return const SizedBox.shrink();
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
                                ? text(i)
                                : lostText(i),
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
                        onAsk: () => onAsk(i),
                      ),
                      if (i.incompleteSince != null)
                        IconButton(
                          tooltip: l10n.common_close,
                          icon: const Icon(Icons.close),
                          onPressed: () => onDismiss(i),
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

/// Under one of mine being sent (a TREX, a voice note; [DtpChat]): waiting
/// its turn, "Packet 2 of 5" ("(repair)" on the last), or not sent and why, with Send again while its
/// packets are still kept. Nothing once it has gone.
class DtpSendLine extends StatelessWidget {
  const DtpSendLine({
    super.key,
    required this.messageId,
    required this.sending,
    required this.canSendAgain,
    required this.onSendAgain,
    this.gone = const SizedBox.shrink(),
  });

  final String messageId;
  final ValueListenable<Map<String, DtpSendState>> sending;
  final bool Function() canSendAgain;
  final VoidCallback onSendAgain;

  /// Shown in its place once it has gone, or for one that came in.
  final Widget gone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: sending,
      builder: (context, all, _) {
        final s = all[messageId];
        if (s == null) return gone;
        final text = Text(
          s.waiting
              ? l10n.photo_waitingToSend
              // the last is always the repair packet ([DtpChat.send])
              : !s.failed && s.packet == s.packets
              ? l10n.photo_sendingRepairPacket(s.packet, s.packets)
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
          child: s.failed && canSendAgain()
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    text,
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: onSendAgain,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: Text(l10n.trex_sendAgain),
                    ),
                  ],
                )
              : text,
        );
      },
    );
  }
}
