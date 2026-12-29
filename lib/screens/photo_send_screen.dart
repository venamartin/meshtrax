import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:traxmap/traxmap.dart';
import 'package:traxpix/traxpix.dart';
import 'package:traxpix_litert/traxpix_litert.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/utf8_length_limiter.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../models/channel.dart';
import '../storage/prefs_manager.dart';
import '../services/photo_mesh.dart';
import '../services/photo_rules.dart';
import '../services/photo_store.dart';
import '../widgets/experimental_title.dart';
import '../widgets/photo_ai_mark.dart';
import '../widgets/photo_footprint_mark.dart';
import '../widgets/photo_message_card.dart'
    show PhotoViewerScreen, photoPositionDistance;

enum _Step { pick, crop, working, ready, flagged, sending }

class PhotoSendScreen extends StatefulWidget {
  final Channel channel;

  /// Photos through repeaters still wait after the last one: this one goes
  /// zero hop, and the switch stays on.
  final bool zeroHopOnly;

  const PhotoSendScreen({
    super.key,
    required this.channel,
    this.zeroHopOnly = false,
  });

  /// Opens the photo screen for [channel]. Where the photo rules apply, a
  /// photo through repeaters waits after the last one by that photo's size
  /// ([photoSendBlocked]): while it does, the sender is told at once, before
  /// picking a photo, and can go on zero hop, which never waits.
  static Future<void> open(BuildContext context, Channel channel) async {
    final connector = context.read<MeshCoreConnector>();
    final blocked =
        PhotoStore.instance.waitsLifted ||
            connector.isNearbyOnlyChannel(channel.index)
        ? null
        : photoSendBlocked(
            freqKhz: connector.currentFreqHz,
            last: photoLastSentViaRepeaters(connector.selfPublicKeyHex),
            now: DateTime.now(),
          );
    if (blocked != null) {
      final l10n = context.l10n;
      final zeroHop = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.photo_waitTitle(blocked.minutes)),
          content: Text(l10n.photo_waitBody(blocked.packets, blocked.gap)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.common_close),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.photo_zeroHop),
            ),
          ],
        ),
      );
      if (zeroHop != true || !context.mounted) return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) =>
            PhotoSendScreen(channel: channel, zeroHopOnly: blocked != null),
      ),
    );
  }

  @override
  State<PhotoSendScreen> createState() => _PhotoSendScreenState();
}

class _PhotoSendScreenState extends State<PhotoSendScreen> {
  _Step _step = _Step.pick;
  ui.Image? _source;
  final _transform = TransformationController();
  double _viewport = 320;
  bool _centred = false;

  /// Fingers on the crop square. While any are down the page holds still,
  /// so a pinch or a drag there always moves the photo.
  int _cropFingers = 0;
  String _working = '';
  Uint8List? _bitstream;
  Uint8List? _previewPng;

  /// Of a Subject only preview: where its subject is, for the chat to frame.
  List<double>? _previewBox;
  String? _previewNote;
  String _sendStatus = '';
  final _tag = TextEditingController();

  /// Only to the radios in direct range; otherwise the photo goes the way the
  /// channel's messages go.
  bool _zeroHop = false;

  /// Faces are blurred before coding. On for each new photo.
  bool _blurFaces = true;

  /// Faces covered in the photo as coded, and whether in dark grey: the
  /// blurred photo didn't pass the check.
  int _faces = 0;
  bool _darkened = false;

  /// The radio's position goes with the photo. Off for each new photo.
  bool _includePosition = false;
  /// On until the sender turns it off (owner, 2026-12-03): in the owner's
  /// field log, 6 of the 17 photos that arrived whole were rebuilt from it.
  bool _repairPacket = PrefsManager.instance.getBool(_repairPacketKey) ?? true;

  /// The position's size in bytes, which is its accuracy.
  int _positionBytes = 5;

  /// Asked for fresh positions while the switch is on.
  MeshCoreConnector? _positionSource;

  /// What the sender tapped for Subject only or Auto crop, as x, y pairs
  /// from 0 to 1 over the photo, and its outline: 512 x 512 over the photo
  /// stretched to a square, as the tap model sees it.
  final List<double> _taps = [];
  Uint8List? _mask;

  /// The outline shown on the crop square: everything else shaded.
  ui.Image? _shade;

