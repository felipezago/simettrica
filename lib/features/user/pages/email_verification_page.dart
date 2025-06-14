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
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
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
  bool _isInitializing = true;
  bool isCheckingEmail = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _emailController = AnimationController(vsync: this);
    _checkController = AnimationController(vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initializeEmailVerification();
    });
  }

  Future<void> _initializeEmailVerification() async {
    try {
      // Primeiro enviar o email de confirmação
      await sendConfirmationEmail();

      // Aguardar um pouco antes de tentar atualizar os dados do usuário
      await Future.delayed(Duration(seconds: 2));

      // Tentar atualizar os dados do usuário com tratamento de erro
      try {
        final userProvider = context.read<UserProvider>();

        // Verificar se o usuário ainda existe antes de tentar atualizar
        if (_currentUser != null) {
          await userProvider.refreshUser();
        }
      } catch (e) {
        debugPrint("Erro ao atualizar dados do usuário: $e");
        // Não bloquear o fluxo se der erro aqui
      }

      // Marcar inicialização como completa
      if (mounted) {
        setState(() => _isInitializing = false);
      }

      // Após 30 segundos, começar a verificar periodicamente
      Future.delayed(Duration(seconds: 30), () {
        if (mounted && !_isEmailVerified) {
          timer = Timer.periodic(
            Duration(seconds: 5),
            (Timer _) => checkEmailVerified(),
          );
        }
      });
    } catch (e) {
      debugPrint("Erro na inicialização da verificação de email: $e");
      if (mounted) {
        setState(() => _isInitializing = false);
      }
    }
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
    if (emailCounter >= 5) {
      timer?.cancel();

      setState(() {
        isCheckingEmail = false;
      });
      return;
    }

    reloadUserAndCheckVerified();
    emailCounter += 1;
  }

  void reloadUserAndCheckVerified() async {
    try {
      if (_currentUser == null) return;

      await _currentUser?.reload();

      if (_isEmailVerified && mounted) {
        // Atualizar os dados do usuário após verificação
        try {
          await context.read<UserProvider>().refreshUser();
        } catch (e) {
          debugPrint("Erro ao atualizar dados após verificação: $e");
        }
        redirectUser();
      }
    } catch (e) {
      debugPrint("Erro ao recarregar usuário: $e");
    }
  }

  void redirectUser() {
    timer?.cancel();
    _emailController.stop();

    context.read<ScreenIndexProvider>().reset();

    setState(() => checkAnimationVisible = true);
    _checkController
      ..duration = Duration(seconds: 3)
      ..forward();

    _checkController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        Navigator.pushReplacement(
          context,
          SlideRightRoute(page: RootPage()),
        );
      }
    });
  }

  Future<void> sendConfirmationEmail() async {
    if (_currentUser == null) return;

    try {
      await _currentUser!.sendEmailVerification();
    } catch (e) {
      debugPrint("Erro ao enviar email de verificação: $e");
    }
  }

  Future<void> logOut() async {
    try {
      timer?.cancel();
      await context.read<UserProvider>().signOut();

      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint("Erro ao fazer logout: $e");
      // Forçar navegação para login mesmo com erro
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    }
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
      body: _isInitializing
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    "Carregando...",
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            )
          : Padding(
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
                    localization
                        .helloUser(userProvider.user?.name ?? "Usuário"),
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    localization.emailVerificationDescription,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    localization.emailVerificationDescription2,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.onSurface,
                    ),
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
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  if (!isCheckingEmail)
                    ElevatedButton(
                      onPressed: reloadUserAndCheckVerified,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: Text(
                        "Checar Manualmente",
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
