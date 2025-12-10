import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService extends ChangeNotifier {
  static const String _themeKey = 'is_dark_mode';
  static const String _unitKey = 'is_celsius';
  
  late SharedPreferences _prefs;
  bool _isDarkMode = false;
  bool _isCelsius = true;

  bool get isDarkMode => _isDarkMode;
  bool get isCelsius => _isCelsius;

  PreferencesService() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    _prefs = await SharedPreferences.getInstance();
    _isDarkMode = _prefs.getBool(_themeKey) ?? false;
    _isCelsius = _prefs.getBool(_unitKey) ?? true;
    notifyListeners();
  }

  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    await _prefs.setBool(_themeKey, value);
    notifyListeners();
  }

  Future<void> toggleUnit(bool value) async {
    _isCelsius = value;
    await _prefs.setBool(_unitKey, value);
    notifyListeners();
  }
}
