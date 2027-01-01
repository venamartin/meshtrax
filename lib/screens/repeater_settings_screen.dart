import 'dart:async';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:traxmap/traxmap.dart' show LatLng;
import '../l10n/l10n.dart';
import '../models/contact.dart';
import '../connector/meshcore_connector.dart';
import '../connector/meshcore_protocol.dart';
import '../services/app_debug_log_service.dart';
import '../services/repeater_command_service.dart';
import '../services/storage_service.dart';
import '../services/ui_view_state_service.dart';
import '../utils/platform_info.dart';
import '../widgets/position_picker_map.dart';
import '../widgets/routing_dialog.dart';
import '../helpers/firmware_version.dart';
import '../helpers/utf8_length_limiter.dart';
import '../helpers/snack_bar_builder.dart';

class RepeaterSettingsScreen extends StatefulWidget {
  final Contact repeater;
  final String password;

  const RepeaterSettingsScreen({
    super.key,
    required this.repeater,
    required this.password,
  });

  @override
  State<RepeaterSettingsScreen> createState() => _RepeaterSettingsScreenState();
}

class _RepeaterSettingsScreenState extends State<RepeaterSettingsScreen> {
  final StorageService _storage = StorageService();

  /// A repeater defers its reply while the channel is busy — carrier
  /// sense retries every 200 ms, and because cad_busy_start resets on
  /// every quiet instant (Dispatcher.cpp) that deferral has no upper
  /// bound. A single attempt therefore reports failure for commands that
  /// actually ran; on the bench roughly 1 in 20 exceeded even a 10 s
  /// window. Three attempts absorb that without making an unreachable
  /// repeater take the full 5 x 8 s to admit defeat.
  ///
  /// The CLI screen deliberately does NOT do this: there the user is
  /// driving and decides when to send again.
  static const int _settingsRetries = 3;

  bool _isLoading = false;
  bool _hasChanges = false;

  /// What the repeater last told us each field was. A save sends only
  /// the fields that differ from this — editing TX power used to
  /// transmit name, radio, lat, lon, both toggles and both intervals as
  /// well, which is ten round trips at ~1.5 s each for a one-field edit.
  /// Captured on load, then a refresh or save updates the settings it read
  /// or wrote, so an untouched field always matches and is never sent
  /// (which also stops a save from writing screen defaults over good
  /// values), and an unsaved edit stays an edit.
  final Map<String, String> _baseline = {};

  /// The command service holds one command per repeater at a time, and the
  /// switches are read on open while a refresh or Save can already be
  /// pressed: each batch of commands waits for the one before it.
  Future<void> _lastBatch = Future.value();

  /// Shown while saving; the sends are sequential and slow, so silence
  /// reads as a hang.
  String? _saveProgress;

  /// From the tap on Save until its last reply. The switches and sliders
  /// are fixed meanwhile: an edit made then could hide under the Packet
  /// Forwarding row, which goes when a room's "set repeat off" lands.
  bool get _saving => _saveProgress != null;
  bool _refreshingBasic = false;
  bool _refreshingRadio = false;
  bool _refreshingLocation = false;
  bool _refreshingRepeat = false;
  bool _refreshingAllowReadOnly = false;
  bool _refreshingAdvertisement = false;
  StreamSubscription<Uint8List>? _frameSubscription;
  RepeaterCommandService? _commandService;
  final Map<String, String> _fetchedSettings = {};

  // Basic settings
  final TextEditingController _nameController = TextEditingController();

  /// Who runs it, as `owner.info` keeps it: up to 119 bytes, a line break
  /// sent as '|'. [_hasOwnerInfo] is null until read, like a switch, and
  /// false for firmware before 1.12, which has none.
  final TextEditingController _ownerInfoController = TextEditingController();
  bool? _hasOwnerInfo;
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _guestPasswordController =
      TextEditingController();

  // Radio settings
  final TextEditingController _freqController = TextEditingController();
  final TextEditingController _txPowerController = TextEditingController();
  int? _bandwidth;
  int? _spreadingFactor;
  int? _codingRate;

  // Location settings
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lonController = TextEditingController();

  // Feature toggles: null, and the switch disabled, until read from the
  // device. They used to start at made-up values (both on), so a room's
  // Guest Access showed on until a refresh read its real "off".
  bool? _repeatEnabled;
  bool? _allowReadOnly;
  bool _autoClockSyncAfterLogin = false;

  /// What the device last said about forwarding, read or saved. A room on
  /// 1.18 or later keeps its Packet Forwarding row only while this is on.
  bool? _forwardingReported;

  /// The last read of forwarding left it in doubt: no value, or a room's
  /// forwarding off with no version to say whether it may go on again. The
  /// row then shows, disabled, so its refresh icon reads it again.
  bool _forwardingNeedsRead = false;

  /// A room's reply to "ver" as it came, e.g. "v1.19.0 (Build: 3 Dec 2026)";
  /// null until a reply reads as a version.
  String? _firmware;

  // Advertisement settings: null, and disabled, until read from the device.
  // 0 is off.
  int? _advertInterval; // minutes
  int? _floodAdvertInterval; // hours

  final List<int> _bandwidthOptions = [
    7800,
    10400,
    15600,
    20800,
    31250,
    41700,
    62500,
    125000,
    250000,
    500000,
  ];
  final List<int> _spreadingFactorOptions = [5, 6, 7, 8, 9, 10, 11, 12];
  final List<int> _codingRateOptions = [5, 6, 7, 8];

