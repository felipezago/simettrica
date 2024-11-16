import 'package:flutter/material.dart';
import 'package:simettrica/model/user.dart';
import 'package:simettrica/services/user_service.dart';
import 'package:simettrica/widgets/utils.dart';

class LanguageProvider with ChangeNotifier {
  final UserService _userService = UserService();

  Locale _locale = getSystemLang();

  Locale get locale => _locale;

  Future<void> setLocale(Locale newLocale) async {
    if (_locale == newLocale) return;

    _locale = newLocale;

    notifyListeners();
  }

  Future<void> loadUserPreferredLocale(String? userId) async {
    if (userId != null) {
      final Locale? lang = await getUserLanguagePreference(userId);
      if (lang != null) {
        setLocale(lang);
      }
    }
  }

  Future<Locale?> getUserLanguagePreference(String userId) async {
    UserProfile? user = await _userService.getUserDetails();
    return user.preferredLang;
  }

  void reset() {
    _locale = getSystemLang();
    notifyListeners();
  }
}
