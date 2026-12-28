import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:file_saver/file_saver.dart';
import 'package:file_selector/file_selector.dart';
import 'package:meshtrax/utils/gpx_export.dart';
import 'package:meshtrax/utils/backup_service.dart';
import 'package:meshtrax/widgets/elements_ui.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../health/health_rules.dart';
import '../helpers/path_helper.dart';
import '../l10n/l10n.dart';
import '../models/device_backup.dart';
import '../models/radio_settings.dart';
import '../services/app_debug_log_service.dart';
import '../services/app_settings_service.dart';
import '../services/battery_sleep_service.dart';
import '../services/custom_radio_presets.dart';
import '../services/dev_remote_service_web.dart'
    if (dart.library.io) '../services/dev_remote_service.dart';
import '../services/notification_service.dart';
import '../storage/app_database.dart';
import '../utils/app_logger.dart';
import '../widgets/app_bar.dart';
import '../widgets/ble_name_dialog.dart';
import '../widgets/ble_pin_dialog.dart';
import '../widgets/experimental_title.dart';
import '../widgets/gps_sleep.dart';
import '../widgets/remote_bench_pill.dart';
import '../helpers/snack_bar_builder.dart';
import 'app_settings_screen.dart';
import 'app_debug_log_screen.dart';
import 'ble_debug_log_screen.dart';
import 'companion_cli_screen.dart';
import 'health_check_screen.dart';
import 'regions_screen.dart';
import 'trax_settings_screen.dart';
import 'wifi_settings_screen.dart';
import '../services/region_service.dart';
import '../services/ui_view_state_service.dart';
import '../widgets/position_picker_map.dart';
import '../widgets/radio_stats_entry.dart';
import '../widgets/sos_dnd_dialog.dart';
import '../widgets/trax_dialogs.dart';
import '../utils/platform_info.dart';
import 'package:traxmap/traxmap.dart' show LatLng;

/// Convert device coding-rate value (1-4 on some firmware, 5-8 on others)
/// to the UI enum range (always 5-8).
int _toUiCodingRate(int deviceCr) {
  return deviceCr <= 4 ? deviceCr + 4 : deviceCr;
}

/// Convert UI coding-rate value (5-8) back to firmware encoding.
/// Uses the current device CR to detect which encoding the firmware expects.
int _toDeviceCodingRate(int uiCr, int? deviceCr) {
  if (deviceCr != null && deviceCr <= 4) {
    return uiCr - 4;
  }
  return uiCr;
}

class SettingsScreen extends StatefulWidget {
  /// Goes straight on to the health check once the screen is up.
  final bool openHealthCheck;

