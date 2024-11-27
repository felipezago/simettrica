import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/main.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/pages/symmetry_analyzer.page.dart';
import 'package:simettrica/provider/language_provider.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:simettrica/services/daily_usage_service.dart';
import 'package:simettrica/widgets/slide_route.dart';

enum LoadingState { initial, loading, loaded, error }

AppBar getDefaultAppBar({
  required BuildContext ctx,
  required String title,
  List<Widget>? actions,
  Widget? leading,
  bool automaticallyImplyLeading = true,
  bool hasDrawer = false,
}) {
  return AppBar(
    title: Text(title),
    elevation: 0,
    actions: actions,
    automaticallyImplyLeading: automaticallyImplyLeading,
    bottom: PreferredSize(
      preferredSize: Size.fromHeight(4.0),
      child: Container(
        color: Colors.grey,
        height: 1,
      ),
    ),
    leading: hasDrawer
        ? Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              );
            },
          )
        : null,
  );
}

InputDecoration getFormFieldInputDecorationDefault({
  required BuildContext context,
  String label = "",
  String placeholder = "",
  Widget? trailing,
}) {
  return InputDecoration(
    labelText: label,
    hintText: placeholder,
    contentPadding: const EdgeInsets.only(left: 10),
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.secondary,
      ),
    ),
    focusedBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.secondary,
      ),
    ),
    errorBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.error,
      ),
    ),
    errorStyle: TextStyle(
      color: Theme.of(context).colorScheme.error,
    ),
    labelStyle: const TextStyle(
      color: Colors.white,
      fontSize: 14,
    ),
    suffixIcon: trailing,
  );
}

Future<AppLocalizations> loadLocalization() async {
  final LanguageProvider langProvider = Provider.of<LanguageProvider>(
    Simettrica.navigatorKey.currentContext!,
    listen: false,
  );
  return await AppLocalizations.delegate.load(langProvider.locale);
}

SnackBar getErrorSnackBar(String description) {
  return SnackBar(
    showCloseIcon: true,
    closeIconColor: Colors.white,
    content: Text(
      description,
      style: const TextStyle(color: Colors.white),
    ),
    backgroundColor: Colors.redAccent,
  );
}

SnackBar getSuccessSnackBar(String description) {
  return SnackBar(
    showCloseIcon: true,
    closeIconColor: Colors.white,
    content: Text(
      description,
      style: const TextStyle(color: Colors.white),
    ),
    backgroundColor: Colors.green,
  );
}

final List<Map<String, dynamic>> availableLanguages = [
  {
    "locale": const Locale("en"),
    "name": "English",
    "flag": countryCodeToEmoji("USA")
  },
  {
    "locale": const Locale("pt"),
    "name": "Português (PT)",
    "flag": countryCodeToEmoji("pt")
  },
  {
    "locale": const Locale.fromSubtags(languageCode: 'pt', countryCode: 'BR'),
    "name": "Português (BR)",
    "flag": countryCodeToEmoji("br")
  },
];

String countryCodeToEmoji(String countryCode) {
  // Converte o código de país para maiúsculas
  final code = countryCode.toUpperCase();
  // Calcula o emoji somando a base U+1F1E6 com o código ASCII de cada letra
  return String.fromCharCode(code.codeUnitAt(0) + 0x1F1E6 - 0x41) +
      String.fromCharCode(code.codeUnitAt(1) + 0x1F1E6 - 0x41);
}

Locale getSystemLang() {
  return getLocaleFromStr(Platform.localeName);
}

Locale getLocaleFromStr(String locale) {
  final List<String> nameSplitted = locale.split('_');
  if (nameSplitted.length == 1) {
    return Locale(nameSplitted[0]);
  }

  return Locale.fromSubtags(
    languageCode: nameSplitted[0],
    countryCode: nameSplitted[1],
  );
}

/// Compress a `Uint8List` image.
Future<Uint8List?> compressImageFromUint8List(
  Uint8List inputImageData, {
  int quality = 50,
  int minWidth = 300,
  int minHeight = 300,
}) async {
  return await FlutterImageCompress.compressWithList(
    inputImageData,
    quality: quality,
    minWidth: minWidth,
    minHeight: minHeight,
    format: CompressFormat.jpeg,
  );
}

Future<void> disableScreenshots() async {
  await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
}

Future<void> enableScreenshots() async {
  await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
}

Future<void> showError(BuildContext context, String description) async {
  final AppLocalizations? localization = AppLocalizations.of(context);

  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(localization!.error),
        content: Text(description),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localization.ok),
          ),
        ],
      );
    },
  );
}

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

/// Shows an rewarded ad.
Future<void> showRewardedAd(
  BuildContext context, {
  Customer? customer,
}) async {
  final DailyUsageService dailyUsageService = DailyUsageService();
  final AppLocalizations? localization = AppLocalizations.of(context);
  final loaderOverlay = context.loaderOverlay;

  loaderOverlay.show();
  bool isRewarded = await dailyUsageService.isRewarded();
  loaderOverlay.hide();
  if (!context.mounted) return;

  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(localization!.ops),
        content: Text(localization.limitExceededMsg),
        actions: <Widget>[
          if (!isRewarded)
            ElevatedButton.icon(
              onPressed: () async {
                await loadAndShowRewardedAd(context, customer: customer);
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              label: Text(
                localization.watchVideo,
                style: TextStyle(color: Colors.green),
              ),
              icon: Icon(
                Iconsax.video,
                color: Colors.green,
              ),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              localization.cancel,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),
        ],
      );
    },
  );
}

Future<void> loadAndShowRewardedAd(
  BuildContext context, {
  Customer? customer,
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
            final dailyUsageService = DailyUsageService();
            dailyUsageService.setRewarded();
            Navigator.of(context).pushReplacement(
              SlideRightRoute(
                page: SymmetryAnalyzer(customer: customer),
              ),
            );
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
