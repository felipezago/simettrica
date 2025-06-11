import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:simettrica/core/tools/misc.dart';

/// Shows an interstitial ad.
Future<void> showIntersitialAd(
  BuildContext context, {
  required VoidCallback onAdClosed,
}) async {
  final loaderOverlay = context.loaderOverlay;

  final adUnitId = Platform.isAndroid
      ? 'ca-app-pub-5298923194668537/2995048554'
      : 'ca-app-pub-5298923194668537/3685297785';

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
        loaderOverlay.hide();
        ScaffoldMessenger.of(context).showSnackBar(
          getErrorSnackBar("Erro carregando anúncio"),
        );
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

  final adUnitId = Platform.isAndroid
      ? 'ca-app-pub-5298923194668537/5101772497'
      : 'ca-app-pub-5298923194668537/2372216114';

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
        ScaffoldMessenger.of(context).showSnackBar(
          getErrorSnackBar("Erro carregando anúncio"),
        );
      },
    ),
  );
}
