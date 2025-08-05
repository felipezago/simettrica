import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/user/pages/login_page.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

class ConfirmDeleteUserPage extends StatefulWidget {
  const ConfirmDeleteUserPage({super.key});

  @override
  State<ConfirmDeleteUserPage> createState() => _ConfirmDeleteUserPageState();
}

class _ConfirmDeleteUserPageState extends State<ConfirmDeleteUserPage> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    AnalyticsService.logScreenView(screenName: 'confirm_delete_user_page');
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void deleteProfile() async {
    if (!mounted || _isDeleting) return;

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final AppLocalizations? localization = AppLocalizations.of(context);
    final String password = _passwordController.text;

    if (password.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(getErrorSnackBar(localization!.informPasswordError));
      return;
    }

    setState(() => _isDeleting = true);

    final loaderOverlay = context.loaderOverlay;
    loaderOverlay.show();

    try {
      String? error = await userProvider.deleteCurrentUser(password: password);

      if (!mounted) return;

      loaderOverlay.hide();

      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(getErrorSnackBar(error));
        setState(() => _isDeleting = false);
        return;
      }

      Navigator.of(context)
          .pushReplacement(SlideRightRoute(page: const LoginPage()));

      ScaffoldMessenger.of(context)
          .showSnackBar(getSuccessSnackBar(localization!.accountDeleted));
    } catch (e) {
      if (mounted) {
        loaderOverlay.hide();
        ScaffoldMessenger.of(context).showSnackBar(
            getErrorSnackBar("Erro inesperado ao deletar conta."));
        setState(() => _isDeleting = false);
      }
    }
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
      appBar: DefaultAppBar(
        backgroundColor: colorScheme.surface,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  localization!.deletingAccount,
                  style: textTheme.titleMedium!.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  localization.deleteAccountDescription,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  localization.insertPasswordToConfirm,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  enabled: !_isDeleting,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isDeleting ? null : deleteProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    child: _isDeleting
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: colorScheme.onError,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            localization.delete,
                            style: textTheme.titleSmall!.copyWith(
                              color: colorScheme.onError,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
