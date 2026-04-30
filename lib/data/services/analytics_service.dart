import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  static Future<void> logAdEvent({
    required String event,
    required String adType,
    required String placement,
    String? errorCode,
    String? errorMessage,
  }) async {
    await _analytics.logEvent(
      name: 'ad_event',
      parameters: {
        'event': event,
        'ad_type': adType,
        'placement': placement,
        if (errorCode != null) 'error_code': errorCode,
        if (errorMessage != null) 'error_message': errorMessage,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logPaywallResult({
    required String source,
    required String result,
  }) async {
    await _analytics.logEvent(
      name: 'paywall_result',
      parameters: {
        'source': source,
        'result': result,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  // Configurar propriedades do usuário
  static Future<void> setUserProperties({
    String? userId,
    String? userType,
    bool? isPremium,
    String? indicationCode,
  }) async {
    if (userId != null) {
      await _analytics.setUserId(id: userId);
    }

    if (userType != null) {
      await _analytics.setUserProperty(name: 'user_type', value: userType);
    }

    if (isPremium != null) {
      await _analytics.setUserProperty(
        name: 'is_premium',
        value: isPremium.toString(),
      );
    }

    if (indicationCode != null) {
      await _analytics.setUserProperty(
        name: 'indication_code',
        value: indicationCode,
      );
    }
  }

  // Eventos personalizados
  static Future<void> logSymmetryAnalysisStarted() async {
    await _analytics.logEvent(
      name: 'symmetry_analysis_started',
      parameters: {
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logSymmetryAnalysisCompleted() async {
    await _analytics.logEvent(
      name: 'symmetry_analysis_completed',
      parameters: {
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logPremiumUpgrade({
    required String source,
  }) async {
    await _analytics.logEvent(
      name: 'premium_upgrade',
      parameters: {
        'source': source,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logAdViewed({
    required String adType,
    required String placement,
  }) async {
    await _analytics.logEvent(
      name: 'ad_viewed',
      parameters: {
        'ad_type': adType, // 'banner', 'interstitial', 'rewarded'
        'placement': placement, // 'home_screen', 'before_analysis'
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  static Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass,
    );
  }

  static Future<void> logUserEngagement({
    required String action,
    String? category,
    String? label,
  }) async {
    await _analytics.logEvent(
      name: 'user_actions',
      parameters: {
        'action': action,
        if (category != null) 'category': category,
        if (label != null) 'label': label,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
    );
  }
}
