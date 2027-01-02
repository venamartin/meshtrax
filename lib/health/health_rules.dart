import '../connector/meshcore_connector.dart';
import '../models/app_settings.dart';
import '../models/channel.dart';
import '../models/device_backup.dart';
import '../models/radio_settings.dart';
import '../helpers/region_helper.dart';
import '../l10n/app_localizations.dart';
import '../models/trax.dart';
import '../services/app_settings_service.dart';
import '../services/battery_sleep_service.dart';
import '../services/heard_service.dart';
import '../services/notification_service.dart';
import '../services/trax_service.dart';
import '../utils/platform_info.dart';

/// The health check's rule list. Edit this file to change what the check
/// looks for. The words it shows are not here: they are the healthRule_*
/// keys in the ARB files (lib/l10n/app_*.arb), read in the app's language.
/// A new or changed text goes in all 18 ARB files, English and the 17
/// translations, then run `flutter gen-l10n`.
///
/// Each [HealthRule] has:
///   enabled   - false leaves the rule out of the check entirely
///   severity  - problem (red, listed first), suggestion (amber), tip (grey)
///   title     - the short line shown on the finding:
///               (l10n) => its healthRule_*Title key
///   why       - one or two plain sentences shown under the title:
///               (l10n) => its healthRule_*Why key
///   notes     - for us, never shown; what needs doing beyond on/off
///   check     - returns true when the finding applies
///   fix       - what the Fix button does; null = report only.
///               HealthFix.apply runs [apply] after a confirm dialog, which
///               shows [fixDescription]: (l10n) => its healthRule_*Fix key.
///               HealthFix.ask needs a value from the user, so the screen
///               opens [dialog] instead.
///   details   - optional extra lines shown under the why:
///               (ctx, l10n) => the lines
///   linkLabel, linkUrl - optional button that opens a web page; linkLabel
///               is (l10n) => a healthRule_* key
///   canFix    - optional; false hides the Fix button for this finding

// ---------------------------------------------------------------------------
// Plumbing
// ---------------------------------------------------------------------------

enum HealthSeverity { problem, suggestion, tip }

/// How the Fix button behaves for a rule.
enum HealthFix {
  /// Applies the recommended value straight away (after the confirm dialog).
  apply,

  /// Needs a value from the user; the screen opens the matching dialog.
  ask,
}

/// The existing screens a [HealthFix.ask] rule can send the user to.
enum HealthDialog {
  name,
  radioSettings,
  location,
  batterySettings,
  notificationSettings,
  sosSettings,
  soundSettings,
  heardCheck,
}

class HealthContext {
  final MeshCoreConnector connector;
  final AppSettingsService settingsService;

  /// False when the phone blocks notifications; null when it can't be known.
  final Future<bool?> Function() notificationsAllowed;

  /// False on Windows and Linux, where the app never shows a notification.
  final bool canShowNotifications;

  /// What the phone lets an SOS alert do; unknown where it can't be known.
  final Future<SosAlertState> Function() sosAlertState;

  /// The alarm volume an SOS alert sounds at, and its most; null where it
  /// can't be known.
  final Future<({int volume, int max})?> Function() alarmVolume;

  HealthContext(
    this.connector,
    this.settingsService, {
    Future<bool?> Function()? notificationsAllowed,
    bool? canShowNotifications,
    Future<SosAlertState> Function()? sosAlertState,
    Future<({int volume, int max})?> Function()? alarmVolume,
  }) : notificationsAllowed =
           notificationsAllowed ?? NotificationService().notificationsAllowed,
       canShowNotifications =
           canShowNotifications ??
           !(PlatformInfo.isWindows || PlatformInfo.isLinux),
       sosAlertState = sosAlertState ?? NotificationService().sosAlertState,
       alarmVolume = alarmVolume ?? NotificationService().alarmVolume;

  AppSettings get app => settingsService.settings;
  bool get radioConnected => connector.isConnected;
}

/// A rule's text in the app's language.
typedef HealthText = String Function(AppLocalizations l10n);

class HealthRule {
  final String id;
  final bool enabled;
  final HealthSeverity severity;
  final HealthText title;
  final HealthText why;
  final String notes;

