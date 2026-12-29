import 'package:traxroute/traxroute.dart' show PathType, RouteOptions;
import 'package:traxwater/traxwater.dart' show WaterRouteOptions;

import 'channel.dart';
import 'chat_icon.dart';

enum UnitSystem { metric, imperial }

extension UnitSystemValue on UnitSystem {
  String get value {
    switch (this) {
      case UnitSystem.imperial:
        return 'imperial';
      case UnitSystem.metric:
        return 'metric';
    }
  }
}

class AppSettings {
  static const Object _unset = Object();

  final bool mapShowRepeaters;
  final bool mapShowChatNodes;
  final bool mapShowOtherNodes;
  final bool mapShowOverlaps;
  final double mapTimeFilterHours; // 0 = all time

  /// The Last Seen filter also hides map pins sent before its window.
  final bool mapTimeFilterPins;
  final bool mapKeyPrefixEnabled;
  final String mapKeyPrefix;
  final bool mapShowMarkers;
  final bool mapShowGuessedLocations;
  final bool enableMessageTracing;

  /// Hold offline map downloads until the phone is on Wi-Fi.
  final bool mapDownloadsWifiOnly;

  /// Which map the map screens draw: `osm`, `usgs` or `charts` (traxmap's
  /// MapType names).
  final String mapType;

  /// Draw contour lines when a contours pack is installed.
  final bool mapContours;

  /// Draw hill shading when a terrain pack is installed.
  final bool mapHillShading;
  final bool mapPlaces;

  /// The map draws every Trex, thin; the followed one is drawn either way.
  final bool mapTrex;

  /// A vibration and a notification after 30 s off the followed Trex.
  final bool trexOffWarning;
  final bool mapParks;

  /// Outline the downloaded areas of the map that's showing.
  final bool mapDownloadedAreas;

  /// Map colours, `light` or `dark`, whatever the app's theme (Martin,
  /// 2026-10-20: light reads better outdoors).
  final String mapTheme;

  /// The route sheet's path type and options, kept for every route.
  final PathType routePathType;
  final RouteOptions routeOptions;

  /// The boat, for every trip on the water.
  final WaterRouteOptions waterRouteOptions;

  /// "Don't show this again" on the boat asked before a trip on the water.
  final bool waterBoatAskDismissed;

  /// Line of sight: your antenna (`handHeld`, `vehicle` or `raised`), and
  /// the raised one's height in metres (null: 20 ft or 6 m).
  final String losAntenna;
  final double? losRaisedM;

  final bool notificationsEnabled;
  final bool notifyOnNewMessage;
  final bool notifyOnNewChannelMessage;
  // Mentions/replies cut through channel mutes and the channel-message
  // toggle; only the master notifications switch outranks them.
  final bool notifyOnMention;
  final bool notifyOnNewAdvert;
  final int maxMessageRetries;
  // How long a direct message waits for a repeater that hears this radio
  // before it fails.
  final int messageWaitLimitMinutes;
  final int maxChannelMessageRetries;
  final String themeMode;
  final String? languageOverride; // null = system default
  final bool appDebugLogEnabled;
  final bool pathGraphEnabled;
  final Map<String, String> batteryChemistryByDeviceId;
  final Map<String, String> batteryChemistryByRepeaterId;
  final UnitSystem unitSystem;

  /// How positions are written: a CoordFormat name (traxcoords), e.g.
  /// `decimalDegrees`, `utm`, `mgrs`.
  final String coordinateFormat;
  final Set<String> mutedChannels;

  /// Muted conversations keyed by contact pubkey hex (room servers today).
  final Set<String> mutedContacts;
  final bool mapShowDiscoveryContacts;
  final String tcpServerAddress;
  final int tcpServerPort;
  final bool jumpToOldestUnread;
  final bool autoFavoriteOnChat;
  final bool autoConnectLastDevice;

  /// Ask the radio only for contacts that changed. Off = every connect
  /// downloads the whole list.
  final bool incrementalContactSync;

  /// Per-sender name colors in channel chats (WhatsApp-style). Off paints
  /// every sender name in the theme color, as before.
  final bool senderNameColors;

  /// The unread count's colour on a muted chat, a key of
  /// `UnreadBadge.mutedColors`: 'red' like any other chat by default.
  final String mutedCountColor;

