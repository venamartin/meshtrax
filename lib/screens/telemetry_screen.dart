import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../models/app_settings.dart';
import '../models/map_focus.dart';
import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../services/app_settings_service.dart';
import '../services/repeater_command_service.dart';
import '../services/server_login_service.dart';
import '../widgets/routing_dialog.dart';
import '../widgets/request_status_line.dart';
import '../helpers/cayenne_lpp.dart';
import '../helpers/date_time_helper.dart';
import '../helpers/geo_format.dart';
import '../helpers/structured_message.dart';
import '../utils/battery_utils.dart';
import 'map_screen.dart';
import '../helpers/snack_bar_builder.dart';

class TelemetryScreen extends StatefulWidget {
  final Contact contact;

  /// A saved password to log in with before the first request, for a
  /// screen opened without the login screen; null when already logged in.
  final String? loginPassword;

  const TelemetryScreen({super.key, required this.contact, this.loginPassword});

  @override
  State<TelemetryScreen> createState() => _TelemetryScreenState();
}

class _TelemetryScreenState extends State<TelemetryScreen> {
  bool _isLoading = false;
  RequestProgress? _status;
  RepeaterCommandService? _commandService;
  bool _loggedIn = false;
  List<Map<String, dynamic>>? _parsedTelemetry;
  DateTime? _receivedAt;

  int _resolveContactIndex = -1;

  Contact _resolveContact(MeshCoreConnector connector) {
    if (_resolveContactIndex >= 0 &&
        _resolveContactIndex < connector.contacts.length &&
        connector.contacts[_resolveContactIndex].publicKeyHex ==
            widget.contact.publicKeyHex) {
      return connector.contacts[_resolveContactIndex];
    }
    _resolveContactIndex = connector.contacts.indexWhere(
      (c) => c.publicKeyHex == widget.contact.publicKeyHex,
    );
    if (_resolveContactIndex == -1) {
      return widget.contact;
    }
    return connector.contacts[_resolveContactIndex];
  }

  @override
  void initState() {
    super.initState();
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    _commandService = RepeaterCommandService(connector);
    _loadTelemetry();
  }

  void _handleTelemetryResponse(Uint8List frame) {
    final parsedTelemetry = CayenneLpp.parseByChannel(frame);
    final batteryMv = _extractTelemetryBatteryMillivolts(parsedTelemetry);
    if (batteryMv != null) {
      final connector = Provider.of<MeshCoreConnector>(context, listen: false);
      connector.updateRepeaterBatterySnapshot(
        widget.contact.publicKeyHex,
        batteryMv,
        source: 'telemetry',
      );
    }
    if (!mounted) return;
    setState(() {
      _parsedTelemetry = parsedTelemetry;
      _receivedAt = DateTime.now();
      _isLoading = false;
      _status = null;
    });
  }

