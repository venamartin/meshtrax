import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/snack_bar_builder.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n.dart';
import '../models/chat_icon.dart';
import '../screens/photo_crop_screen.dart';
import '../services/app_settings_service.dart';
import '../services/chat_icon_photos.dart';
import 'chat_avatar.dart';
import 'reaction_picker_sheet.dart';
import 'thing_sheet.dart';

/// What a screen reader says for each icon, and a long press shows.
String _iconName(AppLocalizations l10n, String key) => switch (key) {
  'trax' => l10n.chatIconName_trax,
  'tower' => l10n.chatIconName_tower,
  'radio' => l10n.chatIconName_radio,
  'test' => l10n.chatIconName_test,
  'signal' => l10n.chatIconName_signal,
  'bot' => l10n.chatIconName_bot,
  'sos' => l10n.chatIconName_sos,
  'alert' => l10n.chatIconName_alert,
  'medical' => l10n.chatIconName_medical,
  'fire' => l10n.chatIconName_fire,
  'quake' => l10n.chatIconName_quake,
  'power' => l10n.chatIconName_power,
  'weather' => l10n.chatIconName_weather,
  'sun' => l10n.chatIconName_sun,
  'snow' => l10n.chatIconName_snow,
  'mountain' => l10n.chatIconName_mountain,
  'forest' => l10n.chatIconName_forest,
  'water' => l10n.chatIconName_water,
  'map' => l10n.chatIconName_map,
  'flag' => l10n.chatIconName_flag,
  'camp' => l10n.chatIconName_camp,
  'waves' => l10n.chatIconName_waves,
  'sailing' => l10n.chatIconName_sailing,
  'anchor' => l10n.chatIconName_anchor,
  'hike' => l10n.chatIconName_hike,
  'vehicle' => l10n.chatIconName_vehicle,
  'motorcycle' => l10n.chatIconName_motorcycle,
  'bicycle' => l10n.chatIconName_bicycle,
  'boat' => l10n.chatIconName_boat,
  'aircraft' => l10n.chatIconName_aircraft,
  'city' => l10n.chatIconName_city,
  'home' => l10n.chatIconName_home,
  'group' => l10n.chatIconName_group,
  'family' => l10n.chatIconName_family,
  'heart' => l10n.chatIconName_heart,
  'star' => l10n.chatIconName_star,
  'chat' => l10n.chatIconName_chat,
  'news' => l10n.chatIconName_news,
  'event' => l10n.chatIconName_event,
  'fun' => l10n.chatIconName_fun,
  'book' => l10n.chatIconName_book,
  'code' => l10n.chatIconName_code,
  _ => key,
};

/// A photo from the gallery or the camera, or null.
typedef PickPhoto = Future<Uint8List?> Function(ImageSource source);

Future<Uint8List?> _pickWithPicker(ImageSource source) async {
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1024,
    maxHeight: 1024,
  );
  return file?.readAsBytes();
}

/// Long-press, Change icon: an emoji or an icon on a colour, or a photo,
/// for one chat, kept on this phone (Martin, 2026-12-02).
Future<void> showChatIconSheet(
  BuildContext context, {
  required String chatKey,
  required String name,
  required Widget Function(ChatIcon? chosen, double size) avatar,
  PickPhoto pick = _pickWithPicker,
}) => showModalBottomSheet(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      ChatIconSheet(chatKey: chatKey, name: name, avatar: avatar, pick: pick),
);

class ChatIconSheet extends StatefulWidget {
  final String chatKey;
  final String name;
  final Widget Function(ChatIcon? chosen, double size) avatar;
  final PickPhoto pick;

  const ChatIconSheet({
    super.key,
    required this.chatKey,
    required this.name,
    required this.avatar,
    this.pick = _pickWithPicker,
  });

  @override
  State<ChatIconSheet> createState() => _ChatIconSheetState();
}

enum _Tab { emoji, icons, photo }

class _ChatIconSheetState extends State<ChatIconSheet> {
  late final ChatIcon? _saved;
  late _Tab _tab;
  String? _emoji;
  String? _icon;
  String? _photo;
  late int _color;

  /// A photo cropped here and not saved yet: deleted if it never is.
  String? _newPhoto;
  bool _kept = false;

  @override
  void initState() {
    super.initState();
    final saved = context
        .read<AppSettingsService>()
        .settings
        .chatIcons[widget.chatKey];
    _saved = saved;
    _emoji = saved?.emoji;
    _icon = saved?.icon;
    _photo = saved?.photo;
    _color = saved != null && saved.photo == null
        ? saved.color
        : ChatIcon.colors.first;
    _tab = _photo != null
        ? _Tab.photo
        : _icon != null
        ? _Tab.icons
        : _Tab.emoji;
  }

  @override
  void dispose() {
    if (!_kept && _newPhoto != null) {
      unawaited(ChatIconPhotos.delete(_newPhoto!));
    }
    super.dispose();
  }

  ChatIcon? get _draft => switch (_tab) {
    _Tab.emoji when _emoji != null => ChatIcon.emoji(_emoji!, _color),
    _Tab.icons when _icon != null => ChatIcon.icon(_icon!, _color),
    _Tab.photo when _photo != null => ChatIcon.photo(_photo!),
    _ => null,
  };

