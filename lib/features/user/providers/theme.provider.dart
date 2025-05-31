import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/services/user_service.dart';

class ThemeProvider with ChangeNotifier {
  final UserService _userService = UserService();
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get currentTheme => _themeMode;

  Future<void> setThemeMode(ThemeMode themeMode, {String? userId}) async {
    _themeMode = themeMode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', themeMode.name);

    if (userId != null) {
      UserProfile user = await _userService.getUserDetails();
      await _userService.updateUser(user.copyWith(preferredTheme: themeMode));
    }
  }

  Future<void> load() async {
    await loadLocalPreferredTheme();
    final User? currentUser = _userService.currentUser;
    if (currentUser != null) {
      await loadUserPreferredTheme(currentUser.uid);
    }
  }

  Future<void> loadLocalPreferredTheme() async {
    final ThemeMode localTheme = await _getLocalTheme();
    if (localTheme != currentTheme) {
      setThemeMode(localTheme);
    }
  }

  Future<void> loadUserPreferredTheme(String? userId) async {
    if (userId != null) {
      final ThemeMode? userTheme = await getUserTheme(userId);
      if (userTheme != null && userTheme != currentTheme) {
        await setThemeMode(userTheme);
      }
    }
  }

  Future<ThemeMode> _getLocalTheme() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return ThemeMode.values.byName(prefs.getString('theme') ?? 'light');
  }

  Future<ThemeMode?> getUserTheme(String userId) async {
    UserProfile user = await _userService.getUserDetails();
    return user.preferredTheme;
  }

  void toggle() {
    setThemeMode(
        currentTheme == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
  }
}
