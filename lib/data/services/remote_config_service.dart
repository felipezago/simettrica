import 'dart:math';
import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';

class RemoteConfigService {
  static final FirebaseRemoteConfig _remoteConfig =
      FirebaseRemoteConfig.instance;

  static Future<void> init() async {
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 8),
        minimumFetchInterval: const Duration(hours: 6),
      ),
    );

    await _remoteConfig.setDefaults({
      // Usage / limits
      'maxUsageLimit': 5,

      // Guest-first
      'guestAuthEnabled': true,

      // Usage ramp (days since install)
      'usageRampEnabled': true,
      'usageRampScheduleJson': '{"0":10,"1":9,"2":8,"3":7,"4":6,"5":5}',
      'usageRampDefaultLimit': 5,

      // Referrals / indication
      'referralsEnabled': true,

      // Watermark (logo overlay — dark_transparent.png)
      'watermarkEnabled': true,
      'watermarkFreeOnly': true,

      // Ads
      'bannerEnabled': true,
      'interstitialEnabled': true,
      'rewardedEnabled': true,

      // Interstitial policy
      // Current behavior shows interstitial after first use.
      'interstitialMinUsageBeforeShowing': 3,
    });

    try {
      await _remoteConfig.fetchAndActivate();
    } catch (_) {
      // Offline / transient errors: keep defaults / cached values.
    }
  }

  static int get maxUsageLimit {
    final value = _remoteConfig.getInt('maxUsageLimit');
    return value > 0 ? value : 5;
  }

  static bool get guestAuthEnabled => _remoteConfig.getBool('guestAuthEnabled');

  static bool get usageRampEnabled => _remoteConfig.getBool('usageRampEnabled');

  static int get usageRampDefaultLimit {
    final value = _remoteConfig.getInt('usageRampDefaultLimit');
    return value > 0 ? value : 5;
  }

  static Map<int, int> get usageRampSchedule {
    final raw = _remoteConfig.getString('usageRampScheduleJson');
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return const {};

      final result = <int, int>{};
      decoded.forEach((key, value) {
        final day = int.tryParse(key.toString());
        final limit = value is num ? value.toInt() : int.tryParse('$value');
        if (day != null && limit != null && limit > 0) {
          result[day] = limit;
        }
      });
      return result;
    } catch (_) {
      return const {};
    }
  }

  static bool get referralsEnabled => _remoteConfig.getBool('referralsEnabled');

  static bool get watermarkEnabled => _remoteConfig.getBool('watermarkEnabled');
  static bool get watermarkFreeOnly =>
      _remoteConfig.getBool('watermarkFreeOnly');
  static String get watermarkText => _remoteConfig.getString('watermarkText');

  static bool get bannerEnabled => _remoteConfig.getBool('bannerEnabled');
  static bool get interstitialEnabled =>
      _remoteConfig.getBool('interstitialEnabled');
  static bool get rewardedEnabled => _remoteConfig.getBool('rewardedEnabled');

  static int get interstitialMinUsageBeforeShowing {
    return max(0, _remoteConfig.getInt('interstitialMinUsageBeforeShowing'));
  }
}
