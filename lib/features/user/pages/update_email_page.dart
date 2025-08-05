import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/components/text_input_field.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';

class UpdateEmailPage extends StatefulWidget {
  const UpdateEmailPage({super.key});

  @override
  State<UpdateEmailPage> createState() => _UpdateEmailPageState();
}

class _UpdateEmailPageState extends State<UpdateEmailPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    AnalyticsService.logScreenView(screenName: 'update_email_page');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void changeEmail() async {
    if (!mounted) return;
    if (formKey.currentState == null) return null;
    if (!formKey.currentState!.validate()) return null;

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final AppLocalizations? localization = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final String email = _emailController.text;
    final String password = _passwordController.text;
    final loaderOverlay = context.loaderOverlay;

    loaderOverlay.show();
    String? error = await userProvider.updateEmail(
      email: email,
      password: password,
    );
    loaderOverlay.hide();

    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return;
    }

    messenger
        .showSnackBar(getSuccessSnackBar(localization!.emailUpdateSuccess));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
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
      appBar: DefaultAppBar(backgroundColor: colorScheme.surface),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    localization!.emailUpdate,
                    style: textTheme.titleMedium!.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    localization.emailUpdateDescription1,
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    localization.emailUpdateDescription2,
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 20),
                  DefaultTextFormField(
                    controller: _emailController,
                    label: localization.insertNewEmail,
                    required: true,
                  ),
                  const SizedBox(height: 20),
                  DefaultTextFormField(
                    controller: _passwordController,
                    label: localization.insertPasswordToConfirm,
                    isPassword: true,
                    required: true,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: changeEmail,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.surface,
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          side: BorderSide(color: colorScheme.primary),
                        ),
                      ),
                      child: Text(
                        localization.update,
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.onSurface,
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
    );
  }
}
