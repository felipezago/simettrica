import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/lang_select_dropdown.dart';
import 'package:simettrica/core/components/text_input_field.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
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
  final TextEditingController _indicationController = TextEditingController();
  final TextEditingController _passwordConfirmationController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  StreamSubscription<Map>? streamSubscription;
  StreamController<String> controllerData = StreamController<String>();
  StreamController<String> controllerInitSession = StreamController<String>();

  Locale preferredLang = Locale('pt', 'BR');

  String? indicationCode;

  @override
  void initState() {
    super.initState();

    FlutterBranchSdk.validateSDKIntegration();
    listenDynamicLinks();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    streamSubscription?.cancel();
    super.dispose();
  }

  void listenDynamicLinks() async {
    streamSubscription = FlutterBranchSdk.listSession().listen((data) async {
      print('listenDynamicLinks - DeepLink Data: $data');
      controllerData.sink.add((data.toString()));

      showSnackBar(
        message: 'Link clicked: DATA - $data',
        duration: 10,
      );

      indicationCode = data['indication_code'];
      _indicationController.text = indicationCode.toString();

      if (data.containsKey('+clicked_branch_link') &&
          data['+clicked_branch_link'] == true) {
        print(
            '------------------------------------Link clicked----------------------------------------------');
        print('Title: ${data['\$og_title']}');
        print('Indication Code: ${data['indication_code']}'); // <-- Adicionado
        print(
            '------------------------------------------------------------------------------------------------');

        indicationCode = data['indication_code'];
        _indicationController.text = indicationCode.toString();

        showSnackBar(
          message:
              'Link clicked: Indication Code - ${data['indication_code'] ?? 'N/A'}',
          duration: 10,
        );
      }
    }, onError: (error) {
      print('listSession error: ${error.toString()}');
    });
  }

  void showSnackBar({required String message, int duration = 2}) {
    scaffoldMessengerKey.currentState!.removeCurrentSnackBar();
    scaffoldMessengerKey.currentState!.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: duration),
      ),
    );
  }

  void registerUser() async {
    if (formKey.currentState == null) return null;
    if (!formKey.currentState!.validate()) return null;

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final AmbassadorProvider ambasssadorProvider =
        Provider.of<AmbassadorProvider>(context, listen: false);
    final loaderOverlay = context.loaderOverlay;

    loaderOverlay.show();
    String? response = await userProvider.register(
      email: _emailController.text,
      name: _nameController.text,
      password: _passwordController.text,
      preferredLang: preferredLang,
      indicationCode: indicationCode,
    );
    await ambasssadorProvider.setupAmbassador(_emailController.text);
    await userProvider.refreshUser();
    loaderOverlay.hide();
    if (!mounted) return;

    if (response != null) {
      ScaffoldMessenger.of(context).showSnackBar(getErrorSnackBar(response));
    }

    Navigator.of(context).pop();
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
                    padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
                    child: SingleChildScrollView(
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DefaultTextFormField(
                              controller: _indicationController,
                              label: "CÓDIGO DE INDICAÇÃO",
                              labelColor: Colors.black,
                              enabledBorderColor: colorScheme.onSecondary,
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: "CÓDIGO DE INDICAÇÃO",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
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
                                onPressed: Navigator.of(context).pop,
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
