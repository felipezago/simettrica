import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/features/user/pages/preferences_page.dart';
import 'package:simettrica/features/user/pages/profile_page.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/tools/misc.dart';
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
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: DefaultAppBar(title: localization!.settings),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                localization.account,
                style: textTheme.titleMedium!.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              ListView(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                children: [
                  GestureDetector(
                    onTap: openProfile,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left:
                              BorderSide(color: colorScheme.primary, width: 2),
                          right:
                              BorderSide(color: colorScheme.primary, width: 2),
                          top: BorderSide(color: colorScheme.primary, width: 2),
                        ),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(10)),
                      ),
                      child: ListTile(
                        title: Text(localization.profile),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: openPreferences,
                    child: Container(
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: colorScheme.primary, width: 2),
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(10),
                        ),
                      ),
                      child: ListTile(
                        title: Text(localization.preferences),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                localization.subscription,
                style: textTheme.titleMedium!.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  GestureDetector(
                    onTap: () async {
                      await showModalBottomSheet(
                        useRootNavigator: true,
                        isDismissible: true,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(25.0)),
                        ),
                        context: context,
                        builder: (BuildContext context) {
                          return StatefulBuilder(builder: (BuildContext context,
                              StateSetter setModalState) {
                            return PaywallView(
                              displayCloseButton: true,
                              onDismiss: () => Navigator.of(context).pop(),
                            );
                          });
                        },
                      );
                    },
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: colorScheme.primary, width: 2),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      title: Text(localization.manageSubscription),
                      subtitle: Text(
                        localization.manageSubscription,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Text(
                localization.support,
                style: textTheme.titleMedium!.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              ListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  GestureDetector(
                    onTap: () => sendEmail(subject: localization.support),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left:
                              BorderSide(color: colorScheme.primary, width: 2),
                          right:
                              BorderSide(color: colorScheme.primary, width: 2),
                          top: BorderSide(color: colorScheme.primary, width: 2),
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(10),
                        ),
                      ),
                      child: ListTile(
                        title: Text(localization.support),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => sendEmail(subject: localization.suggestions),
                    child: Container(
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: colorScheme.primary, width: 2),
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(10),
                        ),
                      ),
                      child: ListTile(
                        title: Text(localization.suggestions),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    await Purchases.logOut();
                    await userProvider.signOut();

                    if (context.mounted) {
                      context.read<CustomerProvider>().reset();
                      context.read<ScreenIndexProvider>().reset();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.surface,
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      side: BorderSide(color: colorScheme.primary),
                    ),
                  ),
                  child: Text(
                    localization.logout,
                    style: textTheme.titleSmall!.copyWith(
                      color: colorScheme.onSurface,
                    ),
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
