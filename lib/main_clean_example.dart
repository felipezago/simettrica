import 'dart:io';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:simettrica/core/pages/root.page.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/features/customer/providers/customer_image.provider.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:simettrica/features/user/pages/email_verification_page.dart';
import 'package:simettrica/features/user/pages/login_page.dart';
import 'package:simettrica/features/user/providers/language.provider.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:simettrica/core/theme/color_scheme.dart';
import 'package:simettrica/core/theme/text_theme.dart';
import 'core/config/firebase_options.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';

// Clean Architecture: Import DI container
import 'package:simettrica/core/di/dependency_injection.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Clean Architecture: Initialize DI container early
  // This ensures all dependencies are available before app starts
  final di = DependencyInjection();

  await MobileAds.instance.initialize();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final ThemeProvider themeProvider = ThemeProvider();
  await themeProvider.load();

  final LanguageProvider langProvider = LanguageProvider();
  await langProvider.load();

  await FlutterBranchSdk.init(enableLogging: true);

  await Purchases.setLogLevel(LogLevel.debug);

  PurchasesConfiguration configuration;
  if (Platform.isAndroid) {
    configuration = PurchasesConfiguration("goog_IYvPhCFiDlITrEAhlkmhkPLuumx");
  } else {
    configuration = PurchasesConfiguration("appl_lcBgboQfhXkixRmdChsNkEfrGYu");
  }

  await Purchases.configure(configuration);

  final status = await AppTrackingTransparency.trackingAuthorizationStatus;
  if (status == TrackingStatus.notDetermined) {
    await AppTrackingTransparency.requestTrackingAuthorization();
  }

  runApp(
    GlobalLoaderOverlay(
      child: MultiProvider(
        providers: [
          // Clean Architecture: Providers now use dependency injection
          // UserProvider already migrated to use clean architecture
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => ScreenIndexProvider()),
          ChangeNotifierProvider(create: (_) => CustomerProvider()),
          ChangeNotifierProvider(create: (_) => CustomerImageProvider()),
          ChangeNotifierProvider(create: (_) => AmbassadorProvider()),
          ChangeNotifierProvider(create: (_) => langProvider),
          ChangeNotifierProvider(create: (_) => themeProvider),
        ],
        child: const Simettrica(),
      ),
    ),
  );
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
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, langProvider, child) {
        return MaterialApp(
          title: 'Simettrica',
          navigatorKey: Simettrica.navigatorKey,
          navigatorObservers: [routeObserver, AnalyticsService.observer],
          locale: langProvider.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          home: StreamBuilder(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasData) {
                User user = snapshot.data as User;
                if (!user.emailVerified) {
                  return const EmailVerificationPage();
                }
                return const RootPage();
              } else {
                return const LoginPage();
              }
            },
          ),
          theme: ThemeData(
            colorScheme: getColorScheme(context),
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
          darkTheme: ThemeData(
            colorScheme: getDarkColorScheme(context),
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
          themeMode: themeProvider.themeMode,
        );
      },
    );
  }
}