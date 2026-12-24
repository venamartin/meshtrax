import 'dart:io';

import 'package:flutter/services.dart' show PlatformException;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxtrex/traxtrex.dart' show TrailPoint, jpegGpsPosition;

import '../connector/meshcore_connector.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/geo_format.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/trex_icon.dart';
import '../l10n/l10n.dart';
import '../models/trex.dart';
import '../screens/trex_place_screen.dart';
import '../services/app_settings_service.dart';
import '../services/photo_save.dart';
import '../services/trex_photo_jpeg.dart';
import '../services/trex_store.dart';
import 'thing_sheet.dart';

/// A Trex photo's picture at [width] logical pixels, or, when it isn't on
/// this phone (a restored backup), a grey tile that says so, or
/// [placeholder].
class TrexPhotoImage extends StatelessWidget {
  const TrexPhotoImage(
    this.photo, {
    super.key,
    required this.width,
    this.fit = BoxFit.cover,
    this.small = true,
    this.placeholder,
  });

  final TrexPhoto photo;
  final double width;
  final BoxFit fit;

  /// A thumbnail: the missing picture is an icon only.
  final bool small;

  /// What shows when the picture isn't on this phone.
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final file = context.read<TrexStore>().photoFile(photo);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    Widget missing() =>
        placeholder ??
        ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Center(
            child: small
                ? Icon(
                    Icons.image_outlined,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  )
                : Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.no_photography_outlined, size: 48),
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.trex_photoMissing,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          context.l10n.trex_photoBringBack,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
          ),
        );
    if (file == null) return missing();
    return Image.file(
      file,
      fit: fit,
      cacheWidth: small ? (width * ratio).round() : null,
      errorBuilder: (_, _, _) => missing(),
    );
  }
}

/// How far along [t] photo [p] is, from the end it's followed from.
double _alongM(TrexStore store, Trex t, TrexPhoto p) =>
    store.active?.id == t.id && store.activeReversed
    ? t.lengthM - p.alongM
    : p.alongM;

/// A Trex's photos in its sheet: Add photo, then each as a thumbnail that
/// opens it, in the order they come from the end it's followed from; with
/// none yet, Add photo alone.
class TrexPhotoStrip extends StatelessWidget {
  const TrexPhotoStrip({super.key, required this.trex});

