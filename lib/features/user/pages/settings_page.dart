import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/data/model/ambassador.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/features/ambassador/pages/ambassador_form_page.dart';
import 'package:simettrica/features/ambassador/pages/ambassador_list_page.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/features/user/components/setting_container.dart';
import 'package:simettrica/features/user/components/setting_item.dart';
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

  void openAmbassadorList() async {
    final UserProfile? user = context.read<UserProvider>().user;
    if (user?.permission == Permission.ambassador) {
      final Ambassador? amb =
          await context.read<AmbassadorProvider>().getByEmail(user!.email!);

      if (mounted) {
        Navigator.of(context).push(
          SlideRightRoute(page: AmbassadorFormPage(ambassador: amb)),
        );
      }

      return;
    }

    Navigator.of(context)
        .push(SlideRightRoute(page: const AmbassadorListPage()));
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
      appBar: DefaultAppBar(
        title: localization!.settings,
        titleColor: colorScheme.primary,
        leading: Icon(
          Icons.settings,
          color: colorScheme.primary,
          size: 24,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingContainer(
                margin: EdgeInsets.only(top: 20),
                title: localization.account,
                iconData: Icons.person_outline,
                settingItems: [
                  SettingItem(title: localization.profile, onTap: openProfile),
                  SettingItem(
                    title: localization.preferences,
                    onTap: openPreferences,
                  ),
                ],
              ),
              Visibility(
                visible: userProvider.isRegularUser,
                child: SettingContainer(
                  margin: EdgeInsets.only(top: 30),
                  title: localization.subscription,
                  iconData: Icons.credit_card_outlined,
                  settingItems: [
                    SettingItem(
                      title: localization.manageSubscription,
                      onTap: () async {
                        RevenueCatUI.presentPaywall(displayCloseButton: true);

                        /*await showModalBottomSheet(
                          useRootNavigator: true,
                          isDismissible: true,
                          isScrollControlled: true,
                          context: context,
                          builder: (BuildContext context) {
                            return StatefulBuilder(builder:
                                (BuildContext context,
                                    StateSetter setModalState) {
                              return PaywallView(
                                displayCloseButton: true,
                                onDismiss: () => Navigator.of(context).pop(),
                              );
                            });
                          },
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(25.0),
                            ),
                          ),
                        );*/
                      },
                    ),
                  ],
                ),
              ),
              Visibility(
                visible: userProvider.user?.permission == Permission.admin ||
                    userProvider.user?.permission == Permission.ambassador,
                child: SettingContainer(
                  title: localization.ambassors,
                  margin: EdgeInsets.only(top: 30),
                  iconData: FontAwesomeIcons.bullhorn,
                  iconSize: 18,
                  settingItems: [
                    SettingItem(
                        title: localization.manage, onTap: openAmbassadorList),
                  ],
                ),
              ),
              SettingContainer(
                title: localization.support,
                margin: EdgeInsets.only(top: 30),
                iconData: Icons.support_agent_outlined,
                settingItems: [
                  SettingItem(
                    title: localization.support,
                    onTap: () => sendEmail(subject: localization.support),
                  ),
                  SettingItem(
                    title: localization.suggestions,
                    onTap: () => sendEmail(subject: localization.suggestions),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (!await Purchases.isAnonymous) {
                      await Purchases.logOut();
                    }
                    await userProvider.signOut();

                    if (context.mounted) {
                      context.read<CustomerProvider>().reset();
                      context.read<AmbassadorProvider>().reset();
                    }

                    Future.delayed(Duration.zero, () {
                      if (context.mounted) {
                        context.read<ScreenIndexProvider>().reset();
                      }
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.error.withValues(alpha: 0.8),
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                      horizontal: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                        color: colorScheme.error.withValues(alpha: 0.8),
                        width: 2,
                      ),
                    ),
                  ),
                  icon: Icon(
                    Icons.logout,
                    color: colorScheme.onErrorContainer,
                  ),
                  label: Text(
                    localization.logout,
                    style: textTheme.titleMedium!.copyWith(
                      color: colorScheme.onErrorContainer,
                      fontWeight: FontWeight.bold,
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
