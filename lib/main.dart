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
import 'package:simettrica/data/services/remote_config_service.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:simettrica/features/customer/providers/customer_image.provider.dart';
import 'package:simettrica/features/tutorial/providers/tutorial_videos_provider.dart';
import 'package:simettrica/features/user/pages/email_verification_page.dart';
import 'package:simettrica/features/user/pages/login_page.dart';
import 'package:simettrica/features/user/providers/language.provider.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

import 'core/config/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await MobileAds.instance.initialize();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await RemoteConfigService.init();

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
      home: Scaffold(
        body: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (ctx, snapshot) {
            if (snapshot.connectionState == ConnectionState.active) {
              if (snapshot.hasData) {
                if (!snapshot.data!.emailVerified) {
                  return const EmailVerificationPage();
                }
                return RootPage(user: snapshot.data!);
              } else if (snapshot.hasError) {
                return Center(child: Text(snapshot.error.toString()));
              }
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            return LoginPage();
          },
        ),
      ),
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
