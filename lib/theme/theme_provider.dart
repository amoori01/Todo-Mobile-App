import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _themeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.system;
  bool _userChangedTheme = false;
  int _saveVersion = 0;

  ThemeMode get themeMode => _themeMode;

  Future<void> loadThemeMode() async {
    final preferences = await SharedPreferences.getInstance();
    if (_userChangedTheme) return;
    _themeMode = switch (preferences.getString(_themeKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    notifyListeners();
  }

  void setThemeMode(ThemeMode themeMode) {
    if (_themeMode == themeMode) return;
    _userChangedTheme = true;
    _themeMode = themeMode;
    notifyListeners();
    _saveThemeMode(themeMode);
  }

  void toggleTheme() {
    setThemeMode(
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
    );
  }

  Future<void> _saveThemeMode(ThemeMode themeMode) async {
    final saveVersion = ++_saveVersion;
    final preferences = await SharedPreferences.getInstance();
    if (saveVersion != _saveVersion) return;
    if (themeMode == ThemeMode.system) {
      await preferences.remove(_themeKey);
    } else {
      await preferences.setString(_themeKey, themeMode.name);
    }
  }
}
