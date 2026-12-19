import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../models/channel_message.dart';
import '../services/photo_mesh.dart';
import 'dtp_ask.dart';

/// The photos coming in on [channel], above its message box: how many of
/// their packets came, and for one with lost packets, a button that asks its
/// sender for them ([PhotoAsk]). One the chat has said is incomplete is no
/// longer coming in: its own line asks ([PhotoIncompleteCard]).
class PhotoReceivingStrip extends StatelessWidget {
  const PhotoReceivingStrip({super.key, required this.channel});

  final Channel channel;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<PhotoReceiving>>(
      valueListenable: PhotoMesh.receiving,
      builder: (context, receiving, _) {
        final here = [
          for (final r in receiving)
            if (r.key.channelIndex == channel.index &&
                r.incompleteSince == null)
              r,
        ];
        if (here.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          child: Material(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [for (final r in here) _line(context, r)],
            ),
          ),
        );
      },
    );
  }

  Widget _line(BuildContext context, PhotoReceiving r) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final grey = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 36,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: r.total == 0 ? null : r.received / r.total,
                  strokeWidth: 3,
                  backgroundColor: colors.surfaceContainerHighest,
                ),
                Icon(
                  Icons.photo_camera_outlined,
                  size: 18,
                  color: colors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  r.senderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    text: l10n.photo_receivingFacts(
                      PhotoMesh.idText(r.key.imgId),
                      r.received,
                      r.total,
                    ),
                    children: [
                      if (r.lost > 0)
                        TextSpan(
                          text: ' · ${l10n.photo_receivingLost(r.lost)}',
                          style: TextStyle(color: colors.error),
                        ),
                    ],
                  ),
                  style: grey,
                ),
              ],
            ),
          ),
          PhotoAsk(photo: r),
          PhotoCancel(photo: r),
        ],
      ),
    );
  }
}

/// Ask for the rest of [photo], a photo with lost packets
/// ([PhotoMesh.askForRest]); once asked, what became of the ask. Nothing
/// when there is nothing to ask for.
class PhotoAsk extends StatelessWidget {
  const PhotoAsk({super.key, required this.photo});

  final PhotoReceiving photo;

  @override
  Widget build(BuildContext context) => DtpAsk(
    canAsk: photo.canAsk,
    askableAt: photo.askableAt,
    asking: photo.asking,
    othersAsked: photo.othersAsked,
    asked: photo.asked,
    onAsk: () =>
        PhotoMesh.of(context.read<MeshCoreConnector>()).askForRest(photo.key),
  );
}

/// Cancels [photo], coming in or incomplete ([PhotoMesh.cancel]).
class PhotoCancel extends StatelessWidget {
  const PhotoCancel({super.key, required this.photo});

  final PhotoReceiving photo;

  @override
  Widget build(BuildContext context) => DtpCancel(
    onCancel: () =>
        PhotoMesh.of(context.read<MeshCoreConnector>()).cancel(photo),
  );
}

/// The chat line of a photo that came incomplete ([message]), as a card in
/// the look of the strip above the message box: how much came, around the
/// camera; "Photo incomplete" over its id and packets; and Ask for the rest
/// ([PhotoAsk]) with the X that cancels it ([PhotoCancel]). Once this phone no longer keeps what came, the line as it
/// was written, without the camera it starts with.
class PhotoIncompleteCard extends StatelessWidget {
  const PhotoIncompleteCard({super.key, required this.message});

  final ChannelMessage message;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<PhotoReceiving>>(
      valueListenable: PhotoMesh.receiving,
      builder: (context, receiving, _) {
        final photo = PhotoMesh.incompleteOf(message, receiving);
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final icon = Icon(
          Icons.photo_camera_outlined,
          size: 20,
          color: colors.primary,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 40,
                  child: photo == null
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            shape: BoxShape.circle,
                          ),
                          child: icon,
                        )
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: photo.total == 0
                                  ? 0
                                  : photo.received / photo.total,
                              strokeWidth: 3,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                            icon,
                          ],
                        ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        photo == null
                            ? message.text.replaceFirst(RegExp(r'^📷\s*'), '')
                            : l10n.photo_incompleteTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (photo != null)
                        Text(
                          l10n.photo_receivingFacts(
                            PhotoMesh.idText(photo.key.imgId),
                            photo.received,
                            photo.total,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (photo != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PhotoAsk(photo: photo),
                    PhotoCancel(photo: photo),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
