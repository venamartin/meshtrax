import 'dart:async';

import 'package:flutter/foundation.dart';

import '../storage/prefs_manager.dart';

/// Voice notes' switches, in App settings' Messaging card
/// (docs/technical/voice-plan.md).
class VoiceSettings extends ChangeNotifier {
  VoiceSettings._();

  static final VoiceSettings instance = VoiceSettings._();

  static const _enabledKey = 'voice_enabled';
  static const _filterKey = 'voice_noise_filter';
  static const _codebooksKey = 'voice_codebooks';

  /// Voice notes: off by default, as photos are. On, chats offer to record
  /// one and settings offer the voice model.
  bool get enabled => PrefsManager.instance.getBool(_enabledKey) ?? false;

  set enabled(bool on) =>
      _set(() => PrefsManager.instance.setBool(_enabledKey, on));

  /// RNNoise's noise filter before a note is coded: on by default (owner,
  /// 2026-12-12).
  bool get noiseFilter => PrefsManager.instance.getBool(_filterKey) ?? true;

  set noiseFilter(bool on) =>
      _set(() => PrefsManager.instance.setBool(_filterKey, on));

  /// Mimi's codebooks a note is coded with: 2 (Low), 3 (Medium) or 4 (High,
  /// the default); never 1 (owner, 2026-12-12 and 2026-12-16). A note too
  /// long for its packets drops to fewer (`VoiceChain`).
  int get codebooks {
    final n = PrefsManager.instance.getInt(_codebooksKey) ?? 4;
    return n < 2 || n > 4 ? 4 : n;
  }

  set codebooks(int n) {
    if (n < 2 || n > 4) throw ArgumentError('2 to 4 codebooks');
    _set(() => PrefsManager.instance.setInt(_codebooksKey, n));
  }

  void _set(Future<Object?> Function() write) {
    unawaited(write());
    notifyListeners();
  }
}
