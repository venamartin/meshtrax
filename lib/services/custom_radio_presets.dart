import 'dart:convert';

import '../models/radio_settings.dart';
import '../storage/prefs_manager.dart';

/// Radio presets the user saved in Radio Settings (owner, 2026-12-16:
/// "Allow the user to create their own"), kept in the app for every radio.
/// They are not MeshCore's: the rules for MeshCore's frequencies
/// (photo_rules.dart) go by [RadioSettings.presets] alone.
class CustomRadioPresets {
  static const _key = 'radio_custom_presets';

  /// The presets saved, by name.
  static List<(String, RadioSettings)> load() {
    final raw = PrefsManager.instance.getString(_key);
    if (raw == null) return [];
    try {
      return [
        for (final e in (jsonDecode(raw) as List).cast<Map<String, dynamic>>())
          ?_read(e),
      ];
    } on Object {
      return [];
    }
  }

  /// Keeps [presets], sorted by name.
  static Future<List<(String, RadioSettings)>> save(
    List<(String, RadioSettings)> presets,
  ) async {
    final sorted = [...presets]
      ..sort((a, b) => a.$1.toLowerCase().compareTo(b.$1.toLowerCase()));
    await PrefsManager.instance.setString(
      _key,
      jsonEncode([
        for (final (name, s) in sorted)
          {
            'name': name,
            'mhz': s.frequencyMHz,
            'bw': s.bandwidth.hz,
            'sf': s.spreadingFactor.value,
            'cr': s.codingRate.value,
            'tx': s.txPowerDbm,
          },
      ]),
    );
    return sorted;
  }

  static (String, RadioSettings)? _read(Map<String, dynamic> e) {
    T? pick<T>(List<T> values, bool Function(T) test) =>
        values.where(test).firstOrNull;
    final bw = pick(LoRaBandwidth.values, (b) => b.hz == e['bw']);
    final sf = pick(LoRaSpreadingFactor.values, (s) => s.value == e['sf']);
    final cr = pick(LoRaCodingRate.values, (c) => c.value == e['cr']);
    final name = e['name'], mhz = e['mhz'], tx = e['tx'];
    if (name is! String || mhz is! num || tx is! int) return null;
    if (bw == null || sf == null || cr == null) return null;
    return (
      name,
      RadioSettings(
        frequencyMHz: mhz.toDouble(),
        bandwidth: bw,
        spreadingFactor: sf,
        codingRate: cr,
        txPowerDbm: tx,
      ),
    );
  }
}