  Future<void> _loadTelemetry() async {
    final service = _commandService;
    if (service == null) return;

    setState(() {
      _isLoading = true;
      _status = null;
    });
    try {
      final connector = Provider.of<MeshCoreConnector>(context, listen: false);
      final repeater = _resolveContact(connector);
      final password = widget.loginPassword;
      if (password != null && !_loggedIn) {
        final outcome = await ServerLoginService(connector).login(
          repeater,
          password,
          tag: 'Telemetry login',
          onTry: (attempt, attempts, route, wait) {
            if (!mounted) return;
            setState(
              () => _status = RequestProgress.loggingIn(
                attempt,
                attempts,
                route,
                wait,
              ),
            );
          },
        );
        if (!mounted) return;
        if (outcome.success != true) {
          setState(() {
            _isLoading = false;
            _status = null;
          });
          showDismissibleSnackBar(
            context,
            content: Text(context.l10n.login_failedMessage),
            backgroundColor: Colors.red,
          );
          return;
        }
        _loggedIn = true;
      }
      // Retries, per-attempt escalation, timeout-model training and path
      // stats all live in the service. The old code armed one timer with
      // the companion's est_timeout — an OUTBOUND-only estimate that never
      // budgeted the repeater's 300 ms reply hold or the response airtime.
      final payload = await service.sendTelemetryRequest(
        repeater,
        onAttempt: (attempt, attempts, route, wait) {
          if (!mounted) return;
          setState(
            () => _status = RequestProgress.asking(
              attempt,
              attempts,
              route,
              wait,
            ),
          );
        },
      );
      if (!mounted) return;
      _handleTelemetryResponse(payload);
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _status = const RequestProgress.noAnswer(
            RepeaterCommandService.maxBinaryRequestAttempts,
          );
        });
        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.telemetry_requestTimeout),
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _status = null;
        });

        showDismissibleSnackBar(
          context,
          content: Text(context.l10n.telemetry_errorLoading(e.toString())),
          backgroundColor: Colors.red,
        );
      }
    }
  }

  @override
  void dispose() {
    _commandService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final units = context.watch<AppSettingsService>().settings.unitSystem;
    final readings = _parsedTelemetry ?? const <Map<String, dynamic>>[];
    final received = _receivedAt;
    final batteryMv =
        context.watch<MeshCoreConnector>().getRepeaterBatteryMillivolts(
          widget.contact.publicKeyHex,
        ) ??
        _extractTelemetryBatteryMillivolts(readings);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.contact.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              l10n.repeater_telemetry,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: RoutingIcon(contact: widget.contact),
            tooltip: l10n.routing_title,
            onPressed: () =>
                RoutingDialog.show(context, contact: widget.contact),
          ),
          IconButton(
            icon: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadTelemetry,
            tooltip: l10n.repeater_refresh,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _loadTelemetry,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_status != null) RequestStatusLine(_status!, widget.contact),
              if (readings.isEmpty && _status == null)
                Center(
                  child: Text(
                    l10n.telemetry_noData,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              else ...[
                if (received != null) _updatedLine(received),
                if (batteryMv != null) _batteryCard(batteryMv),
                for (final entry in readings) ..._channel(entry, units),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _updatedLine(DateTime received) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(Icons.schedule, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            context.l10n.telemetry_updated(
              DateTimeHelper.time(context, received),
            ),
            style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  /// The battery as a level: percent by the chemistry set for this
  /// repeater, its voltage, and a bar orange below 35% and red below 15%.
  Widget _batteryCard(int millivolts) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = estimateBatteryPercentFromMillivolts(
      millivolts,
      _batteryChemistry(),
    );
    final level = percent < 15
        ? Colors.red
        : percent < 35
        ? Colors.orange
        : Colors.green;
    const bars = [
      Icons.battery_0_bar,
      Icons.battery_1_bar,
      Icons.battery_2_bar,
      Icons.battery_3_bar,
      Icons.battery_4_bar,
      Icons.battery_5_bar,
      Icons.battery_6_bar,
      Icons.battery_full,
    ];
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                bars[(percent * (bars.length - 1) / 100).round().clamp(
                  0,
                  bars.length - 1,
                )],
                color: level,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.telemetry_batteryLabel,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                NumberFormat.percentPattern(locale).format(percent / 100),
                style: theme.textTheme.displaySmall,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.telemetry_voltageValue(
                  (millivolts / 1000).toStringAsFixed(2),
                ),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: percent / 100,
              minHeight: 10,
              color: level,
              backgroundColor: scheme.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// One channel's readings under its heading: the radio's own on channel 1
  /// (its battery is the card above), a sensor's on the others. A person's
  /// radio, opened from their chat, is headed by their name.
  List<Widget> _channel(Map<String, dynamic> entry, UnitSystem units) {
    final l10n = context.l10n;
    final channel = entry['channel'] as int;
    final values = entry['values'] as Map<String, dynamic>;
    final tiles = [
      for (final MapEntry(:key, :value) in values.entries)
        ..._tiles(channel, key, value, units),
    ];
    if (tiles.isEmpty) return const [];
    final theme = Theme.of(context);
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          channel != 1
              ? l10n.telemetry_sensor(channel)
              : widget.contact.type == advTypeRepeater
              ? l10n.telemetry_thisRepeater
              : widget.contact.name,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      ..._rows(tiles),
      const SizedBox(height: 8),
    ];
  }

  List<_Tile> _tiles(int channel, String key, Object? value, UnitSystem units) {
    final l10n = context.l10n;
    final number = value is num ? value.toDouble() : null;
    return switch (key) {
      'voltage' when channel == 1 => const [],
      'voltage' => [
        _Tile(
          Icons.electric_bolt,
          l10n.telemetry_voltageLabel,
          l10n.telemetry_voltageValue(value.toString()),
        ),
      ],
      'temperature' => [
        _Tile(
          channel == 1 ? Icons.memory : Icons.thermostat,
          channel == 1
              ? l10n.telemetry_mcuTemperatureLabel
              : l10n.telemetry_temperatureLabel,
          number == null
              ? l10n.common_notAvailable
              : GeoFormat.temperatureText(number, units, decimals: 1),
        ),
      ],
      'current' => [
        _Tile(
          Icons.bolt,
          l10n.telemetry_currentLabel,
          l10n.telemetry_currentValue(value.toString()),
        ),
      ],
      'humidity' when number != null => [
        _Tile(
          Icons.water_drop_outlined,
          l10n.telemetry_humidityLabel,
          '${_trimmed(number)} %',
        ),
      ],
      'pressure' when number != null => [
        _Tile(
          Icons.speed,
          l10n.telemetry_pressureLabel,
          '${number.toStringAsFixed(1)} hPa',
        ),
      ],
      'luminosity' when number != null => [
        _Tile(
          Icons.light_mode_outlined,
          l10n.telemetry_lightLabel,
          '${number.round()} lux',
        ),
      ],
      'gps' when value is Map => _gpsTiles(value, units),
      _ => [_Tile(Icons.sensors, key, value.toString())],
    };
  }

  static String _trimmed(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

  /// A GPS reading as its position (a dash for a radio without a fix),
  /// which a tap shows on the map, and its altitude.
  List<_Tile> _gpsTiles(Map gps, UnitSystem units) {
    final l10n = context.l10n;
    final position = _positionOf(gps);
    final altitude = (gps['altitude'] as num?)?.toDouble();
    return [
      _Tile(
        Icons.place_outlined,
        l10n.gps_position,
        position == null
            ? l10n.common_notAvailable
            : StructuredMessage.formatCoordinates(position),
        wide: true,
        onMap: position == null
            ? null
            : () => MapScreen.show(
                context,
                MapFocusPoint(position, label: widget.contact.name),
              ),
      ),
      if (position != null && altitude != null)
        _Tile(
          Icons.terrain,
          l10n.gps_altitude,
          GeoFormat.heightText(altitude, units),
        ),
    ];
  }

  /// A GPS reading's position, or null for 0,0: a radio without a fix.
  static LatLng? _positionOf(Map gps) {
    final lat = (gps['latitude'] as num?)?.toDouble();
    final lon = (gps['longitude'] as num?)?.toDouble();
    if (!GeoFormat.isValidPosition(lat, lon)) return null;
    return LatLng(lat!, lon!);
  }

  /// Two tiles to a row; a wide one has its own.
  static List<Widget> _rows(List<_Tile> tiles) {
    final rows = <Widget>[];
    _Tile? waiting;
    void row(List<Widget> children) => rows.add(
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
    void flush() {
      if (waiting case final w?) {
        row([Expanded(child: w), const SizedBox(width: 10), const Spacer()]);
      }
      waiting = null;
    }

    for (final tile in tiles) {
      if (tile.wide) {
        flush();
        row([Expanded(child: tile)]);
      } else if (waiting case final w?) {
        row([
          Expanded(child: w),
          const SizedBox(width: 10),
          Expanded(child: tile),
        ]);
        waiting = null;
      } else {
        waiting = tile;
      }
    }
    flush();
    return rows;
  }

  int? _extractTelemetryBatteryMillivolts(List<Map<String, dynamic>> entries) {
    for (final entry in entries) {
      if (entry['channel'] != 1) continue;
      final values = entry['values'];
      if (values is! Map<String, dynamic>) continue;
      final voltage = values['voltage'];
      if (voltage is num) return (voltage.toDouble() * 1000).round();
    }
    return null;
  }

  String _batteryChemistry() {
    final settingsService = context.read<AppSettingsService>();
    return settingsService.batteryChemistryForRepeater(
      widget.contact.publicKeyHex,
    );
  }
}

/// One reading, flat: its icon and name over its value. One with [onMap]
/// is a position: a tap shows it on the map, and a map icon says so.
class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool wide;
  final VoidCallback? onMap;

  const _Tile(
    this.icon,
    this.label,
    this.value, {
    this.wide = false,
    this.onMap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final showOnMap = context.l10n.contacts_showOnMap;
    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onMap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(value, style: theme.textTheme.titleLarge),
                  ),
                  if (onMap != null)
                    Tooltip(
                      message: showOnMap,
                      child: Icon(
                        Icons.map_outlined,
                        color: scheme.primary,
                        semanticLabel: showOnMap,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
