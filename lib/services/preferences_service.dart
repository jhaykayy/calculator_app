import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _kThemeMode = 'theme_mode';
  static const _kFontScale = 'font_scale';
  static const _kDecimalPlaces = 'decimal_places';
  static const _kHistory = 'calc_history';

  Future<void> saveThemeMode(String mode) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kThemeMode, mode);
  }

  Future<String> loadThemeMode() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kThemeMode) ?? 'system';
  }

  Future<void> saveFontScale(double scale) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setDouble(_kFontScale, scale);
  }

  Future<double> loadFontScale() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getDouble(_kFontScale) ?? 1.0;
  }

  Future<void> saveDecimalPlaces(int places) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(_kDecimalPlaces, places);
  }

  Future<int> loadDecimalPlaces() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getInt(_kDecimalPlaces) ?? 6;
  }

  Future<void> saveHistory(List<String> history) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kHistory, jsonEncode(history));
  }

  Future<List<String>> loadHistory() async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(_kHistory);
    if (s == null) return [];
    try {
      final List decoded = jsonDecode(s);
      return decoded.map((e) => e.toString()).toList();
    } catch (_) {
      return [];
    }
  }
}
