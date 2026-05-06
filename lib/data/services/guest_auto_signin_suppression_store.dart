import 'package:shared_preferences/shared_preferences.dart';

/// Persists the "explicit logout" flag so that [AuthGate] does not
/// automatically sign the user in anonymously immediately after they
/// explicitly log out.
///
/// Lifecycle:
///   - Set to [true] on explicit logout ([suppress]).
///   - Cleared ([clear]) on:
///       • successful login with an existing account
///       • successful guest promotion / registration
///       • user explicitly choosing "Continue as guest"
class GuestAutoSigninSuppressionStore {
  static const _key = 'guest_auto_signin_suppressed';

  Future<bool> isSuppressed() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  Future<void> suppress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