  Future<void> _save(ChatIcon? icon) async {
    _kept = true;
    final old = _saved?.photo;
    await context.read<AppSettingsService>().setChatIcon(widget.chatKey, icon);
    if (old != null && old != icon?.photo) {
      unawaited(ChatIconPhotos.delete(old));
    }
    if (_newPhoto != null && _newPhoto != icon?.photo) {
      unawaited(ChatIconPhotos.delete(_newPhoto!));
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _moreEmoji() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ReactionPickerSheet(
        title: context.l10n.chatIcon_pickEmoji,
        remember: false,
        onEmojiSelected: (emoji) => setState(() => _emoji = emoji),
      ),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final l10n = context.l10n;
    final Uint8List? bytes;
    try {
      bytes = await widget.pick(source);
    } on PlatformException catch (e) {
      if (!mounted) return;
      showDismissibleSnackBar(
        context,
        content: Text(
          e.code == 'camera_access_denied'
              ? l10n.photo_cameraDenied
              : l10n.photo_pickFailed(e.message ?? e.code),
        ),
      );
      return;
    }
    if (bytes == null || !mounted) return;
    final png = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(builder: (_) => PhotoCropScreen(image: bytes!)),
    );
    if (png == null || !mounted) return;
    final name = await ChatIconPhotos.save(png);
    if (_newPhoto != null) unawaited(ChatIconPhotos.delete(_newPhoto!));
    if (!mounted) return;
    setState(() => _newPhoto = _photo = name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = _draft;
    final changed =
        draft != null &&
        (draft.emoji != _saved?.emoji ||
            draft.icon != _saved?.icon ||
            draft.photo != _saved?.photo ||
            (draft.photo == null && draft.color != _saved?.color));
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          SheetHeader(
            color: Colors.transparent,
            icon: Icons.circle,
            avatar: widget.avatar(draft ?? _saved, 56),
            name: widget.name,
            facts: [l10n.chatIcon_onlyHere],
          ),
          const SizedBox(height: 16),
          SegmentedButton<_Tab>(
            segments: [
              ButtonSegment(
                value: _Tab.emoji,
                icon: const Icon(Icons.emoji_emotions_outlined),
                label: Text(l10n.chatIcon_emoji),
              ),
              ButtonSegment(
                value: _Tab.icons,
                icon: const Icon(Icons.category_outlined),
                label: Text(l10n.chatIcon_icons),
              ),
              ButtonSegment(
                value: _Tab.photo,
                icon: const Icon(Icons.photo_outlined),
                label: Text(l10n.chatIcon_photo),
              ),
            ],
            selected: {_tab},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
          const SizedBox(height: 16),
          ...switch (_tab) {
            _Tab.emoji => [_emojiGrid(context), _colors()],
            _Tab.icons => [_iconGrid(context), _colors()],
            _Tab.photo => [_photoButtons(context)],
          },
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (_saved != null) ...[
                OutlinedButton.icon(
                  onPressed: () => _save(null),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.chatIcon_remove),
                ),
                const SizedBox(width: 8),
              ],
              FilledButton.tonal(
                onPressed: changed ? () => _save(draft) : null,
                child: Text(l10n.common_save),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _grid(List<Widget> cells) => GridView.count(
    crossAxisCount: 6,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    children: cells,
  );

  Widget _cell({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
    String? tooltip,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final cell = Material(
      color: selected
          ? Color(_color).withValues(alpha: 0.2)
          : scheme.surfaceContainerHighest,
      shape: CircleBorder(
        side: selected
            ? BorderSide(color: Color(_color), width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Center(child: child),
      ),
    );
    return tooltip == null ? cell : Tooltip(message: tooltip, child: cell);
  }

  Widget _emojiGrid(BuildContext context) {
    final picked = _emoji;
    return _grid([
      if (picked != null && !ChatIcon.emojis.contains(picked))
        _cell(
          selected: true,
          onTap: () {},
          child: Text(picked, style: const TextStyle(fontSize: 24)),
        ),
      for (final e in ChatIcon.emojis)
        _cell(
          selected: e == picked,
          onTap: () => setState(() => _emoji = e),
          child: Text(e, style: const TextStyle(fontSize: 24)),
        ),
      _cell(
        selected: false,
        tooltip: context.l10n.chatIcon_moreEmoji,
        onTap: _moreEmoji,
        child: const Icon(Icons.add),
      ),
    ]);
  }

  Widget _iconGrid(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return _grid([
      for (final name in [ChatIcon.trax, ...ChatIcon.icons.keys])
        _cell(
          selected: name == _icon,
          tooltip: _iconName(l10n, name),
          onTap: () => setState(() => _icon = name),
          child: ChatAvatar.glyph(
            name,
            size: 24,
            color: name != _icon
                ? scheme.onSurfaceVariant
                : ChatAvatar.ink(Color(_color), scheme.brightness),
          ),
        ),
    ]);
  }

  Widget _colors() => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Row(
      children: [
        for (final c in ChatIcon.colors)
          Expanded(
            child: InkResponse(
              onTap: () => setState(() => _color = c),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: Color(c),
                  child: c == _color
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _photoButtons(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => _pickPhoto(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(l10n.chatIcon_choosePhoto),
        ),
        if (Platform.isAndroid || Platform.isIOS)
          OutlinedButton.icon(
            onPressed: () => _pickPhoto(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(l10n.chatIcon_takePhoto),
          ),
      ],
    );
  }
}
