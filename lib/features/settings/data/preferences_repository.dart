import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesRepository {
  final SharedPreferences _prefs;

  PreferencesRepository(this._prefs);

  static const _themeKey = 'themeMode';

  static Future<PreferencesRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesRepository(prefs);
  }

  ThemeMode get themeMode {
    final v = _prefs.getString(_themeKey);
    switch (v) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      _ => 'system'
    });
  }
}

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
      (ref) => throw UnimplementedError(),
);