import 'package:material_ui/material_ui.dart';

import '../helpers/meshtrax_dm.dart';
import '../l10n/l10n.dart';
import 'meshtrax_pill.dart';

/// Under the message box of a contact whose phone runs MeshTrax: where the
/// text stands while it is typed, and which way it will go. The text is
/// packed exactly as a MeshTrax DM packs it ([MeshTraxDmText.pack]) on
/// every change, and the bytes left of [room] are shown beside a MeshTrax
/// mark; packing can make the number go up as well as down. Past the line
/// the message goes as a standard (firmware) one, and [standard], the
/// counter that way has, is shown under the words that say so.
///
/// The mark is also the button that chooses the way (owner, 2026-11-28:
/// "they stay there until the user presses a button (we need a small one
/// when typing a message)"): tapped, messages to this contact go as
/// standard ones and it reads Standard, in grey, beside the standard
/// counter; tapped again, or when a MeshTrax message or ACK of theirs
/// arrives, it is MeshTrax again.
class MeshTraxDmCounter extends StatelessWidget {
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
    final left = room - MeshTraxDmText.pack(text).bytes.length;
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
          context.l10n.chat_meshTraxBytesLeft(left),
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