  final Trex trex;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final store = context.watch<TrexStore>();
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    final reversed = store.active?.id == trex.id && store.activeReversed;
    if (trex.photos.isEmpty) {
      return OutlinedButton.icon(
        onPressed: () => addTrexPhoto(context, trex),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: Text(l10n.trex_addPhoto),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.trex_photos, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        SizedBox(
          height: 88,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              SizedBox(
                width: 88,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => addTrexPhoto(context, trex),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_a_photo_outlined),
                      const SizedBox(height: 4),
                      Text(
                        l10n.trex_addPhoto,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
              for (final p in reversed ? trex.photos.reversed : trex.photos)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Semantics(
                    button: true,
                    label: l10n.trex_photoLabel(
                      p.caption.isEmpty ? l10n.trex_photoUntitled : p.caption,
                      GeoFormat.distanceText(_alongM(store, trex, p), units),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => openTrexPhoto(context, trex.id, p.id),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox.square(
                          dimension: 88,
                          child: TrexPhotoImage(p, width: 88),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A picture from the camera or the phone's photos, or null: asked for as
/// a JPEG of [trexPhotoMaxPx], which only a phone's picker gives.
typedef PickTrexPhoto = Future<XFile?> Function(ImageSource source);

Future<XFile?> _pickWithPicker(ImageSource source) => ImagePicker().pickImage(
  source: source,
  maxWidth: trexPhotoMaxPx.toDouble(),
  maxHeight: trexPhotoMaxPx.toDouble(),
  imageQuality: trexPhotoQuality,
);

/// Adds a photo to [trex]: taken now (and kept in the phone's photos too)
/// or picked from them, kept as a JPEG of [trexPhotoMaxPx] wherever it was
/// picked ([trexPhotoJpeg]), placed where it was taken when it says, where
/// the radio is, or at a point picked on the map, with a caption.
Future<void> addTrexPhoto(
  BuildContext context,
  Trex trex, {
  PickTrexPhoto pick = _pickWithPicker,
}) async {
  final l10n = context.l10n;
  final store = context.read<TrexStore>();
  final camera = Platform.isAndroid || Platform.isIOS;
  final source = camera
      ? await showModalBottomSheet<ImageSource>(
          context: context,
          showDragHandle: true,
          builder: (c) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(l10n.trex_takePhoto),
                  onTap: () => Navigator.pop(c, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(l10n.trex_fromPhotos),
                  onTap: () => Navigator.pop(c, ImageSource.gallery),
                ),
              ],
            ),
          ),
        )
      : ImageSource.gallery;
  if (source == null || !context.mounted) return;
  final XFile? file;
  try {
    file = await pick(source);
  } on PlatformException catch (e) {
    if (context.mounted) {
      showDismissibleSnackBar(
        context,
        content: Text(
          e.code == 'camera_access_denied'
              ? l10n.photo_cameraDenied
              : l10n.photo_pickFailed(e.message ?? e.code),
        ),
      );
    }
    return;
  }
  if (file == null || !context.mounted) return;
  final picked = await file.readAsBytes();
  // Taken here, the app's copy would be the only one.
  final saved = source == ImageSource.camera && await savePhotoPicture(picked);
  final jpeg = await trexPhotoJpeg(picked);
  if (!context.mounted) return;
  if (jpeg == null) {
    showDismissibleSnackBar(context, content: Text(l10n.trex_photoNotKept));
    return;
  }
  final connector = context.read<MeshCoreConnector?>();
  // Where the radio is, only when its GPS says so now: an old or typed-in
  // position isn't where the photo was taken.
  final here =
      connector != null &&
          connector.isConnected &&
          connector.gpsOn &&
          !connector.selfPositionMayBeOld &&
          connector.hasSelfPosition
      ? (lat: connector.selfLatitude!, lon: connector.selfLongitude!)
      : null;
  // From the file as picked: the kept picture is written again without
  // its place.
  final taken = jpegGpsPosition(picked);
  _Placed? place;
  TrailPoint? at;
  // Back from the map comes back to the question, not out.
  while (at == null) {
    place = await showDialog<_Placed>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PlaceDialog(
        trex: trex,
        taken: taken,
        here: here,
        fromCamera: source == ImageSource.camera,
        last: place,
      ),
    );
    if (place == null || !context.mounted) return;
    at =
        place.at ??
        await Navigator.of(context).push<TrailPoint>(
          MaterialPageRoute(builder: (_) => TrexPlaceScreen(trex: trex)),
        );
    if (!context.mounted) return;
  }
  final first = store.all.every((t) => t.photos.isEmpty);
  final added = await store.addPhoto(
    trex.id,
    jpeg,
    at,
    caption: place!.caption,
  );
  if (!context.mounted) return;
  showDismissibleSnackBar(
    context,
    content: Text(
      added == null
          ? l10n.trex_photoNotKept
          : [
              saved ? l10n.trex_photoAddedSaved : l10n.trex_photoAdded,
              // The first one: where its backup is.
              if (first) l10n.trex_photoBackupHint,
            ].join('\n'),
    ),
  );
}

/// Where a photo goes (null: pick it on the map) and its caption.
typedef _Placed = ({TrailPoint? at, String caption});

class _PlaceDialog extends StatefulWidget {
  const _PlaceDialog({
    required this.trex,
    required this.taken,
    required this.here,
    required this.fromCamera,
    this.last,
  });

  final Trex trex;
  final TrailPoint? taken;
  final TrailPoint? here;
  final bool fromCamera;

  /// What was answered before going to the map and back.
  final _Placed? last;

  @override
  State<_PlaceDialog> createState() => _PlaceDialogState();
}

enum _Where { taken, here, map }

class _PlaceDialogState extends State<_PlaceDialog> {
  late final _caption = TextEditingController(text: widget.last?.caption);
  // Where it says it was taken; just taken, where you are; picked from the
  // phone's photos without a place, it could be anywhere.
  late var _where = widget.last != null
      ? _Where.map
      : widget.taken != null
      ? _Where.taken
      : widget.fromCamera && widget.here != null
      ? _Where.here
      : _Where.map;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  String _against(TrailPoint p) {
    final units = context.read<AppSettingsService>().settings.unitSystem;
    final spot = widget.trex.line.nearest(p);
    return spot.offM > 100
        ? context.l10n.trex_offLine(GeoFormat.distanceText(spot.offM, units))
        : context.l10n.trex_alongTrex(
            GeoFormat.distanceText(spot.alongM, units),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget choice(_Where w, String title, String? subtitle) =>
        RadioListTile<_Where>(
          contentPadding: EdgeInsets.zero,
          value: w,
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle),
        );
    return AlertDialog(
      title: Text(l10n.trex_placePhotoTitle),
      content: SingleChildScrollView(
        child: RadioGroup<_Where>(
          groupValue: _where,
          onChanged: (w) => setState(() => _where = w ?? _where),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.taken case final t?)
                choice(_Where.taken, l10n.trex_placeTaken, _against(t)),
              if (widget.here case final h?)
                choice(_Where.here, l10n.trex_placeHere, _against(h)),
              choice(_Where.map, l10n.trex_placeOnMap, null),
              const SizedBox(height: 8),
              TextField(
                controller: _caption,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.trex_photoCaption),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop<_Placed>(context, (
            at: switch (_where) {
              _Where.taken => widget.taken,
              _Where.here => widget.here,
              _Where.map => null,
            },
            caption: _caption.text,
          )),
          child: Text(_where == _Where.map ? l10n.trex_next : l10n.trex_add),
        ),
      ],
    );
  }
}

/// A Trex photo tapped on the map: its picture, how far along the Trex,
/// and Open photo (whole, to zoom and change) or Open the Trex.
class TrexPhotoSheet extends StatelessWidget {
  const TrexPhotoSheet({
    super.key,
    required this.trexId,
    required this.photoId,
    required this.onOpenTrex,
  });

  final String trexId;
  final String photoId;
  final VoidCallback onOpenTrex;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TrexStore>();
    final t = store.byId(trexId);
    final p = t?.photos.where((p) => p.id == photoId).firstOrNull;
    if (t == null || p == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    void open() => openTrexPhoto(context, t.id, p.id);
    return ThingSheet(
      color: Color(t.colour),
      icon: Icons.photo_camera_outlined,
      name: p.caption.isEmpty ? l10n.trex_photoUntitled : p.caption,
      facts: [
        l10n.trex_waypointAlong(
          GeoFormat.distanceText(_alongM(store, t, p), units),
          t.name,
        ),
        l10n.trex_photoAddedOn(_added(context, p)),
      ],
      body: [
        Semantics(
          button: true,
          label: l10n.trex_openPhoto,
          child: InkWell(
            onTap: open,
            borderRadius: BorderRadius.circular(12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 200,
                width: double.infinity,
                child: TrexPhotoImage(
                  p,
                  width: MediaQuery.sizeOf(context).width,
                ),
              ),
            ),
          ),
        ),
      ],
      actions: [
        SheetAction(Icons.photo_outlined, l10n.trex_openPhoto, open),
        SheetAction(trexIcon, l10n.trex_openTrex, onOpenTrex),
      ],
    );
  }
}

/// When [p] was added, with its date: a photo can be from another year.
String _added(BuildContext context, TrexPhoto p) =>
    '${DateTimeHelper.date(context, p.createdAt)} '
    '${DateTimeHelper.time(context, p.createdAt)}';

/// Opens photo [photoId] of Trex [trexId] on a screen of its own.
Future<void> openTrexPhoto(
  BuildContext context,
  String trexId,
  String photoId,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => TrexPhotoScreen(trexId: trexId, photoId: photoId),
  ),
);

/// A Trex photo, whole and zoomable, with its caption and where it is on
/// the Trex: cover, caption, move and delete in the bar.
class TrexPhotoScreen extends StatelessWidget {
  const TrexPhotoScreen({
    super.key,
    required this.trexId,
    required this.photoId,
  });

