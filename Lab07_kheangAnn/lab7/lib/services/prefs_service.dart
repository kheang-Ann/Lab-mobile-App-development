import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const _keyTheme = 'theme_mode'; // 'light' | 'dark' | 'system'
  static const _keyLanguage = 'language'; // 'en' | 'km' | 'ja'

  // TODO 1: implement setTheme(String mode) and getTheme() → default 'system'
  
  /// Save theme mode to SharedPreferences
  static Future<void> setTheme(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTheme, mode);
  }

  /// Get theme mode from SharedPreferences, default to 'system'
  static Future<String> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyTheme) ?? 'system';
  }

  // TODO 2: implement setLanguage(String lang) and getLanguage() → default 'en'
  
  /// Save language to SharedPreferences
  static Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
  }

  /// Get language from SharedPreferences, default to 'en'
  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? 'en';
  }
}