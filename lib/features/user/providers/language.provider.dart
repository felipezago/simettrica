import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/services/user_service.dart';
import 'package:simettrica/core/tools/locale.dart';

class LanguageProvider with ChangeNotifier {
  final UserService _userService = UserService();
  Locale _locale = getSystemLang();

  Locale get locale => _locale;

  Future<void> setLocale(Locale newLocale, {String? userId}) async {
    if (_locale == newLocale) return;

    _locale = newLocale;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', locale.toString());

    if (userId != null) {
      UserProfile user = await _userService.getUserDetails();
      await _userService.updateUser(user.copyWith(preferredLang: locale));
    }
  }

  Future<void> load() async {
    await loadLocalPreferredLocale();
    final User? currentUser = _userService.currentUser;
    if (currentUser != null) {
      await loadUserPreferredLocale(currentUser.uid);
    }
  }

  Future<void> loadLocalPreferredLocale() async {
    final Locale localeLang = await _getLocalLang();
    if (localeLang != locale) {
      setLocale(localeLang);
    }
  }

  Future<void> loadUserPreferredLocale(String? userId) async {
    if (userId != null) {
      final Locale? lang = await getUserLanguagePreference(userId);
      if (lang != null) {
        setLocale(lang);
      }
    }
  }

  Future<Locale> _getLocalLang() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return getLocaleFromStr(prefs.getString('lang') ?? 'pt_BR');
  }

  Future<Locale?> getUserLanguagePreference(String userId) async {
    UserProfile? user = await _userService.getUserDetails();
    return user.preferredLang;
  }
}