  /// True when the rule needs a connected radio.
  final bool needsRadio;
  final Future<bool> Function(HealthContext ctx) check;
  final HealthFix? fix;
  final Future<void> Function(HealthContext ctx)? apply;

  /// What Fix will do, shown in the confirm dialog.
  final HealthText fixDescription;

  /// Where a [HealthFix.ask] rule sends the user.
  final HealthDialog? dialog;
  final List<String> Function(HealthContext ctx, AppLocalizations l10n)?
  details;
  final HealthText? linkLabel;
  final String? linkUrl;
  final bool Function(HealthContext ctx)? canFix;

  const HealthRule({
    required this.id,
    required this.enabled,
    required this.severity,
    required this.title,
    required this.why,
    this.notes = '',
    this.needsRadio = false,
    required this.check,
    this.fix,
    this.apply,
    this.fixDescription = _noText,
    this.dialog,
    this.details,
    this.linkLabel,
    this.linkUrl,
    this.canFix,
  });

  static String _noText(AppLocalizations l10n) => '';
}

// Shared helpers for the radio rules.

/// "#channel: region" for each channel whose own region no nearby repeater
/// said lately that it carries; empty until some repeater answered.
List<String> _regionsNotCarried(MeshCoreConnector connector) {
  final regions = connector.regionService;
  if (regions == null || !regions.hasRepeaterReports) return const [];
  return [
    for (final channel in connector.channels)
      if (regions.regionOf(channel.idKey) case final region?
          when RegionHelper.isRegionName(region) &&
              regions.carriersOf(region) == 0)
        '${channel.name}: $region',
  ];
}

/// The settings a radio ships with. They are also the app's EU/UK (Narrow) and
/// Switzerland presets, so only the user can say whether they are right.
bool _onFactoryRadioSettings(MeshCoreConnector c) =>
    c.currentFreqHz == 869618 &&
    c.currentBwHz == 62500 &&
    c.currentSf == 8 &&
    c.currentCr == 5;

/// Compares the version text, because the version code can't tell these
/// apart: 1.16.0, 1.17.0 and 1.17.1 all report code 13.
bool _firmwareOlderThan(MeshCoreConnector c, List<int> wanted) {
  final match = RegExp(r'(\d+)\.(\d+)\.(\d+)')
      .firstMatch(c.firmwareVersion ?? '');
  if (match == null) {
    final code = c.firmwareVerCode;
    return code != null && code < 13;
  }
  for (var i = 0; i < wanted.length; i++) {
    final part = int.parse(match.group(i + 1)!);
    if (part != wanted[i]) return part < wanted[i];
  }
  return false;
}

/// True when the radio has the Public channel and its messages would notify.
/// Muted follows the notification code: older versions saved mutes by name.
bool _publicChannelNotifies(HealthContext ctx) {
  final settings = ctx.settingsService;
  if (!ctx.app.notificationsEnabled || !ctx.app.notifyOnNewChannelMessage) {
    return false;
  }
  for (final channel in ctx.connector.channels) {
    if (!channel.isPublicChannel) continue;
    return !settings.isChannelMuted(channel.idKey) &&
        !settings.isChannelMuted(channel.name) &&
        !settings.isChannelMuted(channel.displayName);
  }
  return false;
}

/// TRAX mode: off the regular mesh on purpose, with repeat on. The TRAX
/// button shows it; the radio rules don't call it a problem.
bool _inTraxMode(MeshCoreConnector c) =>
    Trax.isOn(clientRepeat: c.clientRepeat, freqKhz: c.currentFreqHz);

bool _onAnyPreset(MeshCoreConnector c) {
  final freq = c.currentFreqHz;
  if (freq == null) return true; // unknown yet; don't flag
  return RadioSettings.presets.any(
    (p) =>
        p.$2.frequencyHz == freq &&
        p.$2.bandwidthHz == c.currentBwHz &&
        p.$2.sf == c.currentSf &&
        p.$2.cr == c.currentCr,
  );
}

bool _radioHasAutoAdd(MeshCoreConnector c) => firmwareSupports(
  RadioSetting.autoAdd,
  c.firmwareVerCode,
  c.firmwareVersion,
);

