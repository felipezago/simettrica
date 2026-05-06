import 'package:shared_preferences/shared_preferences.dart';

class IndicationCodeStore {
  static const _pendingKey = 'pendingIndicationCode';
  static const _attributedKey = 'attributedIndicationCode';

  Future<void> setPending(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingKey, code);
  }

  Future<String?> getPending() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pendingKey);
  }

  Future<void> setAttributed(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_attributedKey, code);
  }

  Future<String?> getAttributed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_attributedKey);
  }

  Future<void> clearPending() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingKey);
  }
}
