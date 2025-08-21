import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:iconsax/iconsax.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:simettrica/core/components/shortcut_card.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/core/tools/payment.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/services/ad_service.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_analyzer.dart';
import 'package:simettrica/features/tutorial/pages/tutorial_welcome_screen.dart';
import 'package:simettrica/features/user/pages/preferences_page.dart';
import 'package:simettrica/features/user/providers/language.provider.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:simettrica/main.dart';
import 'package:skeleton_text/skeleton_text.dart';

class HomePage extends StatefulWidget {
  final User? user;

  const HomePage({required this.user, super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  late BannerAd _bannerAd;
  bool _isAdLoaded = false;

  String? profilePicture;

  final AdService _adService = AdService();

  @override
  void initState() {
    super.initState();

    loadAds();

    WidgetsBinding.instance.addPostFrameCallback((_) => fetchUserData());

    AnalyticsService.logScreenView(screenName: 'home_screen');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    routeObserver.subscribe(this, ModalRoute.of(context)! as PageRoute);
  }

  @override
  void didPopNext() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(Duration(milliseconds: 200));
      if (mounted) {
        setState(setStatusBarColor);
      }
    });
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  void setStatusBarColor() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Theme.of(context).colorScheme.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );
  }

  Future<void> fetchUserData() async {
    final loaderOverlay = context.loaderOverlay;
    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final ThemeProvider themeProvider =
        Provider.of<ThemeProvider>(context, listen: false);
    final AmbassadorProvider ambProvider =
        Provider.of<AmbassadorProvider>(context, listen: false);
    final LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    loaderOverlay.show();

    await userProvider.initalizeUserData();

    if (userProvider.user != null) {
      await AnalyticsService.setUserProperties(
        userId: userProvider.user!.uid,
        userType: userProvider.user!.permission.toString(),
        isPremium: userProvider.isPremium,
        indicationCode: userProvider.user!.indicationCode,
      );
    }

    await configurePurchases(userProvider.user);
    await themeProvider.load();
    await langProvider.load();
    await ambProvider.setupAmbassador(userProvider.user?.email);

    final String? deviceId = await getDeviceId();
    final bool isDeviceAllowed =
        userProvider.availableDevices.any((device) => device.uid == deviceId);
    if (!isDeviceAllowed && mounted) {
      await userProvider.setCurrentDevice();
    }

    loaderOverlay.hide();
  }

  Future<void> configurePurchases(UserProfile? user) async {
    if (user == null) return;

    await Purchases.logIn(user.uid);

    if (user.indicationCode != null) {
      await Purchases.setAttributes({'indicationCode': user.indicationCode!});
    }
  }

  Future<void> loadAds() async {
    _bannerAd = _adService.getBannerAd(
      onAdLoaded: () {
        setState(() => _isAdLoaded = true);

        AnalyticsService.logAdViewed(
          adType: 'banner',
          placement: 'home_screen',
        );
      },
      onAdFailedToLoad: (error) {
        setState(() => _isAdLoaded = false);
      },
    );
    await _bannerAd.load();
  }

  ImageProvider? getProfilePicture(String? profilePictureEncoded) {
    if (profilePictureEncoded == null) {
      return AssetImage("assets/blank_avatar.png");
    }

    return Image.memory(base64Decode(profilePictureEncoded)).image;
  }

  Future<void> startSymmetry() async {
    AnalyticsService.logUserEngagement(
      action: 'symmetry_opened',
      category: 'navigation',
    );

    final UserProvider userProvider = context.read<UserProvider>();
    await userProvider.checkUserPermission();

    final bool canUse = await userProvider.canUse();
    final bool isRewarded = await userProvider.isRewarded();
    final bool isPremium = userProvider.isPremium;

    if (!mounted) return;
    if (!canUse) {
      AnalyticsService.logUserEngagement(
        action: 'limit_reached',
        category: 'symmetry_analysis',
      );

      return await showLimitExceededDialog(
        context,
        isRewarded: isRewarded,
        onRewarded: () {
          userProvider.setRewarded();
          Navigator.of(context).pushReplacement(
            SlideRightRoute(
              page: SymmetryAnalyzer(),
            ),
          );
        },
      );
    }

    if (!isPremium && userProvider.qtyUsed >= 1) {
      AnalyticsService.logAdViewed(
        adType: 'interstitial',
        placement: 'before_analysis_home',
      );

      final loaderOverlay = context.loaderOverlay;
      loaderOverlay.show();

      // Intercala entre rewarded e interstitial para não cansar o usuário
      if (userProvider.qtyUsed % 2 == 0) {
        await _adService.showRewardedAd(
          context,
          onRewarded: () async {
            loaderOverlay.hide();
            if (context.mounted) {
              await navigateToSymmetry(context);
            }
          },
        );
      } else {
        await _adService.showInterstitialAd(
          context,
          onAdClosed: () async {
            loaderOverlay.hide();
            if (context.mounted) {
              await navigateToSymmetry(context);
            }
          },
        );
      }
      return;
    }

    await navigateToSymmetry(context);
  }

  Future<void> showPaywall(UserProvider userProvider) async {
    AnalyticsService.logUserEngagement(
      action: 'premium_paywall_opened',
      category: 'monetization',
      label: 'usage_limit',
    );

    final Offering? offering = await getOffering(
      context: context,
      indicationCode: userProvider.user?.indicationCode,
    );

    final PaywallResult result = await RevenueCatUI.presentPaywallIfNeeded(
      "premium",
      displayCloseButton: true,
      offering: offering,
    );

    if (result == PaywallResult.purchased || result == PaywallResult.restored) {
      await AnalyticsService.logPremiumUpgrade(
        source: 'usage_limit',
      );
      await userProvider.checkUserPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    setStatusBarColor();

    return Scaffold(
      backgroundColor: colorScheme.primary,
      body: Consumer<UserProvider>(builder: (context, userProvider, _) {
        return Column(
          children: [
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: 10,
                      child: Container(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              "${localization!.welcome},",
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.onPrimary,
                              ),
                            ),
                            Container(
                              margin: const EdgeInsets.only(bottom: 5),
                              child: userProvider.user != null
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        Flexible(
                                          child: Text(
                                            userProvider.user!.name ??
                                                localization.unknown,
                                            style: textTheme.headlineMedium!
                                                .copyWith(
                                              color: colorScheme.onPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : SkeletonAnimation(
                                      shimmerColor: Colors.grey,
                                      borderRadius: BorderRadius.circular(20),
                                      shimmerDuration: 1000,
                                      child: Container(
                                        height: 35,
                                        width: 250,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        margin: const EdgeInsets.only(top: 20),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    CircleAvatar(
                      backgroundImage:
                          getProfilePicture(userProvider.user?.profilePicture),
                      radius: 40,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
                  color: colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.surface.withValues(alpha: 0.3),
                      blurRadius: 12.0,
                      spreadRadius: 4.0,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Visibility(
                                visible: !userProvider.isPremium,
                                child: Container(
                                  margin: const EdgeInsets.only(top: 20),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            Text(
                                              userProvider.remainingAttempts <=
                                                      0
                                                  ? localization.noRemainingUses
                                                  : localization.remainingUses,
                                              style: textTheme.titleMedium!
                                                  .copyWith(
                                                color: colorScheme.onSurface,
                                              ),
                                            ),
                                            if (userProvider
                                                    .remainingAttempts <=
                                                0)
                                              GestureDetector(
                                                onTap: () async {
                                                  final bool isRewarded =
                                                      await userProvider
                                                          .isRewarded();
                                                  if (!context.mounted) return;
                                                  await showLimitExceededDialog(
                                                    context,
                                                    isRewarded: isRewarded,
                                                    onRewarded: () {
                                                      userProvider
                                                          .setRewarded();
                                                      userProvider
                                                          .updateQty(-1);
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                  );
                                                },
                                                child: Padding(
                                                  padding:
                                                      EdgeInsets.only(left: 5),
                                                  child: TextButton(
                                                    style: TextButton.styleFrom(
                                                      padding: EdgeInsets.zero,
                                                      minimumSize: Size(0, 0),
                                                      tapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                    ),
                                                    onPressed: () =>
                                                        showPaywall(
                                                            userProvider),
                                                    child: Text(
                                                      localization.findOutMore,
                                                      style: textTheme
                                                          .titleMedium!
                                                          .copyWith(
                                                        color:
                                                            Colors.blueAccent,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            const SizedBox(width: 10),
                                            if (userProvider.remainingAttempts >
                                                0)
                                              ...List.generate(
                                                userProvider.maxUsage,
                                                (index) => Icon(
                                                  index <
                                                          userProvider
                                                              .remainingAttempts
                                                      ? Icons.favorite
                                                      : Icons.favorite_border,
                                                  color: index <
                                                          userProvider
                                                              .remainingAttempts
                                                      ? Theme.of(context)
                                                          .colorScheme
                                                          .primary
                                                      : Colors.grey,
                                                  size: 25,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Container(
                                margin:
                                    const EdgeInsets.only(top: 20, bottom: 5),
                                padding: EdgeInsets.all(10),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      localization.shortcuts,
                                      style: textTheme.titleMedium!.copyWith(
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ShortcutCard(
                                onTap: startSymmetry,
                                title: localization.symmetry,
                                description: localization.startSymmetry,
                                leadingIcon: Iconsax.camera,
                              ),
                              const SizedBox(height: 10),
                              ShortcutCard(
                                onTap: () {
                                  // Log da navegação para preferências
                                  AnalyticsService.logUserEngagement(
                                    action: 'preferences_opened',
                                    category: 'navigation',
                                  );
                                  Navigator.of(context).push(
                                    SlideRightRoute(
                                      page: const PreferencesPage(),
                                    ),
                                  );
                                },
                                title: localization.preferences,
                                description:
                                    localization.customizeAppDescription,
                                leadingIcon: Iconsax.setting_5,
                              ),
                              const SizedBox(height: 10),
                              ShortcutCard(
                                onTap: () {
                                  AnalyticsService.logUserEngagement(
                                    action: 'tutorial_opened',
                                    category: 'navigation',
                                  );
                                  Navigator.of(context).push(
                                    SlideRightRoute(
                                      page: TutorialWelcomeScreen(
                                        onComplete: navigateToSymmetry,
                                      ),
                                    ),
                                  );
                                },
                                title: localization.tutorial,
                                description: localization.tutorialDescription,
                                leadingIcon: Iconsax.teacher,
                                isComingSoon: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_isAdLoaded && !userProvider.isPremium)
                      Column(
                        children: [
                          Center(
                            child: GestureDetector(
                              onTap: () async {
                                AnalyticsService.logUserEngagement(
                                  action: 'remove_ads_clicked',
                                  category: 'monetization',
                                );

                                final Offering? offering = await getOffering(
                                  context: context,
                                  indicationCode:
                                      userProvider.user?.indicationCode,
                                );

                                PaywallResult result =
                                    await RevenueCatUI.presentPaywall(
                                  displayCloseButton: true,
                                  offering: offering,
                                );

                                if (result == PaywallResult.purchased ||
                                    result == PaywallResult.restored) {
                                  await AnalyticsService.logPremiumUpgrade(
                                    source: 'remove_ads',
                                  );
                                  await userProvider.checkUserPermission();
                                }
                              },
                              child: Text(
                                localization.removeAds,
                                style: textTheme.bodySmall!.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: SafeArea(
                              child: SizedBox(
                                width: _bannerAd.size.width.toDouble(),
                                height: _bannerAd.size.height.toDouble(),
                                child: AdWidget(ad: _bannerAd),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
