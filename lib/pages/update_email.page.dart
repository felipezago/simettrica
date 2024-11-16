import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/provider/user_provider.dart';
import 'package:simettrica/widgets/utils.dart';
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

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void changeEmail() async {
    if (!mounted) return;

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
    AppLocalizations? localization = AppLocalizations.of(context);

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
                localization!.emailUpdate,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              const SizedBox(height: 20),
              Text(
                localization.emailUpdateDescription1,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 10),
              Text(
                localization.emailUpdateDescription2,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              Text(
                localization.insertNewEmail,
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              TextField(controller: _emailController),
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
                  onPressed: changeEmail,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  child: Text(
                    localization.update,
                    style: TextStyle(fontSize: 14),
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