  final String trexId;
  final String photoId;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<TrexStore>();
    final t = store.byId(trexId);
    final p = t?.photos.where((p) => p.id == photoId).firstOrNull;
    if (t == null || p == null) return const Scaffold();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    final cover = t.coverPhotoId == p.id;
    final red = theme.colorScheme.error;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(p.caption.isEmpty ? t.name : p.caption),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InteractiveViewer(
              maxScale: 6,
              child: Center(
                child: TrexPhotoImage(
                  p,
                  width: MediaQuery.sizeOf(context).width,
                  fit: BoxFit.contain,
                  small: false,
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.trex_photoAt(
                      GeoFormat.distanceText(_alongM(store, t, p), units),
                      t.name,
                      _added(context, p),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            store.setCover(t.id, cover ? null : p.id),
                        icon: Icon(cover ? Icons.star : Icons.star_border),
                        label: Text(
                          cover ? l10n.trex_coverIs : l10n.trex_coverSet,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final caption = await showDialog<String>(
                            context: context,
                            builder: (_) => _CaptionDialog(initial: p.caption),
                          );
                          if (caption != null) {
                            await store.setPhotoCaption(t.id, p.id, caption);
                          }
                        },
                        icon: const Icon(Icons.short_text),
                        label: Text(l10n.trex_photoCaption),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final at = await Navigator.of(context)
                              .push<TrailPoint>(
                                MaterialPageRoute(
                                  builder: (_) => TrexPlaceScreen(
                                    trex: t,
                                    from: p.position,
                                  ),
                                ),
                              );
                          if (at != null) {
                            await store.movePhoto(t.id, p.id, at);
                          }
                        },
                        icon: const Icon(Icons.place_outlined),
                        label: Text(l10n.trex_movePhoto),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: red,
                          side: BorderSide(color: red),
                        ),
                        onPressed: () => _delete(context, store, t, p),
                        icon: const Icon(Icons.delete_outline),
                        label: Text(l10n.common_delete),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    TrexStore store,
    Trex t,
    TrexPhoto p,
  ) async {
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.trex_deletePhotoTitle),
        content: Text(l10n.trex_deletePhotoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(c).colorScheme.error,
              foregroundColor: Theme.of(c).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.common_delete),
          ),
        ],
      ),
    );
    if (sure != true || !context.mounted) return;
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    await store.deletePhoto(t.id, p.id);
    // Left already (Back during the delete, its screen still going): the
    // screen below stays.
    if (route?.isCurrent ?? false) navigator.pop();
  }
}

/// A photo's caption: empty is fine.
class _CaptionDialog extends StatefulWidget {
  const _CaptionDialog({required this.initial});

  final String initial;

  @override
  State<_CaptionDialog> createState() => _CaptionDialogState();
}

class _CaptionDialogState extends State<_CaptionDialog> {
  late final _controller = TextEditingController(text: widget.initial)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initial.length,
    );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.trex_photoCaption),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.common_save),
        ),
      ],
    );
  }
}
