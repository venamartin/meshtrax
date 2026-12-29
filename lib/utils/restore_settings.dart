import 'dart:typed_data';

import '../connector/meshcore_protocol.dart';
import '../l10n/app_localizations.dart';
import '../models/device_backup.dart';
import '../services/notification_service.dart';

/// The app's language, for the labels and notes a restore reports.
AppLocalizations get _l10n =>
    lookupAppLocalizations(NotificationService().locale);

/// One settings write of a restore. [retry] is sent instead if [frame] is
/// refused, and [retryNote] then explains what changed.
typedef RestoreWrite = ({
  String label,
  Uint8List frame,
  Uint8List? retry,
  String? retryNote,
});

/// Decides which settings frames a restore sends to the connected radio.
///
/// A setting is written only when the backup carries it AND the target
/// firmware understands it; otherwise it is left as-is and a plain-words
/// note says why. Pure so the firmware matrix is unit-testable.
({List<RestoreWrite> writes, List<String> notes}) planRestoreSettings(
  DeviceBackup backup, {
  required int? targetVerCode,
  required String? targetVersion,
  required bool? currentClientRepeat,
  required int currentManualAddByte,
  required int currentTelemetryByte,
  required int currentAdvertLocPolicy,
  required int currentMultiAcks,
}) {
  final writes = <RestoreWrite>[];
  final notes = <String>[];
  bool targetHas(RadioSetting s) =>
      firmwareSupports(s, targetVerCode, targetVersion);
  final l10n = _l10n;
  final notInBackup = l10n.restore_whyNotInBackup;
  final unsupported = l10n.restore_whyUnsupported;
  void note(String what, String why) =>
      notes.add(l10n.restore_settingNote(what, why));
  void write(String label, Uint8List frame) =>
      writes.add((label: label, frame: frame, retry: null, retryNote: null));

  write(l10n.settings_infoName, buildSetAdvertNameFrame(backup.name));

  if (backup.freqHz != null &&
      backup.bwHz != null &&
      backup.sf != null &&
      backup.cr != null) {
    Uint8List radio(bool? repeat) => buildSetRadioParamsFrame(
      backup.freqHz!,
      backup.bwHz!,
      backup.sf!,
      backup.cr!,
      clientRepeat: repeat,
    );
    if (targetHas(RadioSetting.clientRepeat)) {
      // Omitting the byte on v9+ firmware would turn repeat OFF.
      final repeat = backup.clientRepeat ?? currentClientRepeat ?? false;
      writes.add((
        label: l10n.restore_labelRadioSettings,
        frame: radio(repeat),
        // Repeat is refused outright on an off-grid frequency, which would
        // lose the frequency, bandwidth, SF and CR with it.
        retry: repeat ? radio(false) : null,
        retryNote: l10n.restore_repeatTurnedOff,
      ));
      if (backup.clientRepeat == null) {
        note(l10n.restore_labelClientRepeat, notInBackup);
      }
    } else {
      write(l10n.restore_labelRadioSettings, radio(null));
    }
  }

  if (backup.txPower != null) {
    write(
      l10n.restore_labelTxPower,
      buildSetRadioTxPowerFrame(backup.txPower!),
    );
  }
  if (backup.latitude != null && backup.longitude != null) {
    write(
      l10n.settings_location,
      buildSetAdvertLatLonFrame(backup.latitude!, backup.longitude!),
    );
  }

  if (!targetHas(RadioSetting.pathHash)) {
    note(l10n.restore_labelPathHashSize, unsupported);
  } else if (backup.pathHashMode == null) {
    note(l10n.restore_labelPathHashSize, notInBackup);
  } else {
    write(
      l10n.restore_labelPathHashSize,
      buildSetPathHashModeFrame(backup.pathHashMode!),
    );
  }

  final targetHasAutoAdd = targetHas(RadioSetting.autoAdd);
  if ((targetVerCode ?? 0) >= 4) {
    final telemetry = backup.telemetryBase != null
        ? (backup.telemetryEnv! << 4) |
              (backup.telemetryLoc! << 2) |
              backup.telemetryBase!
        : currentTelemetryByte;
    if (backup.telemetryBase == null && targetHas(RadioSetting.telemetry)) {
      note(l10n.restore_labelTelemetrySharing, notInBackup);
    }
    if (backup.advertLocPolicy == null &&
        targetHas(RadioSetting.advertLocPolicy)) {
      note(l10n.locationSharing_adverts, notInBackup);
    }
    write(
      l10n.restore_labelTelemetryAdvert,
      buildSetOtherParamsFrame(
        telemetry,
        backup.advertLocPolicy ?? currentAdvertLocPolicy,
        // Never the backup's: MeshTrax decides who sends the second ACK.
        currentMultiAcks,
        manualAdd: _manualAddByte(
          backup,
          targetHasAutoAdd: targetHasAutoAdd,
          current: currentManualAddByte,
          note: note,
        ),
      ),
    );
  } else {
    note(l10n.restore_labelTelemetryAdvert, unsupported);
  }

  if (!targetHasAutoAdd) {
    // On/off-only firmware: handled by the manual-add byte above.
  } else if (backup.autoAddChat == null) {
    note(l10n.restore_labelAutoAdd, notInBackup);
  } else {
    final sendHops =
        backup.autoAddMaxHops != null && targetHas(RadioSetting.autoAddMaxHops);
    if (!sendHops && targetHas(RadioSetting.autoAddMaxHops)) {
      note(l10n.restore_labelAutoAddHops, notInBackup);
    }
    write(
      l10n.restore_labelAutoAddSettings,
      buildSetAutoAddConfigFrame(
        autoAddChat: backup.autoAddChat!,
        autoAddRepeater: backup.autoAddRepeater!,
        autoAddRoomServer: backup.autoAddRoomServer!,
        autoAddSensor: backup.autoAddSensor!,
        overwriteOldest: backup.autoAddOverwriteOldest!,
        maxHops: sendHops ? backup.autoAddMaxHops : null,
      ),
    );
  }

  if (!targetHas(RadioSetting.floodScope)) {
    note(l10n.restore_labelFloodScope, unsupported);
  } else if (!backup.hasFloodScope) {
    note(l10n.restore_labelFloodScope, notInBackup);
  } else {
    final keyHex = backup.floodScopeKeyHex;
    write(
      l10n.restore_labelFloodScope,
      buildSetDefaultFloodScopeFrame(
        backup.floodScopeName,
        keyHex != null ? hex2Uint8List(keyHex) : null,
      ),
    );
  }

  if (backup.tuning != null) {
    write(
      l10n.restore_labelTuning,
      buildSetTuningParamsFrame(
        backup.tuning!.rxDelayBase,
        backup.tuning!.airtimeFactor,
      ),
    );
  }

  if (backup.customVars.isNotEmpty) {
    if (targetHas(RadioSetting.customVars)) {
      for (final entry in backup.customVars.entries) {
        write(
          l10n.restore_labelSetting(entry.key),
          buildSetCustomVarFrame('${entry.key}:${entry.value}'),
        );
      }
    } else {
      note(
        l10n.restore_labelRadioSettingsNamed(backup.customVars.keys.join(', ')),
        unsupported,
      );
    }
  }

  return (writes: writes, notes: notes);
}

