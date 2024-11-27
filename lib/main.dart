import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/pages/login.page.dart';
import 'package:simettrica/pages/root.page.dart';
import 'package:simettrica/provider/customer_image_provider.dart';
import 'package:simettrica/provider/customer_provider.dart';
import 'package:simettrica/provider/language_provider.dart';
import 'package:simettrica/provider/screen_index_provider.dart';
import 'package:simettrica/provider/user_provider.dart';
import 'resources/firebase_options.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    GlobalLoaderOverlay(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => ScreenIndexProvider()),
          ChangeNotifierProvider(create: (_) => CustomerProvider()),
          ChangeNotifierProvider(create: (_) => CustomerImageProvider()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ],
        child: const Simettrica(),
      ),
    ),
  );
}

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
    return MaterialApp(
      title: "Simettrica",
      navigatorKey: Simettrica.navigatorKey,
      locale: context.watch<LanguageProvider>().locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StreamBuilder(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (ctx, snapshot) {
            if (snapshot.connectionState == ConnectionState.active) {
              if (snapshot.hasData) {
                return FutureBuilder(
                  future: context
                      .read<LanguageProvider>()
                      .loadUserPreferredLocale(snapshot.data?.uid),
                  builder: (context, localeSnapshot) {
                    if (localeSnapshot.connectionState ==
                        ConnectionState.done) {
                      return const RootPage();
                    } else {
                      return const Center(child: CircularProgressIndicator());
                    }
                  },
                );
              } else if (snapshot.hasError) {
                return Center(
                  child: Text(snapshot.error.toString()),
                );
              }
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            return const LoginPage();
          },
        ),
      ),
      theme: ThemeData.dark(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
    );
  }
}
