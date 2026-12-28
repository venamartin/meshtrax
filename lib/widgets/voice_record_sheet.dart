import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxvoice/traxvoice.dart' show VoiceMeta, voiceLength;
import 'package:traxvoice_litert/traxvoice_litert.dart' show VoiceProgress;

import '../helpers/snack_bar_builder.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../services/photo_rules.dart'
    show PhotoWarning, photoGapRepeaters, photoRulesApply, photoWarningFor;
import '../services/photo_store.dart';
import '../services/voice_mesh.dart';
import '../services/voice_model_downloads.dart';
import '../services/voice_player.dart';
import '../services/voice_recorder.dart';
import '../services/voice_settings.dart';
import 'dtp_chat_widgets.dart' show mustWaitForRepeaters;
import 'experimental_title.dart';
import 'thing_sheet.dart';
import 'voice_message_card.dart' show getVoiceNotes;
import 'voice_settings_section.dart' show VoiceSettingsSection;

/// The tray's Voice note: checks the radio, the voice model and the wait
/// between photos (voice notes share the air with photos and TREX), then
/// records one in [VoiceRecordSheet] and sends it on [channel].
Future<void> recordVoiceNote(BuildContext context, Channel channel) async {
  final l10n = context.l10n;
  final mesh = context.read<VoiceMesh?>();
  final connector = mesh?.connector;
  final models = VoiceModelDownloads.instance;
  if (mesh == null || connector == null || !connector.isConnected) {
    showDismissibleSnackBar(context, content: Text(l10n.voice_notConnected));
    return;
  }
  if (!mesh.radioSupported) {
    showDismissibleSnackBar(context, content: Text(l10n.voice_radioTooOld));
    return;
  }
  if (models == null) return;
  if (!models.installed || !VoiceSettings.instance.enabled) {
    await getVoiceNotes(context, models);
    return;
  }
  if (await mustWaitForRepeaters(
    context,
    connector,
    channel,
    title: l10n.voice_waitTitle,
    text: l10n.voice_waitText,
  )) {
    return;
  }
  if (!context.mounted) return;
  final zeroHop = connector.isNearbyOnlyChannel(channel.index);
  final freq = connector.currentFreqHz;
  final bodies = await showModalBottomSheet<List<Uint8List>>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => VoiceRecordSheet(
      channel: channel,
      dir: models.dir.path,
      maxPackets: VoiceMesh.maxPackets(freq),
      waits:
          photoRulesApply(freq) && !zeroHop && !PhotoStore.instance.waitsLifted,
      openChannel: photoWarningFor(channel, freq) == PhotoWarning.openChannel,
    ),
  );
  if (bodies == null || bodies.isEmpty) return;
  // the radio may have gone while the note was recorded
  if (await mesh.send(channel, bodies) == null && context.mounted) {
    showDismissibleSnackBar(
      context,
      content: Text(context.l10n.voice_notConnected),
    );
  }
}

enum _Step { starting, recording, finishing, ready, nothing, refused }

/// Records one voice note for [channel], as soon as it opens: what has been
/// kept and about how much more fits, until Stop or until the note is full.
/// Then Listen, Record again or Send, which closes it with the note's packet
/// bodies. Closing it any other way drops the recording.
class VoiceRecordSheet extends StatefulWidget {
  const VoiceRecordSheet({
    super.key,
    required this.channel,
    required this.dir,
    required this.maxPackets,
    this.waits = false,
    this.openChannel = false,
    this.recorder,
  });

  final Channel channel;

  /// The voice model's folder.
  final String dir;
  final int maxPackets;

  /// Through repeaters on a MeshCore frequency: the next photo, TREX or note
  /// waits after this one (photo_rules.dart).
  final bool waits;

  /// Public, or a hashtag channel anyone can join.
  final bool openChannel;

  /// A stand-in for tests.
  final VoiceRecorder? recorder;

  @override
  State<VoiceRecordSheet> createState() => _VoiceRecordSheetState();
}

class _VoiceRecordSheetState extends State<VoiceRecordSheet> {
  late final VoiceRecorder _recorder = widget.recorder ?? VoiceRecorder();
  var _step = _Step.starting;
  String? _why;
  bool _full = false;
  List<Uint8List> _bodies = const [];

  /// The codebooks the note was started at; it may end with fewer.
  int _asked = 4;

  /// The draft's id while it plays.
  late final String _draft = 'draft-${identityHashCode(this)}';

  @override
  void initState() {
    super.initState();
    _recorder.progress.addListener(_onProgress);
    unawaited(_start());
  }

  @override
  void dispose() {
    _recorder.progress.removeListener(_onProgress);
    if (VoicePlayer.shared.playing.value == _draft) {
      unawaited(VoicePlayer.shared.stop());
    }
    if (widget.recorder == null) {
      unawaited(_recorder.dispose());
    } else {
      unawaited(_recorder.cancel());
    }
    super.dispose();
  }

  void _onProgress() {
    if (_recorder.progress.value?.full ?? false) _full = true;
  }