// ---------------------------------------------------------------------------
// The rules
// ---------------------------------------------------------------------------

final List<HealthRule> healthRules = [
  // ------------------------------------------------------------ Radio ------
  HealthRule(
    id: 'radio_name',
    enabled: true,
    severity: HealthSeverity.problem,
    title: (l10n) => l10n.healthRule_radioNameTitle,
    why: (l10n) => l10n.healthRule_radioNameWhy,
    needsRadio: true,
    check: (ctx) async => ctx.connector.hasFactoryName,
    fix: HealthFix.ask,
    dialog: HealthDialog.name,
    notes:
        'Opens the node name dialog. Other builds may set their own fixed '
        'names; add them to MeshCoreConnector.hasFactoryName as we find them.',
  ),
  HealthRule(
    id: 'radio_frequency',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioFrequencyTitle,
    why: (l10n) => l10n.healthRule_radioFrequencyWhy,
    needsRadio: true,
    check: (ctx) async =>
        !_onAnyPreset(ctx.connector) && !_inTraxMode(ctx.connector),
    fix: HealthFix.ask,
    dialog: HealthDialog.radioSettings,
    notes:
        'Opens the radio settings dialog so the user picks a preset. '
        'The factory settings match a preset, so radio_factory_settings '
        'covers those. Quiet in TRAX mode, which the TRAX button shows.',
  ),
  HealthRule(
    id: 'radio_factory_settings',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioFactorySettingsTitle,
    why: (l10n) => l10n.healthRule_radioFactorySettingsWhy,
    needsRadio: true,
    check: (ctx) async => _onFactoryRadioSettings(ctx.connector),
    fix: HealthFix.ask,
    dialog: HealthDialog.radioSettings,
    notes: 'Opens the radio settings dialog so the user picks a preset.',
  ),
  HealthRule(
    id: 'radio_position',
    enabled: false,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioPositionTitle,
    why: (_) => '',
    needsRadio: true,
    check: (ctx) async => !ctx.connector.hasSelfPosition,
    fix: HealthFix.ask,
    dialog: HealthDialog.location,
    notes:
        'Opens the location dialog. If the radio has GPS, the fix could '
        'turn GPS on instead.',
  ),
  HealthRule(
    id: 'radio_gps',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_radioGpsTitle,
    why: (_) => '',
    needsRadio: true,
    check: (ctx) async => ctx.connector.hasGps && !ctx.connector.gpsOn,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_radioGpsFix,
    apply: (ctx) => ctx.connector.setGps(true),
    notes: 'Only runs when the radio reports a GPS.',
  ),
  HealthRule(
    id: 'radio_auto_add_users',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioAutoAddUsersTitle,
    why: (l10n) => l10n.healthRule_radioAutoAddUsersWhy,
    needsRadio: true,
    check: (ctx) async =>
        _radioHasAutoAdd(ctx.connector) && ctx.connector.autoAddUsers == false,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_radioAutoAddUsersFix,
    apply: (ctx) => ctx.connector.setAutoAddConfig(users: true),
  ),
  HealthRule(
    id: 'radio_auto_add_repeaters',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioAutoAddRepeatersTitle,
    why: (l10n) => l10n.healthRule_radioAutoAddRepeatersWhy,
    needsRadio: true,
    check: (ctx) async => ctx.connector.autoAddRepeaters == true,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_radioAutoAddRepeatersFix,
    apply: (ctx) => ctx.connector.setAutoAddConfig(repeaters: false),
  ),
  HealthRule(
    id: 'radio_auto_add_rooms',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioAutoAddRoomsTitle,
    why: (l10n) => l10n.healthRule_radioAutoAddRoomsWhy,
    needsRadio: true,
    check: (ctx) async => ctx.connector.autoAddRoomServers == true,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_radioAutoAddRoomsFix,
    apply: (ctx) => ctx.connector.setAutoAddConfig(rooms: false),
  ),
  HealthRule(
    id: 'radio_auto_add_sensors',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioAutoAddSensorsTitle,
    why: (l10n) => l10n.healthRule_radioAutoAddSensorsWhy,
    needsRadio: true,
    check: (ctx) async => ctx.connector.autoAddSensors == true,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_radioAutoAddSensorsFix,
    apply: (ctx) => ctx.connector.setAutoAddConfig(sensors: false),
  ),
  HealthRule(
    id: 'radio_auto_add_overwrite_oldest',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioAutoAddOverwriteOldestTitle,
    why: (l10n) => l10n.healthRule_radioAutoAddOverwriteOldestWhy,
    needsRadio: true,
    check: (ctx) async =>
        _radioHasAutoAdd(ctx.connector) &&
        ctx.connector.autoAddOverwriteOldest == false,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_radioAutoAddOverwriteOldestFix,
    apply: (ctx) => ctx.connector.setAutoAddConfig(overwriteOldest: true),
  ),
  HealthRule(
    id: 'radio_client_repeat',
    enabled: false,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioClientRepeatTitle,
    why: (l10n) => l10n.healthRule_radioClientRepeatWhy,
    needsRadio: true,
    check: (ctx) async =>
        ctx.connector.clientRepeat == true && !_inTraxMode(ctx.connector),
    fix: HealthFix.ask,
    dialog: HealthDialog.radioSettings,
    notes:
        'Turning it off goes through the radio settings dialog, which '
        'knows the off-grid presets. Quiet in TRAX mode: repeat on an '
        'off-grid frequency is what TRAX mode is, and its button shows it.',
  ),
  HealthRule(
    id: 'radio_path_hash_width',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioPathHashWidthTitle,
    why: (l10n) => l10n.healthRule_radioPathHashWidthWhy,
    needsRadio: true,
    check: (ctx) async =>
        ctx.connector.pathHashByteWidth == 1 &&
        (ctx.connector.firmwareVerCode ?? 0) >= 10,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_radioPathHashWidthFix,
    apply: (ctx) => ctx.connector.setPathHashMode(1),
    notes:
        'Width is bytes per hop (1 = 1-byte, 2 = 2-byte). setPathHashMode takes '
        'width - 1 (0 = 1-byte, 1 = 2-byte). Firmware below code 10 has no '
        'setting for this.',
  ),
  HealthRule(
    id: 'radio_firmware',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioFirmwareTitle('1.17.1'),
    why: (l10n) => l10n.healthRule_radioFirmwareWhy,
    needsRadio: true,
    check: (ctx) async => _firmwareOlderThan(ctx.connector, [1, 17, 1]),
    linkLabel: (l10n) => l10n.healthRule_firmwareFlasher,
    linkUrl: 'https://flasher.meshcore.io',
    notes:
        "Report only. Change the version here and in the title's argument "
        'when we need a newer one.',
  ),
  HealthRule(
    id: 'radio_trax_firmware',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioTraxFirmwareTitle,
    why: (l10n) => l10n.healthRule_radioTraxFirmwareWhy,
    needsRadio: true,
    check: (ctx) async =>
        ctx.connector.firmwareVerCode != null &&
        !TraxService.supportedBy(ctx.connector),
    linkLabel: (l10n) => l10n.healthRule_firmwareFlasher,
    linkUrl: 'https://flasher.meshcore.io',
    notes:
        'Report only. Off-Grid Repeat came with ver code 9 (companion 1.13); '
        'TraxService.supportedBy decides. Quiet until the radio has said '
        'which firmware it runs.',
  ),
  HealthRule(
    id: 'radio_clock',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioClockTitle,
    why: (l10n) => l10n.healthRule_radioClockWhy,
    needsRadio: true,
    check: (ctx) async {
      final skew = ctx.connector.deviceClockSkew;
      return skew != null && skew.abs() > const Duration(minutes: 5);
    },
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_radioClockFix,
    apply: (ctx) => ctx.connector.syncTime(),
    canFix: (ctx) => !ctx.connector.deviceClockStuckAhead,
    details: (ctx, l10n) => [
      if (ctx.connector.deviceClockStuckAhead) l10n.healthRule_radioClockAhead,
    ],
    notes:
        'Messages from this app carry the phone time, not the radio time. A '
        'clock a few seconds fast is normal and cannot be wound back, so small '
        'differences are not flagged.',
  ),
  HealthRule(
    id: 'radio_contacts_full',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioContactsFullTitle,
    why: (l10n) => l10n.healthRule_radioContactsFullWhy,
    needsRadio: true,
    check: (ctx) async {
      final c = ctx.connector;
      if (c.autoAddOverwriteOldest != false || c.maxContacts == 0) return false;
      return c.contacts.length * 100 >= c.maxContacts * 90;
    },
    notes:
        'Only when overwrite oldest is off: with it on, a full list is normal. '
        'Fix could offer the purge of old discovered contacts.',
  ),
  HealthRule(
    id: 'radio_storage_full',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioStorageFullTitle,
    why: (l10n) => l10n.healthRule_radioStorageFullWhy,
    needsRadio: true,
    check: (ctx) async {
      final c = ctx.connector;
      final used = c.storageUsedKb, total = c.storageTotalKb;
      if (used == null || total == null || total == 0) return false;
      return used * 100 >= total * 90;
    },
  ),
  HealthRule(
    id: 'radio_battery_low',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_radioBatteryLowTitle,
    why: (_) => '',
    needsRadio: true,
    check: (ctx) async {
      final pct = ctx.connector.batteryPercent;
      return pct != null && pct < 20;
    },
    notes: 'Probably noise; the battery already shows in the app bar.',
  ),
  HealthRule(
    id: 'radio_channels',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_radioChannelsTitle,
    why: (l10n) => l10n.healthRule_radioChannelsWhy,
    needsRadio: true,
    check: (ctx) async => ctx.connector.channelHealthWarnings.isNotEmpty,
    details: (ctx, _) => ctx.connector.channelHealthWarnings,
    notes: 'Fix could offer to delete the extra slot.',
  ),
  HealthRule(
    id: 'radio_second_app',
    enabled: true,
    severity: HealthSeverity.problem,
    title: (l10n) => l10n.healthRule_radioSecondAppTitle,
    why: (l10n) => l10n.healthRule_radioSecondAppWhy,
    needsRadio: true,
    check: (ctx) async => ctx.connector.secondAppSuspected,
  ),
  HealthRule(
    id: 'regions_no_plain_nearby',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_regionsNoPlainNearbyTitle,
    why: (l10n) => l10n.healthRule_regionsNoPlainNearbyWhy,
    check: (ctx) async =>
        ctx.connector.regionService?.nearbyRefuseNoRegion == true,
    notes: 'From the regions repeaters told us after a Discover the user '
        'started (RegionService.nearbyRefuseNoRegion).',
  ),
  HealthRule(
    id: 'regions_channel_not_carried',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_regionsChannelNotCarriedTitle,
    why: (l10n) => l10n.healthRule_regionsChannelNotCarriedWhy,
    check: (ctx) async => _regionsNotCarried(ctx.connector).isNotEmpty,
    details: (ctx, _) => _regionsNotCarried(ctx.connector),
  ),

  // --------------------------------------------------------- App: map ------
  HealthRule(
    id: 'app_map_wifi_only',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appMapWifiOnlyTitle,
    why: (_) => '',
    check: (ctx) async => !ctx.app.mapDownloadsWifiOnly,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appMapWifiOnlyFix,
    apply: (ctx) => ctx.settingsService.setMapDownloadsWifiOnly(true),
  ),
  HealthRule(
    id: 'app_map_theme',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appMapThemeTitle,
    why: (_) => '',
    check: (ctx) async => ctx.app.mapTheme != 'light',
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appMapThemeFix,
    apply: (ctx) => ctx.settingsService.setMapTheme('light'),
    notes: 'light reads better outdoors (owner, 2026-10-20).',
  ),
  // Other map toggles (repeaters, chat nodes, other nodes, overlaps, time
  // filter, key prefix, markers, guessed locations, discovery contacts, map
  // type, contours, hill shading, downloaded areas, map source) are view
  // preferences; add a rule here if one matters.

  // ------------------------------------------------- App: notifications ----
  HealthRule(
    id: 'app_notifications_off',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appNotificationsOffTitle,
    why: (l10n) => l10n.healthRule_appNotificationsOffWhy,
    check: (ctx) async =>
        ctx.canShowNotifications && !ctx.app.notificationsEnabled,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appNotificationsOffFix,
    apply: (ctx) => ctx.settingsService.setNotificationsEnabled(true),
    notes: 'OS-level permission is app_notifications_blocked.',
  ),
  HealthRule(
    id: 'app_notifications_blocked',
    enabled: true,
    severity: HealthSeverity.problem,
    title: (l10n) => l10n.healthRule_appNotificationsBlockedTitle,
    why: (l10n) => l10n.healthRule_appNotificationsBlockedWhy,
    check: (ctx) async =>
        ctx.app.notificationsEnabled &&
        await ctx.notificationsAllowed() == false,
    fix: HealthFix.ask,
    dialog: HealthDialog.notificationSettings,
    notes:
        'Asks the device; if it will not ask again, opens its settings. Also '
        'covers a blocked message or channel category on Android and alerts '
        'turned off on iOS and macOS. Unknown on Windows and Linux, so those '
        'pass.',
  ),
  HealthRule(
    id: 'app_sos_dnd',
    enabled: true,
    severity: HealthSeverity.problem,
    title: (l10n) => l10n.healthRule_appSosDndTitle,
    why: (l10n) => l10n.healthRule_appSosDndWhy,
    check: (ctx) async =>
        ctx.app.notificationsEnabled &&
        switch (await ctx.sosAlertState()) {
          SosAlertState.silencedByDnd || SosAlertState.blocked => true,
          SosAlertState.throughDnd || SosAlertState.unknown => false,
        },
    fix: HealthFix.ask,
    dialog: HealthDialog.sosSettings,
    notes:
        'Android only: elsewhere the state is unknown and the rule passes. '
        'Fix (fixSosAlerts) first says where the switch is, then opens it: '
        'on Samsung the Do not disturb page (App notifications → Add apps; '
        'its category page has no such switch), elsewhere the SOS alerts '
        'category, made first so its page exists, with Override Do Not '
        'Disturb. Also flags SOS alerts turned off on the phone; Fix then '
        'opens the category page. With notifications off in the app, '
        'app_notifications_off speaks instead (owner, 2026-11-18).',
  ),
  HealthRule(
    id: 'app_sos_alarm_volume',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appSosAlarmVolumeTitle,
    why: (l10n) => l10n.healthRule_appSosAlarmVolumeWhy,
    check: (ctx) async {
      if (!ctx.app.notificationsEnabled) return false;
      final alarm = await ctx.alarmVolume();
      if (alarm == null) return false;
      return alarm.volume == 0 || alarm.volume * 3 < alarm.max;
    },
    fix: HealthFix.ask,
    dialog: HealthDialog.soundSettings,
    notes:
        'Android only (MainActivity getAlarmVolume). Flags 0 and anything '
        "under a third of the alarm stream's most. Fix opens the phone's "
        'sound settings (owner, 2026-11-18).',
  ),
  HealthRule(
    id: 'app_notify_dm',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appNotifyDmTitle,
    why: (l10n) => l10n.healthRule_appNotifyDmWhy,
    check: (ctx) async =>
        ctx.canShowNotifications &&
        ctx.app.notificationsEnabled &&
        !ctx.app.notifyOnNewMessage,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appNotifyDmFix,
    apply: (ctx) => ctx.settingsService.setNotifyOnNewMessage(true),
  ),
  HealthRule(
    id: 'app_notify_channel',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appNotifyChannelTitle,
    why: (l10n) => l10n.healthRule_appNotifyChannelWhy,
    check: (ctx) async =>
        ctx.canShowNotifications &&
        ctx.app.notificationsEnabled &&
        !ctx.app.notifyOnNewChannelMessage,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appNotifyChannelFix,
    apply: (ctx) => ctx.settingsService.setNotifyOnNewChannelMessage(true),
  ),
  HealthRule(
    id: 'app_notify_mention',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appNotifyMentionTitle,
    why: (l10n) => l10n.healthRule_appNotifyMentionWhy,
    check: (ctx) async =>
        ctx.canShowNotifications &&
        ctx.app.notificationsEnabled &&
        !ctx.app.notifyOnMention,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appNotifyMentionFix,
    apply: (ctx) => ctx.settingsService.setNotifyOnMention(true),
  ),
  HealthRule(
    id: 'app_notify_advert',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appNotifyAdvertTitle,
    why: (l10n) => l10n.healthRule_appNotifyAdvertWhy,
    check: (ctx) async =>
        ctx.canShowNotifications &&
        ctx.app.notificationsEnabled &&
        ctx.app.notifyOnNewAdvert,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appNotifyAdvertFix,
    apply: (ctx) => ctx.settingsService.setNotifyOnNewAdvert(false),
    notes: 'Default off; on is noisy in a busy mesh.',
  ),
  HealthRule(
    id: 'app_notify_public_channel',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appNotifyPublicChannelTitle,
    why: (l10n) => l10n.healthRule_appNotifyPublicChannelWhy,
    check: (ctx) async =>
        ctx.canShowNotifications && _publicChannelNotifies(ctx),
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appNotifyPublicChannelFix,
    apply: (ctx) => ctx.settingsService.muteChannel(Channel.publicChannelPsk),
    notes:
        'Muted by default for new installs (owner rule: defaults match the '
        'rules). The other notification rules stay quiet with the master '
        'switch off, because app_notifications_off already covers that.',
  ),

  // ---------------------------------------------------- App: messaging -----
  HealthRule(
    id: 'app_message_tracing',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appMessageTracingTitle,
    why: (_) => '',
    check: (ctx) async => !ctx.app.enableMessageTracing,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appMessageTracingFix,
    apply: (ctx) => ctx.settingsService.setEnableMessageTracing(true),
  ),
  HealthRule(
    id: 'app_dm_retries',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appDmRetriesTitle,
    why: (l10n) => l10n.healthRule_appDmRetriesWhy,
    check: (ctx) async => ctx.app.maxMessageRetries < 4,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appDmRetriesFix,
    apply: (ctx) => ctx.settingsService.setMaxMessageRetries(4),
    notes:
        '4 and 5 both pass. Attempts at each setting: path_selection.dart, '
        'planAttempts (the last 2 are floods from 3 tries up, and with '
        'Pathfinder on a route slot it cannot fill floods too).',
  ),
  HealthRule(
    id: 'app_channel_retries',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appChannelRetriesTitle,
    why: (_) => '',
    check: (ctx) async => ctx.app.maxChannelMessageRetries != 1,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appChannelRetriesFix,
    apply: (ctx) => ctx.settingsService.setMaxChannelMessageRetries(1),
  ),
  HealthRule(
    id: 'app_heard_check',
    enabled: true,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appHeardCheckTitle,
    why: (l10n) => l10n.healthRule_appHeardCheckWhy,
    check: (ctx) async => !HeardService.instance.enabled,
    fix: HealthFix.ask,
    dialog: HealthDialog.heardCheck,
    notes:
        'Owner, 2026-12-31, and 2027-01-01: a tip, with a short reason in '
        'plain words. Fix is the switch in App settings (turnOnHeardCheck): '
        'with no server saved it asks for one first. Off is the default, '
        'since it needs a server picked, so this is the one finding the '
        "app's default settings raise. No server covers every area, so the "
        "text names Don't show again for someone with no observers nearby.",
  ),
  HealthRule(
    id: 'app_channel_retries_observers',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appChannelRetriesObserversTitle,
    why: (l10n) => l10n.healthRule_appChannelRetriesObserversWhy,
    check: (ctx) async =>
        HeardService.instance.enabled && ctx.app.maxChannelMessageRetries < 2,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appChannelRetriesObserversFix,
    apply: (ctx) => ctx.settingsService.setMaxChannelMessageRetries(2),
    notes: 'Owner, 2026-11-17: 2 or 3 with traxheard on; the slider goes to 3.',
  ),
  HealthRule(
    id: 'app_auto_favorite',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appAutoFavoriteTitle,
    why: (l10n) => l10n.healthRule_appAutoFavoriteWhy,
    check: (ctx) async => !ctx.app.autoFavoriteOnChat,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appAutoFavoriteFix,
    apply: (ctx) => ctx.settingsService.setAutoFavoriteOnChat(true),
  ),
  HealthRule(
    id: 'app_jump_to_oldest_unread',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appJumpToOldestUnreadTitle,
    why: (l10n) => l10n.healthRule_appJumpToOldestUnreadWhy,
    check: (ctx) async => !ctx.app.jumpToOldestUnread,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appJumpToOldestUnreadFix,
    apply: (ctx) => ctx.settingsService.setJumpToOldestUnread(true),
  ),
  HealthRule(
    id: 'app_sender_name_colors',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appSenderNameColorsTitle,
    why: (l10n) => l10n.healthRule_appSenderNameColorsWhy,
    check: (ctx) async => !ctx.app.senderNameColors,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appSenderNameColorsFix,
    apply: (ctx) => ctx.settingsService.setSenderNameColors(true),
  ),
  HealthRule(
    id: 'app_text_formatting',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appTextFormattingTitle,
    why: (l10n) => l10n.healthRule_appTextFormattingWhy,
    check: (ctx) async => !ctx.app.showTextFormatting,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appTextFormattingFix,
    apply: (ctx) => ctx.settingsService.setShowTextFormatting(true),
  ),

  // --------------------------------------------------- App: connection -----
  HealthRule(
    id: 'app_auto_connect',
    enabled: false,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appAutoConnectTitle,
    why: (_) => '',
    check: (ctx) async => !ctx.app.autoConnectLastDevice,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appAutoConnectFix,
    apply: (ctx) => ctx.settingsService.setAutoConnectLastDevice(true),
  ),
  HealthRule(
    id: 'app_incremental_sync',
    enabled: true,
    severity: HealthSeverity.tip,
    title: (l10n) => l10n.healthRule_appIncrementalSyncTitle,
    why: (l10n) => l10n.healthRule_appIncrementalSyncWhy,
    check: (ctx) async => !ctx.app.incrementalContactSync,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appIncrementalSyncFix,
    apply: (ctx) => ctx.settingsService.setIncrementalContactSync(true),
    notes:
        'On by default for new installs (owner, 2026-10-31). Existing users '
        'keep their saved value, so this tip reaches the ones who have it off.',
  ),

  // --------------------------------------------------- App: Pathfinder -----
  HealthRule(
    id: 'app_pathfinder',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appPathfinderTitle,
    why: (l10n) => l10n.healthRule_appPathfinderWhy,
    check: (ctx) async => !ctx.app.pathGraphEnabled,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appPathfinderFix,
    apply: (ctx) => ctx.settingsService.setPathGraphEnabled(true),
    notes:
        'On by default for new installs (owner, 2026-10-31). Existing users '
        'keep their saved value, so this reaches the ones who have it off.',
  ),

  // ------------------------------------------------------ App: general -----
  HealthRule(
    id: 'app_debug_log',
    enabled: true,
    severity: HealthSeverity.suggestion,
    title: (l10n) => l10n.healthRule_appDebugLogTitle,
    why: (l10n) => l10n.healthRule_appDebugLogWhy,
    check: (ctx) async => ctx.app.appDebugLogEnabled,
    fix: HealthFix.apply,
    fixDescription: (l10n) => l10n.healthRule_appDebugLogFix,
    apply: (ctx) => ctx.settingsService.setAppDebugLogEnabled(false),
  ),
  HealthRule(
    id: 'app_battery_sleep',
    enabled: true,
    severity: HealthSeverity.problem,
    title: (l10n) => l10n.healthRule_appBatterySleepTitle,
    why: (l10n) => l10n.healthRule_appBatterySleepWhy,
    check: (ctx) async => BatterySleepService.shouldWarn(),
    fix: HealthFix.ask,
    dialog: HealthDialog.batterySettings,
    notes: 'Android only.',
  ),
  // theme, languageOverride, unitSystem, battery chemistry: taste or
  // per-device; no rule.
];
