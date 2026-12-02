import 'package:material_ui/material_ui.dart';

import '../models/chat_icon.dart';
import '../services/chat_icon_photos.dart';
import 'trax_dialogs.dart';

/// A chat's round icon: the one chosen on this phone, or its own. A chosen
/// one carries [badge] at its upper edge, so a channel stays a channel
/// (Martin, 2026-12-02).
class ChatAvatar extends StatelessWidget {
  final double size;

  /// The chat's own look: its colour, and what goes in the middle.
  final Color color;
  final Widget child;

  final ChatIcon? chosen;

  /// What kind of chat this is, in [badgeColor].
  final IconData badge;
  final Color badgeColor;

  const ChatAvatar({
    super.key,
    required this.size,
    required this.color,
    required this.child,
    required this.badge,
    required this.badgeColor,
    this.chosen,
  });

  /// An icon in [tint] on its own pale circle: darker on a light screen
  /// and lighter on a dark one, so even amber or indigo reach 3:1.
  static Color ink(Color tint, Brightness brightness) =>
      brightness == Brightness.dark
      ? Color.lerp(tint, Colors.white, 0.4)!
      : Color.lerp(tint, Colors.black, 0.3)!;

  /// One of [ChatIcon.icons], or [ChatIcon.trax].
  static Widget glyph(String name, {required double size, Color? color}) =>
      name == ChatIcon.trax
      ? TraxIcon(size: size, color: color)
      // Bold, so the one line-drawn symbol (earthquake) sits with the
      // filled ones; the filled font has no weights and ignores it.
      : Icon(ChatIcon.icons[name], size: size, color: color, weight: 700);

  @override
  Widget build(BuildContext context) {
    final chosen = this.chosen;
    if (chosen == null) return _circle(color, child);
    final badgeSize = (size * 0.4).clamp(16.0, 24.0);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _chosen(context, chosen),
          Positioned(
            top: -badgeSize * 0.15,
            right: -badgeSize * 0.15,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surface,
              ),
              alignment: Alignment.center,
              child: Icon(badge, size: badgeSize * 0.7, color: badgeColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chosen(BuildContext context, ChatIcon chosen) {
    if (chosen.photo case final name?) {
      final file = ChatIconPhotos.file(name);
      if (file != null) {
        return ClipOval(
          child: Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _circle(color, child),
          ),
        );
      }
      return _circle(color, child);
    }
    final tint = Color(chosen.color);
    final ink = ChatAvatar.ink(tint, Theme.of(context).brightness);
    return _circle(
      tint,
      chosen.emoji != null
          ? Text(chosen.emoji!, style: TextStyle(fontSize: size * 0.48))
          : glyph(chosen.icon!, color: ink, size: size * 0.52),
    );
  }

  Widget _circle(Color color, Widget child) => CircleAvatar(
    radius: size / 2,
    backgroundColor: color.withValues(alpha: 0.2),
    child: child,
  );
}