  /// Markdown in message bubbles (bold, italic, spoilers, headers, links).
  /// Off shows the raw characters; links, mentions and hashtags still work.
  final bool showTextFormatting;

  /// Draw `SVG:` messages. Off shows their path data.
  final bool showDrawings;

  /// How drawings look on this phone; a message only says what to draw. The
  /// defaults are the owner's pick from the preview page (2026-10-31).
  static const defaultDrawingPenColor = 0xFF33FF33;
  static const defaultDrawingLineWidth = 2.0;
  static const defaultDrawingGlow = 65;
  static const defaultDrawingScanlines = 33;

  /// ARGB.
  final int drawingPenColor;
  final double drawingLineWidth;

  /// 0 to 100.
  final int drawingGlow;

  /// 0 to 100.
  final int drawingScanlines;

  /// One-time "channel names can be imitated" warning on DM-from-channel;
  /// set when the user checks "don't show again".
  final bool dmIdentityWarningDismissed;

  /// One-time "your phone may put MeshTrax to sleep" warning; set when the
  /// user checks "don't show again".
  final bool batterySleepWarningDismissed;

  /// The "Not for navigation" dialog, shown once per run when the map
  /// first draws charts; set when the user checks "don't show again".
  final bool chartsNoticeDismissed;

  /// The one-time "Run a health check?" prompt has been shown.
  final bool healthCheckPromptSeen;

  /// Health check rule ids the user chose not to see again.
  final Set<String> dismissedHealthRules;

  /// Public-key hexes of blocked direct-message contacts.
  final Set<String> blockedContactKeys;

  /// Sender names of blocked channel participants (channel messages carry
  /// only a display name, not a verified key).
  final Set<String> blockedSenderNames;

  /// Reactions this user sent, newest first (QuickReactions keeps twelve).
  final List<String> recentReactions;

  /// Chats pinned to the top of Chats, newest pin first, as
  /// `channel:<psk hex>` or `contact:<public key hex>`. A pin stays while
  /// its chat is on another radio.
  final List<String> pinnedChats;

  /// Icons chosen on this phone, by the keys [pinnedChats] uses.
  final Map<String, ChatIcon> chatIcons;

  AppSettings({
    this.mapShowRepeaters = false,
    this.mapShowChatNodes = true,
    this.mapShowOtherNodes = false,
    this.mapShowOverlaps = false,
    this.mapTimeFilterHours = 0, // all time
    this.mapTimeFilterPins = false,
    this.mapKeyPrefixEnabled = false,
    this.mapKeyPrefix = '',
    this.mapShowMarkers = false,
    this.mapShowGuessedLocations = false,
    this.enableMessageTracing = true,
    this.mapDownloadsWifiOnly = true,
    this.mapType = 'osm',
    this.mapContours = false,
    this.mapHillShading = false,
    this.mapPlaces = true,
    this.mapTrex = true,
    this.trexOffWarning = true,
    this.mapParks = true,
    this.mapDownloadedAreas = true,
    this.mapTheme = 'light',
    this.routePathType = PathType.hiking,
    this.routeOptions = const RouteOptions(),
    this.waterRouteOptions = const WaterRouteOptions(),
    this.waterBoatAskDismissed = false,
    this.losAntenna = 'handHeld',
    this.losRaisedM,
    this.notificationsEnabled = true,
    this.notifyOnNewMessage = true,
    this.notifyOnNewChannelMessage = true,
    this.notifyOnMention = true,
    this.notifyOnNewAdvert = false,
    this.maxMessageRetries = 4,
    this.messageWaitLimitMinutes = 60,
    this.maxChannelMessageRetries = 1,
    this.themeMode = 'dark',
    this.languageOverride,
    this.appDebugLogEnabled = false,
    this.pathGraphEnabled = true,
    Map<String, String>? batteryChemistryByDeviceId,
    Map<String, String>? batteryChemistryByRepeaterId,
    this.unitSystem = UnitSystem.metric,
    this.coordinateFormat = 'decimalDegrees',
    Set<String>? mutedChannels,
    Set<String>? mutedContacts,
    this.mapShowDiscoveryContacts = true,
    this.tcpServerAddress = '',
    this.tcpServerPort = 0,
    this.jumpToOldestUnread = true,
    this.autoFavoriteOnChat = true,
    this.autoConnectLastDevice = true,
    this.incrementalContactSync = true,
    this.senderNameColors = true,
    this.mutedCountColor = 'red',
    this.showTextFormatting = true,
    this.showDrawings = true,
    this.drawingPenColor = defaultDrawingPenColor,
    this.drawingLineWidth = defaultDrawingLineWidth,
    this.drawingGlow = defaultDrawingGlow,
    this.drawingScanlines = defaultDrawingScanlines,
    this.dmIdentityWarningDismissed = false,
    this.batterySleepWarningDismissed = false,
    this.chartsNoticeDismissed = false,
    this.healthCheckPromptSeen = false,
    Set<String>? dismissedHealthRules,
    Set<String>? blockedContactKeys,
    Set<String>? blockedSenderNames,
    this.recentReactions = const [],
    this.pinnedChats = const [],
    this.chatIcons = const {},
  }) : batteryChemistryByDeviceId = batteryChemistryByDeviceId ?? {},
       batteryChemistryByRepeaterId = batteryChemistryByRepeaterId ?? {},
       mutedChannels = mutedChannels ?? {Channel.publicChannelPsk},
       dismissedHealthRules = dismissedHealthRules ?? {},
       mutedContacts = mutedContacts ?? {},
       blockedContactKeys = blockedContactKeys ?? {},
       blockedSenderNames = blockedSenderNames ?? {};

