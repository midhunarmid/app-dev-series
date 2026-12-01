import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small settings only, behind a repository, keys in one place (session 25, "Preferences").
class SettingsRepository {
  SettingsRepository([SharedPreferencesAsync? prefs]) : _prefs = prefs ?? SharedPreferencesAsync();
  final SharedPreferencesAsync _prefs;

  static const _themeKey = 'theme_mode';

  Future<ThemeMode> themeMode() async {
    final saved = await _prefs.getString(_themeKey);
    // Tolerant: a value from an older version falls back instead of crashing.
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) => _prefs.setString(_themeKey, mode.name);
}
