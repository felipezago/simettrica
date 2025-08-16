import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:loader_overlay/loader_overlay.dart';

class AdService {
  static const androidInterstititalAdUnitId =
      'ca-app-pub-5298923194668537/2995048554';
  static const iosInterstititalAdUnitId =
      'ca-app-pub-5298923194668537/3685297785';

  static const androidRewardedAdUnitId =
      'ca-app-pub-5298923194668537/5101772497';
  static const iosRewardedAdUnitId = 'ca-app-pub-5298923194668537/2372216114';

  static const androidBannerAdUnitId = 'ca-app-pub-5298923194668537/5157612816';
  static const iosBannerAdUnitId = 'ca-app-pub-5298923194668537/1681966883';

  String get interstitialAdUnitId => Platform.isAndroid
      ? androidInterstititalAdUnitId
      : iosInterstititalAdUnitId;

  String get rewardedAdUnitId =>
      Platform.isAndroid ? androidRewardedAdUnitId : iosRewardedAdUnitId;

  String get bannerAdUnitId =>
      Platform.isAndroid ? androidBannerAdUnitId : iosBannerAdUnitId;

  BannerAd getBannerAd({
    VoidCallback? onAdLoaded,
    Function(LoadAdError)? onAdFailedToLoad,
  }) =>
      BannerAd(
        adUnitId: bannerAdUnitId,
        request: const AdRequest(),
        size: AdSize.banner,
        listener: BannerAdListener(
          onAdLoaded: (_) {
            onAdLoaded?.call();
          },
          onAdFailedToLoad: (ad, err) {
            onAdFailedToLoad?.call(err);
            ad.dispose();
          },
        ),
      );

  Future<void> showInterstitialAd(
    BuildContext context, {
    required VoidCallback onAdClosed,
  }) async {
    final loaderOverlay = context.loaderOverlay;
    loaderOverlay.show();

    await InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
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
          loaderOverlay.hide();
          onAdClosed();
        },
      ),
    );
  }

  Future<void> showRewardedAd(
    BuildContext context, {
    required VoidCallback onRewarded,
  }) async {
    await RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) async {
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
          onRewarded();
        },
      ),
    );
  }
}
