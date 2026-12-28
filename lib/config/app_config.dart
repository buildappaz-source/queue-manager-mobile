import 'package:shared_preferences/shared_preferences.dart';

class AppConfig {
  static const String _defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://vahidbilet.babin.az',
  );

  static const String _prefsKeyBaseUrl = 'qm_api_base_url';
  static const String _prefsKeyLang = 'qm_lang';

  static String normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return _defaultBaseUrl;
    return trimmed.replaceAll(RegExp(r'/+$'), '');
  }

  static Future<String> getApiBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKeyBaseUrl);
    if (saved != null && saved.trim().isNotEmpty) {
      return normalizeBaseUrl(saved);
    }
    return normalizeBaseUrl(_defaultBaseUrl);
  }

  static Future<void> setApiBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyBaseUrl, normalizeBaseUrl(url));
  }

  static Future<void> resetApiBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKeyBaseUrl);
  }

  static Future<String> getSavedLang() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsKeyLang);
    if (saved == 'en' || saved == 'ru' || saved == 'az') return saved!;
    return 'az';
  }

  static Future<void> setSavedLang(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyLang, lang);
  }

  static String wsUrlFromBase(String baseUrl) {
    final clean = normalizeBaseUrl(baseUrl);
    if (clean.startsWith('https://')) {
      return 'wss://${clean.substring('https://'.length)}/ws';
    }
    if (clean.startsWith('http://')) {
      return 'ws://${clean.substring('http://'.length)}/ws';
    }
    return 'wss://$clean/ws';
  }
}
