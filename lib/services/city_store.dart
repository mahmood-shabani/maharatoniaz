import 'package:shared_preferences/shared_preferences.dart';

class CityStore {
  static const _key = 'selected_city';
  static const _webKey = 'web_selected_city';

  Future<String> getSelectedCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? 'آبادان';
  }

  Future<void> saveSelectedCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, city);
  }

  // The website keeps its own city preference and defaults to Tehran.
  // This avoids changing the installed app's existing city preference.
  Future<String> getWebSelectedCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_webKey) ?? 'تهران';
  }

  Future<void> saveWebSelectedCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webKey, city);
  }
}
