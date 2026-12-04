import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../helpers/meshtrax_dm.dart';
import '../l10n/l10n.dart';
import 'meshtrax_pill.dart';

/// Under the message box of a contact whose phone runs MeshTrax: where the
/// text stands while it is typed, and which way it will go. The text is
/// packed exactly as a MeshTrax DM packs it ([MeshTraxDmText.pack]) on
/// every change, and about how many more characters fit in [room] is shown
/// beside a MeshTrax mark ([charactersLeft]); packing can make the number
/// go up as well as down. Past the line the message goes as a standard
/// (firmware) one, and [standard], the counter that way has, is shown under
/// the words that say so.
///
/// The mark is also the button that chooses the way (owner, 2026-11-28:
/// "they stay there until the user presses a button (we need a small one
/// when typing a message)"): tapped, messages to this contact go as
/// standard ones and it reads Standard, in grey, beside the standard
/// counter; tapped again, or when a MeshTrax DM of theirs arrives, it is
/// MeshTrax again.
class MeshTraxDmCounter extends StatelessWidget {
  /// About how many more characters fit in [bytesLeft] packed bytes, at the
  /// rate [text] packs so far ([packed] bytes), starting from what ordinary
  /// English packs to (owner, 2026-12-01: "Why so few characters in
  /// MeshTrax mode? It was a ton more before"; the packed bytes left read
  /// as about 60% of the characters that fit).
  static int charactersLeft(
    String text, {
    required int packed,
    required int bytesLeft,
  }) {
    if (bytesLeft <= 0) return 0;
    final runes = text.runes.toList();
    final start = _startBytesPerCharacter(runes);
    final perCharacter =
        (packed + start * _startWeight) / (runes.length + _startWeight);
    return (bytesLeft / perCharacter).floor();
  }

  /// What the estimate starts from: ordinary English packs to about 0.6
  /// bytes a character, and any other character to its UTF-8 bytes, which
  /// packing leaves as they are (Cyrillic 2, Chinese, Japanese and Korean
  /// 3). Before anything is typed, English. 1.13.0 review: started from
  /// English alone, one Cyrillic letter read as about 173 characters left
  /// where some 55 fit.
  static double _startBytesPerCharacter(List<int> runes) {
    if (runes.isEmpty) return _englishBytesPerCharacter;
    var bytes = 0.0;
    for (final r in runes) {
      bytes += r < 0x80
          ? _englishBytesPerCharacter
          : utf8.encode(String.fromCharCode(r)).length;
    }
    return bytes / runes.length;
  }

  /// Packed bytes a character of ordinary English takes (100 characters
  /// packed to 57, 133 to 82), and how many characters the estimate starts
  /// as if already typed.
  static const double _englishBytesPerCharacter = 0.6;
  static const int _startWeight = 40;

  const MeshTraxDmCounter({
    super.key,
    required this.text,
    required this.room,
    required this.standard,
    this.standardByUser = false,
    this.onToggle,
  });

  final String text;

  /// The most packed bytes of text a MeshTrax DM carries.
  final int room;

  final Widget standard;

  /// The user chose standard messages for this contact.
  final bool standardByUser;

  /// The mark was tapped: the other way from now on.
  final VoidCallback? onToggle;

  Widget _button(BuildContext context) {
    final l10n = context.l10n;
    return Tooltip(
      message: standardByUser
          ? l10n.chat_switchToMeshTrax
          : l10n.chat_switchToStandard,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: standardByUser
              ? MeshTraxPill(label: l10n.chat_standardMode, muted: true)
              : const MeshTraxPill(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (standardByUser) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [_button(context), const SizedBox(width: 2), standard],
      );
    }
    final packed = MeshTraxDmText.pack(text).bytes.length;
    final left = room - packed;
    final scheme = Theme.of(context).colorScheme;
    if (left < 0) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            context.l10n.chat_meshTraxTooLong,
            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
          ),
          standard,
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(context),
        const SizedBox(width: 2),
        Text(
          context.l10n.chat_meshTraxBytesLeft(
              charactersLeft(text, packed: packed, bytesLeft: left)),
          style: TextStyle(
            fontSize: 11,
            color: left < room * 0.1 ? Colors.orange : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Under a DM this phone sent to a contact on MeshTrax: the way it went,
/// as MeshTrax's own packet or as a standard (firmware) message. A message
/// can change way while it is being sent, when the other phone stops
/// answering.
class SentWayMark extends StatelessWidget {
  const SentWayMark({super.key, required this.meshTrax});

  final bool meshTrax;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      meshTrax ? 'MeshTrax' : context.l10n.chat_sentStandard,
      style: TextStyle(
        fontSize: 10,
        fontWeight: meshTrax ? FontWeight.w600 : FontWeight.w400,
        color: meshTrax ? scheme.primary : scheme.onSurfaceVariant,
      ),
    );
  }
}
