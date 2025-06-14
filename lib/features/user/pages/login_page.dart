import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/components/text_input_field.dart';
import 'package:simettrica/core/pages/root.page.dart';
import 'package:simettrica/core/tools/logger_service.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/features/user/pages/email_verification_page.dart';
import 'package:simettrica/features/user/pages/reset_password_page.dart';
import 'package:simettrica/features/user/pages/signup_page.dart';
import 'package:simettrica/features/user/providers/language.provider.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _listenIndicationCodeLink();

    // Verificar se já está logado
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthState();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _listenIndicationCodeLink() async {
    FlutterBranchSdk.listSession().listen((data) async {
      if (data.containsKey('+clicked_branch_link') &&
          data['+clicked_branch_link'] == true &&
          data.containsKey('indication_code')) {
        // store the indication code on a shared preference to retrieve it on signup.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('indicationCode', data['indication_code']);
      }
    }, onError: (error) {
      LoggerService.error('Branch error: ${error.toString()}', tag: 'ERROR');
    });
  }

  void _checkAuthState() async {
    final userProvider = context.read<UserProvider>();

    // Verificar se há usuário autenticado
    if (FirebaseAuth.instance.currentUser != null) {
      try {
        await userProvider.refreshUser();

        if (userProvider.user != null && mounted) {
          // Se o email não está verificado, ir para verificação
          if (!FirebaseAuth.instance.currentUser!.emailVerified) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => EmailVerificationPage()),
            );
            return;
          }

          final themeProvider = context.read<ThemeProvider>();
          final langProvider = context.read<LanguageProvider>();

          await themeProvider.load();
          await langProvider.load();

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => RootPage()),
            );
          }
        }
      } catch (e) {
        debugPrint("Erro ao verificar estado de autenticação: $e");
        // Se der erro, fazer logout para limpar estado inconsistente
        await userProvider.signOut();
      }
    }
  }

  void loginUser() async {
    if (formKey.currentState == null || !formKey.currentState!.validate()) {
      return;
    }

    final loaderOverlay = context.loaderOverlay;
    loaderOverlay.show();

    try {
      final userProvider = context.read<UserProvider>();
      final themeProvider = context.read<ThemeProvider>();
      final langProvider = context.read<LanguageProvider>();
      final ambProvider = context.read<AmbassadorProvider>();

      context.read<ScreenIndexProvider>().reset();

      String? response = await userProvider.login(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (response != null) {
        loaderOverlay.hide();
        ScaffoldMessenger.of(context).showSnackBar(getErrorSnackBar(response));
        return;
      }

      // Verificar se o email foi verificado
      if (!FirebaseAuth.instance.currentUser!.emailVerified) {
        loaderOverlay.hide();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => EmailVerificationPage()),
        );
        return;
      }

      await themeProvider.load();
      await langProvider.load();

      final prefs =
          await SharedPreferences.getInstance().timeout(Duration(seconds: 3));
      await prefs.remove('indicationCode');

      await ambProvider.setupAmbassador(_emailController.text);

      loaderOverlay.hide();

      // Navegar para a tela principal
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => RootPage()),
        );
      }
    } catch (e, stack) {
      loaderOverlay.hide();
      LoggerService.error("Erro durante login: $e\n$stack");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          getErrorSnackBar("Erro inesperado ao fazer login."),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final ThemeProvider themeProvider =
        Provider.of<ThemeProvider>(context, listen: false);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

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
      body: Stack(
        children: [
          Container(
            height: screenHeight,
            width: screenWidth,
            color: colorScheme.surface,
          ),
          Positioned(
            top: screenHeight * 0.100,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset("assets/logo_icon.png", height: 200),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              height: screenHeight * 0.6,
              width: screenWidth,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(80),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 12.0,
                    spreadRadius: 4.0,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 35,
                    left: 25,
                    child: Text(localization!.helloWelcome),
                  ),
                  Positioned(
                    top: 30,
                    right: 30,
                    child: GestureDetector(
                      onTap: themeProvider.toggle,
                      child: Icon(
                        themeProvider.currentTheme == ThemeMode.light
                            ? Icons.dark_mode_sharp
                            : Icons.light_mode_sharp,
                        color: Colors.black.withValues(alpha: 0.7),
                        size: 30,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                      child: SingleChildScrollView(
                        child: Form(
                          key: formKey,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DefaultTextFormField(
                                controller: _emailController,
                                label: localization.email,
                                labelColor: Colors.black,
                                enabledBorderColor: colorScheme.onSecondary,
                                required: true,
                                decoration: InputDecoration(
                                  labelText: localization.email,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              DefaultTextFormField(
                                controller: _passwordController,
                                label: localization.password,
                                inputAction: TextInputAction.done,
                                required: true,
                                isPassword: true,
                                labelColor: Colors.black,
                                enabledBorderColor: colorScheme.onSecondary,
                                decoration: InputDecoration(
                                  labelText: localization.password,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).push(
                                      SlideRightRoute(
                                        page: ResetPasswordPage(),
                                      ),
                                    ),
                                    child: Text(
                                      localization.forgotMyPassword,
                                      style: TextStyle(
                                        color:
                                            Colors.black.withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => SignupPage(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      localization.doesntHaveAcc,
                                      style: TextStyle(
                                        color:
                                            Colors.black.withValues(alpha: 0.7),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: loginUser,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    padding: const EdgeInsets.fromLTRB(
                                        20, 10, 20, 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                    ),
                                  ),
                                  child: Text(
                                    localization.login,
                                    style: textTheme.titleSmall!.copyWith(
                                      color: colorScheme.onPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
