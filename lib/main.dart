import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:symface/pages/login.page.dart';
import 'package:symface/pages/root.page.dart';
import 'package:symface/provider/customer_provider.dart';
import 'package:symface/provider/language_provider.dart';
import 'package:symface/provider/screen_index_provider.dart';
import 'package:symface/provider/user_provider.dart';
import 'resources/firebase_options.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    GlobalLoaderOverlay(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => ScreenIndexProvider()),
          ChangeNotifierProvider(create: (_) => CustomerProvider()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ],
        child: const SymFace(),
      ),
    ),
  );
}

class SymFace extends StatefulWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  const SymFace({super.key});

  @override
  State<SymFace> createState() => _SymFaceState();
}

class _SymFaceState extends State<SymFace> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "SymFace",
      navigatorKey: SymFace.navigatorKey,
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
