import 'package:material_ui/material_ui.dart';

/// A chat's icon chosen on this phone: an emoji or one of [icons] on one of
/// [colors], or a photo saved by `ChatIconPhotos`. Nobody else sees it.
class ChatIcon {
  final String? emoji;
  final String? icon;

  /// The photo's file name in `ChatIconPhotos`.
  final String? photo;
  final int color;

  const ChatIcon.emoji(String this.emoji, this.color)
    : icon = null,
      photo = null;

  const ChatIcon.icon(String this.icon, this.color)
    : emoji = null,
      photo = null;

  const ChatIcon.photo(String this.photo)
    : emoji = null,
      icon = null,
      color = 0;

  /// The MeshTrax boot print, drawn from the app's own image: no font has
  /// it.
  static const trax = 'trax';

  Map<String, dynamic> toJson() => {
    'emoji': ?emoji,
    'icon': ?icon,
    'photo': ?photo,
    if (photo == null) 'color': color,
  };

  /// Null for anything this version can't draw.
  static ChatIcon? fromJson(Object? json) {
    if (json is! Map) return null;
    final color = json['color'] is int ? json['color'] as int : colors.first;
    return switch (json) {
      {'photo': final String p} => ChatIcon.photo(p),
      {'emoji': final String e} when e.isNotEmpty => ChatIcon.emoji(e, color),
      {'icon': final String i} when i == trax || icons.containsKey(i) =>
        ChatIcon.icon(i, color),
      _ => null,
    };
  }

  static const colors = [
    0xFF1E88E5, // blue
    0xFF00897B, // teal
    0xFF43A047, // green
    0xFFFFA000, // amber
    0xFFF4511E, // orange
    0xFFE53935, // red
    0xFFD81B60, // pink
    0xFF8E24AA, // purple
    0xFF3949AB, // indigo
    0xFF6D4C41, // brown
  ];

  /// After [trax], in the order of what channels on a mesh are for: the
  /// mesh itself, emergencies, places, travel (the TRAX map icons), then
  /// people and interests.
  static const icons = <String, IconData>{
    'tower': Icons.cell_tower,
    'radio': Icons.sensors,
    'test': Icons.check_circle,
    'bot': Icons.smart_toy,
    'health': Icons.monitor_heart,
    'radar': Icons.radar,
    'alert': Icons.warning_amber,
    'medical': Icons.medical_services,
    'quake': Icons.landslide,
    'weather': Icons.thunderstorm,
    'fire': Icons.local_fire_department,
    'power': Icons.bolt,
    'city': Icons.location_city,
    'home': Icons.home,
    'mountain': Icons.terrain,
    'forest': Icons.forest,
    'water': Icons.water_drop,
    'hike': Icons.hiking,
    'vehicle': Icons.directions_car,
    'truck': Icons.local_shipping,
    'motorcycle': Icons.two_wheeler,
    'bicycle': Icons.directions_bike,
    'boat': Icons.directions_boat,
    'kayak': Icons.kayaking,
    'aircraft': Icons.flight,
    'camp': Icons.cabin,
    'group': Icons.groups,
    'family': Icons.family_restroom,
    'chat': Icons.forum,
    'event': Icons.event,
    'book': Icons.menu_book,
    'code': Icons.code,
    'pets': Icons.pets,
    'heart': Icons.favorite,
    'star': Icons.star,
  };

  /// A few to start from; the full emoji picker has the rest.
  static const emojis = [
    '📡', '🤖', '✅', '🚨', '🌎', '⚡', //
    '🔥', '🌦️', '🏙️', '🏔️', '🌊', '🏕️', //
    '🥾', '🚙', '⛵', '🏠', '👪', '📚', //
    '📅', '👋', '❤️', '⭐', '🐾',
  ];
}