/// CLI commands that put back the backup's CLI-only settings (firmware
/// 1.18+), with the same plain-words notes as [planRestoreSettings]. WiFi
/// keys go only to a radio with WiFi; the password is never in a backup.
({List<String> commands, List<String> notes}) planRestoreCliSettings(
  DeviceBackup backup, {
  required int? targetVerCode,
  required String? targetVersion,
  required bool targetHasWifi,
}) {
  final commands = <String>[];
  final notes = <String>[];
  final saved = backup.cliSettings;
  final l10n = _l10n;
  if (saved.isEmpty) return (commands: commands, notes: notes);
  if (!firmwareSupports(RadioSetting.cliSettings, targetVerCode, targetVersion)) {
    notes.add(
      l10n.restore_settingNote(
        l10n.restore_labelCliSettings,
        l10n.restore_whyUnsupported,
      ),
    );
    return (commands: commands, notes: notes);
  }
  for (final key in backupCliKeys) {
    if (saved[key] != null) commands.add('set $key ${saved[key]}');
  }
  if (!backupWifiKeys.any(saved.containsKey)) {
    return (commands: commands, notes: notes);
  }
  if (!targetHasWifi) {
    notes.add(
      l10n.restore_settingNote(l10n.restore_labelWifi, l10n.restore_whyNoWifi),
    );
    return (commands: commands, notes: notes);
  }
  for (final key in backupWifiKeys) {
    if (saved[key] != null) commands.add('set $key ${saved[key]}');
  }
  if (saved.containsKey('wifi.ssid')) {
    notes.add(l10n.restore_wifiPasswordNote);
  }
  return (commands: commands, notes: notes);
}

/// Byte 1 of CMD_SET_OTHER_PARAMS. On per-type firmware (1.12+) MeshTrax
/// keeps the radio in manual mode and filters with the auto-add flags, so
/// the byte is always 1 there — writing 0 would make the connector's
/// _checkManualAddContacts overwrite the flags just restored. Older firmware
/// only knows on/off, so derive that from the flags when the backup has them.
int _manualAddByte(
  DeviceBackup backup, {
  required bool targetHasAutoAdd,
  required int current,
  required void Function(String what, String why) note,
}) {
  if (targetHasAutoAdd) return 1;
  final flags = [
    backup.autoAddChat,
    backup.autoAddRepeater,
    backup.autoAddRoomServer,
    backup.autoAddSensor,
  ];
  if (flags.every((f) => f == true)) return 0;
  if (flags.every((f) => f == false)) return 1;
  if (flags.any((f) => f != null)) {
    note(_l10n.restore_labelAutoAdd, _l10n.restore_whyOnOffOnly);
    return current;
  }
  if (backup.manualAddContacts == null) {
    note(_l10n.restore_labelAutoAdd, _l10n.restore_whyNotInBackup);
  }
  return backup.manualAddContacts ?? current;
}
