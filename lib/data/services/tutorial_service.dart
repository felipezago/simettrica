import 'package:shared_preferences/shared_preferences.dart';

class TutorialService {
  static const String _tutorialCompletedKey = 'tutorial_completed';
  static const String _tutorialSkippedKey = 'tutorial_skipped';

  /// Check if the user has completed or skipped the tutorial
  static Future<bool> hasTutorialBeenSeen() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_tutorialCompletedKey) ?? false;
    final skipped = prefs.getBool(_tutorialSkippedKey) ?? false;
    return completed || skipped;
  }

  /// Mark tutorial as completed
  static Future<void> markTutorialAsCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_tutorialCompletedKey, true);
  }

  /// Mark tutorial as skipped
  static Future<void> markTutorialAsSkipped() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_tutorialSkippedKey, true);
  }

  /// Reset tutorial state (for testing purposes)
  static Future<void> resetTutorialState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tutorialCompletedKey);
    await prefs.remove(_tutorialSkippedKey);
  }

  /// Check if tutorial was completed (not skipped)
  static Future<bool> wasTutorialCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_tutorialCompletedKey) ?? false;
  }
}
