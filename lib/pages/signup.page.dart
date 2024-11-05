import 'package:flutter/material.dart';
import 'package:symface/pages/login.page.dart';
import 'package:symface/services/auth_service.dart';
import 'package:symface/widgets/text_input_field.dart';
import 'package:symface/widgets/utils.dart';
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

    AppLocalizations? localization = AppLocalizations.of(context);

    String? response = await AuthService().registerUser(
      email: _emailController.text,
      name: _nameController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (response != null) {
      return showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(localization!.error),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text(response),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Ok'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (ctx) => const LoginPage(),
      ),
    );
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
