import 'dart:math' as math;

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as epf;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../helpers/quick_reactions.dart';
import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../utils/platform_info.dart';

/// Bottom sheet for picking a reaction: a search box, the twelve reactions
/// used last, and the full system emoji picker (categories, skin tones).
/// Reactions travel as MeshCore One text with the literal emoji on the wire,
/// so any emoji is sendable — no fixed table.
class ReactionPickerSheet extends StatefulWidget {
  final Function(String) onEmojiSelected;

  /// Instead of "Add reaction".
  final String? title;

  /// Whether the emoji joins the recent reactions.
  final bool remember;

  const ReactionPickerSheet({
    super.key,
    required this.onEmojiSelected,
    this.title,
    this.remember = true,
  });

  @override
  State<ReactionPickerSheet> createState() => _ReactionPickerSheetState();
}

class _ReactionPickerSheetState extends State<ReactionPickerSheet> {
  final _search = TextEditingController();
  String _query = '';
  List<epf.Emoji> _results = const [];

  /// Per app language: every emoji this device can draw, with that
  /// language's keywords plus English, so either finds it. Built once per
  /// language; the package's own search keeps the first set it is ever
  /// given, so a language switch would not reach it.
  static final _searchSets = <String, Future<List<epf.Emoji>>>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static Future<List<epf.Emoji>> _searchSet(Locale locale) =>
      _searchSets.putIfAbsent(locale.languageCode, () async {
        final sets = await epf.EmojiPickerUtils().filterUnsupported(
          _drawable(_keywords(locale)),
        );
        return [for (final c in sets) ...c.emoji];
      });

  /// Emoji from Unicode 15.1 (2023) on, besides people facing right (a ZWJ
  /// and ➡). Only on Android does the picker ask which emoji the system can
  /// draw ([epf.Config.checkPlatformCompatibility]); elsewhere a system a few
  /// years old draws these as empty boxes, so they are left out there.
  static const _newer = {
    // 15.1: head shaking both ways, phoenix, lime, brown mushroom, broken
    // chain.
    '\u{1F642}\u{200D}\u{2194}\u{FE0F}', //
    '\u{1F642}\u{200D}\u{2195}\u{FE0F}', //
    '\u{1F426}\u{200D}\u{1F525}', '\u{1F34B}\u{200D}\u{1F7E9}', //
    '\u{1F344}\u{200D}\u{1F7EB}', '\u{26D3}\u{FE0F}\u{200D}\u{1F4A5}', //
    // 16.0: face with bags under eyes, fingerprint, leafless tree, root
    // vegetable, harp, shovel, splatter, flag of Sark.
    '\u{1FAE9}', '\u{1FAC6}', '\u{1FABE}', '\u{1FADC}', //
    '\u{1FA89}', '\u{1FA8F}', '\u{1FADF}', '\u{1F1E8}\u{1F1F6}', //
    // 17.0: distorted face, hairy creature, ballet dancers, fight cloud,
    // orca, landslide, trombone, treasure chest.
    '\u{1FAEA}', '\u{1FAC8}', '\u{1F9D1}\u{200D}\u{1FA70}', '\u{1FAEF}', //
    '\u{1FACD}', '\u{1F6D8}', '\u{1FA8A}', '\u{1FA8E}', //
  };

  static List<epf.CategoryEmoji> _drawable(List<epf.CategoryEmoji> sets) =>
      PlatformInfo.isAndroid
      ? sets
      : [
          for (final c in sets)
            c.copyWith(
              emoji: [
                for (final e in c.emoji)
                  if (!_newer.contains(e.emoji) &&
                      !e.emoji.contains('\u{200D}\u{27A1}'))
                    e,
              ],
            ),
        ];

  static List<epf.CategoryEmoji> _pickerSet(Locale _) =>
      _drawable(epf.emojiSetEnglish);

  static List<epf.CategoryEmoji> _keywords(Locale locale) {
    final local = epf.getEmojiSetFromAllLocales(locale);
    if (identical(local, epf.emojiSetEnglish)) return local;
    final english = {
      for (final c in epf.emojiSetEnglish)
        for (final e in c.emoji) e.emoji: e.name,
    };
    return [
      for (final c in local)
        epf.CategoryEmoji(c.category, [
          for (final e in c.emoji)
            epf.Emoji(
              e.emoji,
              english[e.emoji] == null
                  ? e.name
                  : '${e.name} | ${english[e.emoji]}',
              hasSkinTone: e.hasSkinTone,
            ),
        ]),
    ];
  }

