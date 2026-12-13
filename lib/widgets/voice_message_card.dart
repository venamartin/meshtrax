import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxvoice/traxvoice.dart' show voiceLength;
import 'package:traxvoice_litert/traxvoice_litert.dart' show voiceNotePlayable;

import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../services/photo_mesh.dart' show photosSupported;
import '../services/voice_mesh.dart';
import '../services/voice_model_downloads.dart';
import '../services/voice_player.dart';
import '../services/voice_settings.dart';
import '../utils/format_bytes.dart';
import 'dtp_chat_widgets.dart';

/// Whether this phone can play voice notes: where photos run (LiteRT, and
/// memory enough), with the voice model's downloads followed.
bool get _canPlay => photosSupported && VoiceModelDownloads.instance != null;

/// Turns voice notes on, and downloads the voice model once the user said
/// yes to its size, as App settings, Messaging, Voice notes does.
Future<void> getVoiceNotes(
  BuildContext context,
  VoiceModelDownloads models,
) async {
  final settings = VoiceSettings.instance;
  if (models.installed) {
    settings.enabled = true;
    return;
  }
  final l10n = context.l10n;
  final size = formatBytes(VoiceModelDownloads.totalBytes);
  final wifiOnly = context
      .read<AppSettingsService>()
      .settings
      .mapDownloadsWifiOnly;
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.voice_getVoiceTitle),
      content: Text(
        wifiOnly
            ? '${l10n.voice_getVoiceBody(size)} ${l10n.photo_getPhotosWifi}'
            : l10n.voice_getVoiceBody(size),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.voice_downloadModel),
        ),
      ],
    ),
  );
  if (yes != true || !context.mounted) return;
  settings.enabled = true;
  await models.download(l10n);
}

/// Plays [bodies] as chat row [id], saying why when it can't.
Future<void> _play(
  BuildContext context,
  String id,
  List<Uint8List?> bodies,
) async {
  final player = VoicePlayer.shared;
  if (player.playing.value == id) {
    await player.stop();
    return;
  }
  final refused = await player.play(
    id,
    bodies,
    dir: VoiceModelDownloads.instance!.dir.path,
  );
  if (refused == null || !context.mounted) return;
  final l10n = context.l10n;
  showDismissibleSnackBar(
    context,
    content: Text(switch (refused) {
      VoicePlayRefused.newer => l10n.voice_newer,
      VoicePlayRefused.memory => l10n.voice_noMemory,
      VoicePlayRefused.failed => l10n.voice_playFailed,
    }),
  );
}

/// A voice note in a chat (docs/technical/voice-plan.md): Play, its length,
/// how far it has played, and for one that didn't all arrive how many
/// packets came. While one of mine is sent, where its packets are, as a
/// TREX's ([DtpSendLine]). A phone without the voice model offers it; Linux
/// and Windows only say to play it on a phone.
class VoiceMessageCard extends StatefulWidget {
  const VoiceMessageCard({
    super.key,
    required this.messageId,
    required this.senderName,
  });

  final String messageId;
  final String senderName;

  @override
  State<VoiceMessageCard> createState() => _VoiceMessageCardState();
}

