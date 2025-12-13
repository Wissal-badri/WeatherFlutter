import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService extends ChangeNotifier {
  static const String _themeKey = 'is_dark_mode';
  static const String _unitKey = 'is_celsius';
  
  late SharedPreferences _prefs;
  bool _isDarkMode = true; // Default to dark mode
  bool _isCelsius = true;
  List<String> _favorites = [];

  bool get isDarkMode => _isDarkMode;
  bool get isCelsius => _isCelsius;
  List<String> get favorites => _favorites;

  PreferencesService() {
    loadPreferences();
  }

  Future<void> loadPreferences() async {
    _prefs = await SharedPreferences.getInstance();
    _isCelsius = _prefs.getBool('isCelsius') ?? true;
    _isDarkMode = _prefs.getBool('isDarkMode') ?? true;
    _favorites = _prefs.getStringList('favorites') ?? [];
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _prefs.setBool('isDarkMode', _isDarkMode);
    notifyListeners();
  }

  Future<void> toggleUnit() async {
    _isCelsius = !_isCelsius;
    await _prefs.setBool('isCelsius', _isCelsius);
    notifyListeners();
  }

  Future<void> toggleFavorite(String city) async {
    if (_favorites.contains(city)) {
      _favorites.remove(city);
    } else {
      _favorites.add(city);
    }
    await _prefs.setStringList('favorites', _favorites);
    notifyListeners();
  }

  bool isFavorite(String city) {
    return _favorites.contains(city);
  }
}
