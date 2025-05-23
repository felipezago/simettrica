import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/shortcut_card.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_analyzer.dart';
import 'package:simettrica/core/tools/ads.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/features/user/pages/preferences_page.dart';
import 'package:skeleton_text/skeleton_text.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late BannerAd _bannerAd;
  bool _isAdLoaded = false;

  UserProfile? user;
  String? profilePicture;

  late Future<bool> _futureCheckUserPremium;

  @override
  void initState() {
    super.initState();

    loadAds();

    WidgetsBinding.instance.addPostFrameCallback((_) => fetchUserData());
  }

  _onRefresh(UserProvider userProvider) {
    _futureCheckUserPremium = userProvider.hasPremiumAccess();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> fetchUserData() async {
    final loaderOverlay = context.loaderOverlay;
    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);

    loaderOverlay.show();
    await userProvider.refreshUser();
    await userProvider.getQtyUsed();
    await userProvider.fetchAvailableDevices();
    await configurePurchases(userProvider);

    if (userProvider.user?.uid != null) {
      await Purchases.logIn(userProvider.user!.uid);
    }

    final String? deviceId = await getDeviceId();
    final bool isDeviceAllowed =
        userProvider.availableDevices.any((device) => device.uid == deviceId);
    if (!isDeviceAllowed && mounted) {
      // TODO: allow only one device
      await userProvider.setCurrentDevice();
    }

    loaderOverlay.hide();
  }

  Future<void> configurePurchases(UserProvider userProvider) async {
    /*if (await Purchases.isConfigured) return;

    await Purchases.setLogLevel(LogLevel.debug);

    PurchasesConfiguration configuration;
    if (Platform.isAndroid) {
      configuration =
          PurchasesConfiguration("goog_IYvPhCFiDlITrEAhlkmhkPLuumx");
    } else {
      configuration = PurchasesConfiguration("appl_lcBgboQfhXkixRmdChsNkEfrGYu");
    }

    if (userProvider.user != null) {
      configuration.appUserID = userProvider.user!.uid;
    }

    await Purchases.configure(configuration);*/

    if (userProvider.user == null) return;
    await Purchases.logIn(userProvider.user!.uid);
  }

  void loadAds() async {
    // TODO: replace this test ad unit with your own ad unit.
    final bannerAdUnitId = Platform.isAndroid
        ? 'ca-app-pub-2500071389881877/7684997405'
        : 'ca-app-pub-2500071389881877/2380699836';

    _bannerAd = BannerAd(
      adUnitId: bannerAdUnitId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('BannerAd failed to load: $err');
          ad.dispose();
        },
      ),
    );
    
    _bannerAd.load();
  }

  ImageProvider? getProfilePicture() {
    profilePicture = user?.profilePicture;
    if (profilePicture == null) {
      return AssetImage("assets/blank_avatar.png");
    }

    return Image.memory(base64Decode(user!.profilePicture!)).image;
  }

  Future<void> startSymmetry() async {
    final UserProvider userProvider = context.read<UserProvider>();
    final bool canUse = await userProvider.canUse();
    final bool isRewarded = await userProvider.isRewarded();
    final bool isPremium = await userProvider.hasPremiumAccess();
    if (!mounted) return;
    if (!canUse) {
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

    if (!isPremium) {
      return await showIntersitialAd(
        context,
        onAdClosed: () {
          if (context.mounted) {
            navigateToSymmetry(context);
          }
        },
      );
    }
    navigateToSymmetry(context);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final UserProvider userProvider = context.watch<UserProvider>();
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    user = userProvider.user;

    _onRefresh(userProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(35),
                      ),
                      color: colorScheme.primary,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          flex: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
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
                                  child: user != null
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            Flexible(
                                              child: Text(
                                                user!.name ??
                                                    localization.unknown,
                                                style: textTheme.headlineMedium,
                                              ),
                                            ),
                                          ],
                                        )
                                      : SkeletonAnimation(
                                          shimmerColor: Colors.grey,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          shimmerDuration: 1000,
                                          child: Container(
                                            height: 35,
                                            width: 250,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[300],
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            margin:
                                                const EdgeInsets.only(top: 20),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 20),
                          child: CircleAvatar(
                            backgroundImage: getProfilePicture(),
                            radius: 40,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          FutureBuilder(
                              future: _futureCheckUserPremium,
                              builder: (context, snapshot) {
                                if (!snapshot.hasData ||
                                    (snapshot.data as bool)) {
                                  return Container();
                                }

                                return Container(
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
                                                      // give another use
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
                                                    onPressed: () async {
                                                      final PaywallResult
                                                          result =
                                                          await RevenueCatUI
                                                              .presentPaywallIfNeeded(
                                                        "premium",
                                                        displayCloseButton:
                                                            true,
                                                      );

                                                      if (result ==
                                                              PaywallResult
                                                                  .purchased ||
                                                          result ==
                                                              PaywallResult
                                                                  .restored) {
                                                        
                                                        _onRefresh(userProvider);
                                                      }
                                                    },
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
                                );
                              }),

                          /*badges.Badge(
                            badgeContent: Text(
                              localization.endsInHours(13),
                              style: textTheme.bodySmall!.copyWith(
                                color: Colors.black,
                              ),
                            ),
                            badgeStyle: badges.BadgeStyle(
                              padding: const EdgeInsets.all(5),
                              badgeColor: Colors.white,
                              shape: badges.BadgeShape.square,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            position:
                                badges.BadgePosition.topEnd(end: 15, top: 17),
                            child: Container(
                              margin: const EdgeInsets.only(top: 30),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: colorScheme.primary,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.stars,
                                      color: colorScheme.onPrimary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localization.premiumTitle,
                                            style: textTheme.titleMedium,
                                          ),
                                          Text(
                                            localization.premiumDescription,
                                            style:
                                                textTheme.bodyMedium!.copyWith(
                                              color: colorScheme.onPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                      color: colorScheme.onPrimary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),*/
                          Container(
                            margin: const EdgeInsets.only(top: 10, bottom: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            onTap: () => Navigator.of(context).push(
                              SlideRightRoute(
                                page: const PreferencesPage(),
                              ),
                            ),
                            title: localization.preferences,
                            description: localization.customizeAppDescription,
                            leadingIcon: Iconsax.setting_5,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_isAdLoaded)
              FutureBuilder(
                future: _futureCheckUserPremium,
                builder: (context, snapshot) {
                  if (!snapshot.hasData || (snapshot.data as bool)) {
                    return Container();
                  }

                  return Column(
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: () async {
                            PaywallResult result =
                                await RevenueCatUI.presentPaywall(
                                    displayCloseButton: true);

                            if (result == PaywallResult.purchased ||
                                result == PaywallResult.restored) {
                              _onRefresh(userProvider);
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
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