class _VoiceMessageCardState extends State<VoiceMessageCard> {
  late final Future<List<Uint8List?>?> _note = context
      .read<VoiceMesh>()
      .notes
      .load(widget.messageId);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return FutureBuilder<List<Uint8List?>?>(
      future: _note,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const SizedBox(height: 48);
        }
        final bodies = snap.data;
        if (bodies == null || bodies.isEmpty) {
          return Text(l10n.voice_cantRead);
        }
        final have = bodies.whereType<Uint8List>().length;
        final facts = [
          VoiceMesh.clock(voiceLength(bodies)),
          if (have < bodies.length) l10n.voice_partial(have, bodies.length),
        ].join(' · ');
        // the button and the line under it follow the voice model and the
        // switch
        return ListenableBuilder(
          listenable: Listenable.merge([
            ?VoiceModelDownloads.instance,
            VoiceSettings.instance,
          ]),
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _button(context, bodies),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.voice_title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(facts, style: quiet),
                      ],
                    ),
                  ),
                ],
              ),
              _below(context, bodies, quiet),
              DtpSendLine(
                messageId: widget.messageId,
                sending: VoiceMesh.sending,
                canSendAgain: () =>
                    context.read<VoiceMesh>().canSendAgain(widget.messageId),
                onSendAgain: () =>
                    context.read<VoiceMesh>().sendAgain(widget.messageId),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Play or Stop; a microphone where the note can't be played here.
  Widget _button(BuildContext context, List<Uint8List?> bodies) {
    final models = VoiceModelDownloads.instance;
    final scheme = Theme.of(context).colorScheme;
    if (!_canPlay ||
        !voiceNotePlayable(bodies) ||
        !models!.installed ||
        !VoiceSettings.instance.enabled) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: scheme.surfaceContainerHighest,
        child: Icon(Icons.mic_none, color: scheme.onSurfaceVariant),
      );
    }
    final player = VoicePlayer.shared;
    return ValueListenableBuilder<String?>(
      valueListenable: player.playing,
      builder: (context, playing, _) {
        final mine = playing == widget.messageId;
        return IconButton.filledTonal(
          tooltip: mine ? context.l10n.voice_stop : context.l10n.voice_play,
          onPressed: () => _play(context, widget.messageId, bodies),
          icon: Icon(mine ? Icons.stop : Icons.play_arrow),
        );
      },
    );
  }

  /// Under the name: how far it has played, why it can't play here, or the
  /// voice model to get.
  Widget _below(
    BuildContext context,
    List<Uint8List?> bodies,
    TextStyle? quiet,
  ) {
    final l10n = context.l10n;
    if (!voiceNotePlayable(bodies)) {
      return _line(Text(l10n.voice_newer, style: quiet));
    }
    if (!_canPlay) return _line(Text(l10n.voice_playOnPhone, style: quiet));
    final models = VoiceModelDownloads.instance!;
    return Builder(
      builder: (context) {
        if (models.installed && VoiceSettings.instance.enabled) {
          return _progress(context, quiet);
        }
        final total = VoiceModelDownloads.totalBytes;
        if (models.active.isNotEmpty) {
          return _line(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: models.bytesDone / total),
                const SizedBox(height: 4),
                Text(
                  l10n.photo_modelProgress(
                    formatBytes(models.bytesDone),
                    formatBytes(total),
                  ),
                  style: quiet,
                ),
              ],
            ),
          );
        }
        return _line(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                models.installed
                    ? l10n.voice_offHint
                    : l10n.voice_getVoiceHint(formatBytes(total)),
                style: quiet,
              ),
              const SizedBox(height: 6),
              FilledButton.tonal(
                onPressed: () => getVoiceNotes(context, models),
                child: Text(l10n.voice_getVoice),
              ),
            ],
          ),
        );
      },
    );
  }

  /// While this note is decoded or plays: getting it ready, then how far.
  Widget _progress(BuildContext context, TextStyle? quiet) {
    final player = VoicePlayer.shared;
    return ValueListenableBuilder<String?>(
      valueListenable: player.playing,
      builder: (context, playing, _) {
        if (playing != widget.messageId) return const SizedBox.shrink();
        return ValueListenableBuilder<bool>(
          valueListenable: player.decoding,
          builder: (context, decoding, _) => decoding
              ? _line(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const LinearProgressIndicator(),
                      const SizedBox(height: 4),
                      Text(context.l10n.voice_preparing, style: quiet),
                    ],
                  ),
                )
              : StreamBuilder<Duration>(
                  stream: player.position,
                  builder: (context, at) {
                    final length = player.duration?.inMilliseconds ?? 0;
                    final done = at.data?.inMilliseconds ?? 0;
                    return _line(
                      LinearProgressIndicator(
                        value: length == 0 ? 0 : (done / length).clamp(0, 1),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  static Widget _line(Widget child) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: SizedBox(width: 220, child: child),
  );
}

/// The voice notes coming in on [channelIndex], each a slim bar above the
/// composer ([DtpReceivingStrip]). One that didn't all arrive in its time
/// can still play what came.
class VoiceReceivingStrip extends StatelessWidget {
  const VoiceReceivingStrip({super.key, required this.channelIndex});

  final int channelIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mesh = context.read<VoiceMesh?>();
    if (mesh == null) return const SizedBox.shrink();
    return DtpReceivingStrip(
      channelIndex: channelIndex,
      incoming: VoiceMesh.receiving,
      text: (i) => l10n.voice_incoming(i.senderName, i.received, i.total),
      lostText: (i) =>
          l10n.voice_incomingLost(i.senderName, i.received, i.total),
      onAsk: mesh.askForRest,
      onDismiss: mesh.dismiss,
      extra: (i) {
        final models = VoiceModelDownloads.instance;
        if (i.incompleteSince == null ||
            !_canPlay ||
            !models!.installed ||
            !VoiceSettings.instance.enabled) {
          return null;
        }
        final id = 'incoming-${i.key.senderPrefix}-${i.key.id}';
        return ValueListenableBuilder<String?>(
          valueListenable: VoicePlayer.shared.playing,
          builder: (context, playing, _) => IconButton(
            tooltip: playing == id ? l10n.voice_stop : l10n.voice_playWhatCame,
            icon: Icon(playing == id ? Icons.stop : Icons.play_arrow),
            onPressed: () => unawaited(_play(context, id, mesh.heard(i))),
          ),
        );
      },
    );
  }
}
