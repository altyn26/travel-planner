import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode get themeMode {
    final value = _prefs.getString('theme_mode');

    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  String get displayName => _prefs.getString('display_name') ?? 'Traveler';

  String? get photoPath => _prefs.getString('photo_path');

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString('theme_mode', mode.name);
    notifyListeners();
  }

  Future<void> setDisplayName(String name) async {
    await _prefs.setString('display_name', name.trim());
    notifyListeners();
  }

  Future<void> setPhotoPath(String path) async {
    await _prefs.setString('photo_path', path);
    notifyListeners();
  }

  Future<void> removePhoto() async {
    await _prefs.remove('photo_path');
    notifyListeners();
  }
}