  /// Waiting for taps, and outlining the last one.
  bool _tapping = false;
  bool _outlining = false;

  /// Auto crop was pressed before anything was tapped: the first outline
  /// crops to it.
  bool _cropOnOutline = false;

  /// Only what was tapped goes, the rest black.
  bool _subjectOnly = false;

  /// The tap model's worker, kept while the sender taps, and the photo
  /// stretched to its square.
  ImageCodecSession? _tapSession;
  Uint8List? _stretched;

  /// The sender has read why photos on Public and hashtag channels ask a lot
  /// of the mesh, and asked not to see it again.
  static const _openChannelKey = 'photo_open_channel_explained';
  static const _repairPacketKey = 'photo_repair_packet';

  @override
  void dispose() {
    _transform.dispose();
    _source?.dispose();
    _shade?.dispose();
    unawaited(_tapSession?.dispose());
    _tag.dispose();
    _positionSource?.removeSelfPositionViewer();
    super.dispose();
  }

  bool get _canUseCamera => Platform.isIOS || Platform.isAndroid;

  Future<void> _pick(ImageSource source) async {
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 95,
      );
    } on PlatformException catch (e) {
      // The picker asks for the camera itself; this is the answer "no".
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.code == 'camera_access_denied'
                ? context.l10n.photo_cameraDenied
                : context.l10n.photo_pickFailed(e.message ?? e.code),
          ),
        ),
      );
      return;
    }
    if (file == null) return;
    final ui.FrameInfo frame;
    try {
      final codec = await ui.instantiateImageCodec(await file.readAsBytes());
      try {
        frame = await codec.getNextFrame();
      } finally {
        codec.dispose();
      }
    } on Object catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.photo_pickFailed('$e'))),
      );
      return;
    }
    if (!mounted) {
      frame.image.dispose();
      return;
    }
    setState(() {
      _source?.dispose();
      _source = frame.image;
      _centred = false;
      _transform.value = Matrix4.identity();
      _clearSubject();
      _subjectOnly = false;
      _tapping = false;
      _stretched = null;
      _step = _Step.crop;
    });
  }

  /// Scale that makes the photo's short side fill the square.
  double get _fit {
    final s = _source!;
    return _viewport / math.min(s.width, s.height);
  }

  /// The square in the crop view, in photo pixels. Once a subject is
  /// chosen it may run past the photo, where black fills in.
  PhotoSquare get _cropSquare {
    final inverse = Matrix4.inverted(_transform.value);
    final a = MatrixUtils.transformPoint(inverse, Offset.zero) / _fit;
    final b =
        MatrixUtils.transformPoint(inverse, Offset(_viewport, _viewport)) /
        _fit;
    return (left: a.dx, top: a.dy, side: b.dx - a.dx);
  }

  /// The crop scaled to 512x512 packed RGB, what the codec takes, black past
  /// the photo's edges.
  Future<Uint8List> _cropToRgb() async {
    final s = _source!;
    final sq = _cropSquare;
    final src = Rect.fromLTWH(sq.left, sq.top, sq.side, sq.side).intersect(
      Rect.fromLTWH(0, 0, s.width.toDouble(), s.height.toDouble()),
    );
    final k = 512 / sq.side;
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder)
      ..drawRect(
        const Rect.fromLTWH(0, 0, 512, 512),
        Paint()..color = const Color(0xFF000000),
      );
    if (!src.isEmpty) {
      c.drawImageRect(
        s,
        src,
        Rect.fromLTRB(
          (src.left - sq.left) * k,
          (src.top - sq.top) * k,
          (src.right - sq.left) * k,
          (src.bottom - sq.top) * k,
        ),
        Paint()..filterQuality = FilterQuality.high,
      );
    }
    return _toRgb(await recorder.endRecording().toImage(512, 512));
  }

  /// [image], 512 x 512, as packed RGB; [image] is disposed.
  static Future<Uint8List> _toRgb(ui.Image image) async {
    final rgba = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!
        .buffer
        .asUint8List();
    image.dispose();
    final rgb = Uint8List(512 * 512 * 3);
    for (var i = 0, j = 0; j < rgba.length; i += 3, j += 4) {
      rgb[i] = rgba[j];
      rgb[i + 1] = rgba[j + 1];
      rgb[i + 2] = rgba[j + 2];
    }
    return rgb;
  }

  /// The whole photo stretched to the tap model's 512 x 512 square.
  Future<Uint8List> _stretchedRgb() async {
    if (_stretched case final done?) return done;
    final s = _source!;
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      s,
      Rect.fromLTWH(0, 0, s.width.toDouble(), s.height.toDouble()),
      const Rect.fromLTWH(0, 0, 512, 512),
      Paint()..filterQuality = FilterQuality.medium,
    );
    return _stretched = await _toRgb(
      await recorder.endRecording().toImage(512, 512),
    );
  }

  /// Subject only on or off. It needs something tapped; the square stays
  /// where the sender put it.
  void _setSubjectOnly(bool on) {
    setState(() {
      _subjectOnly = on;
      if (on && _mask == null) _tapping = true;
    });
  }

  /// Auto crop: the square around what was tapped, or around the first thing
  /// tapped next.
  void _autoCrop() {
    setState(() {
      if (_mask == null) {
        _tapping = true;
        _cropOnOutline = true;
      } else {
        _frameSubject();
      }
    });
  }

  /// Forgets what was tapped; the square goes back to the photo's middle.
  void _clearSubject() {
    _taps.clear();
    _mask = null;
    _shade?.dispose();
    _shade = null;
    _centred = false;
    _cropOnOutline = false;
  }

  /// A tap on the photo at [local] (the crop view's photo coordinates):
  /// outlines what's there, joined with what was tapped before. Only Auto
  /// crop moves the square.
  Future<void> _onTap(Offset local) async {
    if (_outlining) return;
    final l10n = context.l10n;
    final s = _source!;
    final store = PhotoStore.instance;
    if (!await store.modelsReady()) {
      _say(l10n.photo_modelMissing);
      return;
    }
    final x = (local.dx / (s.width * _fit)).clamp(0.0, 1.0);
    final y = (local.dy / (s.height * _fit)).clamp(0.0, 1.0);
    setState(() => _outlining = true);
    try {
      var session = _tapSession;
      if (session == null) {
        final spawned = await ImageCodecSession.spawn(
          await store.sendingBundle(),
        );
        // Spawning takes seconds: the screen may have closed, or moved on.
        if (!mounted || _step != _Step.crop) {
          unawaited(spawned.dispose());
          if (mounted) setState(() => _outlining = false);
          return;
        }
        session = _tapSession = spawned;
      }
      final taps = [..._taps, x, y];
      final mask = await session.segment(await _stretchedRgb(), taps);
      if (!mounted) return;
      if (subjectSquare(mask, 512, s.width, s.height) == null) {
        setState(() => _outlining = false);
        _say(l10n.photo_nothingThere);
        return;
      }
      final shade = await _shadeOf(mask);
      if (!mounted) {
        shade.dispose();
        return;
      }
      setState(() {
        _taps
          ..clear()
          ..addAll(taps);
        _mask = mask;
        _shade?.dispose();
        _shade = shade;
        _outlining = false;
        if (_cropOnOutline) {
          _cropOnOutline = false;
          _frameSubject();
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _outlining = false);
      _say(l10n.photo_prepareFailed('$e'));
    }
  }

  /// Black over everything outside [mask], as an image to lay over the photo.
  static Future<ui.Image> _shadeOf(Uint8List mask) {
    final rgba = Uint8List(512 * 512 * 4);
    for (var i = 0; i < mask.length; i++) {
      rgba[i * 4 + 3] = ((255 - mask[i]) * 0.75).round();
    }
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      512,
      512,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    return done.future;
  }

  /// Puts the square around what was tapped.
  void _frameSubject() {
    final s = _source!;
    final sq = subjectSquare(_mask!, 512, s.width, s.height);
    if (sq == null) return;
    final k = _viewport / (sq.side * _fit);
    _centred = true;
    _transform.value = Matrix4.identity()
      ..translateByDouble(-sq.left * _fit * k, -sq.top * _fit * k, 0, 1)
      ..scaleByDouble(k, k, 1, 1);
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// What's coded: the crop, with everything outside the outline black for
  /// Subject only.
  Uint8List _composed(Uint8List rgb) {
    final mask = _mask;
    if (!_subjectOnly || mask == null) return rgb;
    final s = _source!;
    return blackOutside(
      rgb,
      cropMask(mask, 512, s.width, s.height, _cropSquare),
    );
  }

  bool get _sendsSubjectOnly => _subjectOnly && _mask != null;

  Future<void> _preview() async {
    final l10n = context.l10n;
    setState(() {
      _step = _Step.working;
      _working = l10n.photo_checkingAndCoding;
      _previewPng = null;
      _previewBox = null;
      _previewNote = null;
    });
    final store = PhotoStore.instance;
    if (!await store.modelsReady()) {
      _fail(l10n.photo_modelMissing);
      return;
    }
    ImageCodecSession? codec;
    try {
      final rgb = _composed(await _cropToRgb());
      // Its models leave memory before the photo model's come in.
      await _tapSession?.dispose();
      _tapSession = null;
      codec = await ImageCodecSession.spawn(await store.sendingBundle());
      final cover = _blurFaces ? FaceCover.blur : FaceCover.none;
      var sent = await codec.encode(rgb, faces: cover);
      var bitstream = sent.bitstream;
      if (bitstream == null) {
        setState(() => _step = _Step.flagged);
        return;
      }
      _bitstream = bitstream;
      _faces = sent.faces;
      _darkened = false;
      // What the receivers will see: rebuilt and checked here first.
      var room = imageCodecHasRoomToRebuild();
      if (!room) {
        releaseMapMemory();
        await Future<void>.delayed(const Duration(seconds: 1));
        room = imageCodecHasRoomToRebuild();
      }
      if (!room) {
        // No rebuild to check here, so the original takes the sender's margin.
        if (store.bundle.safetyRule.flags(sent.scores, forSender: true)) {
          setState(() => _step = _Step.flagged);
          return;
        }
        _previewNote = l10n.photo_previewNoMemory;
      } else {
        setState(() => _working = l10n.photo_rebuildingPreview);
        var rebuilt = await codec.rebuild(bitstream, forSender: true);
        if (rebuilt.flagged && cover == FaceCover.blur && sent.faces > 0) {
          // A blurred face can still be rebuilt as something it isn't: the
          // faces go under dark grey instead.
          sent = await codec.encode(rgb, faces: FaceCover.dark);
          bitstream = sent.bitstream;
          if (bitstream == null) {
            setState(() => _step = _Step.flagged);
            return;
          }
          _bitstream = bitstream;
          _darkened = true;
          rebuilt = await codec.rebuild(bitstream, forSender: true);
        }
        if (rebuilt.flagged) {
          setState(() => _step = _Step.flagged);
          return;
        }
        _previewPng = await rgbToPng(rebuilt.rgb!);
        _previewBox = _sendsSubjectOnly ? subjectBoxOf(rebuilt.rgb!) : null;
      }
      if (mounted) setState(() => _step = _Step.ready);
    } catch (e) {
      _fail(l10n.photo_prepareFailed('$e'));
    } finally {
      await codec?.dispose();
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    setState(() => _step = _Step.crop);
  }

  static String _secs(AppLocalizations l10n, Duration d) {
    final s = d.inMilliseconds / 1000.0;
    return l10n.photo_seconds(
      NumberFormat(s < 10 ? '0.0' : '0', l10n.localeName).format(s),
    );
  }

  /// What goes with the picture: the tag as typed and, when switched on, the
  /// radio's position at the chosen accuracy.
  PhotoExtras _extras(MeshCoreConnector connector) => PhotoExtras(
    subjectOnly: _sendsSubjectOnly,
    tag: _tag.text,
    position: _includePosition && connector.hasSelfPosition
        ? PhotoPosition.at(
            connector.selfLatitude!,
            connector.selfLongitude!,
            bytes: _positionBytes,
          )
        : null,
  );

  /// Packets the coded photo takes with its extras (Subject only's marker
  /// among them), and the repair packet when it's on.
  int _packets(MeshCoreConnector connector) =>
      imageDataChunkCount(
        photoPayload(_bitstream!, _extras(connector)).length,
      ) +
      (_repairPacket ? 1 : 0);

  /// The preview full screen, as receivers will have it: zoom, Enhance 4x.
  void _openPreview(MeshCoreConnector connector) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PhotoViewerScreen.preview(
        _previewPng!,
        tag: _extras(connector).sentTag,
        subjectOnly: _sendsSubjectOnly,
        subjectBox: _previewBox,
      ),
    ),
  );

  void _watchPosition(MeshCoreConnector connector, bool on) {
    _includePosition = on;
    if (on && _positionSource == null) {
      _positionSource = connector..addSelfPositionViewer();
    } else if (!on && _positionSource != null) {
      _positionSource!.removeSelfPositionViewer();
      _positionSource = null;
    }
  }

  /// A Nearby only channel sends every photo zero hop.
  bool _nearbyOnly(MeshCoreConnector connector) =>
      connector.isNearbyOnlyChannel(widget.channel.index);

  bool _goesZeroHop(MeshCoreConnector connector) =>
      _zeroHop || widget.zeroHopOnly || _nearbyOnly(connector);

  /// On a MeshCore frequency the sender confirms what the photo costs. On
  /// Public or a hashtag channel they first read why a photo there asks a lot
  /// of the mesh, until they say not to show it again.
  Future<bool> _confirmSend(MeshCoreConnector connector) async {
    final warning = photoWarningFor(widget.channel, connector.currentFreqHz);
    if (warning == PhotoWarning.none) return true;
    final l10n = context.l10n;
    final airtimeMs = connector.estimatePacketAirtimeMs;
    final onAir =
        Duration(milliseconds: airtimeMs(kPhotoPacketAirBytes)) *
        _packets(connector);
    final messages = photoTextMessages(onAir, airtimeMs);
    final open = warning == PhotoWarning.openChannel;
    if (open && !(PrefsManager.instance.getBool(_openChannelKey) ?? false)) {
      if (!await _explainOpenChannel(onAir, messages) || !mounted) {
        return false;
      }
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.photo_confirmTitle),
        content: Text(
          [
            l10n.photo_confirmAirtime(
              _packets(connector),
              _secs(l10n, onAir),
              messages,
            ),
            if (open)
              l10n.photo_confirmOpenChannel(widget.channel.displayNameIn(l10n)),
            _goesZeroHop(connector)
                ? l10n.photo_confirmZeroHop
                : l10n.photo_confirmFlood,
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.photo_send),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  /// Why a photo on Public or a hashtag channel asks a lot of the mesh, and
  /// what's better; "don't show again" persists.
  Future<bool> _explainOpenChannel(Duration onAir, int messages) async {
    final l10n = context.l10n;
    var dontShowAgain = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(
            l10n.photo_openChannelTitle(widget.channel.displayNameIn(l10n)),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in [
                  l10n.photo_openChannelNotEveryone,
                  l10n.photo_openChannelAirtime(_secs(l10n, onAir), messages),
                  l10n.photo_openChannelRepeaters,
                  l10n.photo_openChannelBetter,
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(line),
                  ),
                CheckboxListTile(
                  title: Text(l10n.photo_dontShowAgain),
                  value: dontShowAgain,
                  onChanged: (value) =>
                      setDialogState(() => dontShowAgain = value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.common_continue),
            ),
          ],
        ),
      ),
    );
    if (ok == true && dontShowAgain) {
      await PrefsManager.instance.setBool(_openChannelKey, true);
    }
    return ok == true;
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final connector = context.read<MeshCoreConnector>();
    if (!await _confirmSend(connector) || !mounted) return;
    final zeroHop = _goesZeroHop(connector);
    setState(() {
      _step = _Step.sending;
      _sendStatus = l10n.photo_sending;
    });
    try {
      await PhotoMesh.of(connector).sendPhoto(
        _bitstream!,
        widget.channel.index,
        tag: _tag.text,
        position: _extras(connector).position,
        subjectOnly: _sendsSubjectOnly,
        subjectBox: _previewBox,
        zeroHop: zeroHop,
        repairPacket: _repairPacket,
        previewPng: _previewPng,
      );
    } catch (e) {
      if (!mounted) return;
      final why = e is PhotoSendException ? e.text(l10n) : '$e';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.photo_notSent(why))));
      setState(() => _step = _Step.ready);
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ExperimentalTitle(
          Text(
            context.l10n.photo_sendTitle(
              widget.channel.displayNameIn(context.l10n),
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          physics: _step == _Step.crop && _cropFingers > 0
              ? const NeverScrollableScrollPhysics()
              : null,
          padding: const EdgeInsets.all(16),
          children: switch (_step) {
            _Step.pick => _pickView(context),
            _Step.crop => _cropView(context),
            _Step.working => [
              const SizedBox(height: 48),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 16),
              Text(_working, textAlign: TextAlign.center),
            ],
            _Step.flagged => [
              const SizedBox(height: 32),
              const Icon(Icons.block, size: 48),
              const SizedBox(height: 12),
              Text(
                context.l10n.photo_flaggedNotSent,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => setState(() => _step = _Step.pick),
                child: Text(context.l10n.photo_chooseAnother),
              ),
            ],
            _Step.ready || _Step.sending => _readyView(context),
          },
        ),
      ),
    );
  }

  List<Widget> _pickView(BuildContext context) => [
    Text(context.l10n.photo_squareIntro),
    const SizedBox(height: 16),
    if (_canUseCamera)
      FilledButton.icon(
        onPressed: () => _pick(ImageSource.camera),
        icon: const Icon(Icons.photo_camera),
        label: Text(context.l10n.photo_takePhoto),
      ),
    const SizedBox(height: 8),
    FilledButton.tonalIcon(
      onPressed: () => _pick(ImageSource.gallery),
      icon: const Icon(Icons.photo_library),
      label: Text(context.l10n.photo_choosePhoto),
    ),
  ];

  List<Widget> _cropView(BuildContext context) => [
    Text(
      !_tapping
          ? context.l10n.photo_cropHint
          : _outlining
          ? context.l10n.photo_outlining
          : context.l10n.photo_tapWhatMatters,
    ),
    const SizedBox(height: 12),
    LayoutBuilder(
      builder: (context, constraints) {
        _viewport = math.min(constraints.maxWidth, 420);
        final s = _source!;
        final w = s.width * _fit, h = s.height * _fit;
        if (!_centred) {
          _centred = true;
          _transform.value = Matrix4.translationValues(
            -(w - _viewport) / 2,
            -(h - _viewport) / 2,
            0,
          );
        }
        return Center(
          child: Listener(
            onPointerDown: (_) => setState(() => _cropFingers++),
            onPointerUp: (_) => setState(
              () => _cropFingers = math.max(0, _cropFingers - 1),
            ),
            onPointerCancel: (_) => setState(
              () => _cropFingers = math.max(0, _cropFingers - 1),
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
              child: ClipRect(
                child: SizedBox(
                  width: _viewport,
                  height: _viewport,
                  child: ColoredBox(
                    color: Colors.black,
                    child: InteractiveViewer(
                      transformationController: _transform,
                      constrained: false,
                      minScale: _mask == null ? 1 : 0.2,
                      maxScale: 8,
                      boundaryMargin: _mask == null
                          ? EdgeInsets.zero
                          : const EdgeInsets.all(double.infinity),
                      child: GestureDetector(
                        onTapUp: _tapping
                            ? (d) => unawaited(_onTap(d.localPosition))
                            : null,
                        child: SizedBox(
                          width: w,
                          height: h,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              RawImage(image: s, fit: BoxFit.fill),
                              if (_shade case final shade?)
                                Opacity(
                                  opacity: _subjectOnly ? 1 : 0.45,
                                  child: RawImage(
                                    image: shade,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
    const SizedBox(height: 8),
    Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        FilterChip(
          label: Text(context.l10n.photo_subjectOnly),
          selected: _subjectOnly,
          showCheckmark: false,
          visualDensity: VisualDensity.compact,
          onSelected: _setSubjectOnly,
        ),
        ActionChip(
          label: Text(context.l10n.photo_autoCrop),
          visualDensity: VisualDensity.compact,
          onPressed: _autoCrop,
        ),
        if (_mask != null)
          ActionChip(
            label: Text(context.l10n.photo_clearTaps),
            visualDensity: VisualDensity.compact,
            onPressed: () => setState(() {
              _clearSubject();
              _tapping = true;
            }),
          ),
      ],
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      secondary: const Icon(Icons.face_retouching_off),
      title: Text(context.l10n.photo_blurFaces),
      value: _blurFaces,
      onChanged: (on) => setState(() => _blurFaces = on),
    ),
    Row(
      children: [
        TextButton(
          onPressed: _outlining
              ? null
              : () => setState(() => _step = _Step.pick),
          child: Text(context.l10n.photo_chooseAnother),
        ),
        const Spacer(),
        // While a tap is outlined its model is loading or running: the photo
        // model waits for it to finish, and so does choosing another photo.
        FilledButton(
          onPressed: _outlining ? null : _preview,
          child: Text(context.l10n.photo_preview),
        ),
      ],
    ),
  ];

  List<Widget> _readyView(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final connector = context.watch<MeshCoreConnector>();
    final nearbyOnly = _nearbyOnly(connector);
    final zeroHop = _goesZeroHop(connector);
    final packets = _packets(connector);
    final airtimeMs = connector.estimatePacketAirtimeMs;
    final sendTime =
        photoGapFor(
              photoPayload(_bitstream!, _extras(connector)).length,
              zeroHop: zeroHop,
              repairPacket: _repairPacket,
              airtimeMs: airtimeMs,
              shared: photoRulesApply(connector.currentFreqHz),
            ) *
            (packets - 1) +
        Duration(milliseconds: airtimeMs(kPhotoPacketAirBytes));
    final sending = _step == _Step.sending;
    return [
      if (_previewPng != null) ...[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: GestureDetector(
              onTap: () => _openPreview(connector),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  children: [
                    Image.memory(_previewPng!, width: double.infinity),
                    const Positioned(left: 8, bottom: 6, child: PhotoAiMark()),
                    const Positioned.fill(child: PhotoFootprintMark()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
      if (_previewNote != null) Text(_previewNote!, style: quiet),
      if (_faces > 0)
        Text(
          _darkened
              ? l10n.photo_facesDarkened(_faces)
              : l10n.photo_facesBlurred(_faces),
          style: quiet,
        ),
      const SizedBox(height: 16),
      TextField(
        controller: _tag,
        enabled: !sending,
        maxLength: kPhotoTagMaxCharacters,
        inputFormatters: [
          Utf8LengthLimitingTextInputFormatter(kPhotoTagMaxBytes),
        ],
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.photo_tagTitle,
          border: const OutlineInputBorder(),
          isDense: true,
          counterText: '',
        ),
        onChanged: (_) => setState(() {}),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        secondary: const Icon(Icons.place_outlined),
        title: Text(l10n.photo_includePosition),
        subtitle: connector.hasSelfPosition
            ? null
            : Text(l10n.photo_noPosition),
        value: _includePosition && connector.hasSelfPosition,
        onChanged: sending || !connector.hasSelfPosition
            ? null
            : (on) => setState(() => _watchPosition(connector, on)),
      ),
      if (_includePosition && connector.hasSelfPosition)
        SegmentedButton<int>(
          segments: [
            for (final size in kPhotoPositionSizes)
              ButtonSegment(
                value: size,
                label: Text(photoPositionDistance(l10n, size)),
              ),
          ],
          selected: {_positionBytes},
          showSelectedIcon: false,
          onSelectionChanged: sending
              ? null
              : (s) => setState(() => _positionBytes = s.first),
        ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        secondary: const Icon(Icons.near_me_outlined),
        title: Text(l10n.photo_zeroHop),
        subtitle: nearbyOnly
            ? Text(l10n.photo_zeroHopNearbyOnly)
            : widget.zeroHopOnly
            ? Text(l10n.photo_zeroHopWaiting)
            : null,
        value: zeroHop,
        onChanged: sending || nearbyOnly || widget.zeroHopOnly
            ? null
            : (on) => setState(() => _zeroHop = on),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        secondary: const Icon(Icons.healing_outlined),
        title: Text(l10n.photo_repairPacket),
        value: _repairPacket,
        onChanged: sending
            ? null
            : (on) async {
                setState(() => _repairPacket = on);
                await PrefsManager.instance.setBool(_repairPacketKey, on);
              },
      ),
      Text(
        l10n.photo_sendFigures(packets, _secs(l10n, sendTime)),
        style: quiet,
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          if (!sending)
            TextButton.icon(
              onPressed: () => setState(() => _step = _Step.crop),
              icon: const Icon(Icons.crop, size: 18),
              label: Text(l10n.photo_changeCrop),
            ),
          const Spacer(),
          FilledButton.icon(
            onPressed: sending || !connector.isConnected ? null : _send,
            icon: const Icon(Icons.send),
            label: Text(sending ? _sendStatus : l10n.photo_send),
          ),
        ],
      ),
    ];
  }
}
