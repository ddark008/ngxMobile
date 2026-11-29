import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/app_logger.dart';
import '../../core/utils/json.dart';
import '../../domain/models/app_settings.dart';

/// Persists [AppSettings] and small app-level values in shared preferences.
/// Nothing sensitive is stored here – see [SecureStore].
class SettingsStore {
  SettingsStore(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _settingsKey = 'settings.v1';
  static const _activeProfileKey = 'profile.active';

  Future<AppSettings> load() async {
    try {
      final raw = await _prefs.getString(_settingsKey);
      if (raw == null) return const AppSettings();
      return AppSettings.fromJson(asMap(jsonDecode(raw)));
    } catch (e) {
      AppLogger.warning('Settings', 'Could not read settings, using defaults', e);
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) => _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));

  Future<int?> activeProfileId() => _prefs.getInt(_activeProfileKey);

  Future<void> setActiveProfileId(int? id) =>
      id == null ? _prefs.remove(_activeProfileKey) : _prefs.setInt(_activeProfileKey, id);

  Future<String?> getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  Future<void> remove(String key) => _prefs.remove(key);
}