  @override
  void initState() {
    super.initState();
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    _commandService = RepeaterCommandService(connector);
    _setupMessageListener();
    _loadSettings();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _readOnOpen();
    });
  }

  bool get _isRoom => widget.repeater.type == advTypeRoom;

  Future<void> _oneAtATime(Future<void> Function() batch) {
    final run = _lastBatch.then((_) => batch());
    _lastBatch = run.then<void>((_) {}, onError: (_) {});
    return run;
  }

  @override
  void dispose() {
    _frameSubscription?.cancel();
    _commandService?.dispose();
    _nameController.dispose();
    _ownerInfoController.dispose();
    _passwordController.dispose();
    _guestPasswordController.dispose();
    _freqController.dispose();
    _txPowerController.dispose();
    _latController.dispose();
    _lonController.dispose();
    super.dispose();
  }

  void _setupMessageListener() {
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);

    // Listen for incoming text messages from the repeater
    _frameSubscription = connector.receivedFrames.listen((frame) {
      if (frame.isEmpty) return;

      // Check if it's a text message response
      if (frame[0] == respCodeContactMsgRecv ||
          frame[0] == respCodeContactMsgRecvV3) {
        _handleTextMessageResponse(frame);
      }
    });
  }

  void _handleTextMessageResponse(Uint8List frame) {
    final parsed = parseContactMessageText(frame);
    if (parsed != null) _commandService?.handleReply(widget.repeater, parsed);
  }

  int _resolveRepeaterIndex = -1;

  Contact _resolveRepeater(MeshCoreConnector connector) {
    if (_resolveRepeaterIndex >= 0 &&
        _resolveRepeaterIndex < connector.contacts.length &&
        connector.contacts[_resolveRepeaterIndex].publicKeyHex ==
            widget.repeater.publicKeyHex) {
      return connector.contacts[_resolveRepeaterIndex];
    }
    _resolveRepeaterIndex = connector.contacts.indexWhere(
      (c) => c.publicKeyHex == widget.repeater.publicKeyHex,
    );
    if (_resolveRepeaterIndex == -1) {
      return widget.repeater;
    }
    return connector.contacts[_resolveRepeaterIndex];
  }

  void _updateUIFromFetchedSettings() {
    if (_fetchedSettings.isEmpty) return;

    final appLog = Provider.of<AppDebugLogService>(context, listen: false);
    appLog.info(
      'Updating UI with keys: ${_fetchedSettings.keys.toList()}',
      tag: 'RadioSettings',
    );

    setState(() {
      // Update name
      if (_fetchedSettings.containsKey('name')) {
        _nameController.text = _fetchedSettings['name']!;
      }
      if (_fetchedSettings['owner.info'] case final owner?) {
        _ownerInfoController.text = owner.replaceAll('|', '\n');
      }

      // Update radio settings - parse "908.205017,62.5,10,7" format
      // Format: freq_mhz,bandwidth_khz,spreading_factor,coding_rate
      if (_fetchedSettings.containsKey('radio')) {
        final appLog = Provider.of<AppDebugLogService>(context, listen: false);
        final radioStr = _fetchedSettings['radio']!;
        appLog.info('Raw radio string: "$radioStr"', tag: 'RadioSettings');
        final parts = radioStr.split(',');
        appLog.info(
          'Split into ${parts.length} parts: $parts',
          tag: 'RadioSettings',
        );

        if (parts.isNotEmpty) {
          final freqText = parts[0].replaceAll(RegExp(r'[^0-9.]'), '').trim();
          appLog.info('Frequency text: "$freqText"', tag: 'RadioSettings');
          if (freqText.isNotEmpty) {
            _freqController.text = freqText;
          }
        }
        if (parts.length > 1) {
          final bwText = parts[1].replaceAll(RegExp(r'[^0-9.]'), '').trim();
          appLog.info('Bandwidth text: "$bwText"', tag: 'RadioSettings');
          final bw = double.tryParse(bwText);
          if (bw != null) {
            _bandwidth = (bw * 1000).toInt();
            appLog.info('Bandwidth Hz: $_bandwidth', tag: 'RadioSettings');
            if (_bandwidth != null && !_bandwidthOptions.contains(_bandwidth)) {
              _bandwidthOptions.add(_bandwidth!);
              _bandwidthOptions.sort();
            }
          }
        }
        if (parts.length > 2) {
          final sfText = parts[2].replaceAll(RegExp(r'[^0-9]'), '').trim();
          appLog.info('SF text: "$sfText"', tag: 'RadioSettings');
          _spreadingFactor = int.tryParse(sfText) ?? _spreadingFactor;
        }
        if (parts.length > 3) {
          final crText = parts[3].replaceAll(RegExp(r'[^0-9]'), '').trim();
          appLog.info('CR text: "$crText"', tag: 'RadioSettings');
          _codingRate = int.tryParse(crText) ?? _codingRate;
        }
        appLog.info(
          'Final values: freq=${_freqController.text}, bw=$_bandwidth, sf=$_spreadingFactor, cr=$_codingRate',
          tag: 'RadioSettings',
        );
      }

      if (_fetchedSettings.containsKey('tx')) {
        final txValue = _fetchedSettings['tx']!;
        // Extract just the power value - format is typically "10" or "10 dBm"
        final powerStr = txValue.replaceAll(RegExp(r'[^0-9-]'), '');
        final powerInt = int.tryParse(powerStr);
        if (powerInt != null && powerInt >= -9 && powerInt <= 30) {
          _txPowerController.text = powerInt.toString();
        }
      }

      if (_fetchedSettings.containsKey('lat')) {
        appLog.info(
          'Setting lat to: "${_fetchedSettings['lat']}"',
          tag: 'RadioSettings',
        );
        _latController.text = _fetchedSettings['lat']!;
      }
      if (_fetchedSettings.containsKey('lon')) {
        appLog.info(
          'Setting lon to: "${_fetchedSettings['lon']}"',
          tag: 'RadioSettings',
        );
        _lonController.text = _fetchedSettings['lon']!;
      }

      if (_fetchedSettings.containsKey('repeat')) {
        _repeatEnabled = _normalizeOnOff(_fetchedSettings['repeat']!);
        _forwardingReported = _repeatEnabled;
      }
      if (_fetchedSettings.containsKey('allow.read.only')) {
        _allowReadOnly = _normalizeOnOff(_fetchedSettings['allow.read.only']!);
      }
      if (_fetchedSettings.containsKey('advert.interval')) {
        _advertInterval = _parseIntWithFallback(
          _fetchedSettings['advert.interval']!,
          _advertInterval,
        );
      }
      if (_fetchedSettings.containsKey('flood.advert.interval')) {
        _floodAdvertInterval = _parseIntWithFallback(
          _fetchedSettings['flood.advert.interval']!,
          _floodAdvertInterval,
        );
      }
    });
    // These values came FROM the repeater, so they are what a save must
    // compare against: but only the settings just read. An unsaved edit in
    // another section stays an edit, and the save still sends it.
    final current = _currentValues();
    for (final key in _fetchedSettings.keys) {
      final value = current[key];
      if (value == null) {
        _baseline.remove(key);
      } else {
        _baseline[key] = value;
      }
    }
  }

  bool _normalizeOnOff(String value) {
    final normalized = value.trim().toLowerCase();
    return normalized == 'on' ||
        normalized == 'true' ||
        normalized == '1' ||
        normalized == 'enabled';
  }

  int? _parseIntWithFallback(String value, int? fallback) {
    final parsed = int.tryParse(value.replaceAll(RegExp(r'[^0-9-]'), ''));
    return parsed ?? fallback;
  }

  String _formatBandwidthLabel(int bandwidthHz) {
    final bandwidthKHz = bandwidthHz / 1000;
    var text = bandwidthKHz.toStringAsFixed(2);
    text = text.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return '$text kHz';
  }

  /// Keeps a `get` reply's value in [_fetchedSettings]; true when it was
  /// accepted.
  bool _applySettingResponse(String command, String response) {
    final appLog = Provider.of<AppDebugLogService>(context, listen: false);
    appLog.info(
      'Command: "$command", Raw response: "$response"',
      tag: 'RadioSettings',
    );
    // None is a bare "> "; firmware before 1.12 answers "??: owner.info".
    if (command.trim().toLowerCase() == 'get owner.info') {
      final text = response.trim();
      if (RepeaterCommandService.isRefusal(text)) {
        _hasOwnerInfo = false;
        return true;
      }
      if (!text.startsWith('>')) return false;
      _hasOwnerInfo = true;
      _fetchedSettings['owner.info'] = text.substring(1).trim();
      return true;
    }
    final value = _extractCliValue(response);
    appLog.info('Extracted value: "$value"', tag: 'RadioSettings');
    if (value == null) return false;

    final normalized = command.trim().toLowerCase();
    if (!normalized.startsWith('get ')) return false;
    final key = normalized.substring(4);

    // Validate response content matches expected format for the command
    // This prevents mismatched responses over LoRa where order isn't guaranteed
    if (!_validateResponseForCommand(key, value)) {
      appLog.warn(
        'Response "$value" does not match expected format for "$key", ignoring',
        tag: 'RadioSettings',
      );
      return false;
    }

    switch (key) {
      case 'name':
      case 'radio':
      case 'tx':
      case 'lat':
      case 'lon':
      case 'repeat':
      case 'allow.read.only':
      case 'advert.interval':
      case 'flood.advert.interval':
        appLog.info('Storing key="$key" value="$value"', tag: 'RadioSettings');
        _fetchedSettings[key] = value;
        return true;
    }
    return false;
  }

  /// Validates that a response value matches the expected format for a given command.
  /// Returns true if the response appears valid for the command type.
  bool _validateResponseForCommand(String key, String value) {
    switch (key) {
      case 'radio':
        // Radio format: "freq,bw,sf,cr" e.g., "908.205017,62.5,10,7"
        // Must have at least 3 commas and start with a frequency-like number
        final parts = value.split(',');
        if (parts.length < 4) return false;
        final freq = double.tryParse(
          parts[0].replaceAll(RegExp(r'[^0-9.]'), ''),
        );
        // Frequency should be in reasonable LoRa range (300-2500 MHz)
        return freq != null && freq >= 300 && freq <= 2500;

      case 'tx':
        // TX power: a whole number of dBm, -9 to 30, as the form reads it
        // (0 dBm and below are real settings).
        final power = int.tryParse(value.replaceAll(RegExp(r'[^0-9-]'), ''));
        // Must NOT contain commas (distinguishes from radio format)
        if (value.contains(',')) return false;
        return power != null && power >= -9 && power <= 30;

      case 'lat':
        // Latitude: decimal number between -90 and 90
        if (value.contains(',')) return false; // Not radio format
        final lat = double.tryParse(value.replaceAll(RegExp(r'[^0-9.\-]'), ''));
        return lat != null && lat >= -90 && lat <= 90;

      case 'lon':
        // Longitude: decimal number between -180 and 180
        if (value.contains(',')) return false; // Not radio format
        final lon = double.tryParse(value.replaceAll(RegExp(r'[^0-9.\-]'), ''));
        return lon != null && lon >= -180 && lon <= 180;

      case 'repeat':
      case 'allow.read.only':
        // Boolean values: on/off/true/false/1/0/enabled/disabled
        final lower = value.toLowerCase().trim();
        return [
          'on',
          'off',
          'true',
          'false',
          '1',
          '0',
          'enabled',
          'disabled',
        ].contains(lower);

      case 'advert.interval':
      case 'flood.advert.interval':
      case 'priv.advert.interval':
        // Interval: non-negative integer (0 means disabled)
        if (value.contains(',')) return false;
        final interval = int.tryParse(value.replaceAll(RegExp(r'[^0-9]'), ''));
        return interval != null && interval >= 0;

      case 'name':
        // Name: any non-empty string, but should NOT look like radio settings
        if (value.isEmpty) return false;
        // If it has 3+ commas and looks like numbers, probably radio data
        final commaCount = ','.allMatches(value).length;
        if (commaCount >= 3 && RegExp(r'^[\d.,\s]+$').hasMatch(value)) {
          return false;
        }
        return true;

      default:
        // Unknown keys - accept any value
        return true;
    }
  }

  String? _extractCliValue(String response) {
    final lines = response.split('\n');
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.startsWith('>')) {
        final value = trimmed.substring(1).trim();
        if (value.isNotEmpty) return value;
      }
      final colonIndex = trimmed.indexOf(':');
      if (colonIndex > 0) {
        final value = trimmed.substring(colonIndex + 1).trim();
        if (value.isNotEmpty) return value;
      }
    }
    return null;
  }

  /// Reads [commands] one at a time, after any batch still running. The
  /// section's icon spins from the call, and a section already reading or
  /// waiting its turn is left alone. [quiet]: no snackbar unless nothing was
  /// read, for the reads on open.
  Future<void> _refreshSection({
    required String label,
    required List<String> commands,
    required bool refreshing,
    required ValueSetter<bool> setRefreshing,
    bool quiet = false,
  }) {
    if (refreshing || _commandService == null) return Future.value();
    setState(() => setRefreshing(true));
    return _oneAtATime(() async {
      try {
        if (!mounted) return;
        final l10n = context.l10n;
        _fetchedSettings.clear();

        var readCount = 0;
        final connector =
            Provider.of<MeshCoreConnector>(context, listen: false);
        final repeater = _resolveRepeater(connector);
        // Once for the batch, not once per command.
        final plan = _commandService!
            .preparePath(repeater, attempts: _settingsRetries);
        for (final command in commands) {
          // Closed meanwhile: nothing more goes out.
          if (!mounted) return;
          try {
            final response = await _commandService!.sendCommand(
              repeater,
              command,
              retries: _settingsRetries,
              plan: plan,
            );
            if (command == 'ver') {
              if (firmwareAtLeast(response, 0, 0)) _firmware = response.trim();
            } else if (_applySettingResponse(command, response)) {
              readCount += 1;
            }
            await Future.delayed(const Duration(milliseconds: 200));
          } catch (e) {
            debugPrint('Error fetching $command: $e');
          }
        }

        if (!mounted) return;
        if (readCount == 0) {
          showDismissibleSnackBar(
            context,
            content: Text(l10n.repeater_errorRefreshing(label)),
            backgroundColor: Colors.red,
          );
        } else if (!quiet) {
          showDismissibleSnackBar(
            context,
            content: Text(l10n.repeater_refreshed(label)),
            backgroundColor: Colors.green,
          );
        }

        if (_fetchedSettings.isNotEmpty) {
          _updateUIFromFetchedSettings();
        }
      } finally {
        if (mounted) setState(() => setRefreshing(false));
      }
    });
  }

  Future<void> _refreshBasicSettings({bool ownerOnly = false}) =>
      _refreshSection(
        label: context.l10n.repeater_basicSettings,
        commands: [if (!ownerOnly) 'get name', 'get owner.info'],
        refreshing: _refreshingBasic,
        setRefreshing: (value) => _refreshingBasic = value,
        quiet: ownerOnly,
      );

  Future<void> _refreshRadioSettings() => _refreshSection(
        label: context.l10n.repeater_radioSettings,
        commands: const ['get radio', 'get tx'],
        refreshing: _refreshingRadio,
        setRefreshing: (value) => _refreshingRadio = value,
      );

  Future<void> _refreshLocationSettings() => _refreshSection(
        label: context.l10n.repeater_locationSettings,
        commands: const ['get lat', 'get lon'],
        refreshing: _refreshingLocation,
        setRefreshing: (value) => _refreshingLocation = value,
      );

  Future<void> _refreshRepeat({bool quiet = false}) => _refreshSection(
        label: context.l10n.repeater_packetForwarding,
        // A room's version decides whether its row shows at all.
        commands: [if (_isRoom && _firmware == null) 'ver', 'get repeat'],
        refreshing: _refreshingRepeat,
        setRefreshing: (value) {
          _refreshingRepeat = value;
          if (value) return;
          // The read is over.
          _forwardingNeedsRead = _forwardingReported == null ||
              (_isRoom && _firmware == null && _forwardingReported == false);
        },
        quiet: quiet,
      );

  Future<void> _refreshAllowReadOnly({bool quiet = false}) => _refreshSection(
        label: context.l10n.repeater_guestAccess,
        commands: const ['get allow.read.only'],
        refreshing: _refreshingAllowReadOnly,
        setRefreshing: (value) => _refreshingAllowReadOnly = value,
        quiet: quiet,
      );

  Future<void> _refreshAdvertisementSettings({bool quiet = false}) =>
      _refreshSection(
        label: context.l10n.repeater_advertisementSettings,
        commands: const [
          'get advert.interval',
          'get flood.advert.interval',
        ],
        refreshing: _refreshingAdvertisement,
        setRefreshing: (value) => _refreshingAdvertisement = value,
        quiet: quiet,
      );

  /// What would otherwise show a made-up value, read on open: a room's
  /// version and both its switches, a repeater's forwarding, the advert
  /// intervals, then the owner info. All are queued at once, so each icon
  /// spins from the start.
  void _readOnOpen() {
    _refreshRepeat(quiet: true);
    if (_isRoom) _refreshAllowReadOnly(quiet: true);
    _refreshAdvertisementSettings(quiet: true);
    _refreshBasicSettings(ownerOnly: true);
  }

  /// Room server firmware 1.18 and later answers "set repeat on" with "ERR
  /// - repeat now deprecated" (MeshCore PR #3589), so there the row is only
  /// for turning forwarding off: it shows while the room reports it on. With
  /// no version, a read that finds it off keeps the row, disabled, to ask
  /// again ([_forwardingNeedsRead]); a save that turns it off lets it go.
  bool get _showsForwarding {
    if (!_isRoom || _forwardingReported == true || _forwardingNeedsRead) {
      return true;
    }
    // An unsaved edit stays in sight, to be saved or undone.
    if (_edits.any((e) => e.key == 'repeat')) return true;
    final versionKnown = firmwareAtLeast(_firmware, 0, 0);
    return versionKnown && !firmwareAtLeast(_firmware, 1, 18);
  }

  Future<void> _loadSettings() async {
    // The contact's name and location until their sections are refreshed;
    // only the switches are read from the device on open.
    setState(() {
      _nameController.text = widget.repeater.name;

      if (widget.repeater.hasLocation) {
        _latController.text = widget.repeater.latitude?.toString() ?? '';
        _lonController.text = widget.repeater.longitude?.toString() ?? '';
      }
    });
    // Baseline for an unsynced screen: whatever it is showing now. An
    // untouched field therefore matches and is never transmitted, so a
    // save cannot write screen defaults over the repeater's real values.
    _baseline.addAll(_currentValues());

    final autoClockSync = await _storage
        .getRepeaterAutoClockSyncAfterLoginEnabled(
          widget.repeater.publicKeyHex,
        );
    if (!mounted) return;
    setState(() {
      _autoClockSyncAfterLogin = autoClockSync;
    });
  }

  /// `set radio` takes full precision — `strtof` parses it, and one
  /// decimal turned 910.525 into "910.5", retuning the repeater off
  /// frequency. Its four values are split by commas (CommonRadioPrefs,
  /// parseTextParts): split by spaces, every save was refused.
  String? _radioValue() {
    if (_freqController.text.isEmpty ||
        _bandwidth == null ||
        _spreadingFactor == null ||
        _codingRate == null) {
      return null;
    }
    final freqMHz = double.tryParse(_freqController.text);
    if (freqMHz == null) return null;
    return '${freqMHz.toStringAsFixed(3)},${_bandwidth! / 1000},'
        '$_spreadingFactor,$_codingRate';
  }

  /// Every field's current value, keyed by its firmware setting name. A
  /// switch or an advert interval not yet read has none.
  Map<String, String> _currentValues() => {
        if (_nameController.text.isNotEmpty) 'name': _nameController.text,
        // Empty is a value too: "set owner.info " clears it.
        if (_hasOwnerInfo == true)
          'owner.info': _ownerInfoController.text.replaceAll('\n', '|'),
        if (_radioValue() != null) 'radio': _radioValue()!,
        if (_txPowerController.text.isNotEmpty)
          'tx': _txPowerController.text.trim(),
        if (_latController.text.isNotEmpty) 'lat': _latController.text,
        if (_lonController.text.isNotEmpty) 'lon': _lonController.text,
        if (_repeatEnabled case final on?) 'repeat': on ? 'on' : 'off',
        if (_allowReadOnly case final on?)
          'allow.read.only': on ? 'on' : 'off',
        // Stored as minutes/2, so odd values round down.
        if (_advertInterval case final minutes?)
          'advert.interval': '${minutes - minutes % 2}',
        if (_floodAdvertInterval case final hours?)
          'flood.advert.interval': '$hours',
      };

  /// The settings that differ from [_baseline]: the user's unsaved edits.
  Iterable<MapEntry<String, String>> get _edits =>
      _currentValues().entries.where((e) => _baseline[e.key] != e.value);

  /// Commands the firmware actually implements, in MeshCore/src/helpers/
  /// CommonCLI.cpp. A `set` of anything not in that file is refused with
  /// `unknown config: name`, which the old blind save could never notice.
  ///
  /// Only fields that differ from [_baseline] are sent: a save is the
  /// user's edits, not a broadcast of the whole form. Each command comes
  /// with the setting it writes, none for the passwords.
  Map<String, MapEntry<String, String>?> _buildSaveCommands() => {
        // Passwords have no readable baseline — a non-empty box IS the
        // intent.
        if (_passwordController.text.isNotEmpty)
          'password ${_passwordController.text}': null,
        if (_guestPasswordController.text.isNotEmpty)
          'set guest.password ${_guestPasswordController.text}': null,
        for (final edit in _edits) 'set ${edit.key} ${edit.value}': edit,
        // NOT SENT: "set privacy" and "set priv.advert.interval" do not
        // exist in the firmware at all — they were always answered with
        // "unknown config: …".
      };

  /// [command] as a save shows and logs it: a command that sets a password
  /// ends at its name, so the password is never on screen or in the log.
  static String _shown(String command) {
    final words = command.split(' ');
    final secret = words.indexWhere((w) => w.endsWith('password'));
    return secret < 0 ? command : words.take(secret + 1).join(' ');
  }

  Future<void> _saveSettings() async {
    if (_commandService == null) return;
    // A radio change goes in at the repeater's next restart, and then only
    // a radio on the same settings reaches it: asked first.
    if (_edits.any((e) => e.key == 'radio') && !await _confirmRadioChange()) {
      return;
    }
    if (!mounted) return;
    // Spinning from the tap, though it may wait for a read still running.
    setState(() {
      _isLoading = true;
      _saveProgress = '';
    });
    try {
      await _oneAtATime(_sendSettings);
    } finally {
      // The radio fields are locked while it runs: never left so.
      if (mounted && _isLoading) {
        setState(() {
          _isLoading = false;
          _saveProgress = null;
        });
      }
    }
  }

  /// "910.525 MHz · 62.5 kHz · SF7 · 4/5" for a `get radio` or `set radio`
  /// value.
  String _radioShown(String value) {
    final parts = value.split(',');
    if (parts.length < 4) return value;
    final freq = double.tryParse(parts[0].replaceAll(RegExp(r'[^0-9.]'), ''));
    final bw = double.tryParse(parts[1].replaceAll(RegExp(r'[^0-9.]'), ''));
    if (freq == null || bw == null) return value;
    final sf = parts[2].replaceAll(RegExp(r'[^0-9]'), '');
    final cr = parts[3].replaceAll(RegExp(r'[^0-9]'), '');
    return '${freq.toStringAsFixed(3)} MHz · '
        '${_formatBandwidthLabel((bw * 1000).round())} · SF$sf · 4/$cr';
  }

  Future<bool> _confirmRadioChange() async {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // What the repeater has, and what it will have: a stray pick or a
    // typo shows before it goes.
    final from = _baseline['radio'];
    final to = _radioValue();
    final change = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.repeater_radioChangeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.repeater_radioChangeBody),
            const SizedBox(height: 16),
            if (from != null) ...[
              Text(
                _radioShown(from),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Icon(Icons.arrow_downward, size: 18),
            ],
            if (to != null)
              Text(
                _radioShown(to),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.common_save),
          ),
        ],
      ),
    );
    return change == true;
  }

  Future<void> _sendSettings() async {
    if (!mounted) return;
    final l10n = context.l10n;
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    final repeater = _resolveRepeater(connector);
    final service = _commandService!;

    // Built at its turn, not at the tap: a read that ended meanwhile has
    // moved the baseline.
    final commands = _buildSaveCommands().entries.toList();
    if (commands.isEmpty) {
      showDismissibleSnackBar(
        context,
        content: Text(l10n.repeater_settingsSaved),
        backgroundColor: Colors.green,
      );
      setState(() {
        _isLoading = false;
        _saveProgress = null;
        _hasChanges = false;
      });
      return;
    }

    setState(() => _saveProgress = '0/${commands.length}');

    final failures = <String>[];
    var sent = 0;
    // The admin password the repeater took, for Auto login, and the guest
    // one.
    String? newAdminPassword;
    String? newGuestPassword;
    // Once for the whole save, not once per command.
    final plan = service.preparePath(repeater, attempts: _settingsRetries);

    // One command at a time, waiting for the repeater's reply, exactly as
    // the refresh buttons already do. The old version fired everything
    // blind 200 ms apart and reported success unconditionally, so a lost
    // or rejected write was indistinguishable from a saved one.
    for (var i = 0; i < commands.length; i++) {
      final MapEntry(key: command, value: setting) = commands[i];
      if (mounted) {
        setState(() => _saveProgress = '${i + 1}/${commands.length} · '
            '${_shown(command).split(' ').take(2).join(' ')}');
      }
      try {
        final response = await service.sendCommand(repeater, command,
            retries: _settingsRetries, plan: plan);
        if (RepeaterCommandService.isRefusal(response)) {
          failures.add('${_shown(command)} → ${response.trim()}');
        } else {
          sent += 1;
          if (command.startsWith('password ')) {
            newAdminPassword = command.substring('password '.length);
          } else if (command.startsWith('set guest.password ')) {
            newGuestPassword = command.substring('set guest.password '.length);
          }
          // What landed is the new baseline; only the failures remain
          // "changed".
          if (setting != null) {
            _baseline[setting.key] = setting.value;
            if (setting.key == 'repeat') {
              _forwardingReported = setting.value == 'on';
            }
          }
        }
      } catch (e) {
        failures.add('${_shown(command)} → $e');
      }
      // No inter-command delay: the reply IS the pacing. Nothing is ever
      // in flight but the command we are waiting on.
    }

    // Any save turns a local advert interval under 60 minutes off
    // (CommonCLI::savePrefs), so a fresh node's 2 minutes is now 0.
    final advert = _advertInterval;
    if (sent > 0 &&
        advert != null &&
        advert > 0 &&
        advert < 60 &&
        !commands.any((c) => c.value?.key == 'advert.interval')) {
      _advertInterval = 0;
      _baseline['advert.interval'] = '0';
    }

    // Auto login goes on with the password the repeater now has, when it
    // kept one; and a password it took is not sent again with the next
    // edit.
    if (newAdminPassword != null) {
      final storage = StorageService();
      final key = repeater.publicKeyHex;
      if (await storage.getRepeaterPassword(key) != null) {
        await storage.saveRepeaterPassword(key, newAdminPassword);
      }
    }

    if (!mounted) return;
    // A password the repeater took is not sent again with the next edit.
    if (newAdminPassword != null &&
        _passwordController.text == newAdminPassword) {
      _passwordController.clear();
    }
    if (newGuestPassword != null &&
        _guestPasswordController.text == newGuestPassword) {
      _guestPasswordController.clear();
    }
    setState(() {
      _isLoading = false;
      _saveProgress = null;
      // An edit made while the save ran is still unsaved.
      _hasChanges = failures.isNotEmpty || _edits.isNotEmpty;
    });

    for (final failure in failures) {
      Provider.of<AppDebugLogService>(context, listen: false)
          .warn(failure, tag: 'RadioSettings');
    }

    showDismissibleSnackBar(
      context,
      content: Text(failures.isEmpty
          ? l10n.repeater_settingsSaved
          : l10n.repeater_errorSavingSettings(
              l10n.repeater_settingsFailedCount(
                failures.length,
                sent + failures.length,
                failures.first,
              ))),
      backgroundColor: failures.isEmpty ? Colors.green : Colors.red,
    );
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    }
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String tooltip,
    required bool isRefreshing,
    required VoidCallback onRefresh,
  }) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).textTheme.headlineSmall?.color),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        IconButton(
          icon: isRefreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          onPressed: isRefreshing ? null : onRefresh,
          tooltip: tooltip,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connector = context.watch<MeshCoreConnector>();
    final repeater = _resolveRepeater(connector);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.repeater_settingsTitle),
            Text(
              repeater.name,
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
            icon: RoutingIcon(contact: repeater),
            tooltip: l10n.routing_title,
            onPressed: () =>
                RoutingDialog.show(context, contact: repeater),
          ),
          // Saving is a sequence of slow round trips; show which one is
          // in flight so a 3-command save does not look like a hang.
          if (_saveProgress != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(_saveProgress!, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            )
          else if (_hasChanges)
            TextButton.icon(
              // A radio read under way would undo the radio change before
              // it went: Save waits for it.
              onPressed:
                  _isLoading ||
                      (_refreshingRadio && _edits.any((e) => e.key == 'radio'))
                  ? null
                  : _saveSettings,
              icon: const Icon(Icons.save),
              label: Text(l10n.common_save),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _isLoading && _nameController.text.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildBasicSettingsCard(),
                  const SizedBox(height: 16),
                  _buildRadioSettingsCard(),
                  const SizedBox(height: 16),
                  _buildLocationSettingsCard(),
                  const SizedBox(height: 16),
                  _buildFeatureTogglesCard(),
                  const SizedBox(height: 16),
                  _buildAdvertisementSettingsCard(),
                  const SizedBox(height: 32),
                  _buildDangerZoneCard(),
                ],
              ),
      ),
    );
  }

  Widget _buildBasicSettingsCard() {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              icon: Icons.settings,
              title: l10n.repeater_basicSettings,
              tooltip: l10n.repeater_refreshBasicSettings,
              isRefreshing: _refreshingBasic,
              onRefresh: _refreshBasicSettings,
            ),
            const Divider(),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.repeater_repeaterName,
                helperText: l10n.repeater_repeaterNameHelper,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => _markChanged(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _ownerInfoController,
              enabled: _hasOwnerInfo == true,
              minLines: 1,
              maxLines: 3,
              keyboardType: TextInputType.multiline,
              inputFormatters: [Utf8LengthLimitingTextInputFormatter(119)],
              decoration: InputDecoration(
                labelText: l10n.repeater_ownerInfo,
                helperText: _hasOwnerInfo == false
                    ? l10n.repeater_ownerInfoUnsupported
                    : l10n.repeater_ownerInfoHelper,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => _markChanged(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: l10n.repeater_adminPassword,
                helperText: l10n.repeater_adminPasswordHelper,
                border: const OutlineInputBorder(),
              ),
              obscureText: true,
              onChanged: (_) => _markChanged(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _guestPasswordController,
              decoration: InputDecoration(
                labelText: l10n.repeater_guestPassword,
                // A room's members log in with it and post
                // (PERM_ACL_READ_WRITE); its read-only guests come from
                // Guest Access.
                helperText: _isRoom
                    ? l10n.repeater_guestPasswordHelperRoom
                    : l10n.repeater_guestPasswordHelper,
                border: const OutlineInputBorder(),
              ),
              obscureText: true,
              onChanged: (_) => _markChanged(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioSettingsCard() {
    final l10n = context.l10n;
    final radioLocked = _isLoading || _refreshingRadio;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              icon: Icons.radio,
              title: l10n.repeater_radioSettings,
              tooltip: l10n.repeater_refreshRadioSettings,
              isRefreshing: _refreshingRadio,
              onRefresh: _refreshRadioSettings,
            ),
            const Divider(),
            // Locked while a save waits, as the radio change was asked
            // about at the tap and goes at the save's turn; and while the
            // radio is read, as the read would undo a change.
            TextField(
              controller: _freqController,
              enabled: !radioLocked,
              decoration: InputDecoration(
                labelText: l10n.repeater_frequencyMhz,
                helperText: l10n.repeater_frequencyHelper,
                border: const OutlineInputBorder(),
                suffixText: 'MHz',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => _markChanged(),
            ),
            const SizedBox(height: 16),
            // No refresh button of its own: the Radio Settings refresh
            // fetches "get radio" and "get tx" together. They are only
            // separate commands because the firmware keeps TX power out
            // of the radio line — that is not a reason to make the user
            // press two buttons.
            TextField(
              controller: _txPowerController,
              decoration: InputDecoration(
                labelText: l10n.repeater_txPower,
                helperText: l10n.repeater_txPowerHelper,
                border: const OutlineInputBorder(),
                suffixText: 'dBm',
              ),
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              onChanged: (_) => _markChanged(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _bandwidth,
              decoration: InputDecoration(
                labelText: l10n.repeater_bandwidth,
                border: const OutlineInputBorder(),
              ),
              items: _bandwidthOptions.map((bw) {
                return DropdownMenuItem(
                  value: bw,
                  child: Text(_formatBandwidthLabel(bw)),
                );
              }).toList(),
              onChanged: radioLocked
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          _bandwidth = value;
                        });
                        _markChanged();
                      }
                    },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _spreadingFactor,
              decoration: InputDecoration(
                labelText: l10n.repeater_spreadingFactor,
                border: const OutlineInputBorder(),
              ),
              items: _spreadingFactorOptions.map((sf) {
                return DropdownMenuItem(value: sf, child: Text('SF$sf'));
              }).toList(),
              onChanged: radioLocked
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          _spreadingFactor = value;
                        });
                        _markChanged();
                      }
                    },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              initialValue: _codingRate,
              decoration: InputDecoration(
                labelText: l10n.repeater_codingRate,
                border: const OutlineInputBorder(),
              ),
              items: _codingRateOptions.map((cr) {
                return DropdownMenuItem(value: cr, child: Text('4/$cr'));
              }).toList(),
              onChanged: radioLocked
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          _codingRate = value;
                        });
                        _markChanged();
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSettingsCard() {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              icon: Icons.location_on,
              title: l10n.repeater_locationSettings,
              tooltip: l10n.repeater_refreshLocationSettings,
              isRefreshing: _refreshingLocation,
              onRefresh: _refreshLocationSettings,
            ),
            const Divider(),
            TextField(
              controller: _latController,
              decoration: InputDecoration(
                labelText: l10n.repeater_latitude,
                helperText: l10n.repeater_latitudeHelper,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              onChanged: (_) => _markChanged(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _lonController,
              decoration: InputDecoration(
                labelText: l10n.repeater_longitude,
                helperText: l10n.repeater_longitudeHelper,
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              onChanged: (_) => _markChanged(),
            ),
            // Web has no map packs service, so no map.
            if (!PlatformInfo.isWeb) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _setLocationOnMap,
                icon: const Icon(Icons.map_outlined),
                label: Text(l10n.repeater_setOnMap),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// The position typed in the boxes; a repeater with none reports 0, 0.
  LatLng? _typedPosition() {
    final lat = double.tryParse(_latController.text.trim());
    final lon = double.tryParse(_lonController.text.trim());
    if (lat == null || lon == null) return null;
    if (lat < -90 || lat > 90 || lon < -180 || lon > 180) return null;
    if (lat == 0 && lon == 0) return null;
    return LatLng(lat, lon);
  }

  /// A tap on the map fills the boxes; Save sends them, as when typed.
  Future<void> _setLocationOnMap() async {
    final l10n = context.l10n;
    final lastMapView = context.read<UiViewStateService>().mapCamera;
    var picked = _typedPosition();
    final chosen = await showDialog<LatLng>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.repeater_locationSettings),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PositionPickerMap(
                  position: picked,
                  emptyCamera: lastMapView,
                  height: 280,
                  onPicked: (point) => setDialogState(() => picked = point),
                ),
                const SizedBox(height: 8),
                Text(
                  picked == null
                      ? l10n.repeater_setOnMapHint
                      : '${picked!.latitude.toStringAsFixed(6)}, '
                            '${picked!.longitude.toStringAsFixed(6)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.common_cancel),
            ),
            FilledButton(
              onPressed: picked == null
                  ? null
                  : () => Navigator.pop(context, picked),
              child: Text(l10n.common_ok),
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _latController.text = chosen.latitude.toStringAsFixed(6);
      _lonController.text = chosen.longitude.toStringAsFixed(6);
    });
    _markChanged();
  }

  Widget _buildFeatureTogglesCard() {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.toggle_on,
                  color: Theme.of(context).textTheme.headlineSmall?.color,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.repeater_features,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            if (_showsForwarding)
              _buildFeatureToggleRow(
                title: l10n.repeater_packetForwarding,
                subtitle: l10n.repeater_packetForwardingSubtitle,
                value: _forwardingNeedsRead ? null : _repeatEnabled,
                isRefreshing: _refreshingRepeat,
                onChanged: (value) {
                  setState(() {
                    _repeatEnabled = value;
                  });
                  _markChanged();
                },
                onRefresh: _refreshRepeat,
                refreshTooltip: l10n.repeater_refreshPacketForwarding,
              ),
            // Only a room server reads allow.read.only: while it is on, a
            // wrong or blank password logs in as a read-only guest. A
            // repeater's read-only login is its ro.password instead.
            if (_isRoom)
              _buildFeatureToggleRow(
                title: l10n.repeater_guestAccess,
                subtitle: l10n.repeater_guestAccessSubtitle,
                value: _allowReadOnly,
                isRefreshing: _refreshingAllowReadOnly,
                onChanged: (value) {
                  setState(() {
                    _allowReadOnly = value;
                  });
                  _markChanged();
                },
                onRefresh: _refreshAllowReadOnly,
                refreshTooltip: l10n.repeater_refreshGuestAccess,
              ),
            SwitchListTile(
              title: Text(l10n.repeater_clockSyncAfterLogin),
              subtitle: Text(l10n.repeater_clockSyncAfterLoginSubtitle),
              value: _autoClockSyncAfterLogin,
              onChanged: (value) async {
                setState(() {
                  _autoClockSyncAfterLogin = value;
                });
                await _storage.setRepeaterAutoClockSyncAfterLoginEnabled(
                  widget.repeater.publicKeyHex,
                  value,
                );
              },
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  /// [value] is null until read: the switch is then off and disabled. It is
  /// disabled while a save runs too ([_saving]).
  Widget _buildFeatureToggleRow({
    required String title,
    required String subtitle,
    required bool? value,
    required bool isRefreshing,
    required ValueChanged<bool> onChanged,
    required VoidCallback onRefresh,
    required String refreshTooltip,
  }) {
    return Row(
      children: [
        Expanded(
          child: SwitchListTile(
            title: Text(title),
            subtitle: Text(subtitle),
            value: value ?? false,
            onChanged: value == null || _saving ? null : onChanged,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        IconButton(
          icon: isRefreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh, size: 20),
          onPressed: isRefreshing ? null : onRefresh,
          tooltip: refreshTooltip,
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }

  Widget _buildAdvertisementSettingsCard() {
    final l10n = context.l10n;
    // Null until read. The switches and sliders are disabled until then,
    // and while a save runs.
    final advert = _advertInterval;
    final flood = _floodAdvertInterval;
    final advertOn = (advert ?? 0) > 0;
    final floodOn = (flood ?? 0) > 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              icon: Icons.broadcast_on_personal,
              title: l10n.repeater_advertisementSettings,
              tooltip: l10n.repeater_refreshAdvertisementSettings,
              isRefreshing: _refreshingAdvertisement,
              onRefresh: _refreshAdvertisementSettings,
            ),
            const Divider(),
            ListTile(
              title: Text(l10n.repeater_localAdvertInterval),
              subtitle: advert == null
                  ? null
                  : Text(l10n.repeater_localAdvertIntervalMinutes(advert)),
              trailing: Switch(
                value: advertOn,
                onChanged: advert == null || _saving
                    ? null
                    : (value) {
                        setState(() {
                          _advertInterval = value ? 60 : 0;
                        });
                        _markChanged();
                      },
              ),
            ),
            Slider(
              // A fresh node says 2 minutes, under the slider's range: the
              // thumb keeps to the track, and the line above says what the
              // node holds.
              value: (advert ?? 0).clamp(60, 240).toDouble(),
              min: 60,
              max: 240,
              divisions: 18,
              label: advert == null
                  ? null
                  : l10n.repeater_localAdvertIntervalMinutes(advert),
              onChanged: advertOn && !_saving
                  ? (value) {
                      setState(() {
                        _advertInterval = value.toInt();
                      });
                      _markChanged();
                    }
                  : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: Text(l10n.repeater_floodAdvertInterval),
              subtitle: flood == null
                  ? null
                  : Text(l10n.repeater_floodAdvertIntervalHours(flood)),
              trailing: Switch(
                value: floodOn,
                onChanged: flood == null || _saving
                    ? null
                    : (value) {
                        setState(() {
                          _floodAdvertInterval = value ? 3 : 0;
                        });
                        _markChanged();
                      },
              ),
            ),
            Slider(
              value: (flood ?? 0).clamp(3, 168).toDouble(),
              min: 3,
              max: 168,
              divisions: 165,
              label: flood == null
                  ? null
                  : l10n.repeater_floodAdvertIntervalHours(flood),
              onChanged: floodOn && !_saving
                  ? (value) {
                      setState(() {
                        _floodAdvertInterval = value.toInt();
                      });
                      _markChanged();
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerZoneCard() {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning, color: colorScheme.onErrorContainer),
                const SizedBox(width: 8),
                Text(
                  l10n.repeater_dangerZone,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
            const Divider(),
            ListTile(
              leading: Icon(Icons.refresh, color: colorScheme.onErrorContainer),
              title: Text(
                l10n.repeater_rebootRepeater,
                style: TextStyle(color: colorScheme.onErrorContainer),
              ),
              subtitle: Text(
                l10n.repeater_rebootRepeaterSubtitle,
                style: TextStyle(
                  color: colorScheme.onErrorContainer.withValues(alpha: 0.8),
                ),
              ),
              onTap: () => _confirmAction(
                l10n.repeater_rebootRepeater,
                l10n.repeater_rebootRepeaterConfirm,
                () => _sendDangerCommand('reboot'),
              ),
            ),
            // Regenerate identity key - hidden until fully implemented
            // ListTile(
            //   leading: Icon(Icons.vpn_key, color: colorScheme.onErrorContainer),
            //   title: Text('Regenerate Identity Key', style: TextStyle(color: colorScheme.onErrorContainer)),
            //   subtitle: Text(
            //     'Generate new public/private key pair',
            //     style: TextStyle(color: colorScheme.onErrorContainer.withValues(alpha: 0.8)),
            //   ),
            //   onTap: () => _confirmAction(
            //     'Regenerate Identity',
            //     'This will generate a new identity for the repeater. Continue?',
            //     () => _sendDangerCommand('regen key'),
            //   ),
            // ),
            ListTile(
              leading: Icon(
                Icons.delete_forever,
                color: colorScheme.onErrorContainer,
              ),
              title: Text(
                l10n.repeater_eraseFileSystem,
                style: TextStyle(color: colorScheme.onErrorContainer),
              ),
              subtitle: Text(
                l10n.repeater_eraseFileSystemSubtitle,
                style: TextStyle(
                  color: colorScheme.onErrorContainer.withValues(alpha: 0.8),
                ),
              ),
              onTap: () => _confirmAction(
                l10n.repeater_eraseFileSystem,
                l10n.repeater_eraseFileSystemConfirm,
                () => _sendDangerCommand('erase'),
                isDestructive: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendDangerCommand(String command) async {
    final l10n = context.l10n;
    final connector = Provider.of<MeshCoreConnector>(context, listen: false);
    final repeater = _resolveRepeater(connector);

    if (command == 'erase') {
      if (mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(l10n.repeater_eraseSerialOnly),
        );
      }
      return;
    }

    try {
      final selection = connector.planRequestAttempts(repeater, 1).first;
      final timestampSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      connector.trackRepeaterAck(
        contact: repeater,
        selection: selection,
        text: command,
        timestampSeconds: timestampSeconds,
      );
      final frame = buildSendCliCommandFrame(
        repeater.publicKey,
        command,
        timestampSeconds: timestampSeconds,
      );
      await connector.sendOnRoute(
          repeater, selection, () => connector.sendFrame(frame));

      if (mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(l10n.repeater_commandSent(command)),
        );
      }
    } catch (e) {
      if (mounted) {
        showDismissibleSnackBar(
          context,
          content: Text(l10n.repeater_errorSendingCommand(e.toString())),
          backgroundColor: Colors.red,
        );
      }
    }
  }

  void _confirmAction(
    String title,
    String message,
    VoidCallback onConfirm, {
    bool isDestructive = false,
  }) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.common_cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: isDestructive
                ? FilledButton.styleFrom(backgroundColor: Colors.red)
                : null,
            child: Text(l10n.repeater_confirm),
          ),
        ],
      ),
    );
  }
}
