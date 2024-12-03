import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/pages/reset_password.page.dart';
import 'package:simettrica/provider/language_provider.dart';
import 'package:simettrica/provider/theme_provider.dart';
import 'package:simettrica/provider/user_provider.dart';
import 'package:simettrica/components/lang_select_dropdown.dart';
import 'package:simettrica/components/slide_route.dart';
import 'package:simettrica/components/text_input_field.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/tools/misc.dart';
import 'package:loader_overlay/loader_overlay.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmationController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  Locale preferredLang = Locale('pt', 'BR');
  bool isLogin = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }

  void loginUser() async {
    if (formKey.currentState == null) return null;
    if (!formKey.currentState!.validate()) return null;

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final ThemeProvider themeProvider =
        Provider.of<ThemeProvider>(context, listen: false);
    final LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    final loaderOverlay = context.loaderOverlay;

    loaderOverlay.show();
    String? response = await userProvider.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    loaderOverlay.hide();

    if (!mounted) return;
    if (response != null) {
      ScaffoldMessenger.of(context).showSnackBar(getErrorSnackBar(response));
    } else {
      await themeProvider.load();
      await langProvider.load();
    }
  }

  void registerUser() async {
    if (formKey.currentState == null) return null;
    if (!formKey.currentState!.validate()) return null;

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final loaderOverlay = context.loaderOverlay;

    loaderOverlay.show();
    String? response = await userProvider.register(
      email: _emailController.text,
      name: _nameController.text,
      password: _passwordController.text,
      preferredLang: preferredLang,
    );
    loaderOverlay.hide();
    if (!mounted) return;

    if (response != null) {
      ScaffoldMessenger.of(context).showSnackBar(getErrorSnackBar(response));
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

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 32,
          ),
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.secondary,
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GestureDetector(
                        onTap: themeProvider.toggle,
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Icon(
                            themeProvider.currentTheme == ThemeMode.light
                                ? Icons.dark_mode_sharp
                                : Icons.light_mode_sharp,
                            color: colorScheme.onSecondary,
                          ),
                        ),
                      ),
                      Image.network(
                        "https://github.com/ricarthlima/listin_assetws/raw/main/logo-icon.png",
                        height: 64,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          isLogin
                              ? localization!.welcomeLogin
                              : localization!.letsBegin,
                          textAlign: TextAlign.center,
                          style: textTheme.titleLarge!.copyWith(
                            color: colorScheme.onSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Visibility(
                        visible: !isLogin,
                        child: LangSelectDropdown(
                          onChanged: (item) => preferredLang = item!['locale'],
                          backgroundColor: colorScheme.secondary,
                          textColor: colorScheme.onSecondary,
                        ),
                      ),
                      Visibility(
                        visible: !isLogin,
                        child: Container(
                          margin: const EdgeInsets.only(top: 10),
                          child: DefaultTextFormField(
                            controller: _nameController,
                            label: localization.name,
                            required: !isLogin,
                            labelColor: colorScheme.onSecondary,
                            enabledBorderColor: colorScheme.onSecondary,
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        child: DefaultTextFormField(
                          controller: _emailController,
                          label: localization.email,
                          labelColor: colorScheme.onSecondary,
                          enabledBorderColor: colorScheme.onSecondary,
                          required: true,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        child: DefaultTextFormField(
                          controller: _passwordController,
                          label: localization.password,
                          inputAction: TextInputAction.done,
                          required: true,
                          isPassword: true,
                          labelColor: colorScheme.onSecondary,
                          enabledBorderColor: colorScheme.onSecondary,
                        ),
                      ),
                      Visibility(
                        visible: isLogin,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).push(
                            SlideRightRoute(
                              page: ResetPasswordPage(),
                            ),
                          ),
                          child: Text(localization.forgotMyPassword),
                        ),
                      ),
                      Visibility(
                        visible: !isLogin,
                        child: Container(
                          margin: const EdgeInsets.only(top: 10),
                          child: DefaultTextFormField(
                            controller: _passwordConfirmationController,
                            labelColor: colorScheme.onSecondary,
                            enabledBorderColor: colorScheme.onSecondary,
                            label: localization.confirmPassword,
                            validator: validatePasswordConfirmation,
                            isPassword: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: isLogin ? loginUser : registerUser,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        child: Text(
                          isLogin
                              ? localization.login
                              : localization.register(""),
                          style: textTheme.titleSmall!.copyWith(
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              localization.doesntHaveAcc,
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.onSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          GestureDetector(
                            onTap: () {
                              setState(() => isLogin = !isLogin);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                isLogin
                                    ? localization.register('pronominal')
                                    : localization.login,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
