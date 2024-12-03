import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:loader_overlay/loader_overlay.dart';

/// Shows an interstitial ad.
Future<void> showIntersitialAd(
  BuildContext context, {
  required VoidCallback onAdClosed,
}) async {
  final loaderOverlay = context.loaderOverlay;

  // TODO: replace this test ad unit with your own ad unit.
  final adUnitId = Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-3940256099942544/4411468910';

  loaderOverlay.show();
  await InterstitialAd.load(
    adUnitId: adUnitId,
    request: const AdRequest(),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (ad) {
        loaderOverlay.hide();

        ad.fullScreenContentCallback = FullScreenContentCallback(
          // Called when the ad failed to show full screen content.
          onAdFailedToShowFullScreenContent: (ad, err) {
            ad.dispose();
            onAdClosed();
          },
          // Called when the ad dismissed full screen content.
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            onAdClosed();
          },
        );

        ad.show();
      },
      onAdFailedToLoad: (LoadAdError error) {
        debugPrint('InterstitialAd failed to load: $error');
      },
    ),
  );
}

Future<void> loadAndShowRewardedAd(
  BuildContext context, {
  required VoidCallback onRewarded,
}) async {
  final loaderOverlay = context.loaderOverlay;
  loaderOverlay.show();

  // TODO: replace this test ad unit with your own ad unit.
  final adUnitId = Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/5224354917'
      : 'ca-app-pub-3940256099942544/1712485313';

  await RewardedAd.load(
    adUnitId: adUnitId,
    request: const AdRequest(),
    rewardedAdLoadCallback: RewardedAdLoadCallback(
      onAdLoaded: (ad) async {
        loaderOverlay.hide();

        ad.fullScreenContentCallback = FullScreenContentCallback(
          onAdFailedToShowFullScreenContent: (ad, err) {
            ad.dispose();
          },
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
          },
        );

        await ad.show(
          onUserEarnedReward: (AdWithoutView ad, RewardItem rewardItem) {
            onRewarded();
          },
        );
      },
      onAdFailedToLoad: (LoadAdError error) {
        loaderOverlay.hide();
        debugPrint('RewardedAd failed to load: $error');
      },
    ),
  );
}
