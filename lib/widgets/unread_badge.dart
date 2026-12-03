import 'package:material_ui/material_ui.dart';

class UnreadBadge extends StatelessWidget {
  final int count;

  /// A muted chat's count, in [mutedColor] (App settings): the Chats tab's
  /// total leaves it out.
  final bool muted;

  /// One of [mutedColors]' keys.
  final String mutedColor;

  const UnreadBadge({
    super.key,
    required this.count,
    this.muted = false,
    this.mutedColor = 'red',
  });

  /// The colours a muted chat's count can take, in the picker's order: red
  /// like any other chat, the theme's grey, then the rest.
  static const mutedColors = <String, Color?>{
    'red': Colors.redAccent,
    'grey': null,
    'blue': Color(0xFF1E88E5),
    'teal': Color(0xFF00897B),
    'green': Color(0xFF43A047),
    'amber': Color(0xFFFFA000),
    'orange': Color(0xFFF4511E),
    'pink': Color(0xFFD81B60),
    'purple': Color(0xFF8E24AA),
    'indigo': Color(0xFF3949AB),
    'brown': Color(0xFF6D4C41),
  };

  /// [key]'s fill and the count's colour on it; red for a key this version
  /// doesn't have.
  static (Color, Color) look(String key, ColorScheme scheme) {
    if (key == 'grey') return (scheme.outline, scheme.surface);
    final fill = mutedColors[key] ?? Colors.redAccent;
    return (
      fill,
      ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
          ? Colors.white
          : Colors.black87,
    );
  }

  @override
  Widget build(BuildContext context) {
    final display = count > 9999 ? '9999+' : count.toString();
    final (fill, ink) = look(
      muted ? mutedColor : 'red',
      Theme.of(context).colorScheme,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        display,
        style: TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