  const SettingsScreen({super.key, this.openHealthCheck = false});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _showBatteryVoltage = false;
  bool _deviceInfoExpanded = false;
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadVersionInfo();
    if (widget.openHealthCheck) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openHealthCheck(context, thenLeave: true);
      });
    }
  }

  Future<void> _loadVersionInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    var build = packageInfo.buildNumber;
    final code = int.tryParse(build);
    // A split APK's versionCode is the build plus 1000 times its ABI
    // (Flutter's --split-per-abi): arm64's 2217 is build 217.
    if (PlatformInfo.isAndroid && code != null) build = '${code % 1000}';
    setState(() {
      _appVersion = build.isEmpty
          ? packageInfo.version
          : '${packageInfo.version} ($build)';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: AppBarTitle(
          l10n.settings_title,
          indicators: false,
          subtitle: false,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Consumer<MeshCoreConnector>(
          builder: (context, connector, child) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHealthCheckCard(context),
                const SizedBox(height: 16),
                _buildDeviceInfoCard(context, connector),
                const SizedBox(height: 16),
                _buildAppSettingsCard(context),
                const SizedBox(height: 16),
                _buildNodeSettingsCard(context, connector),
                const SizedBox(height: 16),
                _buildActionsCard(context, connector),
                const SizedBox(height: 16),
                _buildDebugCard(context),
                const SizedBox(height: 16),
                _buildExportCard(connector),
                const SizedBox(height: 16),
                _buildAboutCard(context, connector),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDeviceInfoCard(
    BuildContext context,
    MeshCoreConnector connector,
  ) {
    final l10n = context.l10n;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                _deviceInfoExpanded = !_deviceInfoExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.settings_deviceInfo,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _deviceInfoExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.expand_more),
                  ),
                ],
              ),
            ),
          ),

          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow(
                    l10n.settings_infoName,
                    connector.deviceDisplayName,
                  ),
                  _buildInfoRow(l10n.settings_infoId, connector.deviceIdLabel),
                  _buildInfoRow(
                    l10n.settings_infoStatus,
                    connector.isConnected
                        ? l10n.common_connected
                        : l10n.common_disconnected,
                  ),
                  _buildInfoRow(
                    'Firmware Version',
                    connector.firmwareVersion ??
                        (connector.firmwareVerCode != null
                            ? 'v${connector.firmwareVerCode}'
                            : 'Unknown'),
                  ),
                  if (connector.firmwareVerCode != null)
                    _buildInfoRow(
                      'Protocol Version',
                      'v${connector.firmwareVerCode}',
                    ),
                  _buildInfoRow(
                    'Transport Type',
                    connector.activeTransport.name,
                  ),
                  _buildBatteryInfoRow(context, connector),
                  if (connector.selfName != null)
                    _buildInfoRow(l10n.settings_nodeName, connector.selfName!),
                  if (connector.selfPublicKey != null)
                    _buildInfoRow(
                      l10n.settings_infoPublicKey,
                      '${pubKeyToHex(connector.selfPublicKey!).substring(0, 16)}...',
                    ),
                  if (connector.currentTxPower != null)
                    _buildInfoRow(
                      'Current TX Power',
                      '${connector.currentTxPower} dBm',
                    ),
                  if (connector.maxTxPower != null)
                    _buildInfoRow('Max TX Power', '${connector.maxTxPower} dBm'),
                  if (connector.currentFreqHz != null)
                    _buildInfoRow(
                      'Frequency',
                      '${(connector.currentFreqHz! / 1000).toStringAsFixed(3)} MHz',
                    ),
                  if (connector.currentBwHz != null)
                    _buildInfoRow(
                      'Bandwidth',
                      '${connector.currentBwHz! / 1000} kHz',
                    ),
                  if (connector.currentSf != null)
                    _buildInfoRow(
                      'Spreading Factor (SF)',
                      '${connector.currentSf}',
                    ),
                  if (connector.currentCr != null)
                    _buildInfoRow('Coding Rate (CR)', '4/${connector.currentCr}'),
                  if (connector.selfLatitude != null &&
                      connector.selfLongitude != null)
                    _buildInfoRow(
                      'Location',
                      '${connector.selfLatitude!.toStringAsFixed(4)}, ${connector.selfLongitude!.toStringAsFixed(4)}',
                    ),
                  _buildInfoRow(
                    l10n.settings_infoContactsCount,
                    '${connector.contacts.length}',
                  ),
                  _buildInfoRow(
                    l10n.settings_infoChannelCount,
                    '${connector.channels.length}',
                  ),
                ],
              ),
            ),
            crossFadeState: _deviceInfoExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildBatteryInfoRow(
    BuildContext context,
    MeshCoreConnector connector,
  ) {
    final l10n = context.l10n;
    final percent = connector.batteryPercent;
    final millivolts = connector.batteryMillivolts;

    // figure out display value
    final String displayValue;
    if (millivolts == null) {
      displayValue = l10n.common_notAvailable;
    } else if (_showBatteryVoltage) {
      displayValue = l10n.common_voltageValue(
        (millivolts / 1000.0).toStringAsFixed(2),
      );
    } else {
      displayValue = percent != null
          ? l10n.common_percentValue(percent)
          : l10n.common_notAvailable;
    }

    final IconData icon;
    final Color? iconColor;
    final Color? valueColor;

    if (percent == null) {
      icon = Icons.battery_unknown;
      iconColor = Colors.grey;
      valueColor = null;
    } else if (percent <= 15) {
      icon = Icons.battery_alert;
      iconColor = Colors.orange;
      valueColor = Colors.orange;
    } else {
      icon = Icons.battery_full;
      iconColor = null;
      valueColor = null;
    }

    return _buildInfoRow(
      l10n.settings_infoBattery,
      displayValue,
      leading: Icon(icon, size: 18, color: iconColor),
      valueColor: valueColor,
      onTap: millivolts != null
          ? () {
              setState(() {
                _showBatteryVoltage = !_showBatteryVoltage;
              });
            }
          : null,
    );
  }

  Widget _buildHealthCheckCard(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.health_and_safety_outlined),
        title: Text(l10n.healthCheck_title),
        subtitle: Text(l10n.healthCheck_subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openHealthCheck(context),
      ),
    );
  }

  /// [thenLeave]: run by itself after the first sync, so finishing returns to
  /// the screen it was offered on, not to Settings (owner, 2026-11-02).
  Future<void> _openHealthCheck(
    BuildContext context, {
    bool thenLeave = false,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HealthCheckScreen(openDialog: _openHealthDialog),
      ),
    );
    if (!thenLeave || !context.mounted) return;
    // Removed while the check slides away, so Settings is never seen.
    final route = ModalRoute.of(context);
    if (route != null) Navigator.of(context).removeRoute(route);
  }

  Future<void> _openHealthDialog(BuildContext context, HealthDialog dialog) {
    final connector = context.read<MeshCoreConnector>();
    return switch (dialog) {
      HealthDialog.name => _editNodeName(context, connector),
      HealthDialog.radioSettings => _showRadioSettings(context, connector),
      HealthDialog.location => _editLocation(context, connector),
      HealthDialog.batterySettings => BatterySleepService.openSettings(),
      HealthDialog.notificationSettings => NotificationService().askToAllow(),
      HealthDialog.sosSettings => fixSosAlerts(context),
      HealthDialog.soundSettings => NotificationService().openSoundSettings(),
    };
  }

  Widget _buildAppSettingsCard(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.settings_outlined),
        title: Text(l10n.settings_appSettings),
        subtitle: Text(l10n.settings_appSettingsSubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AppSettingsScreen()),
          );
        },
      ),
    );
  }

  Widget _buildNodeSettingsCard(
    BuildContext context,
    MeshCoreConnector connector,
  ) {
    final l10n = context.l10n;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.settings_nodeSettings,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(l10n.settings_nodeName),
            subtitle: Text(connector.selfName ?? l10n.settings_nodeNameNotSet),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editNodeName(context, connector),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.radio),
            title: Text(l10n.settings_radioSettings),
            subtitle: Text(l10n.settings_radioSettingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showRadioSettings(context, connector),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const TraxIcon(size: 24),
            title: ExperimentalTitle(Text(l10n.trax_settings)),
            subtitle: Text(l10n.settings_traxSettingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const TraxSettingsScreen(),
              ),
            ),
          ),
          const Divider(height: 1),
          if (connector.supportsBlePin && connector.blePin != null) ...[
            ListTile(
              leading: const Icon(Icons.pin_outlined),
              title: Text(l10n.blePin_title),
              subtitle: Text(
                connector.blePin == 0
                    ? l10n.blePin_default
                    : '${connector.blePin}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showBlePinDialog(context, connector),
            ),
            const Divider(height: 1),
          ],
          if (connector.isConnected && connector.bleName != null) ...[
            ListTile(
              leading: const Icon(Icons.bluetooth),
              title: Text(l10n.bleName_title),
              subtitle: Text(connector.bleName!),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showBleNameDialog(context, connector),
            ),
            const Divider(height: 1),
          ],
          ListTile(
            leading: const Icon(Icons.share_location_outlined),
            title: const Text("Path Hash Size"),
            subtitle: const Text("Configure the path hash size (1-2 bytes)"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editPathHashSize(context, connector),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(l10n.settings_location),
            subtitle: Text(l10n.settings_locationSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editLocation(context, connector),
          ),
          const Divider(height: 1),
          if (connector.isConnected && connector.buzzerOn != null) ...[
            SwitchListTile(
              secondary: const Icon(Icons.volume_up_outlined),
              title: Text(l10n.buzzer_title),
              subtitle: Text(l10n.buzzer_subtitle),
              value: connector.buzzerOn!,
              onChanged: (on) async {
                final ok = await connector.setBuzzer(on);
                if (!ok && context.mounted) {
                  showDismissibleSnackBar(
                    context,
                    content: Text(l10n.buzzer_failed),
                  );
                }
              },
            ),
            const Divider(height: 1),
          ],
          ListTile(
            leading: const Icon(Icons.hexagon_outlined),
            title: Text(l10n.regions_title),
            subtitle: Text(l10n.regions_settingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const RegionsScreen()),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.group_add_outlined),
            title: Text(l10n.settings_contactSettings),
            subtitle: Text(l10n.settings_contactSettingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editAutoAddConfig(context, connector),
          ),
          const Divider(height: 1),
          if (connector.isConnected && connector.hasWifi == true) ...[
            ListTile(
              leading: const Icon(Icons.wifi),
              title: Text(l10n.wifi_title),
              subtitle: Text(l10n.wifi_settingsSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WifiSettingsScreen()),
              ),
            ),
            const Divider(height: 1),
          ],
          ListTile(
            leading: const Icon(Icons.visibility_off_outlined),
            title: Text(l10n.settings_privacy),
            subtitle: Text(l10n.settings_privacySubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showPrivacySettings(context, connector),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.sensors_outlined),
            title: Text(l10n.radioStats_settingsTile),
            subtitle: Text(l10n.radioStats_settingsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            enabled:
                connector.isConnected && connector.supportsCompanionRadioStats,
            onTap: () => pushCompanionRadioStatsScreen(context),
          ),
          const Divider(height: 1),
          if (connector.isConnected && connector.supportsCompanionCli) ...[
            ListTile(
              leading: const Icon(Icons.terminal),
              title: Text(l10n.companionCli_title),
              subtitle: Text(l10n.companionCli_settingsSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CompanionCliScreen()),
              ),
            ),
            const Divider(height: 1),
          ],
          ListTile(
            leading: const Icon(Icons.route_outlined),
            title: const Text("Forget all routes"),
            subtitle: const Text(
              "Relearn every route at the current path hash size. "
              "The next message to each contact floods once.",
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _forgetAllRoutes(context, connector),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsCard(BuildContext context, MeshCoreConnector connector) {
    final l10n = context.l10n;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.settings_actions,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: Text(l10n.settings_syncTime),
            subtitle: Text(l10n.settings_syncTimeSubtitle),
            onTap: () => _syncTime(context, connector),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: Text(l10n.settings_refreshContacts),
            subtitle: Text(l10n.settings_refreshContactsSubtitle),
            onTap: () => connector.getContacts(),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.restart_alt, color: Colors.orange),
            title: Text(l10n.settings_rebootDevice),
            subtitle: Text(l10n.settings_rebootDeviceSubtitle),
            onTap: () => _confirmReboot(context, connector),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.delete_sweep, color: Colors.red),
            title: const Text('Purge Contacts'),
            subtitle: const Text('Remove non-favorite contacts from device'),
            onTap: () => _confirmPurgeContacts(context, connector),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.delete_sweep, color: Colors.red),
            title: Text(context.l10n.discoveredContacts_deleteContactAll),
            subtitle: Text(context.l10n.discoveredContacts_deleteSubtitle),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) {
                  bool includeRepeaters = false;
                  return StatefulBuilder(
                    builder: (context, setState) {
                      return AlertDialog(
                        title: Text(
                          context.l10n.discoveredContacts_deleteContactAll,
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CheckboxListTile(
                              title: Text(
                                context
                                    .l10n
                                    .discoveredContacts_includeRepeaters,
                              ),
                              value: includeRepeaters,
                              onChanged: (value) {
                                setState(() {
                                  includeRepeaters = value ?? false;
                                });
                              },
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                            ),
                            const Divider(),
                            ListTile(
                              title: Text(
                                context.l10n.discoveredContacts_olderThan(1),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                connector.removeDiscoveredContactsOlderThan(const Duration(days: 1), includeRepeaters: includeRepeaters);
                                showDismissibleSnackBar(
                                  context,
                                  content: Text(
                                    context.l10n
                                        .discoveredContacts_deletedOlderThan(1),
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: Text(
                                context.l10n.discoveredContacts_olderThan(7),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                connector.removeDiscoveredContactsOlderThan(const Duration(days: 7), includeRepeaters: includeRepeaters);
                                showDismissibleSnackBar(
                                  context,
                                  content: Text(
                                    context.l10n
                                        .discoveredContacts_deletedOlderThan(7),
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: Text(
                                context.l10n.discoveredContacts_olderThan(30),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                connector.removeDiscoveredContactsOlderThan(const Duration(days: 30), includeRepeaters: includeRepeaters);
                                showDismissibleSnackBar(
                                  context,
                                  content: Text(
                                    context.l10n
                                        .discoveredContacts_deletedOlderThan(
                                          30,
                                        ),
                                  ),
                                );
                              },
                            ),
                            ListTile(
                              title: Text(
                                context.l10n.discoveredContacts_all,
                                style: const TextStyle(color: Colors.red),
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                connector.removeAllDiscoveredContacts(includeRepeaters: includeRepeaters);
                                showDismissibleSnackBar(
                                  context,
                                  content: Text(
                                    context.l10n.discoveredContacts_deletedAll,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(l10n.common_cancel),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Back up this radio'),
            subtitle: const Text(
              'Save the radio\'s identity, settings, channels, contacts, and app settings to a file',
            ),
            enabled: connector.isConnected,
            onTap: () => _startBackup(context, connector),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restore this radio'),
            subtitle: const Text('Set up the radio from a backup file'),
            enabled: connector.isConnected,
            onTap: () async {
              final XFile? file = await openFile(
                acceptedTypeGroups: [
                  const XTypeGroup(
                    label: 'JSON',
                    extensions: ['json'],
                    uniformTypeIdentifiers: ['public.json'],
                  ),
                ],
              );
              if (file != null && context.mounted) {
                _processImport(context, connector, file.path);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(BuildContext context, MeshCoreConnector connector) {
    final l10n = context.l10n;
    final firmware = connector.isConnected ? connector.firmwareVersion : null;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.settings_about),
            trailing: DevRemoteService.builtIn ? const RemoteBenchPill() : null,
            subtitle: Text(
              [
                l10n.settings_aboutVersion(
                  _appVersion.isEmpty ? l10n.common_loading : _appVersion,
                ),
                if (firmware != null) l10n.settings_radioFirmware(firmware),
              ].join('\n'),
            ),
            onTap: () => _showAbout(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(l10n.settings_reportBug),
            subtitle: Text(l10n.settings_reportBugSubtitle),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () => launchUrl(
              Uri.parse(
                'https://github.com/venamartin/meshtrax/issues/new?template=bug_report.yml',
              ),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugCard(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.settings_debug,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.bluetooth_outlined),
            title: Text(l10n.settings_bleDebugLog),
            subtitle: Text(l10n.settings_bleDebugLogSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BleDebugLogScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.code_outlined),
            title: Text(l10n.settings_appDebugLog),
            subtitle: Text(l10n.settings_appDebugLogSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AppDebugLogScreen(),
                ),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: Text(l10n.settings_exportDatabase),
            subtitle: Text(l10n.settings_exportDatabaseSubtitle),
            onTap: _exportDatabase,
          ),
        ],
      ),
    );
  }

  /// Saves a copy of the app database (every chat, contact and setting the
  /// database holds) for offline debugging.
  Future<void> _exportDatabase() async {
    final l10n = context.l10n;
    final stamp = DateTime.now()
        .toIso8601String()
        .split('.')
        .first
        .replaceAll(':', '-');
    final name = 'meshtrax-db-$stamp';
    final temp = File(
      '${(await getTemporaryDirectory()).path}'
      '${Platform.pathSeparator}$name.sqlite',
    );
    String? savedPath;
    try {
      if (temp.existsSync()) temp.deleteSync();
      await AppDatabase.instance.snapshotTo(temp.path);
      if (Platform.isAndroid || Platform.isIOS) {
        savedPath = await FileSaver.instance.saveAs(
          name: name,
          file: temp,
          fileExtension: 'sqlite',
          mimeType: MimeType.other,
        );
      } else {
        final location = await getSaveLocation(
          suggestedName: '$name.sqlite',
          acceptedTypeGroups: [
            const XTypeGroup(label: 'SQLite', extensions: ['sqlite']),
          ],
        );
        if (location != null) {
          await temp.copy(location.path);
          savedPath = location.path;
        }
      }
    } catch (e) {
      appLogger.error('Database export failed: $e', tag: 'Settings');
      if (mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(l10n.settings_exportDatabaseFailed(e.toString())),
        );
      }
      return;
    } finally {
      if (temp.existsSync()) temp.deleteSync();
    }
    if (!mounted || savedPath == null || savedPath.isEmpty) return;
    showDismissibleSnackBar(
      context,
      content: Text(l10n.settings_exportDatabaseSaved(savedPath)),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    Widget? leading,
    Color? valueColor,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading != null) ...[leading, const SizedBox(width: 8)],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: row,
      );
    }

    return row;
  }

  Future<void> _editNodeName(BuildContext context, MeshCoreConnector connector) {
    final l10n = context.l10n;
    final controller = TextEditingController(text: connector.selfName ?? '');
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settings_nodeName),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: l10n.settings_nodeNameHint,
            border: const OutlineInputBorder(),
          ),
          maxLength: 31,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await connector.setNodeName(controller.text);
              unawaited(connector.refreshRadioSettings());
              if (!mounted) return;
              showDismissibleSnackBar(
                this.context,
                content: Text(l10n.settings_nodeNameUpdated),
              );
            },
            child: Text(l10n.common_save),
          ),
        ],
      ),
    );
  }

  Future<void> _showRadioSettings(BuildContext context, MeshCoreConnector connector) {
    return showDialog<void>(
      context: context,
      builder: (context) => _RadioSettingsDialog(connector: connector),
    );
  }

  Future<void> _editLocation(BuildContext context, MeshCoreConnector connector) {
    final l10n = context.l10n;
    final latController = TextEditingController();
    final lonController = TextEditingController();
    // A radio with no position reports 0, 0: nothing to show or to keep.
    final lat0 = connector.selfLatitude;
    final lon0 = connector.selfLongitude;
    if (lat0 != null && lon0 != null && (lat0 != 0 || lon0 != 0)) {
      latController.text = lat0.toStringAsFixed(6);
      lonController.text = lon0.toStringAsFixed(6);
    }
    final lastMapView = context.read<UiViewStateService>().mapCamera;

    // Safe access to custom vars - may be null before device responds
    final customVars = connector.currentCustomVars ?? {};
    final bool hasGPS = customVars.containsKey("gps");
    bool isGPSEnabled = customVars["gps"] == "1";
    int? gpsSleep = connector.gpsPeriod?.inSeconds;
    final traxHoldsGps =
        gpsSleep != null && gpsSleepHeldByTrax(context, gpsSleep);
    // Counts the choices the radio refused: a new field shows the old one.
    var gpsSleepRefused = 0;

    LatLng? typedPosition() {
      final lat = double.tryParse(latController.text.trim());
      final lon = double.tryParse(lonController.text.trim());
      if (lat == null || lon == null) return null;
      if (lat < -90 || lat > 90 || lon < -180 || lon > 180) return null;
      // A radio with no position reports 0, 0.
      if (lat == 0 && lon == 0) return null;
      return LatLng(lat, lon);
    }

    return showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.settings_location),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Web has no map packs service, so no map.
              if (!PlatformInfo.isWeb) ...[
                PositionPickerMap(
                  position: typedPosition(),
                  emptyCamera: lastMapView,
                  height: 150,
                  onPicked: (point) => setDialogState(() {
                    latController.text = point.latitude.toStringAsFixed(6);
                    lonController.text = point.longitude.toStringAsFixed(6);
                  }),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.settings_locationTapMap,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
              ],
              // Side by side: the dialog has to fit a phone with the map in it.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: latController,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.settings_latitude,
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: lonController,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.settings_longitude,
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                    ),
                  ),
                ],
              ),
              if (hasGPS) ...[
                const SizedBox(height: 16),
                FeatureToggleRow(
                  title: l10n.settings_locationGPSEnable,
                  subtitle: l10n.settings_locationGPSEnableSubtitle,
                  value: isGPSEnabled,
                  onChanged: (value) async {
                    setDialogState(() => isGPSEnabled = value);
                    await connector.setGps(value);
                  },
                ),
                if (isGPSEnabled && gpsSleep != null) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    key: ValueKey(gpsSleepRefused),
                    initialValue: gpsSleep,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.settings_gpsSleep,
                      helperText: traxHoldsGps
                          ? l10n.settings_gpsSleepTrax
                          : gpsSleep! > 0
                          ? l10n.settings_gpsSleepNote
                          : null,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (final seconds in gpsSleepChoices(gpsSleep!))
                        DropdownMenuItem(
                          value: seconds,
                          child: Text(gpsSleepText(l10n, seconds)),
                        ),
                    ],
                    onChanged: traxHoldsGps
                        ? null
                        : (value) async {
                            final before = gpsSleep;
                            if (value == null || value == before) return;
                            setDialogState(() => gpsSleep = value);
                            final ok = await connector.setGpsPeriod(
                              Duration(seconds: value),
                            );
                            if (ok || !context.mounted) return;
                            setDialogState(() {
                              gpsSleep = before;
                              gpsSleepRefused++;
                            });
                            showDismissibleSnackBar(
                              context,
                              content: Text(l10n.settings_gpsSleepFailed),
                            );
                          },
                  ),
                ],
                if (isGPSEnabled) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.settings_locationGpsNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);

                // Earlier versions of this dialog set a 15-minute interval:
                // the position the radio reported was up to 15 minutes old,
                // for no power saving. 0 is the radio's default, every
                // second.
                if (hasGPS) {
                  await connector.setCustomVar("gps_interval:0");
                }

                final latText = latController.text.trim();
                final lonText = lonController.text.trim();
                if (latText.isEmpty && lonText.isEmpty) {
                  return;
                }

                final currentLat = connector.selfLatitude;
                final currentLon = connector.selfLongitude;
                final lat = latText.isNotEmpty
                    ? double.tryParse(latText)
                    : currentLat;
                final lon = lonText.isNotEmpty
                    ? double.tryParse(lonText)
                    : currentLon;
                if (lat == null || lon == null) {
                  if (!mounted) return;
                  showDismissibleSnackBar(
                    this.context,
                    content: Text(l10n.settings_locationBothRequired),
                  );
                  return;
                }
                if (lat < -90 || lat > 90 || lon < -180 || lon > 180) {
                  if (!mounted) return;
                  showDismissibleSnackBar(
                    this.context,
                    content: Text(l10n.settings_locationInvalid),
                  );
                  return;
                }

                await connector.setNodeLocation(lat: lat, lon: lon);
                unawaited(connector.refreshRadioSettings());
                if (!mounted) return;
                showDismissibleSnackBar(
                  this.context,
                  content: Text(l10n.settings_locationUpdated),
                );
              },
              child: Text(l10n.common_save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _forgetAllRoutes(
    BuildContext context,
    MeshCoreConnector connector,
  ) async {
    final l10n = context.l10n;
    final routed = connector.contacts.where((c) => c.pathLength > 0).length;
    if (routed == 0) {
      showDismissibleSnackBar(
        context,
        content: const Text("The radio holds no learned routes."),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Forget all routes"),
        content: Text(
          "The radio keeps $routed learned route${routed == 1 ? '' : 's'}, "
          "each at the hash size it was learned with. Forgetting them makes "
          "the next message to each contact flood once and relearn the route "
          "at ${connector.pathHashByteWidth} byte"
          "${connector.pathHashByteWidth == 1 ? '' : 's'}.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.common_cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Forget"),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final navigator = Navigator.of(context);
    _showProgressDialog(
      context,
      "Forget all routes",
      ValueNotifier<String>("Forgetting routes…"),
    );
    final done = await connector.forgetAllRoutes();
    navigator.pop();
    if (!context.mounted) return;
    showDismissibleSnackBar(
      context,
      content: Text("Forgot $done route${done == 1 ? '' : 's'}."),
    );
  }

  void _editPathHashSize(BuildContext context, MeshCoreConnector connector) {
    final radioMode = PathHelper.hashModeFromWidth(connector.pathHashByteWidth);
    // The dialog only offers 1- and 2-byte widths: a radio at 3 shows none.
    int? currentMode = radioMode <= 1 ? radioMode : null;
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("Path Hash Size"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Select the number of bytes per hop. Larger hashes reduce collisions but decrease the maximum hop count (1 byte \u2248 64 hops, 2 bytes \u2248 32 hops)."),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: currentMode,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('1 Byte')),
                  DropdownMenuItem(value: 1, child: Text('2 Bytes')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => currentMode = value);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(context);
                final mode = currentMode;
                if (mode == null || mode == radioMode) return;
                await connector.setPathHashMode(mode);
                await Future.delayed(const Duration(milliseconds: 200));
                unawaited(connector.refreshRadioSettings());
                if (!mounted) return;
                showDismissibleSnackBar(
                  this.context,
                  content: const Text("Path hash size updated."),
                );
              },
              child: Text(l10n.common_save),
            ),
          ],
        ),
      ),
    );
  }

  void _syncTime(BuildContext context, MeshCoreConnector connector) {
    final l10n = context.l10n;
    connector.syncTime();
    showDismissibleSnackBar(
      context,
      content: Text(l10n.settings_timeSynchronized),
    );
  }

  void _confirmReboot(BuildContext context, MeshCoreConnector connector) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settings_rebootDevice),
        content: Text(l10n.settings_rebootDeviceConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.common_cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              connector.rebootDevice();
            },
            child: Text(
              l10n.common_reboot,
              style: const TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmPurgeContacts(BuildContext context, MeshCoreConnector connector) {
    bool includeFavorites = false;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Purge Contacts'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('This will remove contacts from the device memory. This cannot be undone unless you have a backup.'),
              const SizedBox(height: 16),
              CheckboxListTile(
                title: const Text('Include Favorites'),
                subtitle: const Text('If checked, even starred contacts will be removed.'),
                value: includeFavorites,
                onChanged: (val) {
                  setDialogState(() {
                    includeFavorites = val ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                connector.purgeContacts(includesFavorites: includeFavorites);
              },
              child: const Text(
                'Purge',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    final l10n = context.l10n;
    showAboutDialog(
      context: context,
      applicationName: l10n.appTitle,
      applicationVersion: _appVersion.isEmpty
          ? l10n.common_loading
          : _appVersion,
      applicationLegalese: l10n.settings_aboutLegalese,
      children: [
        const SizedBox(height: 16),
        Text(l10n.settings_aboutDescription),
      ],
    );
  }

  Future<void> _gpxExport(
    GpxExport exporter,
    String name,
    String description,
    String filename,
    String shareText,
    String subject,
  ) async {
    final l10n = context.l10n;
    final result = await exporter.exportGPX(
      name,
      description,
      filename,
      shareText,
      subject,
    );
    if (!mounted) return;
    switch (result) {
      case gpxExportSuccess:
        showDismissibleSnackBar(
          context,
          content: Text(l10n.settings_gpxExportSuccess),
        );
      case gpxExportNoContacts:
        showDismissibleSnackBar(
          context,
          content: Text(l10n.settings_gpxExportNoContacts),
        );
        break;
      case gpxExportNotAvailable:
        showDismissibleSnackBar(
          context,
          content: Text(l10n.settings_gpxExportNotAvailable),
        );
        break;
      case gpxExportFailed:
        showDismissibleSnackBar(
          context,
          content: Text(l10n.settings_gpxExportError),
        );
        break;
    }
  }

  Widget _buildExportCard(MeshCoreConnector connector) {
    final l10n = context.l10n;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(l10n.settings_gpxExportRepeaters),
            subtitle: Text(l10n.settings_gpxExportRepeatersSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final exporter = GpxExport(connector);
              exporter.addRepeaters();
              _gpxExport(
                exporter,
                l10n.map_repeater,
                l10n.settings_gpxExportRepeatersRoom,
                "meshcore_repeaters_",
                l10n.settings_gpxExportShareText,
                l10n.settings_gpxExportShareSubject,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(l10n.settings_gpxExportContacts),
            subtitle: Text(l10n.settings_gpxExportContactsSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final exporter = GpxExport(connector);
              exporter.addContacts();
              _gpxExport(
                exporter,
                l10n.map_repeater,
                l10n.settings_gpxExportChat,
                "meshcore_contacts_",
                l10n.settings_gpxExportShareText,
                l10n.settings_gpxExportShareSubject,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(l10n.settings_gpxExportAll),
            subtitle: Text(l10n.settings_gpxExportAllSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final exporter = GpxExport(connector);
              exporter.addAll();
              _gpxExport(
                exporter,
                l10n.map_repeater,
                l10n.settings_gpxExportAllContacts,
                "meshcore_all_",
                l10n.settings_gpxExportShareText,
                l10n.settings_gpxExportShareSubject,
              );
            },
          ),
        ],
      ),
    );
  }


  void _editAutoAddConfig(BuildContext context, MeshCoreConnector connector) {
    final l10n = context.l10n;
    bool autoAddChat = false;
    bool autoAddRepeater = false;
    bool autoAddRoomServer = false;
    bool autoAddSensor = false;
    bool overwriteOldest = false;

    final connector = context.read<MeshCoreConnector>();
    autoAddChat = connector.autoAddUsers ?? false;
    autoAddRepeater = connector.autoAddRepeaters ?? false;
    autoAddRoomServer = connector.autoAddRoomServers ?? false;
    autoAddSensor = connector.autoAddSensors ?? false;
    overwriteOldest = connector.autoAddOverwriteOldest ?? false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.contactsSettings_autoAddTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FeatureToggleRow(
                  title: l10n.contactsSettings_autoAddUsersTitle,
                  subtitle: l10n.contactsSettings_autoAddUsersSubtitle,
                  value: autoAddChat,
                  onChanged: (value) {
                    setDialogState(() => autoAddChat = value);
                  },
                ),
                SizedBox(height: 8),
                FeatureToggleRow(
                  title: l10n.contactsSettings_autoAddRepeatersTitle,
                  subtitle: l10n.contactsSettings_autoAddRepeatersSubtitle,
                  value: autoAddRepeater,
                  onChanged: (value) {
                    setDialogState(() => autoAddRepeater = value);
                  },
                ),
                SizedBox(height: 8),
                FeatureToggleRow(
                  title: l10n.contactsSettings_autoAddRoomServersTitle,
                  subtitle: l10n.contactsSettings_autoAddRoomServersSubtitle,
                  value: autoAddRoomServer,
                  onChanged: (value) {
                    setDialogState(() => autoAddRoomServer = value);
                  },
                ),
                SizedBox(height: 8),
                FeatureToggleRow(
                  title: l10n.contactsSettings_autoAddSensorsTitle,
                  subtitle: l10n.contactsSettings_autoAddSensorsSubtitle,
                  value: autoAddSensor,
                  onChanged: (value) {
                    setDialogState(() => autoAddSensor = value);
                  },
                ),
                Divider(height: 4),
                FeatureToggleRow(
                  title: l10n.contactsSettings_overwriteOldestTitle,
                  subtitle: l10n.contactsSettings_overwriteOldestSubtitle,
                  value: overwriteOldest,
                  onChanged: (value) {
                    setDialogState(() => overwriteOldest = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.common_cancel),
            ),
            TextButton(
              onPressed: () {
                _sendSettings(
                  connector,
                  autoAddChat,
                  autoAddRepeater,
                  autoAddRoomServer,
                  autoAddSensor,
                  overwriteOldest,
                );
                Navigator.pop(context);
              },
              child: Text(l10n.common_save),
            ),
          ],
        ),
      ),
    );
  }

  void _sendSettings(
    MeshCoreConnector connector,
    bool autoAddChat,
    bool autoAddRepeater,
    bool autoAddRoomServer,
    bool autoAddSensor,
    bool overwriteOldest,
  ) async {
    final frame = buildSetAutoAddConfigFrame(
      autoAddChat: autoAddChat,
      autoAddRepeater: autoAddRepeater,
      autoAddRoomServer: autoAddRoomServer,
      autoAddSensor: autoAddSensor,
      overwriteOldest: overwriteOldest,
    );
    await connector.sendFrame(frame);
    await connector.sendFrame(buildGetAutoAddFlagsFrame());
  }







  void _showProgressDialog(
    BuildContext context,
    String title,
    ValueNotifier<String> message,
  ) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(title),
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Expanded(
                child: ValueListenableBuilder<String>(
                  valueListenable: message,
                  builder: (context, value, _) => Text(value),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startBackup(
    BuildContext context,
    MeshCoreConnector connector,
  ) async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Back up this radio?'),
        content: const Text(
          'The backup saves the radio\'s identity, name, radio settings, '
          'channels, contacts, and this app\'s settings.\n\n'
          'The file contains the radio\'s private key, channel keys, and '
          'saved repeater passwords. Anyone with the file can read your '
          'messages and send as this radio, so store it somewhere safe.\n\n'
          'Only settings this radio\'s firmware reports are saved. Settings '
          'that only exist on the radio\'s own screen (such as the buzzer) '
          'are not included.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Back up'),
          ),
        ],
      ),
    );
    if (proceed != true || !context.mounted) return;

    final progress = ValueNotifier<String>('Reading radio settings...');
    _showProgressDialog(context, 'Backing up', progress);
    final String json;
    final DeviceBackup backup;
    try {
      backup = await connector.gatherDeviceBackup(
        onContactProgress: (done, total) =>
            progress.value = 'Reading contact $done of $total...',
      );
      json = await BackupService.createBackupJson(backup);
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        showDismissibleSnackBar(context, content: Text('Backup failed: $e'));
      }
      return;
    }
    if (!context.mounted) return;
    Navigator.pop(context);

    String? savedPath;
    if (Platform.isAndroid || Platform.isIOS) {
      savedPath = await BackupService.exportToFile(json);
    } else {
      final FileSaveLocation? location = await getSaveLocation(
        suggestedName: BackupService.suggestedFileName(),
        acceptedTypeGroups: [
          const XTypeGroup(label: 'JSON', extensions: ['json']),
        ],
      );
      if (location != null &&
          await BackupService.saveToPath(json, location.path)) {
        savedPath = location.path;
      }
    }
    if (!context.mounted || savedPath == null) return;
    showDismissibleSnackBar(
      context,
      content: Text('Backup saved to: $savedPath'),
    );
    final notSaved = backup.notSaved;
    if (connector.privateKeyExportDisabled || notSaved.isNotEmpty) {
      final noKey = connector.privateKeyExportDisabled;
      final firmware = backup.firmwareVersion ?? 'unknown version';
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            noKey ? 'Backup saved without identity key' : 'Backup saved',
          ),
          content: Text([
            if (noKey)
              'This radio\'s firmware does not allow exporting its identity '
                  'key. Restoring this backup will set up a radio with a new '
                  'identity, and your contacts will need to hear from it '
                  'before they can message it.',
            if (notSaved.isNotEmpty)
              'This radio\'s firmware ($firmware) does not report these '
                  'settings, so they were not saved: ${notSaved.join(', ')}. '
                  'Restoring this backup leaves them as they are on the '
                  'radio.',
          ].join('\n\n')),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _processImport(
    BuildContext context,
    MeshCoreConnector connector,
    String path,
  ) async {
    final parsed = await BackupService.parseBackupFromPath(path);

    if (!context.mounted) return;
    switch (parsed) {
      case null:
        showDismissibleSnackBar(
          context,
          content: const Text(
            'Failed to parse backup data. Ensure it is a valid MeshTrax backup file.',
          ),
        );
      case LegacyContactsBackup(:final contacts):
        showDismissibleSnackBar(
          context,
          content: Text('Restoring ${contacts.length} contacts...'),
        );
        await connector.restoreContacts(contacts);
        if (context.mounted) {
          showDismissibleSnackBar(
            context,
            content: const Text('Contacts restored successfully.'),
          );
        }
      case FullBackup():
        await _startFullRestore(context, connector, parsed);
    }
  }

  Future<void> _startFullRestore(
    BuildContext context,
    MeshCoreConnector connector,
    FullBackup backup,
  ) async {
    final device = backup.device;
    final created = backup.createdAt?.toLocal().toString().split('.')[0];
    final hasIdentity = device.privateKeyHex != null;
    final hasAppSettings = backup.appSettings.isNotEmpty;
    final newerBackup =
        (device.firmwareVerCode ?? 0) > (connector.firmwareVerCode ?? 0);
    // null = cancel, false = radio only, true = radio + app settings.
    final includeApp = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore this radio?'),
        content: Text([
          'Backup of "${device.name}"${created != null ? ', made $created' : ''}, '
              'with ${device.contacts.length} contacts and '
              '${device.channels.length} channels.',
          'This replaces everything on the connected radio — its identity, '
              'name, radio settings, channels, and contacts. '
              '${hasAppSettings ? 'You can also overwrite this app\'s settings with the ones in the backup. ' : ''}'
              'This can\'t be undone.',
          if (!hasIdentity)
            'This backup has no identity key, so the radio keeps its '
                'current identity.',
          if (newerBackup)
            'The backup came from a radio with newer firmware '
                '(${device.firmwareVersion ?? ''}) than this one '
                '(${connector.firmwareVersion ?? ''}). Settings this radio '
                'does not have are left as they are.',
        ].join('\n\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.common_cancel),
          ),
          if (hasAppSettings)
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Radio only'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context, hasAppSettings),
            child: Text(hasAppSettings ? 'Radio + app settings' : 'Restore'),
          ),
        ],
      ),
    );
    if (includeApp == null || !context.mounted) return;

    final progress = ValueNotifier<String>('Starting...');
    _showProgressDialog(context, 'Restoring', progress);
    final RestoreReport report;
    try {
      report = await connector.restoreDeviceBackup(
        device,
        onProgress: (step, done, total) {
          progress.value = switch (step) {
            RestoreStep.identity => 'Restoring identity...',
            RestoreStep.settings => 'Writing settings ($done of $total)...',
            RestoreStep.channels => 'Writing channels ($done of $total)...',
            RestoreStep.removeContacts =>
              'Removing contacts not in the backup ($done of $total)...',
            RestoreStep.contacts => 'Writing contacts ($done of $total)...',
            RestoreStep.resync => 'Re-reading the radio...',
          };
        },
      );
      if (includeApp) {
        await BackupService.restoreAppSettings(backup.appSettings);
        if (context.mounted) {
          await context.read<AppSettingsService>().loadSettings();
        }
        if (context.mounted) await context.read<RegionService>().load();
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        showDismissibleSnackBar(context, content: Text('Restore failed: $e'));
      }
      return;
    }
    if (!context.mounted) return;
    Navigator.pop(context);
    await _showRestoreSummary(
      context,
      connector,
      report,
      appSettingsRestored: includeApp,
    );
  }

  Future<void> _showRestoreSummary(
    BuildContext context,
    MeshCoreConnector connector,
    RestoreReport report, {
    required bool appSettingsRestored,
  }) {
    final lines = <String>[
      '${report.contactsWritten} contacts and ${report.channelsWritten} '
          'channels restored.',
      if (report.identityRestored)
        'The radio now uses the backed-up identity. If the original radio '
            'is still set up, keep only one of them powered on.',
      if (report.identityUnsupported)
        'This radio\'s firmware does not allow importing an identity key, '
            'so it keeps its own identity.',
      if (report.identityMissing)
        'The backup has no identity key, so the radio keeps its own identity.',
      if (report.contactsRemoved > 0)
        '${report.contactsRemoved} contacts that were not in the backup '
            'were removed from the radio.',
      if (report.channelsDropped > 0)
        '${report.channelsDropped} channels did not fit on this radio and '
            'were skipped.',
      if (report.hasFailures)
        'Problems:\n${report.failures.map((f) => '• $f').join('\n')}',
      if (report.notes.isNotEmpty)
        'Left unchanged:\n${report.notes.map((n) => '• $n').join('\n')}',
      if (appSettingsRestored)
        'Restart the app to apply all restored app settings.',
    ];
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          report.hasFailures
              ? 'Restore finished with problems'
              : 'Restore complete',
        ),
        content: SingleChildScrollView(child: Text(lines.join('\n\n'))),
        actions: [
          TextButton(
            onPressed: () {
              connector.rebootDevice();
              Navigator.pop(context);
            },
            child: const Text('Restart radio'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

void showPrivacySettings(BuildContext context, MeshCoreConnector connector) {
  final l10n = context.l10n;

  int telemetryMode = connector.telemetryModeBase;
  int telemetryLocMode = connector.telemetryModeLoc;
  int telemetryEnvMode = connector.telemetryModeEnv;
  bool advertLocPolicy = connector.advertLocationPolicy == 0 ? false : true;

  final telemModeBase = [
    DropdownMenuItem(value: teleModeDeny, child: Text(l10n.settings_denyAll)),
    DropdownMenuItem(
      value: teleModeAllowFlags,
      child: Text(l10n.settings_allowByContact),
    ),
    DropdownMenuItem(
      value: teleModeAllowAll,
      child: Text(l10n.settings_allowAll),
    ),
  ];

  showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (_, setDialogState) => AlertDialog(
        title: Text(l10n.settings_privacy),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settings_privacySettingsDescription),
              const SizedBox(height: 16),
              FeatureToggleRow(
                title: l10n.settings_advertLocation,
                subtitle: l10n.settings_advertLocationSubtitle,
                value: advertLocPolicy,
                onChanged: (value) {
                  setDialogState(() => advertLocPolicy = value);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: telemetryMode,
                decoration: InputDecoration(
                  labelText: l10n.settings_telemetryBaseMode,
                  border: const OutlineInputBorder(),
                ),
                items: telemModeBase,
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => telemetryMode = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: telemetryLocMode,
                decoration: InputDecoration(
                  labelText: l10n.settings_telemetryLocationMode,
                  border: const OutlineInputBorder(),
                ),
                items: telemModeBase,
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => telemetryLocMode = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: telemetryEnvMode,
                decoration: InputDecoration(
                  labelText: l10n.settings_telemetryEnvironmentMode,
                  border: const OutlineInputBorder(),
                ),
                items: telemModeBase,
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => telemetryEnvMode = value);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await connector.setTelemetryModeBase(
                telemetryMode,
                telemetryLocMode,
                telemetryEnvMode,
                advertLocPolicy ? 1 : 0,
              );
              unawaited(connector.refreshRadioSettings());
              if (!context.mounted) return;
              showDismissibleSnackBar(
                context,
                content: Text(l10n.settings_telemetryModeUpdated),
              );
            },
            child: Text(l10n.common_save),
          ),
        ],
      ),
    ),
  );
}

