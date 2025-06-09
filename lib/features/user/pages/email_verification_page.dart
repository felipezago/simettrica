import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/pages/root.page.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/services/user_service.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';
import 'package:lottie/lottie.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

class EmailVerificationPage extends StatefulWidget {
  const EmailVerificationPage({super.key});

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  final UserService _userService = UserService();
  User? get _currentUser => _userService.currentUser;
  bool get _isEmailVerified => _currentUser?.emailVerified ?? false;
  Timer? timer;
  bool checkAnimationVisible = false;
  late final AnimationController _emailController;
  late final AnimationController _checkController;
  int emailCounter = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _emailController = AnimationController(vsync: this);
    _checkController = AnimationController(vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      sendConfirmationEmail();

      // after 30 seconds start to verify
      Future.delayed(Duration(seconds: 30), () {
        timer = Timer.periodic(
          Duration(seconds: 5),
          (Timer _) => checkEmailVerified(),
        );
      });

      await context.read<UserProvider>().refreshUser();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkEmailVerified();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    _emailController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  void checkEmailVerified() {
    if (emailCounter == 5) {
      timer?.cancel();
      return;
    }

    reloadUserAndCheckVerified();

    emailCounter += 1;
  }

  reloadUserAndCheckVerified() {
    _currentUser?.reload().then((_) {
      if (_isEmailVerified && mounted) redirectUser();
    });
  }

  redirectUser() {
    timer?.cancel();
    _emailController.stop();

    setState(() => checkAnimationVisible = true);
    _checkController
      ..duration = Duration(seconds: 3)
      ..forward();

    // wait for the animation to complete before navigating
    _checkController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Navigator.pushReplacement(
          context,
          SlideRightRoute(page: RootPage()),
        );
      }
    });
  }

  void sendConfirmationEmail() {
    if (_currentUser == null) return;

    _currentUser!.sendEmailVerification();
  }

  Future<void> logOut() async {
    timer?.cancel();
    await context.read<UserProvider>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeProvider themeProvider =
        Provider.of<ThemeProvider>(context, listen: false);
    final UserProvider userProvider = context.watch<UserProvider>();

    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: colorScheme.surface,
        statusBarIconBrightness: colorScheme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: colorScheme.brightness,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(localization!.emailVerification),
        actions: [
          GestureDetector(
            onTap: themeProvider.toggle,
            child: Icon(
              themeProvider.currentTheme == ThemeMode.light
                  ? Icons.dark_mode_sharp
                  : Icons.light_mode_sharp,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () async {
              await logOut();
            },
            child: Icon(
              Icons.logout,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      backgroundColor: colorScheme.surface,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 15),
            checkAnimationVisible
                ? Lottie.asset(
                    'assets/animations/check.lottie',
                    width: 200,
                    height: 200,
                    fit: BoxFit.cover,
                    decoder: lottieDecoder,
                    controller: _checkController,
                  )
                : Lottie.asset(
                    'assets/animations/email.lottie',
                    width: 200,
                    height: 200,
                    fit: BoxFit.fill,
                    decoder: lottieDecoder,
                    controller: _emailController,
                    onLoaded: (composition) {
                      _emailController
                        ..duration = composition.duration
                        ..forward()
                        ..repeat();
                    },
                  ),
            const SizedBox(height: 10),
            Text(
              localization.helloUser(userProvider.user?.name ?? "Desconhecido"),
              textAlign: TextAlign.center,
              style:
                  textTheme.bodyLarge!.copyWith(color: colorScheme.onSurface),
            ),
            SizedBox(height: 10),
            Text(
              localization.emailVerificationDescription,
              textAlign: TextAlign.center,
              style:
                  textTheme.bodyLarge!.copyWith(color: colorScheme.onSurface),
            ),
            SizedBox(height: 10),
            Text(
              localization.emailVerificationDescription2,
              textAlign: TextAlign.center,
              style:
                  textTheme.bodySmall!.copyWith(color: colorScheme.onSurface),
            ),
            SizedBox(height: 15),
            ElevatedButton(
              onPressed: sendConfirmationEmail,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
              child: Text(
                localization.resendEmail,
                style: textTheme.bodyMedium!
                    .copyWith(color: colorScheme.onPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
