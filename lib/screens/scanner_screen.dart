import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../utils/platform_info.dart';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';

import '../connector/meshcore_connector.dart';
import '../l10n/l10n.dart';
import '../services/app_settings_service.dart';
import '../services/linux_ble_error_classifier.dart';
import '../services/notification_service.dart';
import '../utils/app_logger.dart';
import '../widgets/adaptive_app_bar_title.dart';
import '../widgets/device_tile.dart';
import '../helpers/snack_bar_builder.dart';
import '../helpers/terms_gate.dart';
import '../helpers/trex_icon.dart';
import 'app_debug_log_screen.dart';
import 'chats_screen.dart';
import 'offline_maps_screen.dart';
import 'no_radio_map_screen.dart';
import 'tcp_screen.dart';
import 'trex_screen.dart';
import 'usb_screen.dart';

/// Screen for scanning and connecting to MeshCore devices
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _changedNavigation = false;
  bool _showAllDevices = false;

  /// The radio a tap is connecting to: a second tap on it would cut that
  /// attempt off, and end in an error.
  String? _tapping;

  /// A failed tap's error is up, until dismissed or a connection works.
  bool _errorShown = false;
  late final MeshCoreConnector _connector;
  late final VoidCallback _connectionListener;
  BluetoothAdapterState _bluetoothState = BluetoothAdapterState.unknown;
  late StreamSubscription<BluetoothAdapterState> _bluetoothStateSubscription;

  @override
  void initState() {
    super.initState();
    _connector = Provider.of<MeshCoreConnector>(context, listen: false);

    _connectionListener = () {
      if (!mounted) return;
      final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;
      if (_errorShown && _connector.state == MeshCoreConnectionState.connected) {
        _errorShown = false;
        ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
      }
      if (_connector.state == MeshCoreConnectionState.disconnected) {
        _changedNavigation = false;
      } else if (_connector.state == MeshCoreConnectionState.connected &&
          isCurrentRoute &&
          !_changedNavigation) {
        _changedNavigation = true;
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const ChatsScreen()),
          );
        }
      }
    };

    _connector.addListener(_connectionListener);

    _bluetoothStateSubscription = FlutterBluePlus.adapterState.listen(
      (state) {
        if (mounted) {
          setState(() {
            _bluetoothState = state;
          });
          // Cancel scan if Bluetooth turns off while scanning
          if (state != BluetoothAdapterState.on) {
            unawaited(_connector.stopScan());
          } else {
            // Adapter is on — try a one-shot auto-connect to the last device.
            unawaited(_connector.autoConnectToLastDevice());
          }
        }
      },
      onError: (Object e) {
        appLogger.warn('Adapter state stream error: $e', tag: 'ScannerScreen');
      },
    );
    // A USB radio or a TCP endpoint does not wait for the Bluetooth adapter.
    unawaited(_connector.autoConnectToLastDevice(includeBluetooth: false));

    // First-launch content-policy acceptance (required for UGC compliance),
    // then ask for notification permission so the BLE-connected foreground
    // notification and message notifications can be shown.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await TermsGate.ensureAccepted(context);
      await NotificationService().requestPermissions();
    });
  }

  /// On top again, after a screen, dialog or sheet opened over this one
  /// (the map, TREX, offline maps): a radio that connected meanwhile moves
  /// on to Chats now, not at the connector's next news.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _connectionListener();
      });
    }
  }

  @override
  void dispose() {
    _connector.removeListener(_connectionListener);
    unawaited(_bluetoothStateSubscription.cancel());
    if (!_changedNavigation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_connector.disconnect(manual: true));
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    return Scaffold(
      appBar: AppBar(
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  appLogger.info('Back button pressed', tag: 'ScannerScreen');
                  Navigator.of(context).maybePop();
                },
              )
            : null,
        title: AdaptiveAppBarTitle(context.l10n.scanner_title),
        centerTitle: true,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(
              _showAllDevices ? Icons.filter_alt_off : Icons.filter_alt,
            ),
            tooltip: _showAllDevices
                ? context.l10n.scanner_showMeshCoreOnly
                : context.l10n.scanner_showAllDevices,
            onPressed: _toggleShowAllDevices,
          ),
          _buildAutoConnectMenu(context),
        ],
      ),
      body: Stack(
        children: [
          // Faded, full-bleed app icon backdrop behind the screen content.
          // The icon art is a dark square, so it needs a higher opacity on
          // dark backgrounds (where it nearly vanishes) than on light ones
          // (where it reads as a grey wash).
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: Theme.of(context).brightness == Brightness.dark
                    ? 0.18
                    : 0.10,
                child: Image.asset(
                  'assets/images/mesah-icon.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Consumer<MeshCoreConnector>(
              builder: (context, connector, child) {
                return Column(
                  children: [
                    // Bluetooth off warning
                    if (_bluetoothState == BluetoothAdapterState.off)
                      _bluetoothOffWarning(context),

                    // Status bar
                    _buildStatusBar(context, connector),

                    // Device list
                    Expanded(child: _buildDeviceList(context, connector)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Consumer<MeshCoreConnector>(
        builder: (context, connector, child) {
          final isScanning =
              connector.state == MeshCoreConnectionState.scanning;
          final isBluetoothOff = _bluetoothState == BluetoothAdapterState.off;
          final usbSupported = PlatformInfo.supportsUsbSerial;
          final tcpSupported = !PlatformInfo.isWeb;

          return SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (usbSupported)
                    FloatingActionButton.extended(
                      onPressed: () {
                        appLogger.info(
                          'USB selected, opening UsbScreen',
                          tag: 'ScannerScreen',
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const UsbScreen()),
                        );
                      },
                      heroTag: 'scanner_usb_action',
                      icon: const Icon(Icons.usb),
                      label: Text(context.l10n.connectionChoiceUsbLabel),
                    ),
                  if (usbSupported) const SizedBox(width: 12),
                  if (tcpSupported)
                    FloatingActionButton.extended(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const TcpScreen()),
                        );
                      },
                      heroTag: 'scanner_tcp_action',
                      icon: const Icon(Icons.lan),
                      label: Text(context.l10n.connectionChoiceTcpLabel),
                    ),
                  if (tcpSupported) const SizedBox(width: 12),
                  FloatingActionButton.extended(
                    heroTag: 'scanner_ble_action',
                    onPressed: isBluetoothOff
                        ? null
                        : () {
                            if (isScanning) {
                              connector.stopScan();
                            } else {
                              _startScan();
                            }
                          },
                    icon: isScanning
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.bluetooth_searching),
                    label: Text(
                      isScanning
                          ? context.l10n.scanner_stop
                          : context.l10n.scanner_scan,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _startScan() {
    unawaited(
      _connector.startScan(showAll: _showAllDevices).catchError((e) {
        appLogger.warn('startScan error: $e', tag: 'ScannerScreen');
      }),
    );
  }

  Future<void> _toggleShowAllDevices() async {
    setState(() => _showAllDevices = !_showAllDevices);
    if (_connector.state != MeshCoreConnectionState.scanning) return;
    await _connector.stopScan();
    if (mounted) _startScan();
  }

  Widget _buildAutoConnectMenu(BuildContext context) {
    return Consumer<AppSettingsService>(
      builder: (context, settingsService, child) {
        final enabled = settingsService.settings.autoConnectLastDevice;
        return PopupMenuButton<void>(
          icon: const Icon(Icons.more_vert),
          itemBuilder: (menuContext) => [
            CheckedPopupMenuItem<void>(
              checked: enabled,
              onTap: () {
                settingsService.setAutoConnectLastDevice(!enabled);
                if (enabled) unawaited(_connector.cancelAutoConnect());
              },
              child: Text(context.l10n.appSettings_autoConnect),
            ),
            // A radio that won't connect can be looked into before any
            // connects: the log records each step of trying.
            CheckedPopupMenuItem<void>(
              checked: settingsService.settings.appDebugLogEnabled,
              onTap: () => settingsService.setAppDebugLogEnabled(
                !settingsService.settings.appDebugLogEnabled,
              ),
              child: Text(context.l10n.appSettings_appDebugLogging),
            ),
            PopupMenuItem<void>(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AppDebugLogScreen()),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.bug_report_outlined),
                title: Text(context.l10n.debugLog_appTitle),
              ),
            ),
            // Maps can be downloaded and managed, and a Trex imported,
            // before any radio is connected, e.g. at home before a trip.
            if (!PlatformInfo.isWeb) ...[
              const PopupMenuDivider(),
              PopupMenuItem<void>(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OfflineMapsScreen()),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.download_for_offline_outlined),
                  title: Text(context.l10n.scanner_offlineMaps),
                ),
              ),
              PopupMenuItem<void>(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NoRadioMapScreen()),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.map_outlined),
                  title: Text(context.l10n.scanner_map),
                ),
              ),
              PopupMenuItem<void>(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TrexScreen()),
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(trexIcon),
                  title: Text(context.l10n.trex_title),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildStatusBar(BuildContext context, MeshCoreConnector connector) {
    String statusText;
    Color statusColor;

    final l10n = context.l10n;
    switch (connector.state) {
      case MeshCoreConnectionState.scanning:
        statusText = l10n.scanner_scanning;
        statusColor = Colors.blue;
        break;
      case MeshCoreConnectionState.connecting:
        statusText = l10n.scanner_connecting;
        statusColor = Colors.orange;
        break;
      case MeshCoreConnectionState.connected:
        statusText = l10n.scanner_connectedTo(connector.deviceDisplayName);
        statusColor = Colors.green;
        break;
      case MeshCoreConnectionState.disconnecting:
        statusText = l10n.scanner_disconnecting;
        statusColor = Colors.orange;
        break;
      case MeshCoreConnectionState.disconnected:
        statusText = l10n.scanner_notConnected;
        statusColor = Colors.grey;
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: statusColor.withValues(alpha: 0.1),
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: statusColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              statusText,
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w500),
            ),
          ),
          if (connector.state == MeshCoreConnectionState.connecting)
            TextButton(
              onPressed: () => unawaited(_connector.cancelAutoConnect()),
              child: Text(context.l10n.common_cancel),
            ),
        ],
      ),
    );
  }

  Widget _buildDeviceList(BuildContext context, MeshCoreConnector connector) {
    if (connector.scanResults.isEmpty) {
      return Center(
        child: Icon(Icons.bluetooth, size: 64, color: Colors.grey[400]),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: connector.scanResults.length,
      separatorBuilder: (context, index) => const Divider(),
      itemBuilder: (context, index) {
        final result = connector.scanResults[index];
        return DeviceTile(
          scanResult: result,
          onTap: () => _connectToDevice(context, connector, result),
        );
      },
    );
  }

  Future<void> _connectToDevice(
    BuildContext context,
    MeshCoreConnector connector,
    ScanResult result,
  ) async {
    // Prefer the advertised name over the OS's cached GATT name (see DeviceTile).
    final advName = result.advertisementData.advName;
    final name = advName.isNotEmpty ? advName : result.device.platformName;
    final id = result.device.remoteId.str;
    if (_tapping == id) return;
    _tapping = id;
    try {
      // A new attempt: an error left from the last one goes.
      if (_errorShown) {
        _errorShown = false;
        ScaffoldMessenger.of(context).clearSnackBars();
      }
      await connector.connect(
        result.device,
        displayName: name,
        userTap: true,
        linuxPairingPinProvider: PlatformInfo.isLinux || PlatformInfo.isWindows
            ? () async {
                if (!context.mounted) return null;
                return _promptLinuxPairingPin(context, name);
              }
            : null,
      );
    } catch (e) {
      final errorText = e.toString();
      final suppressTransientLinuxConnectError =
          PlatformInfo.isLinux &&
          connector.isAutoReconnectScheduled &&
          isLinuxBleConnectFailureText(errorText);
      if (suppressTransientLinuxConnectError) {
        appLogger.info(
          'Suppressing transient Linux connect error while auto-reconnect is active: $e',
          tag: 'ScannerScreen',
        );
        return;
      }
      if (context.mounted) {
        final l10n = context.l10n;
        final message = e is MeshCoreBleFailureException
            ? switch (e.kind) {
                MeshCoreBleFailure.pairingFailed => l10n.scanner_pairingFailed,
                MeshCoreBleFailure.handshakeTimeout =>
                  l10n.scanner_radioNotResponding,
              }
            : l10n.scanner_connectionFailed(e.toString());
        // It stays until dismissed: its error code is what tells why.
        _errorShown = true;
        showDismissibleSnackBar(
          context,
          content: Text(message),
          backgroundColor: Colors.red,
          persist: true,
          showCloseIcon: true,
        );
      }
    } finally {
      if (_tapping == id) _tapping = null;
    }
  }

  Future<String?> _promptLinuxPairingPin(
    BuildContext context,
    String deviceName,
  ) async {
    final l10n = context.l10n;
    var pinValue = '';
    var obscure = true;
    appLogger.info(
      'Showing BLE pairing PIN prompt for $deviceName',
      tag: 'ScannerScreen',
    );
    final pin = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(l10n.scanner_linuxPairingPinTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.scanner_linuxPairingPinPrompt(deviceName)),
                    const SizedBox(height: 12),
                    TextField(
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      obscureText: obscure,
                      enableSuggestions: false,
                      autocorrect: false,
                      onChanged: (value) {
                        pinValue = value.trim();
                      },
                      onSubmitted: (value) {
                        Navigator.of(dialogContext).pop(value.trim());
                      },
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          onPressed: () {
                            setDialogState(() {
                              obscure = !obscure;
                            });
                          },
                          icon: Icon(
                            obscure ? Icons.visibility : Icons.visibility_off,
                          ),
                          tooltip: obscure
                              ? l10n.scanner_linuxPairingShowPin
                              : l10n.scanner_linuxPairingHidePin,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(null),
                  child: Text(l10n.common_cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(pinValue),
                  child: Text(l10n.common_connect),
                ),
              ],
            );
          },
        );
      },
    );
    if (pin == null) {
      appLogger.info(
        'Linux BLE pairing PIN prompt cancelled for $deviceName',
        tag: 'ScannerScreen',
      );
      return null;
    }
    appLogger.info(
      'Linux BLE pairing PIN prompt completed for $deviceName',
      tag: 'ScannerScreen',
    );
    return pin;
  }

  Widget _bluetoothOffWarning(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: errorColor.withValues(alpha: 0.15),
      child: Row(
        children: [
          Icon(Icons.bluetooth_disabled, size: 24, color: errorColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.scanner_bluetoothOff,
                  style: TextStyle(
                    color: errorColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.scanner_bluetoothOffMessage,
                  style: TextStyle(
                    color: errorColor.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (PlatformInfo.isAndroid)
            TextButton(
              onPressed: () => FlutterBluePlus.turnOn(),
              child: Text(context.l10n.scanner_enableBluetooth),
            ),
        ],
      ),
    );
  }
}
