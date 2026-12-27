import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxcoords/traxcoords.dart' show CoordFormat;
import 'package:traxmap/traxmap.dart' show PackKind;
import 'package:url_launcher/url_launcher.dart';

import '../connector/meshcore_connector.dart';
import '../helpers/position_text.dart';
import '../l10n/l10n.dart';
import '../models/app_settings.dart';
import '../services/app_settings_service.dart';
import '../services/battery_sleep_service.dart';
import '../services/chat_text_scale_service.dart';
import '../services/map_packs_service.dart';
import '../services/notification_service.dart';
import '../services/poi_service.dart';
import '../services/routing_service.dart';
import '../services/ui_view_state_service.dart';
import '../services/water_routing_service.dart';
import '../utils/platform_info.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/heard_check_settings.dart';
import '../utils/format_bytes.dart';
import '../widgets/routing_dialog.dart';
import '../widgets/sos_dnd_dialog.dart';
import '../helpers/snack_bar_builder.dart';
import 'drawing_settings_screen.dart';
import 'offline_maps_screen.dart';
import 'path_graph_screen.dart';
import '../services/photo_mesh.dart' show photosSupported;
import '../widgets/photo_settings_section.dart';
import '../widgets/repair_settings_tile.dart';
import '../widgets/voice_settings_section.dart';
import '../widgets/unread_badge.dart';

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AdaptiveAppBarTitle(context.l10n.appSettings_title),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: Consumer2<AppSettingsService, MeshCoreConnector>(
          builder: (context, settingsService, connector, child) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildConnectionCard(context, settingsService),
                const SizedBox(height: 16),
                _buildPrivacyCard(context, settingsService, connector),
                const SizedBox(height: 16),
                _buildAppearanceCard(context, settingsService),
                const SizedBox(height: 16),
                _buildNotificationsCard(context, settingsService),
                const SizedBox(height: 16),
                _buildMessagingCard(context, settingsService, connector),
                const SizedBox(height: 16),
                _buildContactsCard(context, settingsService),
                const SizedBox(height: 16),

                _buildBatteryCard(context, settingsService, connector),
                const SizedBox(height: 16),
                _buildMapSettingsCard(context, settingsService),
                const SizedBox(height: 16),
                _buildDebugCard(context, settingsService),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPrivacyCard(
    BuildContext context,
    AppSettingsService settingsService,
    MeshCoreConnector connector,
  ) {
    final blockedKeys = settingsService.settings.blockedContactKeys.toList();
    final blockedNames = settingsService.settings.blockedSenderNames.toList();
    final hasBlocked = blockedKeys.isNotEmpty || blockedNames.isNotEmpty;

    String contactName(String keyHex) {
      for (final c in connector.contacts) {
        if (c.publicKeyHex == keyHex) return c.name;
      }
      return keyHex.length > 12 ? '${keyHex.substring(0, 12)}…' : keyHex;
    }

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Privacy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of Use'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => launchUrl(
              Uri.parse(
                'https://github.com/venamartin/meshtrax/blob/master/docs/terms.md',
              ),
              mode: LaunchMode.externalApplication,
            ),
          ),
          const Divider(height: 1),
          if (!hasBlocked)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                'No blocked users. Long-press a message to block or report a '
                'sender.',
              ),
            )
          else ...[
            for (final key in blockedKeys)
              ListTile(
                leading: const Icon(Icons.block),
                title: Text(contactName(key)),
                subtitle: const Text('Blocked contact'),
                trailing: TextButton(
                  onPressed: () => settingsService.unblockContact(key),
                  child: const Text('Unblock'),
                ),
              ),
            for (final name in blockedNames)
              ListTile(
                leading: const Icon(Icons.block),
                title: Text(name),
                subtitle: const Text('Blocked channel sender'),
                trailing: TextButton(
                  onPressed: () => settingsService.unblockSender(name),
                  child: const Text('Unblock'),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectionCard(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Connection',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.bluetooth_connected),
            title: const Text('Auto-connect on startup'),
            subtitle: const Text(
              'Automatically connect to the last Bluetooth device when the app '
              'opens. Disconnect from the menu to choose a different device.',
            ),
            value: settingsService.settings.autoConnectLastDevice,
            onChanged: (value) {
              settingsService.setAutoConnectLastDevice(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceCard(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              context.l10n.appSettings_appearance,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text(context.l10n.appSettings_theme),
            subtitle: Text(
              _themeModeLabel(context, settingsService.settings.themeMode),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemeModeDialog(context, settingsService),
          ),
          const Divider(height: 1),
          Builder(
            builder: (context) {
              final scale = context.select<ChatTextScaleService, double>(
                (service) => service.scale,
              );
              return ListTile(
                leading: const Icon(Icons.zoom_in_outlined),
                title: Text(context.l10n.appSettings_zoomLevel),
                subtitle: Text('${scale.toStringAsFixed(2)}x'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showZoomLevelDialog(context),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.language_outlined),
            title: Text(context.l10n.appSettings_language),
            subtitle: Text(
              _languageLabel(
                context,
                settingsService.settings.languageOverride,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguageDialog(context, settingsService),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.location_searching),
            title: Text(context.l10n.appSettings_enableMessageTracing),
            subtitle: Text(
              context.l10n.appSettings_enableMessageTracingSubtitle,
            ),
            value: settingsService.settings.enableMessageTracing,
            onChanged: (value) {
              settingsService.setEnableMessageTracing(value);
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.palette_outlined),
            title: Text(context.l10n.appSettings_senderNameColors),
            subtitle: Text(context.l10n.appSettings_senderNameColorsSubtitle),
            value: settingsService.settings.senderNameColors,
            onChanged: (value) {
              settingsService.setSenderNameColors(value);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.notifications_off_outlined),
            title: Text(context.l10n.appSettings_mutedCount),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _mutedCountColors(context, settingsService),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsCard(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              context.l10n.appSettings_notifications,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(context.l10n.appSettings_enableNotifications),
            subtitle: Text(
              context.l10n.appSettings_enableNotificationsSubtitle,
            ),
            value: settingsService.settings.notificationsEnabled,
            onChanged: (value) async {
              if (value) {
                // Request permission when enabling
                final granted = await NotificationService()
                    .requestPermissions();
                if (!granted) {
                  if (context.mounted) {
                    showDismissibleSnackBar(
                      context,
                      content: Text(
                        context.l10n.appSettings_notificationPermissionDenied,
                      ),
                      duration: const Duration(seconds: 2),
                    );
                  }
                  return;
                }
              }

              await settingsService.setNotificationsEnabled(value);
              if (context.mounted) {
                showDismissibleSnackBar(
                  context,
                  content: Text(
                    value
                        ? context.l10n.appSettings_notificationsEnabled
                        : context.l10n.appSettings_notificationsDisabled,
                  ),
                  duration: const Duration(seconds: 2),
                );
              }
            },
          ),
          if (PlatformInfo.isAndroid) ...[
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.battery_saver_outlined),
              title: Text(context.l10n.batterySleep_settingsTile),
              subtitle: Text(context.l10n.batterySleep_settingsTileSubtitle),
              trailing: const Icon(Icons.open_in_new),
              onTap: BatterySleepService.openSettings,
            ),
          ],
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              Icons.message_outlined,
              color: settingsService.settings.notificationsEnabled
                  ? null
                  : Colors.grey,
            ),
            title: Text(
              context.l10n.appSettings_messageNotifications,
              style: TextStyle(
                color: settingsService.settings.notificationsEnabled
                    ? null
                    : Colors.grey,
              ),
            ),
            subtitle: Text(
              context.l10n.appSettings_messageNotificationsSubtitle,
              style: TextStyle(
                color: settingsService.settings.notificationsEnabled
                    ? null
                    : Colors.grey,
              ),
            ),
            value: settingsService.settings.notifyOnNewMessage,
            onChanged: settingsService.settings.notificationsEnabled
                ? (value) {
                    settingsService.setNotifyOnNewMessage(value);
                  }
                : null,
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              Icons.forum_outlined,
              color: settingsService.settings.notificationsEnabled
                  ? null
                  : Colors.grey,
            ),
            title: Text(
              context.l10n.appSettings_channelMessageNotifications,
              style: TextStyle(
                color: settingsService.settings.notificationsEnabled
                    ? null
                    : Colors.grey,
              ),
            ),
            subtitle: Text(
              context.l10n.appSettings_channelMessageNotificationsSubtitle,
              style: TextStyle(
                color: settingsService.settings.notificationsEnabled
                    ? null
                    : Colors.grey,
              ),
            ),
            value: settingsService.settings.notifyOnNewChannelMessage,
            onChanged: settingsService.settings.notificationsEnabled
                ? (value) {
                    settingsService.setNotifyOnNewChannelMessage(value);
                  }
                : null,
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              Icons.alternate_email,
              color: settingsService.settings.notificationsEnabled
                  ? null
                  : Colors.grey,
            ),
            title: Text(
              context.l10n.appSettings_mentionNotifications,
              style: TextStyle(
                color: settingsService.settings.notificationsEnabled
                    ? null
                    : Colors.grey,
              ),
            ),
            subtitle: Text(
              context.l10n.appSettings_mentionNotificationsSubtitle,
              style: TextStyle(
                color: settingsService.settings.notificationsEnabled
                    ? null
                    : Colors.grey,
              ),
            ),
            value: settingsService.settings.notifyOnMention,
            onChanged: settingsService.settings.notificationsEnabled
                ? (value) {
                    settingsService.setNotifyOnMention(value);
                  }
                : null,
          ),
          if (PlatformInfo.isMobile || PlatformInfo.isMacOS) ...[
            const Divider(height: 1),
            SosAlertsTile(
              enabled: settingsService.settings.notificationsEnabled,
            ),
          ],
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              Icons.cell_tower,
              color: settingsService.settings.notificationsEnabled
                  ? null
                  : Colors.grey,
            ),
            title: Text(
              context.l10n.appSettings_advertisementNotifications,
              style: TextStyle(
                color: settingsService.settings.notificationsEnabled
                    ? null
                    : Colors.grey,
              ),
            ),
            subtitle: Text(
              context.l10n.appSettings_advertisementNotificationsSubtitle,
              style: TextStyle(
                color: settingsService.settings.notificationsEnabled
                    ? null
                    : Colors.grey,
              ),
            ),
            value: settingsService.settings.notifyOnNewAdvert,
            onChanged: settingsService.settings.notificationsEnabled
                ? (value) {
                    settingsService.setNotifyOnNewAdvert(value);
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildContactsCard(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Contacts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.star_border),
            title: const Text('Auto set as favorite on chat'),
            subtitle: const Text(
              'Automatically mark a contact as a favorite when starting a chat. '
              'The hardware will possibly overwrite a contact that is not a favorite, '
              'so it is recommended to keep this enabled.',
            ),
            value: settingsService.settings.autoFavoriteOnChat,
            onChanged: (value) {
              settingsService.setAutoFavoriteOnChat(value);
              showDismissibleSnackBar(
                context,
                content: Text(
                  value ? 'Auto-favorite enabled' : 'Auto-favorite disabled',
                ),
                duration: const Duration(seconds: 2),
              );
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.sync_outlined),
            title: Text(context.l10n.appSettings_incrementalContactSync),
            subtitle: Text(
              context.l10n.appSettings_incrementalContactSyncSubtitle,
            ),
            value: settingsService.settings.incrementalContactSync,
            onChanged: settingsService.setIncrementalContactSync,
          ),
        ],
      ),
    );
  }

  Widget _buildMessagingCard(
    BuildContext context,
    AppSettingsService settingsService,
    MeshCoreConnector connector,
  ) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              context.l10n.appSettings_messaging,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Consumer<UiViewStateService>(
            builder: (context, uiState, _) {
              return Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.gif_box_outlined),
                    title: const Text("Inline GIFs"),
                    subtitle: const Text(
                      "Render Giphy links as animated GIFs in chat",
                    ),
                    value: uiState.renderGifs,
                    onChanged: (value) => uiState.setRenderGifs(value),
                  ),
                  if (uiState.renderGifs) ...[
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.play_circle_outline),
                      title: Text(context.l10n.appSettings_autoPlayGifs),
                      subtitle: Text(
                        context.l10n.appSettings_autoPlayGifsSubtitle,
                      ),
                      value: uiState.autoPlayGifs,
                      onChanged: uiState.setAutoPlayGifs,
                    ),
                  ],
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.link),
                    title: const Text("Send GIFs as links"),
                    subtitle: const Text(
                      "Sends a Giphy https link instead of a g: code. "
                      "People on apps that can't decode g: codes can tap "
                      "the link to see the GIF.",
                    ),
                    value: uiState.sendGifsAsLinks,
                    onChanged: (value) => uiState.setSendGifsAsLinks(value),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.smart_display_outlined),
                    title: Text(context.l10n.appSettings_youTubeThumbnails),
                    subtitle: Text(
                      context.l10n.appSettings_youTubeThumbnailsSubtitle,
                    ),
                    value: uiState.youTubeThumbnails,
                    onChanged: uiState.setYouTubeThumbnails,
                  ),
                ],
              );
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.format_bold),
            title: Text(context.l10n.appSettings_showTextFormatting),
            subtitle: Text(context.l10n.appSettings_showTextFormattingSubtitle),
            value: settingsService.settings.showTextFormatting,
            onChanged: settingsService.setShowTextFormatting,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.draw_outlined),
            title: Text(context.l10n.appSettings_drawings),
            subtitle: Text(context.l10n.appSettings_drawingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DrawingSettingsScreen()),
            ),
          ),
          if (photosSupported) ...[
            const Divider(height: 1),
            const PhotoSettingsSection(),
            // Voice notes run where photos do (LiteRT).
            const Divider(height: 1),
            const VoiceSettingsSection(),
          ],
          // Every platform holds TREX, so may answer asks for them.
          const Divider(height: 1),
          const RepairSettingsTile(),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.vertical_align_top),
            title: Text(context.l10n.appSettings_jumpToOldestUnread),
            subtitle: Text(context.l10n.appSettings_jumpToOldestUnreadSubtitle),
            value: settingsService.settings.jumpToOldestUnread,
            onChanged: settingsService.setJumpToOldestUnread,
          ),
          const Divider(height: 1),
          ListTile(
            title: Row(
              children: [
                Expanded(
                  child: Text(context.l10n.appSettings_maxDirectMessageTries),
                ),
                Text('${settingsService.settings.maxMessageRetries}'),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.appSettings_maxDirectMessageTriesSubtitle),
                Slider(
                  value: settingsService.settings.maxMessageRetries.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: settingsService.settings.maxMessageRetries.toString(),
                  onChanged: (value) =>
                      settingsService.setMaxMessageRetries(value.toInt()),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: Row(
              children: [
                Expanded(child: Text(context.l10n.appSettings_messageWaitLimit)),
                Text(_waitLimitLabel(
                    context, settingsService.settings.messageWaitLimitMinutes)),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.appSettings_messageWaitLimitSubtitle),
                Slider(
                  value: _waitLimitIndex(
                          settingsService.settings.messageWaitLimitMinutes)
                      .toDouble(),
                  max: (_waitLimits.length - 1).toDouble(),
                  divisions: _waitLimits.length - 1,
                  label: _waitLimitLabel(context,
                      settingsService.settings.messageWaitLimitMinutes),
                  onChanged: (value) => settingsService
                      .setMessageWaitLimitMinutes(_waitLimits[value.toInt()]),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: Row(
              children: [
                Expanded(
                  child: Text(context.l10n.appSettings_maxChannelMessageRetries),
                ),
                Text('${settingsService.settings.maxChannelMessageRetries}'),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.appSettings_maxChannelMessageRetriesSubtitle),
                Slider(
                  value: settingsService.settings.maxChannelMessageRetries
                      .toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  label: settingsService.settings.maxChannelMessageRetries
                      .toString(),
                  onChanged: (value) => settingsService
                      .setMaxChannelMessageRetries(value.toInt()),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const HeardCheckSettings(),
          const Divider(height: 1),
          ListTile(
            leading: const RoutingIcon(),
            title: Text(context.l10n.settings_pathGraph),
            subtitle: Text(context.l10n.settings_pathGraphSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PathGraphScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSettingsCard(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    final hours = settingsService.settings.mapTimeFilterHours;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              context.l10n.appSettings_mapDisplay,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.router_outlined),
            title: Text(context.l10n.appSettings_showRepeaters),
            subtitle: Text(context.l10n.appSettings_showRepeatersSubtitle),
            value: settingsService.settings.mapShowRepeaters,
            onChanged: (value) {
              settingsService.setMapShowRepeaters(value);
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.chat_outlined),
            title: Text(context.l10n.appSettings_showChatNodes),
            subtitle: Text(context.l10n.appSettings_showChatNodesSubtitle),
            value: settingsService.settings.mapShowChatNodes,
            onChanged: (value) {
              settingsService.setMapShowChatNodes(value);
            },
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.people_outline),
            title: Text(context.l10n.appSettings_showOtherNodes),
            subtitle: Text(context.l10n.appSettings_showOtherNodesSubtitle),
            value: settingsService.settings.mapShowOtherNodes,
            onChanged: (value) {
              settingsService.setMapShowOtherNodes(value);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.timer_outlined),
            title: Text(context.l10n.appSettings_timeFilter),
            subtitle: Text(
              hours == 0
                  ? context.l10n.appSettings_timeFilterShowAll
                  : hours < 1
                  ? '${(hours * 60).round()} ${context.l10n.time_minutes}'
                  : context.l10n.appSettings_timeFilterShowLast(hours.toInt()),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showTimeFilterDialog(context, settingsService),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.straighten),
            title: Text(context.l10n.appSettings_unitsTitle),
            subtitle: Text(
              settingsService.settings.unitSystem == UnitSystem.imperial
                  ? context.l10n.appSettings_unitsImperial
                  : context.l10n.appSettings_unitsMetric,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showUnitsDialog(context, settingsService),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.gps_fixed),
            title: Text(context.l10n.appSettings_coordinateFormat),
            subtitle: Text(
              coordFormatName(
                context.l10n,
                coordFormatOf(settingsService.settings),
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showCoordinateFormatDialog(context, settingsService),
          ),
          if (!PlatformInfo.isWeb) ...[
            const Divider(height: 1),
            const _OfflineMapsTile(),
          ],
          // Downloads run in the app on desktops, so only phones can wait
          // for Wi-Fi.
          if (PlatformInfo.isMobile) ...[
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.wifi),
              title: Text(context.l10n.appSettings_mapDownloadsWifiOnly),
              subtitle: Text(
                context.l10n.appSettings_mapDownloadsWifiOnlySubtitle,
              ),
              value: settingsService.settings.mapDownloadsWifiOnly,
              onChanged: settingsService.setMapDownloadsWifiOnly,
            ),
          ],
        ],
      ),
    );
  }

  // Fixed rendering issues
  Widget _buildBatteryCard(
    BuildContext context,
    AppSettingsService settingsService,
    MeshCoreConnector connector,
  ) {
    final deviceId = connector.deviceId;
    final isConnected = connector.isConnected && deviceId != null;
    final selection = isConnected
        ? settingsService.batteryChemistryForDevice(deviceId)
        : 'nmc';

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              context.l10n.appSettings_battery,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          // Main tile (icon + text only)
          ListTile(
            leading: const Icon(Icons.battery_full),
            title: Text(context.l10n.appSettings_batteryChemistry),
            subtitle: Text(
              isConnected
                  ? context.l10n.appSettings_batteryChemistryPerDevice(
                      connector.deviceDisplayName,
                    )
                  : context.l10n.appSettings_batteryChemistryConnectFirst,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          ),

          // Dropdown (separate full-width row)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: DropdownButtonFormField<String>(
              initialValue: selection,
              isExpanded: true,
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                isDense: true,
              ),
              onChanged: isConnected
                  ? (value) {
                      if (value != null) {
                        settingsService.setBatteryChemistryForDevice(
                          deviceId,
                          value,
                        );
                      }
                    }
                  : null,
              items: [
                DropdownMenuItem(
                  value: 'nmc',
                  child: Text(context.l10n.appSettings_batteryNmc),
                ),
                DropdownMenuItem(
                  value: 'lifepo4',
                  child: Text(context.l10n.appSettings_batteryLifepo4),
                ),
                DropdownMenuItem(
                  value: 'lipo',
                  child: Text(context.l10n.appSettings_batteryLipo),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showZoomLevelDialog(BuildContext context) {
    final service = context.read<ChatTextScaleService>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.appSettings_zoomLevel),
        // Listens to the service directly so the pinch-zoom value, the
        // slider, and the Reset button all stay in sync while it's open.
        content: AnimatedBuilder(
          animation: service,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${service.scale.toStringAsFixed(2)}x',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Slider(
                value: service.scale,
                min: ChatTextScaleService.minScale,
                max: ChatTextScaleService.maxScale,
                divisions: 20,
                label: '${service.scale.toStringAsFixed(2)}x',
                onChanged: service.setScale,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => service.reset(),
            child: Text(dialogContext.l10n.common_reset),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.l10n.common_close),
          ),
        ],
      ),
    ).then((_) => service.persist());
  }

  void _showThemeModeDialog(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.appSettings_theme),
        content: RadioGroup<String>(
          groupValue: settingsService.settings.themeMode,
          onChanged: (value) {
            if (value != null) {
              settingsService.setThemeMode(value);
              Navigator.pop(context);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: Text(context.l10n.appSettings_themeSystem),
                value: 'system',
              ),
              RadioListTile<String>(
                title: Text(context.l10n.appSettings_themeLight),
                value: 'light',
              ),
              RadioListTile<String>(
                title: Text(context.l10n.appSettings_themeDark),
                value: 'dark',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.common_close),
          ),
        ],
      ),
    );
  }

  /// A circle per colour a muted chat's count can take, the chosen one
  /// ticked.
  Widget _mutedCountColors(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final chosen = settingsService.settings.mutedCountColor;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final key in UnreadBadge.mutedColors.keys)
          if (UnreadBadge.look(key, scheme) case (final fill, final ink))
            Tooltip(
              message: switch (key) {
                'grey' => l10n.colorName_grey,
                'blue' => l10n.colorName_blue,
                'teal' => l10n.colorName_teal,
                'green' => l10n.colorName_green,
                'amber' => l10n.colorName_amber,
                'orange' => l10n.colorName_orange,
                'pink' => l10n.colorName_pink,
                'purple' => l10n.colorName_purple,
                'indigo' => l10n.colorName_indigo,
                'brown' => l10n.colorName_brown,
                _ => l10n.colorName_red,
              },
              child: Semantics(
                button: true,
                selected: key == chosen,
                child: InkResponse(
                  radius: 20,
                  onTap: () => settingsService.setMutedCountColor(key),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: fill,
                    child: key == chosen
                        ? Icon(Icons.check, size: 18, color: ink)
                        : null,
                  ),
                ),
              ),
            ),
      ],
    );
  }

  String _themeModeLabel(BuildContext context, String value) {
    switch (value) {
      case 'light':
        return context.l10n.appSettings_themeLight;
      case 'dark':
        return context.l10n.appSettings_themeDark;
      default:
        return context.l10n.appSettings_themeSystem;
    }
  }

  String _languageLabel(BuildContext context, String? languageCode) {
    switch (languageCode) {
      case 'en':
        return context.l10n.appSettings_languageEn;
      case 'fr':
        return context.l10n.appSettings_languageFr;
      case 'es':
        return context.l10n.appSettings_languageEs;
      case 'de':
        return context.l10n.appSettings_languageDe;
      case 'pl':
        return context.l10n.appSettings_languagePl;
      case 'sl':
        return context.l10n.appSettings_languageSl;
      case 'pt':
        return context.l10n.appSettings_languagePt;
      case 'it':
        return context.l10n.appSettings_languageIt;
      case 'zh':
        return context.l10n.appSettings_languageZh;
      case 'sv':
        return context.l10n.appSettings_languageSv;
      case 'nl':
        return context.l10n.appSettings_languageNl;
      case 'sk':
        return context.l10n.appSettings_languageSk;
      case 'bg':
        return context.l10n.appSettings_languageBg;
      case 'ru':
        return context.l10n.appSettings_languageRu;
      case 'uk':
        return context.l10n.appSettings_languageUk;
      case 'hu':
        return context.l10n.appSettings_languageHu;
      case 'ja':
        return context.l10n.appSettings_languageJa;
      case 'ko':
        return context.l10n.appSettings_languageKo;
      default:
        return context.l10n.appSettings_languageSystem;
    }
  }

  void _showLanguageDialog(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.appSettings_language),
        content: SingleChildScrollView(
          child: RadioGroup<String?>(
            groupValue: settingsService.settings.languageOverride,
            onChanged: (value) {
              settingsService.setLanguageOverride(value);
              Navigator.pop(context);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageSystem),
                  value: null,
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageEn),
                  value: 'en',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageFr),
                  value: 'fr',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageEs),
                  value: 'es',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageDe),
                  value: 'de',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languagePl),
                  value: 'pl',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageSl),
                  value: 'sl',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languagePt),
                  value: 'pt',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageIt),
                  value: 'it',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageZh),
                  value: 'zh',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageSv),
                  value: 'sv',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageNl),
                  value: 'nl',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageSk),
                  value: 'sk',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageBg),
                  value: 'bg',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageRu),
                  value: 'ru',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageUk),
                  value: 'uk',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageHu),
                  value: 'hu',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageJa),
                  value: 'ja',
                ),
                RadioListTile<String?>(
                  title: Text(context.l10n.appSettings_languageKo),
                  value: 'ko',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.common_close),
          ),
        ],
      ),
    );
  }

  void _showTimeFilterDialog(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.appSettings_mapTimeFilter),
        content: RadioGroup<double>(
          groupValue: settingsService.settings.mapTimeFilterHours,
          onChanged: (value) {
            if (value != null) {
              settingsService.setMapTimeFilterHours(value);
              Navigator.pop(context);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.appSettings_showNodesDiscoveredWithin),
              const SizedBox(height: 16),
              RadioListTile<double>(
                title: Text(context.l10n.appSettings_allTime),
                value: 0,
              ),
              RadioListTile<double>(
                title: Text(context.l10n.appSettings_lastHour),
                value: 1,
              ),
              RadioListTile<double>(
                title: Text(context.l10n.appSettings_last6Hours),
                value: 6,
              ),
              RadioListTile<double>(
                title: Text(context.l10n.appSettings_last24Hours),
                value: 24,
              ),
              RadioListTile<double>(
                title: Text(context.l10n.appSettings_lastWeek),
                value: 168,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.common_close),
          ),
        ],
      ),
    );
  }

  void _showCoordinateFormatDialog(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.appSettings_coordinateFormat),
        content: RadioGroup<CoordFormat>(
          groupValue: coordFormatOf(settingsService.settings),
          onChanged: (value) {
            if (value != null) {
              settingsService.setCoordinateFormat(value.name);
              Navigator.pop(context);
            }
          },
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final f in CoordFormat.values)
                  RadioListTile<CoordFormat>(
                    title: Text(coordFormatName(context.l10n, f)),
                    value: f,
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.common_close),
          ),
        ],
      ),
    );
  }

  void _showUnitsDialog(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.appSettings_unitsTitle),
        content: RadioGroup<UnitSystem>(
          groupValue: settingsService.settings.unitSystem,
          onChanged: (value) {
            if (value != null) {
              settingsService.setUnitSystem(value);
              Navigator.pop(context);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<UnitSystem>(
                title: Text(context.l10n.appSettings_unitsMetric),
                value: UnitSystem.metric,
              ),
              RadioListTile<UnitSystem>(
                title: Text(context.l10n.appSettings_unitsImperial),
                value: UnitSystem.imperial,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.common_close),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugCard(
    BuildContext context,
    AppSettingsService settingsService,
  ) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              context.l10n.appSettings_debugCard,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.bug_report_outlined),
            title: Text(context.l10n.appSettings_appDebugLogging),
            subtitle: Text(context.l10n.appSettings_appDebugLoggingSubtitle),
            value: settingsService.settings.appDebugLogEnabled,
            onChanged: (value) async {
              await settingsService.setAppDebugLogEnabled(value);
              if (!context.mounted) return;
              showDismissibleSnackBar(
                context,
                content: Text(
                  value
                      ? context.l10n.appSettings_appDebugLoggingEnabled
                      : context.l10n.appSettings_appDebugLoggingDisabled,
                ),
                duration: const Duration(seconds: 2),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// "Offline maps" row: what's downloaded, or how many updates wait.
/// What an SOS does on this phone, and the way to its own notification
/// settings: on Android, where it is let through Do Not Disturb.
class SosAlertsTile extends StatefulWidget {
  /// The app's notifications are on.
  final bool enabled;

  /// Tests: what the phone allows, instead of asking it.
  final SosAlertState? state;

  const SosAlertsTile({super.key, required this.enabled, this.state});

  @override
  State<SosAlertsTile> createState() => _SosAlertsTileState();
}

class _SosAlertsTileState extends State<SosAlertsTile> {
  late SosAlertState _state = widget.state ?? SosAlertState.unknown;

  // Back from the phone's settings, it may say something else.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: _load,
  );

  @override
  void initState() {
    super.initState();
    if (widget.state != null) return;
    _lifecycle;
    _load();
  }

  @override
  void didUpdateWidget(SosAlertsTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state case final state?) _state = state;
  }

  @override
  void dispose() {
    if (widget.state == null) _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = await NotificationService().sosAlertState();
    if (mounted) setState(() => _state = state);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enabled = widget.enabled;
    final phone = switch (_state) {
      SosAlertState.blocked => l10n.appSettings_sosBlocked,
      SosAlertState.silencedByDnd => l10n.appSettings_sosLetThroughDnd,
      SosAlertState.throughDnd => l10n.appSettings_sosThroughDnd,
      SosAlertState.unknown =>
        PlatformInfo.isAndroid ? null : l10n.appSettings_sosApple,
    };
    final lines = [
      enabled ? l10n.appSettings_sosAlways : l10n.appSettings_sosOff,
      if (enabled) ?phone,
    ];
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      enabled: enabled,
      leading: Icon(
        Icons.warning_rounded,
        color: enabled ? scheme.error : null,
      ),
      title: Text(l10n.appSettings_sosAlerts),
      subtitle: Text(lines.join(' ')),
      trailing: const Icon(Icons.open_in_new),
      onTap: () async {
        await fixSosAlerts(context);
        await _load();
      },
    );
  }
}

class _OfflineMapsTile extends StatelessWidget {
  const _OfflineMapsTile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maps = context.watch<MapPacksService>();
    final routing = context.watch<RoutingService?>();
    final poi = context.watch<PoiService?>();
    final water = context.watch<WaterRoutingService?>();
    // Chart areas count apart from land regions: paths holding only charts.
    final kinds = <String, Set<PackKind>>{};
    for (final p in maps.installed) {
      if (p.region case final region?) (kinds[region] ??= {}).add(p.kind);
    }
    for (final path in {
      ...?routing?.installedRegions,
      ...?poi?.installedRegions,
    }) {
      kinds[path] ??= {};
    }
    final charts = kinds.values
        .where(
          (k) => k.isNotEmpty && k.every((kind) => kind == PackKind.charts),
        )
        .length;
    final regions = kinds.length - charts;
    final updates = maps.updates.length;
    return ListTile(
      leading: const Icon(Icons.download_for_offline_outlined),
      title: Text(l10n.appSettings_offlineMaps),
      subtitle: Text(
        updates > 0
            ? l10n.appSettings_offlineMapsUpdates(updates)
            : kinds.isEmpty
            ? l10n.appSettings_offlineMapsNone
            : [
                if (regions > 0) l10n.appSettings_offlineMapsRegions(regions),
                if (charts > 0) l10n.appSettings_offlineMapsChartAreas(charts),
                formatBytes(
                  maps.installedBytes +
                      (routing?.totalBytes ?? 0) +
                      (poi?.totalBytes ?? 0) +
                      (water?.totalBytes ?? 0),
                ),
              ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OfflineMapsScreen()),
      ),
    );
  }
}

// The choices for how long a direct message waits for a repeater, in minutes.
const _waitLimits = [10, 30, 60, 120, 360, 1440];

int _waitLimitIndex(int minutes) {
  final at = _waitLimits.indexWhere((m) => m >= minutes);
  return at < 0 ? _waitLimits.length - 1 : at;
}

String _waitLimitLabel(BuildContext context, int minutes) => minutes < 60
    ? context.l10n.appSettings_waitMinutes(minutes)
    : context.l10n.appSettings_waitHours(minutes ~/ 60);
