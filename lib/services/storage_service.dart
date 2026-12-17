import 'dart:convert';
import '../storage/prefs_manager.dart';

class StorageService {
  static const String _repeaterPasswordsKey = 'repeater_passwords';
  static const String _repeaterAutoLoginKey = 'repeater_auto_login';
  static const String _repeaterRolesKey = 'repeater_roles';
  static const String _repeaterAutoClockSyncAfterLoginKey =
      'repeater_auto_clock_sync_after_login';
  static const String _roomAdminFlagsKey = 'room_admin_flags';
  static const String _roomPermissionsKey = 'room_permissions';

  Future<Map<String, bool>> _loadRepeaterAutoClockSyncAfterLogin() async {
    final prefs = PrefsManager.instance;
    final jsonStr = prefs.getString(_repeaterAutoClockSyncAfterLoginKey);

    if (jsonStr == null) return {};

    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return json.map((key, value) => MapEntry(key, value == true));
    } catch (e) {
      return {};
    }
  }

  Future<bool> getRepeaterAutoClockSyncAfterLoginEnabled(
    String repeaterPubKeyHex,
  ) async {
    final settings = await _loadRepeaterAutoClockSyncAfterLogin();
    return settings[repeaterPubKeyHex] ?? false;
  }

  Future<void> setRepeaterAutoClockSyncAfterLoginEnabled(
    String repeaterPubKeyHex,
    bool enabled,
  ) async {
    final prefs = PrefsManager.instance;
    final settings = await _loadRepeaterAutoClockSyncAfterLogin();
    settings[repeaterPubKeyHex] = enabled;
    final jsonStr = jsonEncode(settings);
    await prefs.setString(_repeaterAutoClockSyncAfterLoginKey, jsonStr);
  }

  /// Whether the repeater logs in by itself with its saved password.
  Future<bool> getRepeaterAutoLogin(String repeaterPubKeyHex) async =>
      (PrefsManager.instance.getStringList(_repeaterAutoLoginKey) ?? const [])
          .contains(repeaterPubKeyHex);

  Future<void> setRepeaterAutoLogin(String repeaterPubKeyHex, bool on) async {
    final prefs = PrefsManager.instance;
    final keys = {...?prefs.getStringList(_repeaterAutoLoginKey)};
    on ? keys.add(repeaterPubKeyHex) : keys.remove(repeaterPubKeyHex);
    await prefs.setStringList(_repeaterAutoLoginKey, keys.toList());
  }

  /// The role ([LoginRole]) the repeater's last login gave: with it, Auto
  /// login opens the repeater's page before the next login is answered.
  Future<int?> getRepeaterRole(String repeaterPubKeyHex) async {
    final jsonStr = PrefsManager.instance.getString(_repeaterRolesKey);
    if (jsonStr == null) return null;
    try {
      return (jsonDecode(jsonStr) as Map<String, dynamic>)[repeaterPubKeyHex]
          as int?;
    } catch (_) {
      return null;
    }
  }

  Future<void> setRepeaterRole(String repeaterPubKeyHex, int role) async {
    final prefs = PrefsManager.instance;
    Map<String, dynamic> roles;
    try {
      roles = jsonDecode(
        prefs.getString(_repeaterRolesKey) ?? '{}',
      ) as Map<String, dynamic>;
    } catch (_) {
      roles = {};
    }
    roles[repeaterPubKeyHex] = role;
    await prefs.setString(_repeaterRolesKey, jsonEncode(roles));
  }

  /// Save a repeater password by public key hex
  Future<void> saveRepeaterPassword(
    String repeaterPubKeyHex,
    String password,
  ) async {
    final prefs = PrefsManager.instance;
    final passwords = await loadRepeaterPasswords();
    passwords[repeaterPubKeyHex] = password;
    final jsonStr = jsonEncode(passwords);
    await prefs.setString(_repeaterPasswordsKey, jsonStr);
  }

  /// Load all saved repeater passwords (map of pubKeyHex -> password)
  Future<Map<String, String>> loadRepeaterPasswords() async {
    final prefs = PrefsManager.instance;
    final jsonStr = prefs.getString(_repeaterPasswordsKey);

    if (jsonStr == null) return {};

    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return json.map((key, value) => MapEntry(key, value as String));
    } catch (e) {
      return {};
    }
  }

  /// Get a specific repeater's saved password
  Future<String?> getRepeaterPassword(String repeaterPubKeyHex) async {
    final passwords = await loadRepeaterPasswords();
    return passwords[repeaterPubKeyHex];
  }

  /// Remove a saved repeater password
  Future<void> removeRepeaterPassword(String repeaterPubKeyHex) async {
    final prefs = PrefsManager.instance;
    final passwords = await loadRepeaterPasswords();
    passwords.remove(repeaterPubKeyHex);
    final jsonStr = jsonEncode(passwords);
    await prefs.setString(_repeaterPasswordsKey, jsonStr);
  }

  /// Clear all saved repeater passwords
  Future<void> clearAllRepeaterPasswords() async {
    final prefs = PrefsManager.instance;
    await prefs.remove(_repeaterPasswordsKey);
  }

  /// Rooms whose last saved-password login was as admin, by pubKeyHex.
  Future<Set<String>> _loadRoomAdminFlags() async {
    final prefs = PrefsManager.instance;
    final jsonStr = prefs.getString(_roomAdminFlagsKey);
    if (jsonStr == null) return {};
    try {
      return (jsonDecode(jsonStr) as List).cast<String>().toSet();
    } catch (e) {
      return {};
    }
  }

  Future<void> setRoomAdminFlag(String pubKeyHex, bool isAdmin) async {
    final prefs = PrefsManager.instance;
    final flags = await _loadRoomAdminFlags();
    if (isAdmin) {
      flags.add(pubKeyHex);
    } else {
      flags.remove(pubKeyHex);
    }
    await prefs.setString(_roomAdminFlagsKey, jsonEncode(flags.toList()));
  }

  Future<bool> isRoomAdmin(String pubKeyHex) async {
    return (await _loadRoomAdminFlags()).contains(pubKeyHex);
  }

  /// Last known ACL permissions byte per room (low 2 bits are the role:
  /// 0 guest, 1 read-only, 2 member, 3 admin), from the latest explicit
  /// login response. A hint across restarts — the server may have changed
  /// or forgotten the session since.
  Future<Map<String, int>> _loadRoomPermissions() async {
    final prefs = PrefsManager.instance;
    final jsonStr = prefs.getString(_roomPermissionsKey);
    if (jsonStr == null) return {};
    try {
      return (jsonDecode(jsonStr) as Map<String, dynamic>)
          .map((k, v) => MapEntry(k, v as int));
    } catch (e) {
      return {};
    }
  }

  Future<void> setRoomPermissions(String pubKeyHex, int? permissions) async {
    final prefs = PrefsManager.instance;
    final perms = await _loadRoomPermissions();
    if (permissions == null) {
      perms.remove(pubKeyHex);
    } else {
      perms[pubKeyHex] = permissions;
    }
    await prefs.setString(_roomPermissionsKey, jsonEncode(perms));
  }

  Future<int?> getRoomPermissions(String pubKeyHex) async {
    return (await _loadRoomPermissions())[pubKeyHex];
  }
}