  /// What an install from before these defaults ran on if its user never
  /// changed a setting, so nothing was saved. Not [fromJson] with no keys: a
  /// file saved long ago without a key really ran on that key's fallback, and
  /// for two settings the fallback differs from the old constructor.
  factory AppSettings.olderInstall() => AppSettings(
    mapShowRepeaters: true,
    mapShowOtherNodes: true,
    mapShowMarkers: true,
    mapShowGuessedLocations: true,
    mapContours: true,
    mapHillShading: true,
    maxMessageRetries: 3,
    pathGraphEnabled: false,
    incrementalContactSync: false,
    mutedChannels: {},
  );

  /// Where the Last Seen filter starts for map pins at [now]: null for all
  /// time, or when pins aren't filtered ([mapTimeFilterPins] off).
  DateTime? pinCutoff(DateTime now) =>
      mapTimeFilterPins && mapTimeFilterHours > 0
      ? now.subtract(Duration(minutes: (mapTimeFilterHours * 60).round()))
      : null;

  Map<String, dynamic> toJson() {
    return {
      'map_show_repeaters': mapShowRepeaters,
      'map_show_chat_nodes': mapShowChatNodes,
      'map_show_other_nodes': mapShowOtherNodes,
      'map_show_overlaps': mapShowOverlaps,
      'map_time_filter_hours': mapTimeFilterHours,
      'map_time_filter_pins': mapTimeFilterPins,
      'map_key_prefix_enabled': mapKeyPrefixEnabled,
      'map_key_prefix': mapKeyPrefix,
      'map_show_markers': mapShowMarkers,
      'map_show_guessed_locations': mapShowGuessedLocations,
      'enable_message_tracing': enableMessageTracing,
      'map_downloads_wifi_only': mapDownloadsWifiOnly,
      'map_type': mapType,
      'map_contours': mapContours,
      'map_hill_shading': mapHillShading,
      'map_places': mapPlaces,
      'map_trex': mapTrex,
      'trex_off_warning': trexOffWarning,
      'map_parks': mapParks,
      'map_downloaded_areas': mapDownloadedAreas,
      'map_theme': mapTheme,
      'route_path_type': routePathType.name,
      'route_options': routeOptions.toJson(),
      'water_route_options': waterRouteOptions.toJson(),
      'water_boat_ask_dismissed': waterBoatAskDismissed,
      'los_antenna': losAntenna,
      'los_raised_m': losRaisedM,
      'notifications_enabled': notificationsEnabled,
      'notify_on_new_message': notifyOnNewMessage,
      'notify_on_new_channel_message': notifyOnNewChannelMessage,
      'notify_on_mention': notifyOnMention,
      'notify_on_new_advert': notifyOnNewAdvert,
      'max_message_retries': maxMessageRetries,
      'message_wait_limit_minutes': messageWaitLimitMinutes,
      'max_channel_message_retries': maxChannelMessageRetries,
      'theme_mode': themeMode,
      'language_override': languageOverride,
      'app_debug_log_enabled': appDebugLogEnabled,
      'path_graph_enabled': pathGraphEnabled,
      'battery_chemistry_by_device_id': batteryChemistryByDeviceId,
      'battery_chemistry_by_repeater_id': batteryChemistryByRepeaterId,
      'unit_system': unitSystem.value,
      'coordinate_format': coordinateFormat,
      'muted_channels': mutedChannels.toList(),
      'muted_contacts': mutedContacts.toList(),
      'map_show_discovery_contacts': mapShowDiscoveryContacts,
      'tcp_server_address': tcpServerAddress,
      'tcp_server_port': tcpServerPort,
      'jump_to_oldest_unread': jumpToOldestUnread,
      'auto_favorite_on_chat': autoFavoriteOnChat,
      'auto_connect_last_device': autoConnectLastDevice,
      'incremental_contact_sync': incrementalContactSync,
      'sender_name_colors': senderNameColors,
      'muted_count_color': mutedCountColor,
      'show_text_formatting': showTextFormatting,
      'drawing_show': showDrawings,
      'drawing_pen_color': drawingPenColor,
      'drawing_line_width': drawingLineWidth,
      'drawing_glow': drawingGlow,
      'drawing_scanlines': drawingScanlines,
      'dm_identity_warning_dismissed': dmIdentityWarningDismissed,
      'battery_sleep_warning_dismissed': batterySleepWarningDismissed,
      'charts_notice_dismissed': chartsNoticeDismissed,
      'health_check_prompt_seen': healthCheckPromptSeen,
      'dismissed_health_rules': dismissedHealthRules.toList(),
      'blocked_contact_keys': blockedContactKeys.toList(),
      'blocked_sender_names': blockedSenderNames.toList(),
      'recent_reactions': recentReactions,
      'pinned_chats': pinnedChats,
      'chat_icons': {
        for (final e in chatIcons.entries) e.key: e.value.toJson(),
      },
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    UnitSystem parseUnitSystem(dynamic value) {
      if (value is String && value.toLowerCase() == 'imperial') {
        return UnitSystem.imperial;
      }
      return UnitSystem.metric;
    }

    return AppSettings(
      mapShowRepeaters: json['map_show_repeaters'] as bool? ?? true,
      mapShowChatNodes: json['map_show_chat_nodes'] as bool? ?? true,
      mapShowOtherNodes: json['map_show_other_nodes'] as bool? ?? true,
      mapShowOverlaps: json['map_show_overlaps'] as bool? ?? false,
      mapTimeFilterHours:
          (json['map_time_filter_hours'] as num?)?.toDouble() ?? 0,
      mapTimeFilterPins: json['map_time_filter_pins'] as bool? ?? false,
      mapKeyPrefixEnabled: json['map_key_prefix_enabled'] as bool? ?? false,
      mapKeyPrefix: json['map_key_prefix'] as String? ?? '',
      mapShowMarkers: json['map_show_markers'] as bool? ?? true,
      mapShowGuessedLocations:
          json['map_show_guessed_locations'] as bool? ?? true,
      enableMessageTracing: json['enable_message_tracing'] as bool? ?? false,
      mapDownloadsWifiOnly: json['map_downloads_wifi_only'] as bool? ?? true,
      mapType: json['map_type'] as String? ?? 'osm',
      mapContours: json['map_contours'] as bool? ?? true,
      mapHillShading: json['map_hill_shading'] as bool? ?? true,
      mapPlaces: json['map_places'] as bool? ?? true,
      mapTrex: json['map_trex'] as bool? ?? true,
      trexOffWarning: json['trex_off_warning'] as bool? ?? true,
      mapParks: json['map_parks'] as bool? ?? true,
      mapDownloadedAreas: json['map_downloaded_areas'] as bool? ?? true,
      mapTheme: json['map_theme'] as String? ?? 'light',
      routePathType:
          PathType.values.asNameMap()[json['route_path_type']] ??
          PathType.hiking,
      routeOptions: switch (json['route_options']) {
        final Map<String, dynamic> options => RouteOptions.fromJson(options),
        _ => const RouteOptions(),
      },
      waterRouteOptions: switch (json['water_route_options']) {
        final Map<String, dynamic> options => WaterRouteOptions.fromJson(
          options,
        ),
        _ => const WaterRouteOptions(),
      },
      waterBoatAskDismissed: json['water_boat_ask_dismissed'] as bool? ?? false,
      losAntenna: json['los_antenna'] as String? ?? 'handHeld',
      losRaisedM: (json['los_raised_m'] as num?)?.toDouble(),
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
      notifyOnNewMessage: json['notify_on_new_message'] as bool? ?? true,
      notifyOnNewChannelMessage:
          json['notify_on_new_channel_message'] as bool? ?? true,
      notifyOnMention: json['notify_on_mention'] as bool? ?? true,
      notifyOnNewAdvert: json['notify_on_new_advert'] as bool? ?? false,
      maxMessageRetries: json['max_message_retries'] as int? ?? 3,
      messageWaitLimitMinutes:
          json['message_wait_limit_minutes'] as int? ?? 60,
      maxChannelMessageRetries:
          json['max_channel_message_retries'] as int? ?? 1,
      themeMode: json['theme_mode'] as String? ?? 'dark',
      languageOverride: json['language_override'] as String?,
      appDebugLogEnabled: json['app_debug_log_enabled'] as bool? ?? false,
      pathGraphEnabled: json['path_graph_enabled'] as bool? ?? false,
      batteryChemistryByDeviceId:
          (json['battery_chemistry_by_device_id'] as Map?)?.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          ) ??
          {},
      batteryChemistryByRepeaterId:
          (json['battery_chemistry_by_repeater_id'] as Map?)?.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          ) ??
          {},
      unitSystem: parseUnitSystem(json['unit_system']),
      coordinateFormat:
          json['coordinate_format'] as String? ?? 'decimalDegrees',
      mutedChannels:
          ((json['muted_channels'] as List?)
              ?.map((e) => e.toString())
              .toSet()) ??
          {},
      mutedContacts:
          ((json['muted_contacts'] as List?)
              ?.map((e) => e.toString())
              .toSet()) ??
          {},
      mapShowDiscoveryContacts:
          json['map_show_discovery_contacts'] as bool? ?? true,
      tcpServerAddress: json['tcp_server_address'] as String? ?? '',
      tcpServerPort: json['tcp_server_port'] as int? ?? 0,
      jumpToOldestUnread: json['jump_to_oldest_unread'] as bool? ?? false,
      autoFavoriteOnChat: json['auto_favorite_on_chat'] as bool? ?? true,
      autoConnectLastDevice: json['auto_connect_last_device'] as bool? ?? true,
      incrementalContactSync: json['incremental_contact_sync'] as bool? ?? false,
      senderNameColors: json['sender_name_colors'] as bool? ?? true,
      mutedCountColor: json['muted_count_color'] as String? ?? 'red',
      showTextFormatting: json['show_text_formatting'] as bool? ?? true,
      showDrawings: json['drawing_show'] as bool? ?? true,
      drawingPenColor: json['drawing_pen_color'] as int? ?? defaultDrawingPenColor,
      drawingLineWidth: (json['drawing_line_width'] as num?)?.toDouble() ??
          defaultDrawingLineWidth,
      drawingGlow: json['drawing_glow'] as int? ?? defaultDrawingGlow,
      drawingScanlines:
          json['drawing_scanlines'] as int? ?? defaultDrawingScanlines,
      dmIdentityWarningDismissed:
          json['dm_identity_warning_dismissed'] as bool? ?? false,
      batterySleepWarningDismissed:
          json['battery_sleep_warning_dismissed'] as bool? ?? false,
      chartsNoticeDismissed: json['charts_notice_dismissed'] as bool? ?? false,
      healthCheckPromptSeen:
          json['health_check_prompt_seen'] as bool? ?? false,
      dismissedHealthRules:
          ((json['dismissed_health_rules'] as List?)
              ?.map((e) => e.toString())
              .toSet()) ??
          {},
      blockedContactKeys:
          ((json['blocked_contact_keys'] as List?)
              ?.map((e) => e.toString())
              .toSet()) ??
          {},
      blockedSenderNames:
          ((json['blocked_sender_names'] as List?)
              ?.map((e) => e.toString())
              .toSet()) ??
          {},
      recentReactions:
          (json['recent_reactions'] as List?)?.whereType<String>().toList() ??
          const [],
      pinnedChats:
          (json['pinned_chats'] as List?)?.whereType<String>().toList() ??
          const [],
      chatIcons: {
        for (final e in ((json['chat_icons'] as Map?) ?? const {}).entries)
          if (e.key is String) e.key as String: ?ChatIcon.fromJson(e.value),
      },
    );
  }

  AppSettings copyWith({
    bool? mapShowRepeaters,
    bool? mapShowChatNodes,
    bool? mapShowOtherNodes,
    bool? mapShowOverlaps,
    double? mapTimeFilterHours,
    bool? mapTimeFilterPins,
    bool? mapKeyPrefixEnabled,
    String? mapKeyPrefix,
    bool? mapShowMarkers,
    bool? mapShowGuessedLocations,
    bool? enableMessageTracing,
    bool? mapDownloadsWifiOnly,
    String? mapType,
    bool? mapContours,
    bool? mapHillShading,
    bool? mapPlaces,
    bool? mapTrex,
    bool? trexOffWarning,
    bool? mapParks,
    bool? mapDownloadedAreas,
    String? mapTheme,
    PathType? routePathType,
    RouteOptions? routeOptions,
    WaterRouteOptions? waterRouteOptions,
    bool? waterBoatAskDismissed,
    String? losAntenna,
    double? losRaisedM,
    bool? notificationsEnabled,
    bool? notifyOnNewMessage,
    bool? notifyOnNewChannelMessage,
    bool? notifyOnMention,
    bool? notifyOnNewAdvert,
    int? maxMessageRetries,
    int? messageWaitLimitMinutes,
    int? maxChannelMessageRetries,
    String? themeMode,
    Object? languageOverride = _unset,
    bool? appDebugLogEnabled,
    bool? pathGraphEnabled,
    Map<String, String>? batteryChemistryByDeviceId,
    Map<String, String>? batteryChemistryByRepeaterId,
    UnitSystem? unitSystem,
    String? coordinateFormat,
    Set<String>? mutedChannels,
    Set<String>? mutedContacts,
    bool? mapShowDiscoveryContacts,
    String? tcpServerAddress,
    int? tcpServerPort,
    bool? jumpToOldestUnread,
    bool? autoFavoriteOnChat,
    bool? autoConnectLastDevice,
    bool? incrementalContactSync,
    bool? senderNameColors,
    String? mutedCountColor,
    bool? showTextFormatting,
    bool? showDrawings,
    int? drawingPenColor,
    double? drawingLineWidth,
    int? drawingGlow,
    int? drawingScanlines,
    bool? dmIdentityWarningDismissed,
    bool? batterySleepWarningDismissed,
    bool? chartsNoticeDismissed,
    bool? healthCheckPromptSeen,
    Set<String>? dismissedHealthRules,
    Set<String>? blockedContactKeys,
    Set<String>? blockedSenderNames,
    List<String>? recentReactions,
    List<String>? pinnedChats,
    Map<String, ChatIcon>? chatIcons,
  }) {
    return AppSettings(
      mapShowRepeaters: mapShowRepeaters ?? this.mapShowRepeaters,
      mapShowChatNodes: mapShowChatNodes ?? this.mapShowChatNodes,
      mapShowOtherNodes: mapShowOtherNodes ?? this.mapShowOtherNodes,
      mapShowOverlaps: mapShowOverlaps ?? this.mapShowOverlaps,
      mapTimeFilterHours: mapTimeFilterHours ?? this.mapTimeFilterHours,
      mapTimeFilterPins: mapTimeFilterPins ?? this.mapTimeFilterPins,
      mapKeyPrefixEnabled: mapKeyPrefixEnabled ?? this.mapKeyPrefixEnabled,
      mapKeyPrefix: mapKeyPrefix ?? this.mapKeyPrefix,
      mapShowMarkers: mapShowMarkers ?? this.mapShowMarkers,
      mapShowGuessedLocations:
          mapShowGuessedLocations ?? this.mapShowGuessedLocations,
      enableMessageTracing: enableMessageTracing ?? this.enableMessageTracing,
      mapDownloadsWifiOnly: mapDownloadsWifiOnly ?? this.mapDownloadsWifiOnly,
      mapType: mapType ?? this.mapType,
      mapContours: mapContours ?? this.mapContours,
      mapHillShading: mapHillShading ?? this.mapHillShading,
      mapPlaces: mapPlaces ?? this.mapPlaces,
      mapTrex: mapTrex ?? this.mapTrex,
      trexOffWarning: trexOffWarning ?? this.trexOffWarning,
      mapParks: mapParks ?? this.mapParks,
      mapDownloadedAreas: mapDownloadedAreas ?? this.mapDownloadedAreas,
      mapTheme: mapTheme ?? this.mapTheme,
      routePathType: routePathType ?? this.routePathType,
      routeOptions: routeOptions ?? this.routeOptions,
      waterRouteOptions: waterRouteOptions ?? this.waterRouteOptions,
      waterBoatAskDismissed:
          waterBoatAskDismissed ?? this.waterBoatAskDismissed,
      losAntenna: losAntenna ?? this.losAntenna,
      losRaisedM: losRaisedM ?? this.losRaisedM,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notifyOnNewMessage: notifyOnNewMessage ?? this.notifyOnNewMessage,
      notifyOnNewChannelMessage:
          notifyOnNewChannelMessage ?? this.notifyOnNewChannelMessage,
      notifyOnMention: notifyOnMention ?? this.notifyOnMention,
      notifyOnNewAdvert: notifyOnNewAdvert ?? this.notifyOnNewAdvert,
      maxMessageRetries: maxMessageRetries ?? this.maxMessageRetries,
      messageWaitLimitMinutes:
          messageWaitLimitMinutes ?? this.messageWaitLimitMinutes,
      maxChannelMessageRetries:
          maxChannelMessageRetries ?? this.maxChannelMessageRetries,
      themeMode: themeMode ?? this.themeMode,
      languageOverride: languageOverride == _unset
          ? this.languageOverride
          : languageOverride as String?,
      appDebugLogEnabled: appDebugLogEnabled ?? this.appDebugLogEnabled,
      pathGraphEnabled: pathGraphEnabled ?? this.pathGraphEnabled,
      batteryChemistryByDeviceId:
          batteryChemistryByDeviceId ?? this.batteryChemistryByDeviceId,
      batteryChemistryByRepeaterId:
          batteryChemistryByRepeaterId ?? this.batteryChemistryByRepeaterId,
      unitSystem: unitSystem ?? this.unitSystem,
      coordinateFormat: coordinateFormat ?? this.coordinateFormat,
      mutedChannels: mutedChannels ?? this.mutedChannels,
      mutedContacts: mutedContacts ?? this.mutedContacts,
      mapShowDiscoveryContacts:
          mapShowDiscoveryContacts ?? this.mapShowDiscoveryContacts,
      tcpServerAddress: tcpServerAddress ?? this.tcpServerAddress,
      tcpServerPort: tcpServerPort ?? this.tcpServerPort,
      jumpToOldestUnread: jumpToOldestUnread ?? this.jumpToOldestUnread,
      autoFavoriteOnChat: autoFavoriteOnChat ?? this.autoFavoriteOnChat,
      autoConnectLastDevice:
          autoConnectLastDevice ?? this.autoConnectLastDevice,
      incrementalContactSync:
          incrementalContactSync ?? this.incrementalContactSync,
      senderNameColors: senderNameColors ?? this.senderNameColors,
      mutedCountColor: mutedCountColor ?? this.mutedCountColor,
      showTextFormatting: showTextFormatting ?? this.showTextFormatting,
      showDrawings: showDrawings ?? this.showDrawings,
      drawingPenColor: drawingPenColor ?? this.drawingPenColor,
      drawingLineWidth: drawingLineWidth ?? this.drawingLineWidth,
      drawingGlow: drawingGlow ?? this.drawingGlow,
      drawingScanlines: drawingScanlines ?? this.drawingScanlines,
      dmIdentityWarningDismissed:
          dmIdentityWarningDismissed ?? this.dmIdentityWarningDismissed,
      batterySleepWarningDismissed:
          batterySleepWarningDismissed ?? this.batterySleepWarningDismissed,
      chartsNoticeDismissed:
          chartsNoticeDismissed ?? this.chartsNoticeDismissed,
      healthCheckPromptSeen:
          healthCheckPromptSeen ?? this.healthCheckPromptSeen,
      dismissedHealthRules: dismissedHealthRules ?? this.dismissedHealthRules,
      blockedContactKeys: blockedContactKeys ?? this.blockedContactKeys,
      blockedSenderNames: blockedSenderNames ?? this.blockedSenderNames,
      recentReactions: recentReactions ?? this.recentReactions,
      pinnedChats: pinnedChats ?? this.pinnedChats,
      chatIcons: chatIcons ?? this.chatIcons,
    );
  }
}
