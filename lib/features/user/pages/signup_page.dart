import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simettrica/core/components/lang_select_dropdown.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/components/text_input_field.dart';
import 'package:simettrica/core/pages/root.page.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/guest_auto_signin_suppression_store.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/features/user/pages/login_page.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmationController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  Locale preferredLang = Locale('pt', 'BR');

  @override
  void initState() {
    super.initState();
    AnalyticsService.logScreenView(screenName: 'signup_page');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }

  void registerUser() async {
    if (formKey.currentState == null || !formKey.currentState!.validate()) {
      return;
    }

    final UserProvider userProvider = context.read<UserProvider>();
    final AmbassadorProvider ambassadorProvider =
        context.read<AmbassadorProvider>();
    final loaderOverlay = context.loaderOverlay;

    loaderOverlay.show();

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? indicationCode = prefs.getString('indicationCode');

      String? response = await userProvider.register(
        email: _emailController.text,
        name: _nameController.text,
        password: _passwordController.text,
        preferredLang: preferredLang,
        indicationCode: indicationCode,
      );

      if (response != null) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(getErrorSnackBar(response));
        }
        return;
      }

      // Verificar se o usuário foi realmente criado
      await userProvider.refreshUser();
      if (userProvider.user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(getErrorSnackBar(
              "Falha ao carregar dados do usuário após registro."));
        }
        return;
      }

      // Setup do ambassador com tratamento de erro
      try {
        await ambassadorProvider.setupAmbassador(_emailController.text);
      } catch (e) {
        // Log do erro mas não falha o registro
        debugPrint("Erro ao configurar ambassador: $e");
      }

      await prefs.remove('indicationCode');
      // Promotion succeeded — allow auto guest sign-in on future fresh opens.
      await GuestAutoSigninSuppressionStore().clear();
      if (mounted) {
        context.read<ScreenIndexProvider>().reset();
        Navigator.of(context)
            .pushReplacement(SlideRightRoute(page: RootPage()));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            getErrorSnackBar("Erro inesperado durante o registro."));
      }
    } finally {
      loaderOverlay.hide();
    }
  }

  String? validatePasswordConfirmation(String? value) {
    final AppLocalizations? localization = AppLocalizations.of(context);

    if (value == null || value.isEmpty) {
      return localization!.requiredField;
    }

    if (value != _passwordController.text) {
      return localization!.passwordDontMatch;
    }

    return null;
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
            top: screenHeight * 0.05,
            left: 0,
            right: 0,
            child: Center(
              child: Image.asset("assets/logo_icon.png", height: 150),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              height: screenHeight * 0.75,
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
                    top: 30,
                    left: 20,
                    child: GestureDetector(
                      onTap: Navigator.of(context).pop,
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.black.withValues(alpha: 0.7),
                        size: 30,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 30,
                    right: 40,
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 75, 20, 20),
                    child: SingleChildScrollView(
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 15),
                            LangSelectDropdown(
                              onChanged: (item) =>
                                  preferredLang = item!['locale'],
                              backgroundColor: Colors.white,
                              textColor: Colors.black,
                            ),
                            const SizedBox(height: 15),
                            DefaultTextFormField(
                              controller: _nameController,
                              label: localization!.name,
                              labelColor: Colors.black,
                              enabledBorderColor: colorScheme.onSecondary,
                              required: true,
                              decoration: InputDecoration(
                                labelText: localization.name,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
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
                            const SizedBox(height: 15),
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
                            const SizedBox(height: 15),
                            DefaultTextFormField(
                              controller: _passwordConfirmationController,
                              label: localization.confirmPassword,
                              inputAction: TextInputAction.done,
                              required: true,
                              isPassword: true,
                              labelColor: Colors.black,
                              enabledBorderColor: colorScheme.onSecondary,
                              validator: validatePasswordConfirmation,
                              decoration: InputDecoration(
                                labelText: localization.confirmPassword,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            const SizedBox(height: 25),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: registerUser,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 10, 20, 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                ),
                                child: Text(
                                  localization.register(''),
                                  style: textTheme.titleSmall!.copyWith(
                                    color: colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).pushReplacement(
                                      SlideRightRoute(page: const LoginPage()));
                                },
                                child: Text(
                                  localization.alreadyHaveAcc,
                                  style: TextStyle(
                                    color: Colors.black.withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                            ),
                          ],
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
