import 'dart:math';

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

      // Ads
      'bannerEnabled': true,
      'interstitialEnabled': true,
      'rewardedEnabled': true,

      // Interstitial policy
      // Current behavior shows interstitial after first use.
      'interstitialMinUsageBeforeShowing': 1,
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

  static bool get bannerEnabled => _remoteConfig.getBool('bannerEnabled');
  static bool get interstitialEnabled =>
      _remoteConfig.getBool('interstitialEnabled');
  static bool get rewardedEnabled => _remoteConfig.getBool('rewardedEnabled');

  static int get interstitialMinUsageBeforeShowing {
    return max(0, _remoteConfig.getInt('interstitialMinUsageBeforeShowing'));
  }
}
