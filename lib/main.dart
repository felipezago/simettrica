import 'dart:async';
import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:simettrica/core/pages/root.page.dart';
import 'package:simettrica/core/theme/color_scheme.dart';
import 'package:simettrica/core/theme/text_theme.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/guest_auto_signin_suppression_store.dart';
import 'package:simettrica/data/services/indication_code_store.dart';
import 'package:simettrica/data/services/installation_service.dart';
import 'package:simettrica/data/services/referral_attribution_service.dart';
import 'package:simettrica/data/services/remote_config_service.dart';
import 'package:simettrica/data/services/usage_ramp_service.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:simettrica/features/customer/providers/customer_image.provider.dart';
import 'package:simettrica/features/tutorial/providers/tutorial_videos_provider.dart';
import 'package:simettrica/features/user/pages/login_page.dart';
import 'package:simettrica/features/user/providers/language.provider.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

import 'core/config/firebase_options.dart';

// TODO: testar todo o app
// TODO: bug criando multiplos usuarios anonimos - promover anonimo para usuario ao registrar novo

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await RemoteConfigService.init();

  final ThemeProvider themeProvider = ThemeProvider();
  await themeProvider.load();

  final LanguageProvider langProvider = LanguageProvider();
  await langProvider.load();

  await Purchases.setLogLevel(LogLevel.debug);

  final PurchasesConfiguration configuration = Platform.isAndroid
      ? PurchasesConfiguration("goog_IYvPhCFiDlITrEAhlkmhkPLuumx")
      : PurchasesConfiguration("appl_lcBgboQfhXkixRmdChsNkEfrGYu");

  await Purchases.configure(configuration);

  runApp(
    GlobalLoaderOverlay(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => ScreenIndexProvider()),
          ChangeNotifierProvider(create: (_) => CustomerProvider()),
          ChangeNotifierProvider(create: (_) => CustomerImageProvider()),
          ChangeNotifierProvider(create: (_) => AmbassadorProvider()),
          ChangeNotifierProvider(create: (_) => TutorialVideosProvider()),
          ChangeNotifierProvider(create: (_) => langProvider),
          ChangeNotifierProvider(create: (_) => themeProvider),
        ],
        child: const Simettrica(),
      ),
    ),
  );

  // Non-critical SDK initialization (do not block first frame)
  unawaited(_postRunAppInit());
}

Future<void> _postRunAppInit() async {
  try {
    await MobileAds.instance.initialize();
  } catch (_) {
    // Keep app usable if ads SDK init fails.
  }

  try {
    await FlutterBranchSdk.init(enableLogging: true);
    _listenBranchIndicationCode();
  } catch (_) {
    // Keep app usable if Branch init fails.
  }

  try {
    final status = await AppTrackingTransparency.trackingAuthorizationStatus;
    if (status == TrackingStatus.notDetermined) {
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
  } catch (_) {
    // Keep app usable if ATT APIs fail.
  }
}

void _listenBranchIndicationCode() {
  FlutterBranchSdk.listSession().listen((data) async {
    if (data['+clicked_branch_link'] == true &&
        data.containsKey('indication_code')) {
      final code = data['indication_code'] as String;
      await IndicationCodeStore().setPending(code);
      await AnalyticsService.logIndicationCaptured(
          code: code, source: 'branch_deep_link');

      // Attempt attribution (best-effort; requires installId)
      try {
        final installId = await InstallationService().getOrCreateInstallId();
        await ReferralAttributionService().attributeIndicationCode(
          installId: installId,
          code: code,
        );
      } catch (_) {
        // Attribution is non-blocking; continue.
      }
    }
  }, onError: (_) {
    // Non-blocking: Branch link errors must not crash the app.
  });
}

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

class Simettrica extends StatefulWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  const Simettrica({super.key});

  @override
  State<Simettrica> createState() => _SimettricaState();
}

class _SimettricaState extends State<Simettrica> {
  @override
  Widget build(BuildContext context) {
    final LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context);

    return MaterialApp(
      navigatorObservers: [
        routeObserver,
        AnalyticsService.observer,
      ],
      title: "Simettrica",
      debugShowCheckedModeBanner: false,
      navigatorKey: Simettrica.navigatorKey,
      locale: langProvider.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: const AuthGate()),
      themeMode: context.watch<ThemeProvider>().currentTheme,
      theme: ThemeData(
        colorScheme: getDefaultColorScheme(),
        textTheme: getDefaultTextTheme(context),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF958B52),
          surfaceTintColor: Color(0xFF958B52),
          foregroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Color(0xFF958B52),
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: getDefaultColorScheme().copyWith(
          surface: Color(0xFF161616),
          secondary: Colors.white,
          onPrimary: Colors.white,
          onSurface: Colors.white,
          onSecondary: Colors.black,
          brightness: Brightness.dark,
        ),
        textTheme: getDefaultTextTheme(context),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF958B52),
          surfaceTintColor: Color(0xFF958B52),
          foregroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Color(0xFF958B52),
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Future<void>? _guestSignin;

  Future<void> _ensureGuestSignin() async {
    if (!RemoteConfigService.guestAuthEnabled) return;
    if (FirebaseAuth.instance.currentUser != null) return;
    if (_guestSignin != null) return;

    // Respect explicit logout: don't auto-create a new guest session.
    if (await GuestAutoSigninSuppressionStore().isSuppressed()) {
      // Mark as processed so this branch is not entered on every rebuild.
      _guestSignin = Future<void>.value();
      unawaited(AnalyticsService.logGuestAutoSigninSuppressed());
      return;
    }

    _guestSignin = () async {
      await AnalyticsService.logGuestAutoSigninStarted();
      try {
        await FirebaseAuth.instance.signInAnonymously();

        final uidPresent =
            FirebaseAuth.instance.currentUser?.uid.isNotEmpty == true;
        final installIdPresent =
            (await InstallationService().getOrCreateInstallId()).isNotEmpty;

        await AnalyticsService.logGuestAutoSigninSucceeded(
          uidPresent: uidPresent,
          installIdPresent: installIdPresent,
        );
      } catch (e) {
        await AnalyticsService.logGuestAutoSigninFailed(
          errorMessage: e.toString(),
        );
      }
    }();

    await _guestSignin;
  }

  String _installAgeBucket(int days) {
    if (days <= 0) return '0';
    if (days == 1) return '1';
    if (days <= 3) return '2-3';
    if (days <= 6) return '4-6';
    return '7+';
  }

  Future<void> _postAuthSideEffects(User user) async {
    try {
      // Installation is best-effort and should not block rendering.
      unawaited(InstallationService().ensureInstallationInitialized());

      final installDate = await InstallationService().getOrCreateInstallDate();
      final days = UsageRampService().daysSinceInstall(installDate);

      await AnalyticsService.setUserProperties(
        userId: user.uid,
        userType: user.isAnonymous ? 'anonymous' : 'authenticated',
        installAgeDaysBucket: _installAgeBucket(days),
      );
    } catch (_) {
      // Avoid blocking UX on telemetry failures.
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }

        final user = snapshot.data;
        if (user == null) {
          // Attempt guest-first, otherwise fall back to login.
          return FutureBuilder<void>(
            future: _ensureGuestSignin(),
            builder: (ctx, s) {
              if (FirebaseAuth.instance.currentUser != null) {
                return const Center(child: CircularProgressIndicator());
              }
              if (s.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              return LoginPage();
            },
          );
        }

        unawaited(_postAuthSideEffects(user));

        return RootPage(user: user);
      },
    );
  }
}