/// The name for a preset of the user's: none of [taken] (lower case).
class _PresetNameDialog extends StatefulWidget {
  final Set<String> taken;

  const _PresetNameDialog({required this.taken});

  @override
  State<_PresetNameDialog> createState() => _PresetNameDialogState();
}

class _PresetNameDialogState extends State<_PresetNameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = _name.text.trim();
    final taken = widget.taken.contains(name.toLowerCase());
    void save() {
      if (name.isNotEmpty && !taken) Navigator.pop(context, name);
    }

    return AlertDialog(
      title: Text(l10n.settings_presetSaveAs),
      content: TextField(
        controller: _name,
        autofocus: true,
        maxLength: 32,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.settings_presetName,
          errorText: taken ? l10n.settings_presetNameTaken : null,
        ),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: name.isEmpty || taken ? null : save,
          child: Text(l10n.common_save),
        ),
      ],
    );
  }
}

class _RadioSettingsDialog extends StatefulWidget {
  final MeshCoreConnector connector;

  const _RadioSettingsDialog({required this.connector});

  @override
  State<_RadioSettingsDialog> createState() => _RadioSettingsDialogState();
}

class _RadioSettingsDialogState extends State<_RadioSettingsDialog> {
  final _frequencyController = TextEditingController();
  LoRaBandwidth _bandwidth = LoRaBandwidth.bw125;
  LoRaSpreadingFactor _spreadingFactor = LoRaSpreadingFactor.sf7;
  LoRaCodingRate _codingRate = LoRaCodingRate.cr4_5;
  final _txPowerController = TextEditingController(text: '20');
  // Companion firmware rejects anything below -9 (CMD_SET_RADIO_TX_POWER);
  // only the max is reported by the device.
  static const _minTxPower = -9;
  bool _clientRepeat = false;

