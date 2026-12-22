import 'package:material_symbols_icons/material_symbols_icons.dart';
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

  /// Whether [name] could name a chat icon's photo: a file name in its
  /// folder, as `ChatIconPhotos.save` makes one.
  static bool isPhotoName(String name) =>
      RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(name) && !name.contains('..');

  /// Null for anything this version can't draw.
  static ChatIcon? fromJson(Object? json) {
    if (json is! Map) return null;
    final color = json['color'] is int ? json['color'] as int : colors.first;
    return switch (json) {
      {'photo': final String p} when isPhotoName(p) => ChatIcon.photo(p),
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

  /// After [trax], seven rows of six by theme: the mesh, emergencies,
  /// weather and land, trips and water, travel (the TRAX map icons),
  /// places and people, then talk. Picked from community channel lists,
  /// outdoor and boating apps' marks and the APRS symbols.
  static const icons = <String, IconData>{
    'tower': Icons.cell_tower,
    'radio': Icons.radio,
    'test': Icons.check_circle,
    'signal': Icons.signal_cellular_alt,
    'bot': Icons.smart_toy,
    'sos': Icons.sos,
    'alert': Icons.warning,
    'medical': Icons.medical_services,
    'fire': Icons.local_fire_department,
    'quake': Symbols.earthquake,
    'power': Icons.bolt,
    'weather': Icons.thunderstorm,
    'sun': Icons.wb_sunny,
    'snow': Icons.ac_unit,
    'mountain': Icons.terrain,
    'forest': Icons.forest,
    'water': Icons.water_drop,
    'map': Icons.map,
    'flag': Icons.flag,
    'camp': Icons.cabin,
    'waves': Icons.waves,
    'sailing': Icons.sailing,
    'anchor': Icons.anchor,
    'hike': Icons.hiking,
    'vehicle': Icons.directions_car,
    'motorcycle': Icons.two_wheeler,
    'bicycle': Icons.directions_bike,
    'boat': Icons.directions_boat,
    'aircraft': Icons.flight,
    'city': Icons.location_city,
    'home': Icons.home,
    'group': Icons.groups,
    'family': Icons.family_restroom,
    'heart': Icons.favorite,
    'star': Icons.star,
    'chat': Icons.forum,
    'news': Icons.campaign,
    'event': Icons.event,
    'fun': Icons.mood,
    'book': Icons.menu_book,
    'code': Icons.code,
  };

  /// A few to start from; the full emoji picker has the rest. No globe: it
  /// would read as Public's badge.
  static const emojis = [
    '📡', '📻', '🤖', '✅', '🆘', '🚨', //
    '🔥', '⚡', '🌦️', '❄️', '🏜️', '🏔️', //
    '🌊', '🏕️', '🗺️', '🥾', '🚙', '⛵', //
    '🏙️', '🏠', '👪', '🎉', '❤️',
  ];
}
