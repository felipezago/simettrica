import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/pages/signup.page.dart';
import 'package:simettrica/provider/user_provider.dart';
import 'package:simettrica/widgets/text_input_field.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:loader_overlay/loader_overlay.dart';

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
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void loginUser() async {
    if (formKey.currentState == null) return null;
    if (!formKey.currentState!.validate()) return null;

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final loaderOverlay = context.loaderOverlay;

    loaderOverlay.show();
    String? response = await userProvider.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    loaderOverlay.hide();

    if (response != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(getErrorSnackBar(response));
    }
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations? localization = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              /*const Image(
                image: AssetImage("assets/logo.png"),
                width: 200,
                height: 200,
              ),*/
              const SizedBox(height: 24),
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
                        controller: _emailController,
                        label: localization!.email,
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
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: loginUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                child: Text(localization.login),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(localization.doesntHaveAcc),
                  ),
                  const SizedBox(width: 5),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => const SignupPage(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        localization.register('pronominal'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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
    );
  }
}