  /// The package's rule: every word of [query] starts one of the emoji's
  /// keywords, or [query] is the emoji itself.
  static List<epf.Emoji> _match(List<epf.Emoji> all, String query) {
    final words = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return const [];
    return [
      for (final e in all)
        if (e.emoji == query ||
            words.every((w) =>
                e.keywords.any((k) => k.trim().toLowerCase().startsWith(w))))
          e,
    ];
  }

  void _select(String emoji) {
    if (widget.remember) {
      context.read<AppSettingsService>().rememberReaction(emoji);
    }
    widget.onEmojiSelected(emoji);
    Navigator.pop(context);
  }

  Future<void> _onSearch(String text) async {
    final query = text.trim();
    setState(() => _query = query);
    if (query.isEmpty) return;
    final all = await _searchSet(Localizations.localeOf(context));
    if (!mounted || query != _query) return;
    setState(() => _results = _match(all, query));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    // The sheet's route strips the top inset, so ask the window.
    final statusBar = MediaQueryData.fromView(View.of(context)).padding.top;
    // Above the keyboard while searching, never under the status bar, and
    // tall enough in a short window to keep a row of emoji below the tabs.
    final height = math.min(
      math.max(media.size.height * 0.6, 400.0),
      media.size.height - keyboard - statusBar,
    );
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        // The picker's last row stays clear of the phone's navigation bar.
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // The sheet draws its own top, so its own drag handle.
              Semantics(
                button: true,
                label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32,
                  height: 4,
                  // Closer than Material's 22 px: a short window keeps its
                  // rows of emoji.
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    widget.title ?? context.l10n.chat_addReaction,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  controller: _search,
                  onChanged: _onSearch,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: context.l10n.reaction_searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              _onSearch('');
                            },
                          ),
                    filled: true,
                    fillColor: scheme.surfaceContainerHighest,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              if (_query.isEmpty) ...[
                _quickGrid(context, scheme),
                const Divider(height: 1),
                Expanded(child: _picker(scheme)),
              ] else
                Expanded(child: _searchResults(context)),
            ],
          ),
        ),
      ),
    );
  }

  /// Two rows of six across the sheet, a fixed height however wide it is
  /// (a desktop sheet is 640 wide).
  Widget _quickGrid(BuildContext context, ColorScheme scheme) {
    final recent = context.select<AppSettingsService, List<String>>(
      (s) => s.settings.recentReactions,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: GridView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: 56,
        ),
        children: [
          for (final emoji in QuickReactions.of(recent))
            Material(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _select(emoji),
                child: Center(
                  child: FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(emoji, style: const TextStyle(fontSize: 28)),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _searchResults(BuildContext context) {
    if (_results.isEmpty) {
      return Center(child: Text(context.l10n.reaction_noResults));
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 52,
      ),
      itemCount: _results.length,
      itemBuilder: (context, i) {
        final emoji = _results[i].emoji;
        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _select(emoji),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 28)),
          ),
        );
      },
    );
  }

  Widget _picker(ColorScheme scheme) {
    return epf.EmojiPicker(
      onEmojiSelected: (category, emoji) => _select(emoji.emoji),
      config: epf.Config(
        height: double.infinity,
        checkPlatformCompatibility: true,
        emojiSet: _pickerSet,
        emojiViewConfig: epf.EmojiViewConfig(
          columns: 8,
          emojiSizeMax: 28,
          backgroundColor: scheme.surface,
        ),
        categoryViewConfig: epf.CategoryViewConfig(
          // The quick grid above is the recent reactions; the package's own
          // Recent tab only repeated it, or said "No Recents" unreadably.
          recentTabBehavior: epf.RecentTabBehavior.NONE,
          initCategory: epf.Category.SMILEYS,
          backgroundColor: scheme.surface,
          indicatorColor: scheme.primary,
          iconColor: scheme.outline,
          iconColorSelected: scheme.primary,
        ),
        // Search lives in the box at the top; the bar would only add a
        // second, smaller one.
        bottomActionBarConfig: const epf.BottomActionBarConfig(enabled: false),
      ),
    );
  }
}
