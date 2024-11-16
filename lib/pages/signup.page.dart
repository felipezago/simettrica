import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/pages/login.page.dart';
import 'package:simettrica/provider/user_provider.dart';
import 'package:simettrica/widgets/lang_select_dropdown.dart';
import 'package:simettrica/widgets/text_input_field.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';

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

  Locale preferredLang = Locale('pt', 'BR');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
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
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (ctx) => const LoginPage(),
        ),
      );
    }
  }

  String? validatePasswordConfirmation(String? value) {
    AppLocalizations? localization = AppLocalizations.of(context);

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
    AppLocalizations? localization = AppLocalizations.of(context);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: localization!.registration,
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LangSelectDropdown(
                onChanged: (item) => preferredLang = item!['locale'],
              ),
              const SizedBox(height: 10),
              Form(
                key: formKey,
                child: ListView(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  key: const PageStorageKey<String>("signUpForm"),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _nameController,
                        label: localization.name,
                        required: true,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _emailController,
                        label: localization.email,
                        required: true,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _passwordController,
                        label: localization.password,
                        required: true,
                        isPassword: true,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _passwordConfirmationController,
                        label: localization.confirmPassword,
                        validator: validatePasswordConfirmation,
                        isPassword: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: registerUser,
                child: Text(localization.register("")),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