  Future<void> _start() async {
    final settings = VoiceSettings.instance;
    setState(() {
      _step = _Step.starting;
      _full = false;
      _asked = settings.codebooks;
    });
    // a note playing would be recorded with it; its decoder, if still
    // loaded, holds Mimi's turn until it is done. The take keeps the phone's
    // audio the note had, so music it paused doesn't come back into the
    // microphone
    await VoicePlayer.shared.stop(forRecording: true);
    try {
      final refused = await _recorder.start(
        dir: widget.dir,
        codebooks: _asked,
        maxPackets: widget.maxPackets,
        filter: settings.noiseFilter,
      );
      if (!mounted) return;
      if (refused != null) {
        setState(() {
          _step = _Step.refused;
          _why = switch (refused) {
            VoiceRecordRefused.microphone => context.l10n.voice_noMicrophone,
            VoiceRecordRefused.memory => context.l10n.voice_noMemory,
          };
        });
        return;
      }
      final done = _recorder.done;
      if (done == null) return;
      setState(() => _step = _Step.recording);
      final bodies = await done;
      if (!mounted) return;
      setState(() {
        _bodies = bodies;
        _step = bodies.isEmpty ? _Step.nothing : _Step.ready;
      });
    } on Object catch (_) {
      if (!mounted) return;
      setState(() {
        _step = _Step.refused;
        _why = context.l10n.voice_failed;
      });
    }
  }

  Future<void> _stop() async {
    setState(() => _step = _Step.finishing);
    await _recorder.stop();
  }

  Future<void> _listen() async {
    final player = VoicePlayer.shared;
    if (player.playing.value == _draft) {
      await player.stop();
      return;
    }
    final refused = await player.play(_draft, _bodies, dir: widget.dir);
    if (refused != null && mounted) {
      showDismissibleSnackBar(
        context,
        content: Text(
          refused == VoicePlayRefused.memory
              ? context.l10n.voice_noMemory
              : context.l10n.voice_playFailed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final recording = _step == _Step.recording;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(
              color: recording ? scheme.error : scheme.primary,
              icon: recording ? Icons.mic : Icons.mic_none,
              name: l10n.voice_title,
              trailing: const ExperimentalTitle(SizedBox.shrink()),
              facts: [
                widget.channel.displayNameIn(l10n),
                switch (_step) {
                  _Step.starting => l10n.voice_starting,
                  _Step.recording => l10n.voice_recording,
                  _Step.finishing => l10n.voice_finishing,
                  _Step.ready => VoiceMesh.clock(voiceLength(_bodies)),
                  _Step.nothing || _Step.refused => '',
                },
              ].where((f) => f.isNotEmpty).toList(),
            ),
            const SizedBox(height: 16),
            ...switch (_step) {
              _Step.starting ||
              _Step.finishing => [const LinearProgressIndicator()],
              _Step.recording => [
                ValueListenableBuilder<VoiceProgress?>(
                  valueListenable: _recorder.progress,
                  builder: (context, p, _) {
                    final speech = p?.speech ?? Duration.zero;
                    final left = p?.left ?? Duration.zero;
                    final all = (speech + left).inMilliseconds;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.voice_recorded(
                            VoiceMesh.clock(speech),
                            VoiceMesh.clock(left),
                          ),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: all == 0 ? 0 : speech.inMilliseconds / all,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(l10n.voice_recordHint, style: quiet),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: _stop,
                  icon: const Icon(Icons.stop),
                  label: Text(l10n.voice_stop),
                ),
              ],
              _Step.ready => [
                Text(
                  l10n.voice_ready(
                    VoiceMesh.clock(voiceLength(_bodies)),
                    _bodies.length,
                  ),
                  style: theme.textTheme.titleMedium,
                ),
                if (_full) Text(l10n.voice_full, style: quiet),
                if (VoiceMeta.read(_bodies.first[0]).codebooks case final n
                    when n < _asked)
                  Text(
                    l10n.voice_droppedTo(
                      VoiceSettingsSection.qualityName(l10n, n),
                    ),
                    style: quiet,
                  ),
                if (widget.waits &&
                    photoGapRepeaters(_bodies.length + 1) > Duration.zero)
                  Text(
                    l10n.voice_waitAfter(
                      photoGapRepeaters(_bodies.length + 1).inMinutes,
                    ),
                    style: quiet,
                  ),
                if (widget.openChannel)
                  Text(
                    l10n.voice_openChannel(widget.channel.displayNameIn(l10n)),
                    style: quiet,
                  ),
                const SizedBox(height: 12),
                ValueListenableBuilder<String?>(
                  valueListenable: VoicePlayer.shared.playing,
                  builder: (context, playing, _) => Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => Navigator.pop(context, _bodies),
                        icon: const Icon(Icons.send),
                        label: Text(l10n.voice_send),
                      ),
                      OutlinedButton.icon(
                        onPressed: _listen,
                        icon: Icon(
                          playing == _draft ? Icons.stop : Icons.play_arrow,
                        ),
                        label: Text(
                          playing == _draft
                              ? l10n.voice_stop
                              : l10n.voice_listen,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _start,
                        icon: const Icon(Icons.replay),
                        label: Text(l10n.voice_again),
                      ),
                    ],
                  ),
                ),
              ],
              _Step.nothing || _Step.refused => [
                Text(
                  _step == _Step.nothing ? l10n.voice_nothingHeard : _why ?? '',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _start,
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.voice_again),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}
