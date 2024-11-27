import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/pages/preferences.page.dart';
import 'package:simettrica/pages/profile.page.dart';
import 'package:simettrica/provider/customer_provider.dart';
import 'package:simettrica/provider/language_provider.dart';
import 'package:simettrica/provider/screen_index_provider.dart';
import 'package:simettrica/provider/user_provider.dart';
import 'package:simettrica/widgets/slide_route.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  void openProfile() {
    Navigator.of(context).push(SlideRightRoute(page: const ProfilePage()));
  }

  void openPreferences() {
    Navigator.of(context).push(SlideRightRoute(page: const PreferencesPage()));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: localization!.settings,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                localization.account,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 10),
              ListView(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                children: [
                  GestureDetector(
                    onTap: openProfile,
                    child: Container(
                      decoration: const BoxDecoration(
                        border: Border(
                          left: BorderSide(color: Colors.grey, width: 2),
                          right: BorderSide(color: Colors.grey, width: 2),
                          top: BorderSide(color: Colors.grey, width: 2),
                        ),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(10)),
                      ),
                      child: ListTile(
                        title: Text(localization.profile),
                        trailing: const Icon(Icons.arrow_forward_ios),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: openPreferences,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey, width: 2),
                        borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(10)),
                      ),
                      child: ListTile(
                        title: Text(localization.preferences),
                        trailing: const Icon(Icons.arrow_forward_ios),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                localization.subscription,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 10),
              ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  ListTile(
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: Colors.grey, width: 2),
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    title: Text(localization.manageSubscription),
                    subtitle: Text(localization.manageSubscription),
                    trailing: const Icon(Icons.arrow_forward_ios),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                localization.support,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 10),
              ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(color: Colors.grey, width: 2),
                        right: BorderSide(color: Colors.grey, width: 2),
                        top: BorderSide(color: Colors.grey, width: 2),
                      ),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(10)),
                    ),
                    child: ListTile(
                      title: Text(localization.support),
                      trailing: const Icon(Icons.arrow_forward_ios),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey, width: 2),
                      borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(10)),
                    ),
                    child: ListTile(
                      title: Text(localization.suggestions),
                      trailing: Icon(Icons.arrow_forward_ios),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    userProvider.reset();
                    context.read<LanguageProvider>().reset();
                    context.read<CustomerProvider>().reset();
                    context.read<ScreenIndexProvider>().reset();
                    userProvider.signOut();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  child: Text(localization.logout),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
