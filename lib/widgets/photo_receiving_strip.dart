import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../services/photo_mesh.dart';

/// The photos coming in on [channel], above its message box: how many of
/// their packets came, and for one with lost packets, a button that asks its
/// sender for them ([PhotoMesh.askForRest]).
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
            if (r.key.channelIndex == channel.index) r,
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
          if (r.canAsk)
            FilledButton.tonal(
              onPressed: () => _ask(context, r),
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              child: Text(l10n.photo_askForRest),
            )
          else if (r.asking || r.othersAsked || r.asked > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                r.asking
                    ? l10n.photo_asking
                    : r.othersAsked
                    ? l10n.photo_othersAsked
                    : l10n.photo_askedFor(r.asked),
                style: grey,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _ask(BuildContext context, PhotoReceiving r) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.photo_askFailed;
    final mesh = PhotoMesh.of(context.read<MeshCoreConnector>());
    if (!await mesh.askForRest(r.key)) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
