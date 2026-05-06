import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  static Map<String, Object> _cleanParams(Map<String, Object?>? input) {
    final result = <String, Object>{};
    if (input == null) return result;

    input.forEach((key, value) {
      if (value == null) return;
      result[key] = value;
    });

    return result;
  }

  static Future<void> logEvent(
    String name, {
    Map<String, Object?>? parameters,
  }) async {
    final cleaned = _cleanParams(parameters);
    cleaned['timestamp'] = DateTime.now().millisecondsSinceEpoch;

    await _analytics.logEvent(
      name: name,
      parameters: cleaned,
    );
  }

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
    String? installAgeDaysBucket,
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

    if (installAgeDaysBucket != null) {
      await _analytics.setUserProperty(
        name: 'install_age_days_bucket',
        value: installAgeDaysBucket,
      );
    }
  }

  // Boot / Auth
  static Future<void> logGuestAutoSigninStarted() async {
    await logEvent('guest_auto_signin_started');
  }

  static Future<void> logGuestAutoSigninSucceeded({
    required bool uidPresent,
    required bool installIdPresent,
  }) async {
    await logEvent(
      'guest_auto_signin_succeeded',
      parameters: {
        'uid_present': uidPresent,
        'installId_present': installIdPresent,
      },
    );
  }

  static Future<void> logGuestAutoSigninFailed({
    String? errorCode,
    String? errorMessage,
  }) async {
    await logEvent(
      'guest_auto_signin_failed',
      parameters: {
        if (errorCode != null) 'error_code': errorCode,
        if (errorMessage != null) 'error_message': errorMessage,
      },
    );
  }

  // Installation
  static Future<void> logInstallationCreated({
    required String installId,
    required String platform,
  }) async {
    await logEvent(
      'installation_created',
      parameters: {
        'installId': installId,
        'platform': platform,
      },
    );
  }

  static Future<void> logInstallationSeen({
    required String installId,
  }) async {
    await logEvent(
      'installation_seen',
      parameters: {
        'installId': installId,
      },
    );
  }

  // Referral / indication
  static Future<void> logIndicationCaptured({
    required String code,
    required String source,
  }) async {
    await logEvent(
      'indication_captured',
      parameters: {
        'code': code,
        'source': source,
      },
    );
  }

  static Future<void> logIndicationAttributed({
    required String code,
    required String installId,
    bool firstWins = true,
  }) async {
    await logEvent(
      'indication_attributed',
      parameters: {
        'code': code,
        'installId': installId,
        'first_wins': firstWins,
      },
    );
  }

  static Future<void> logIndicationAttributionSkipped({
    required String reason,
  }) async {
    await logEvent(
      'indication_attribution_skipped',
      parameters: {
        'reason': reason,
      },
    );
  }

  // Usage limits
  static Future<void> logUsageLimitEffective({
    required int effectiveLimit,
    required int daysSinceInstall,
  }) async {
    await logEvent(
      'usage_limit_effective',
      parameters: {
        'effective_limit': effectiveLimit,
        'days_since_install': daysSinceInstall,
      },
    );
  }

  static Future<void> logUsageLimitReached({
    required int effectiveLimit,
    required int usageCount,
    required int daysSinceInstall,
  }) async {
    await logEvent(
      'usage_limit_reached',
      parameters: {
        'effective_limit': effectiveLimit,
        'usage_count': usageCount,
        'days_since_install': daysSinceInstall,
      },
    );
  }

  // Watermark
  static Future<void> logWatermarkApplied({
    required String quality,
    required String reason,
  }) async {
    await logEvent(
      'watermark_applied',
      parameters: {
        'quality': quality,
        'reason': reason,
      },
    );
  }

  // Ads impact
  static Future<void> logInterstitialBlockedByPolicy({
    required int qtyUsed,
    required int minUsage,
    required String reason,
  }) async {
    await logEvent(
      'interstitial_blocked_by_policy',
      parameters: {
        'qtyUsed': qtyUsed,
        'minUsage': minUsage,
        'reason': reason,
      },
    );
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

  // Guest Promotion
  static Future<void> logGuestPromotionStarted() async {
    await logEvent('guest_promotion_started');
  }

  static Future<void> logGuestPromotionSucceeded({
    required bool uidPreserved,
  }) async {
    await logEvent(
      'guest_promotion_succeeded',
      parameters: {'uid_preserved': uidPreserved ? 1 : 0},
    );
  }

  static Future<void> logGuestPromotionFailed({
    String? errorCode,
  }) async {
    await logEvent(
      'guest_promotion_failed',
      parameters: {
        if (errorCode != null) 'error_code': errorCode,
      },
    );
  }

  static Future<void> logGuestPromotionConflict() async {
    await logEvent('guest_promotion_conflict');
  }

  static Future<void> logGuestAutoSigninSuppressed() async {
    await logEvent('guest_auto_signin_suppressed');
  }
}
