import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:simettrica/data/services/analytics_service.dart';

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
    String placement = 'unknown',
    VoidCallback? onAdLoaded,
    Function(LoadAdError)? onAdFailedToLoad,
  }) =>
      BannerAd(
        adUnitId: bannerAdUnitId,
        request: const AdRequest(),
        size: AdSize.banner,
        listener: BannerAdListener(
          onAdLoaded: (_) {
            AnalyticsService.logAdEvent(
              event: 'loaded',
              adType: 'banner',
              placement: placement,
            );
            onAdLoaded?.call();
          },
          onAdFailedToLoad: (ad, err) {
            AnalyticsService.logAdEvent(
              event: 'load_failed',
              adType: 'banner',
              placement: placement,
              errorCode: err.code.toString(),
              errorMessage: err.message,
            );
            onAdFailedToLoad?.call(err);
            ad.dispose();
          },
        ),
      );

  Future<void> showInterstitialAd(
    BuildContext context, {
    required String placement,
    required VoidCallback onAdClosed,
  }) async {
    final loaderOverlay = context.loaderOverlay;
    loaderOverlay.show();

    AnalyticsService.logAdEvent(
      event: 'load_start',
      adType: 'interstitial',
      placement: placement,
    );

    await InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          loaderOverlay.hide();

          AnalyticsService.logAdEvent(
            event: 'shown',
            adType: 'interstitial',
            placement: placement,
          );

          ad.fullScreenContentCallback = FullScreenContentCallback(
            // Called when the ad failed to show full screen content.
            onAdFailedToShowFullScreenContent: (ad, err) {
              AnalyticsService.logAdEvent(
                event: 'show_failed',
                adType: 'interstitial',
                placement: placement,
                errorCode: err.code.toString(),
                errorMessage: err.message,
              );
              ad.dispose();
              onAdClosed();
            },
            // Called when the ad dismissed full screen content.
            onAdDismissedFullScreenContent: (ad) {
              AnalyticsService.logAdEvent(
                event: 'dismissed',
                adType: 'interstitial',
                placement: placement,
              );
              ad.dispose();
              onAdClosed();
            },
          );

          ad.show();
        },
        onAdFailedToLoad: (LoadAdError error) {
          loaderOverlay.hide();

          AnalyticsService.logAdEvent(
            event: 'load_failed',
            adType: 'interstitial',
            placement: placement,
            errorCode: error.code.toString(),
            errorMessage: error.message,
          );
          onAdClosed();
        },
      ),
    );
  }

  Future<bool> showRewardedAd(
    BuildContext context, {
    required String placement,
    required VoidCallback onRewarded,
  }) async {
    final completer = Completer<bool>();

    AnalyticsService.logAdEvent(
      event: 'load_start',
      adType: 'rewarded',
      placement: placement,
    );

    await RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) async {
          bool earned = false;

          AnalyticsService.logAdEvent(
            event: 'loaded',
            adType: 'rewarded',
            placement: placement,
          );

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdFailedToShowFullScreenContent: (ad, err) {
              AnalyticsService.logAdEvent(
                event: 'show_failed',
                adType: 'rewarded',
                placement: placement,
                errorCode: err.code.toString(),
                errorMessage: err.message,
              );
              ad.dispose();

              if (!completer.isCompleted) {
                completer.complete(false);
              }
            },
            onAdDismissedFullScreenContent: (ad) {
              AnalyticsService.logAdEvent(
                event: 'dismissed',
                adType: 'rewarded',
                placement: placement,
              );
              ad.dispose();

              if (!completer.isCompleted) {
                completer.complete(earned);
              }
            },
          );

          await ad.show(
            onUserEarnedReward: (AdWithoutView ad, RewardItem rewardItem) {
              earned = true;

              AnalyticsService.logAdEvent(
                event: 'reward_earned',
                adType: 'rewarded',
                placement: placement,
              );
              onRewarded();

              if (!completer.isCompleted) {
                completer.complete(true);
              }
            },
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          AnalyticsService.logAdEvent(
            event: 'load_failed',
            adType: 'rewarded',
            placement: placement,
            errorCode: error.code.toString(),
            errorMessage: error.message,
          );

          if (!completer.isCompleted) {
            completer.complete(false);
          }
        },
      ),
    );

    return completer.future;
  }
}