  /// The user's own presets ([CustomRadioPresets]), first in [_choices].
  List<(String, RadioSettings)> _custom = CustomRadioPresets.load();

  /// The presets to pick from: the user's, then MeshCore's but the
  /// Off-Grid ones, which the repeat switch stands for.
  List<(String, RadioSettings)> get _choices => [
    ..._custom,
    for (final p in RadioSettings.presets)
      if (!p.$1.startsWith('Off-Grid ')) p,
  ];

  /// An index of [_choices].
  int? _selectedPresetIndex;
  _RadioSettingsSnapshot? _lastNonRepeatSnapshot;
  List<({int lowerKhz, int upperKhz})>? _allowedRepeat;
  bool _saving = false;

  AppDebugLogService get _appLog =>
      Provider.of<AppDebugLogService>(context, listen: false);

  @override
  void initState() {
    super.initState();

    // Populate with current settings if available
    if (widget.connector.currentFreqHz != null) {
      _frequencyController.text = (widget.connector.currentFreqHz! / 1000.0)
          .toStringAsFixed(3);
    } else {
      _frequencyController.text = '915.0';
    }

    if (widget.connector.currentBwHz != null) {
      // Find matching bandwidth enum
      final bwValue = widget.connector.currentBwHz!;
      for (var bw in LoRaBandwidth.values) {
        if (bw.hz == bwValue) {
          _bandwidth = bw;
          break;
        }
      }
    }

    if (widget.connector.currentSf != null) {
      // Find matching spreading factor enum
      final sfValue = widget.connector.currentSf!;
      for (var sf in LoRaSpreadingFactor.values) {
        if (sf.value == sfValue) {
          _spreadingFactor = sf;
          break;
        }
      }
    }

    if (widget.connector.currentCr != null) {
      // Find matching coding rate enum
      final crValue = _toUiCodingRate(widget.connector.currentCr!);
      for (var cr in LoRaCodingRate.values) {
        if (cr.value == crValue) {
          _codingRate = cr;
          break;
        }
      }
    }

    if (widget.connector.currentTxPower != null) {
      _txPowerController.text = widget.connector.currentTxPower.toString();
    }

    _clientRepeat = widget.connector.clientRepeat ?? false;
    _selectedPresetIndex = _findMatchingPresetIndex();
    if (_clientRepeat) {
      _lastNonRepeatSnapshot =
          _sessionRememberedNonRepeatSnapshot() ??
          _inferNonRepeatSnapshotForRepeatEnabled();
      _selectedPresetIndex = _findMatchingPresetIndexForSnapshot(
        _lastNonRepeatSnapshot!,
      );
    } else {
      _lastNonRepeatSnapshot = _nonRepeatSnapshotForCurrentSelection();
    }
    if (widget.connector.clientRepeat != null) unawaited(_loadAllowedRepeat());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _logRadioSettingsState('Dialog initialized');
    });
  }

  Future<void> _loadAllowedRepeat() async {
    final allowed = await widget.connector.getAllowedRepeatFrequencies();
    if (!mounted || allowed == null) return;
    setState(() => _allowedRepeat = allowed);
  }

  @override
  void dispose() {
    _frequencyController.dispose();
    _txPowerController.dispose();
    super.dispose();
  }

  void _applyPreset(int index) {
    setState(() {
      _applyPresetState(index);
    });
    _logRadioSettingsState('Applied preset ${_choices[index].$1} (#$index)');
  }

  /// Names the values shown, without repeat, as a preset of the user's.
  Future<void> _saveAsPreset() async {
    final values = _lastNonRepeatSnapshot ?? _currentSnapshot();
    final taken = {for (final (n, _) in RadioSettings.presets) n.toLowerCase()}
      ..addAll(_custom.map((p) => p.$1.toLowerCase()));
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _PresetNameDialog(taken: taken),
    );
    if (name == null || !mounted) return;
    final saved = await CustomRadioPresets.save([
      ..._custom,
      (
        name,
        RadioSettings(
          frequencyMHz: values.frequencyMHz,
          bandwidth: values.bandwidth,
          spreadingFactor: values.spreadingFactor,
          codingRate: values.codingRate,
          txPowerDbm: values.txPowerDbm,
        ),
      ),
    ]);
    if (!mounted) return;
    setState(() {
      _custom = saved;
      _syncPresetSelection();
    });
  }

  /// Forgets the user's preset at [index]; the values shown stay.
  Future<void> _deletePreset(int index) async {
    final saved = await CustomRadioPresets.save([..._custom]..removeAt(index));
    if (!mounted) return;
    setState(() {
      _custom = saved;
      _syncPresetSelection();
    });
  }

  int? _findMatchingPresetIndex() {
    return _findMatchingPresetIndexForSnapshot(_currentSnapshot());
  }

  int? _findMatchingPresetIndexForSnapshot(_RadioSettingsSnapshot snapshot) {
    final choices = _choices;
    for (var i = 0; i < choices.length; i++) {
      final preset = choices[i].$2;
      if (preset.frequencyHz == snapshot.frequencyHz &&
          preset.bandwidth == snapshot.bandwidth &&
          preset.spreadingFactor == snapshot.spreadingFactor &&
          preset.codingRate == snapshot.codingRate &&
          preset.txPowerDbm == snapshot.txPowerDbm) {
        return i;
      }
    }
    return null;
  }

  _RadioSettingsSnapshot _currentSnapshot() {
    final frequencyMHz = double.tryParse(_frequencyController.text) ?? 915.0;
    final txPowerDbm = int.tryParse(_txPowerController.text) ?? 20;
    return _RadioSettingsSnapshot(
      frequencyMHz: frequencyMHz,
      bandwidth: _bandwidth,
      spreadingFactor: _spreadingFactor,
      codingRate: _codingRate,
      txPowerDbm: txPowerDbm,
    );
  }

  double _offGridFrequencyForBaseFrequency(double baseFrequencyMHz) =>
      RadioSettings.offGridFrequencyMHz(
        baseFrequencyMHz,
        allowed: _allowedRepeat,
        firmwareVerCode: widget.connector.firmwareVerCode,
      );

  double _normalFrequencyForBand(double frequencyMHz) {
    if (frequencyMHz < 500) return 433.650;
    if (frequencyMHz < 900) return 869.432;
    return 915.8;
  }

  _RadioSettingsSnapshot _fallbackNonRepeatSnapshot(
    double currentFrequencyMHz,
  ) {
    return _RadioSettingsSnapshot(
      frequencyMHz: _normalFrequencyForBand(currentFrequencyMHz),
      bandwidth: _bandwidth,
      spreadingFactor: _spreadingFactor,
      codingRate: _codingRate,
      txPowerDbm: int.tryParse(_txPowerController.text) ?? 20,
    );
  }

  // An Off-Grid preset is never among the choices, so the values shown
  // are the ones without repeat.
  _RadioSettingsSnapshot _nonRepeatSnapshotForCurrentSelection() =>
      _currentSnapshot();

  _RadioSettingsSnapshot? _sessionRememberedNonRepeatSnapshot() {
    final snapshot = widget.connector.rememberedNonRepeatRadioState;
    if (snapshot == null) return null;
    return _RadioSettingsSnapshot.fromMeshCoreSnapshot(snapshot);
  }

  _RadioSettingsSnapshot _inferNonRepeatSnapshotForRepeatEnabled() {
    final current = _currentSnapshot();
    for (final (_, preset) in _choices) {
      final offGridFreqHz =
          (_offGridFrequencyForBaseFrequency(preset.frequencyMHz) * 1000)
              .round();
      if (offGridFreqHz == current.frequencyHz &&
          preset.bandwidth == current.bandwidth &&
          preset.spreadingFactor == current.spreadingFactor &&
          preset.codingRate == current.codingRate &&
          preset.txPowerDbm == current.txPowerDbm) {
        return _RadioSettingsSnapshot(
          frequencyMHz: preset.frequencyMHz,
          bandwidth: preset.bandwidth,
          spreadingFactor: preset.spreadingFactor,
          codingRate: preset.codingRate,
          txPowerDbm: preset.txPowerDbm,
        );
      }
    }
    return _fallbackNonRepeatSnapshot(current.frequencyMHz);
  }

  void _applySnapshot(_RadioSettingsSnapshot snapshot) {
    _frequencyController.text = snapshot.frequencyMHz.toStringAsFixed(3);
    _bandwidth = snapshot.bandwidth;
    _spreadingFactor = snapshot.spreadingFactor;
    _codingRate = snapshot.codingRate;
    _txPowerController.text = snapshot.txPowerDbm.toString();
  }

  void _applyPresetState(int index) {
    final preset = _choices[index].$2;
    final baseSnapshot = _RadioSettingsSnapshot(
      frequencyMHz: preset.frequencyMHz,
      bandwidth: preset.bandwidth,
      spreadingFactor: preset.spreadingFactor,
      codingRate: preset.codingRate,
      txPowerDbm: preset.txPowerDbm,
    );
    final frequencyMHz = _clientRepeat
        ? _offGridFrequencyForBaseFrequency(baseSnapshot.frequencyMHz)
        : baseSnapshot.frequencyMHz;
    _frequencyController.text = frequencyMHz.toString();
    _bandwidth = preset.bandwidth;
    _spreadingFactor = preset.spreadingFactor;
    _codingRate = preset.codingRate;
    _txPowerController.text = preset.txPowerDbm.toString();
    _selectedPresetIndex = index;
    _lastNonRepeatSnapshot = baseSnapshot;
  }

  void _syncPresetSelection() {
    final previousPresetIndex = _selectedPresetIndex;
    final previousLastNonRepeat = _lastNonRepeatSnapshot;
    if (_clientRepeat) {
      final baseSnapshot =
          previousLastNonRepeat ?? _inferNonRepeatSnapshotForRepeatEnabled();
      if (_bandwidth != baseSnapshot.bandwidth ||
          _spreadingFactor != baseSnapshot.spreadingFactor ||
          _codingRate != baseSnapshot.codingRate ||
          (int.tryParse(_txPowerController.text) ?? 20) !=
              baseSnapshot.txPowerDbm) {
        _lastNonRepeatSnapshot = _RadioSettingsSnapshot(
          frequencyMHz: baseSnapshot.frequencyMHz,
          bandwidth: _bandwidth,
          spreadingFactor: _spreadingFactor,
          codingRate: _codingRate,
          txPowerDbm: int.tryParse(_txPowerController.text) ?? 20,
        );
      }
      _selectedPresetIndex = _findMatchingPresetIndexForSnapshot(
        _lastNonRepeatSnapshot ?? baseSnapshot,
      );
      if (previousPresetIndex != _selectedPresetIndex ||
          previousLastNonRepeat != _lastNonRepeatSnapshot) {
        _logRadioSettingsState(
          'Preset match updated while repeat enabled: ${_presetLabel(previousPresetIndex)} -> ${_presetLabel(_selectedPresetIndex)}',
        );
      }
      return;
    }
    _lastNonRepeatSnapshot = _nonRepeatSnapshotForCurrentSelection();
    _selectedPresetIndex = _findMatchingPresetIndexForSnapshot(
      _lastNonRepeatSnapshot!,
    );
    if (previousPresetIndex != _selectedPresetIndex ||
        previousLastNonRepeat != _lastNonRepeatSnapshot) {
      _logRadioSettingsState(
        'Preset sync updated state from ${_presetLabel(previousPresetIndex)} to ${_presetLabel(_selectedPresetIndex)}',
      );
    }
  }

  void _handleManualSettingsChanged(String source) {
    _logRadioSettingsState('Manual settings edit: $source');
    setState(_syncPresetSelection);
  }

  void _handleClientRepeatChanged(bool enabled) {
    _logRadioSettingsState(
      'Off-grid repeat toggle requested: $_clientRepeat -> $enabled',
    );
    setState(() {
      final currentSnapshot = _currentSnapshot();
      if (enabled) {
        if (!_clientRepeat) {
          _syncPresetSelection();
        }
        final baseSnapshot = _lastNonRepeatSnapshot ?? currentSnapshot;
        _clientRepeat = true;
        _frequencyController.text = _offGridFrequencyForBaseFrequency(
          baseSnapshot.frequencyMHz,
        ).toStringAsFixed(3);
        return;
      }

      _clientRepeat = false;
      _applySnapshot(
        _lastNonRepeatSnapshot ??
            _fallbackNonRepeatSnapshot(currentSnapshot.frequencyMHz),
      );
      _syncPresetSelection();
    });
    _logRadioSettingsState('Off-grid repeat toggle applied');
  }

  Future<void> _saveSettings() async {
    final l10n = context.l10n;
    final freqMHz = double.tryParse(_frequencyController.text);
    final txPower = int.tryParse(_txPowerController.text);

    if (freqMHz == null || freqMHz < 300 || freqMHz > 2500) {
      showDismissibleSnackBar(
        context,
        content: Text(l10n.settings_frequencyInvalid),
      );
      return;
    }

    final maxTxPower = widget.connector.maxTxPower ?? 22;
    if (txPower == null || txPower < _minTxPower || txPower > maxTxPower) {
      showDismissibleSnackBar(
        context,
        content: Text(
          '${l10n.settings_txPowerInvalid} ($_minTxPower – $maxTxPower dBm)',
        ),
      );
      return;
    }

    final freqHz = (freqMHz * 1000).round();
    final bwHz = _bandwidth.hz;
    final sf = _spreadingFactor.value;
    final cr = _toDeviceCodingRate(
      _codingRate.value,
      widget.connector.currentCr,
    );

    // if the client repeat isnt null then we know its supported
    //otherwise we leave it out of the frame to avoid accidentally enabling
    final knownRepeat = widget.connector.clientRepeat != null;

    if (knownRepeat) {
      // if the user changes the frequency manually, don't force it.
      // So we removed the strict frequency validation for off-grid repeat.
    }

    try {
      _logRadioSettingsState('Saving radio settings');
      final repeat = knownRepeat ? _clientRepeat : null;
      setState(() => _saving = true);
      final accepted = await widget.connector.setRadioParams(
        freqHz,
        bwHz,
        sf,
        cr,
        clientRepeat: repeat,
      );
      if (mounted) setState(() => _saving = false);
      if (!accepted) {
        // The radio keeps all its old settings when it refuses the frame.
        _appLog.warn(
          'Radio did not accept radio settings (repeat: $repeat)',
          tag: 'RadioSettings',
        );
        if (!mounted) return;
        showDismissibleSnackBar(
          context,
          content: Text(
            repeat == true
                ? l10n.settings_clientRepeatFreqWarning
                : l10n.healthCheck_fixFailed,
          ),
        );
        return;
      }
      await widget.connector.sendFrame(buildSetRadioTxPowerFrame(txPower));
      widget.connector.noteRadioSettingsSaved(
        freqKhz: freqHz,
        bwHz: bwHz,
        sf: sf,
        cr: cr,
        txPower: txPower,
        clientRepeat: knownRepeat ? _clientRepeat : null,
      );
      unawaited(widget.connector.refreshRadioSettings());
      final rememberedSnapshot = _clientRepeat
          ? _lastNonRepeatSnapshot
          : _currentSnapshot();
      if (rememberedSnapshot != null) {
        widget.connector.rememberNonRepeatRadioState(
          rememberedSnapshot.toMeshCoreSnapshot(widget.connector.currentCr),
        );
      }

      if (!mounted) return;
      _logRadioSettingsState('Radio settings saved successfully');
      showDismissibleSnackBar(
        context,
        content: Text(l10n.settings_radioSettingsUpdated),
      );
    } catch (e) {
      _appLog.warn('Radio settings save failed: $e', tag: 'RadioSettings');
      if (!mounted) return;
      showDismissibleSnackBar(
        context,
        content: Text(l10n.settings_error(e.toString())),
      );
    }
    Navigator.pop(context);
  }

  String _presetLabel(int? index) {
    if (index == null) {
      return 'custom';
    }
    return '${_choices[index].$1} (#$index)';
  }

  String _formatSnapshot(_RadioSettingsSnapshot? snapshot) {
    if (snapshot == null) {
      return 'null';
    }
    return '${snapshot.frequencyMHz.toStringAsFixed(3)}MHz/'
        '${snapshot.bandwidth.label}/'
        '${snapshot.spreadingFactor.label}/'
        '${snapshot.codingRate.label}/'
        '${snapshot.txPowerDbm}dBm';
  }

  void _logRadioSettingsState(String message) {
    if (!kDebugMode) return;
    _appLog.info(
      '$message | '
      'freq=${_frequencyController.text}MHz '
      'bw=${_bandwidth.label} '
      'sf=${_spreadingFactor.label} '
      'cr=${_codingRate.label} '
      'tx=${_txPowerController.text}dBm '
      'repeat=$_clientRepeat '
      'preset=${_presetLabel(_selectedPresetIndex)} '
      'lastNonRepeat=${_formatSnapshot(_lastNonRepeatSnapshot)}',
      tag: 'RadioSettings',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final choices = _choices;
    final selected = _selectedPresetIndex;
    final mine = selected != null && selected < _custom.length;
    return AlertDialog(
      title: Text(l10n.settings_radioSettings),
      content: SingleChildScrollView(
        // Room for the Presets label, which sits on the field's top edge.
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    key: ValueKey((_custom.length, selected)),
                    initialValue: selected,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.settings_presets,
                      border: const OutlineInputBorder(),
                    ),
                    items: [
                      for (var i = 0; i < choices.length; i++) ...[
                        // A line under the user's own presets.
                        if (i > 0 && i == _custom.length)
                          const DropdownMenuItem(
                            enabled: false,
                            value: -1,
                            child: Divider(),
                          ),
                        DropdownMenuItem(
                          value: i,
                          child: Text(
                            choices[i].$1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                    onChanged: (index) {
                      if (index != null) {
                        _applyPreset(index);
                      }
                    },
                  ),
                ),
                if (mine)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n.settings_presetDelete,
                    onPressed: () => _deletePreset(selected),
                  ),
              ],
            ),
            // Values that are no preset yet can become one.
            if (selected == null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: OutlinedButton.icon(
                  onPressed: _saveAsPreset,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: Text(l10n.settings_presetSaveAs),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _frequencyController,
              onChanged: (_) => _handleManualSettingsChanged('frequency'),
              decoration: InputDecoration(
                labelText: l10n.settings_frequency,
                border: const OutlineInputBorder(),
                helperText: l10n.settings_frequencyHelper,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<LoRaBandwidth>(
              initialValue: _bandwidth,
              decoration: InputDecoration(
                labelText: l10n.settings_bandwidth,
                border: const OutlineInputBorder(),
              ),
              items: LoRaBandwidth.values
                  .map(
                    (bw) => DropdownMenuItem(value: bw, child: Text(bw.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _bandwidth = value;
                    _syncPresetSelection();
                  });
                  _logRadioSettingsState('Manual settings edit: bandwidth');
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<LoRaSpreadingFactor>(
              initialValue: _spreadingFactor,
              decoration: InputDecoration(
                labelText: l10n.settings_spreadingFactor,
                border: const OutlineInputBorder(),
              ),
              items: LoRaSpreadingFactor.values
                  .map(
                    (sf) => DropdownMenuItem(value: sf, child: Text(sf.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _spreadingFactor = value;
                    _syncPresetSelection();
                  });
                  _logRadioSettingsState(
                    'Manual settings edit: spreading factor',
                  );
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<LoRaCodingRate>(
              initialValue: _codingRate,
              decoration: InputDecoration(
                labelText: l10n.settings_codingRate,
                border: const OutlineInputBorder(),
              ),
              items: LoRaCodingRate.values
                  .map(
                    (cr) => DropdownMenuItem(value: cr, child: Text(cr.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _codingRate = value;
                    _syncPresetSelection();
                  });
                  _logRadioSettingsState('Manual settings edit: coding rate');
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _txPowerController,
              onChanged: (_) => _handleManualSettingsChanged('tx power'),
              decoration: InputDecoration(
                labelText: l10n.settings_txPower,
                border: const OutlineInputBorder(),
                helperText:
                    '$_minTxPower – ${widget.connector.maxTxPower ?? 22} dBm',
              ),
              keyboardType: const TextInputType.numberWithOptions(signed: true),
            ),
            if (widget.connector.clientRepeat != null) ...[
              const SizedBox(height: 16),
              SwitchListTile(
                title: Text(l10n.settings_clientRepeat),
                subtitle: Text(l10n.settings_clientRepeatSubtitle),
                value: _clientRepeat,
                onChanged: _handleClientRepeatChanged,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _saveSettings,
          child: Text(l10n.common_save),
        ),
      ],
    );
  }
}

class _RadioSettingsSnapshot {
  final double frequencyMHz;
  final LoRaBandwidth bandwidth;
  final LoRaSpreadingFactor spreadingFactor;
  final LoRaCodingRate codingRate;
  final int txPowerDbm;

  const _RadioSettingsSnapshot({
    required this.frequencyMHz,
    required this.bandwidth,
    required this.spreadingFactor,
    required this.codingRate,
    required this.txPowerDbm,
  });

  /// Frequency in integer Hz — avoids floating-point comparison issues.
  int get frequencyHz => (frequencyMHz * 1000).round();

  /// Convert from the connector's raw-int snapshot to UI-enum snapshot.
  static _RadioSettingsSnapshot? fromMeshCoreSnapshot(
    MeshCoreRadioStateSnapshot snapshot,
  ) {
    final bw = LoRaBandwidth.values
        .where((b) => b.hz == snapshot.bwHz)
        .firstOrNull;
    final sf = LoRaSpreadingFactor.values
        .where((s) => s.value == snapshot.sf)
        .firstOrNull;
    final cr = LoRaCodingRate.values
        .where((c) => c.value == _toUiCodingRate(snapshot.cr))
        .firstOrNull;
    if (bw == null || sf == null || cr == null) return null;
    return _RadioSettingsSnapshot(
      frequencyMHz: snapshot.freqHz / 1000.0,
      bandwidth: bw,
      spreadingFactor: sf,
      codingRate: cr,
      txPowerDbm: snapshot.txPowerDbm,
    );
  }

  /// Convert back to the connector's raw-int snapshot.
  MeshCoreRadioStateSnapshot toMeshCoreSnapshot(int? deviceCr) {
    return MeshCoreRadioStateSnapshot(
      freqHz: frequencyHz,
      bwHz: bandwidth.hz,
      sf: spreadingFactor.value,
      cr: _toDeviceCodingRate(codingRate.value, deviceCr),
      txPowerDbm: txPowerDbm,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is _RadioSettingsSnapshot &&
        frequencyHz == other.frequencyHz &&
        bandwidth == other.bandwidth &&
        spreadingFactor == other.spreadingFactor &&
        codingRate == other.codingRate &&
        txPowerDbm == other.txPowerDbm;
  }

  @override
  int get hashCode => Object.hash(
    frequencyHz,
    bandwidth,
    spreadingFactor,
    codingRate,
    txPowerDbm,
  );
}
