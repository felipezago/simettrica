import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/pages/login.page.dart';
import 'package:simettrica/provider/user_provider.dart';
import 'package:simettrica/widgets/slide_route.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';

class ConfirmDeleteUserPage extends StatefulWidget {
  const ConfirmDeleteUserPage({super.key});

  @override
  State<ConfirmDeleteUserPage> createState() => _ConfirmDeleteUserPageState();
}

class _ConfirmDeleteUserPageState extends State<ConfirmDeleteUserPage> {
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void deleteProfile() async {
    if (!mounted) return;

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final AppLocalizations? localization = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final String password = _passwordController.text;
    final loaderOverlay = context.loaderOverlay;

    if (password.isEmpty) {
      messenger
          .showSnackBar(getErrorSnackBar(localization!.informPasswordError));
      return;
    }

    loaderOverlay.show();
    String? error = await userProvider.deleteCurrentUser(password: password);
    loaderOverlay.hide();

    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return;
    }

    navigator.pushReplacement(SlideRightRoute(page: LoginPage()));
    messenger.showSnackBar(getSuccessSnackBar(localization!.accountDeleted));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: "",
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                localization!.deletingAccount,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              const SizedBox(height: 20),
              Text(
                localization.deleteAccountDescription,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              Text(
                localization.insertPasswordToConfirm,
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              TextField(
                controller: _passwordController,
                obscureText: true,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: deleteProfile,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    backgroundColor: Colors.red,
                  ),
                  child: Text(
                    localization.delete,
                    style: TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
