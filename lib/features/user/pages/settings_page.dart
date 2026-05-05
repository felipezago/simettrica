import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/core/tools/payment.dart';
import 'package:simettrica/data/model/ambassador.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/ambassador/pages/ambassador_form_page.dart';
import 'package:simettrica/features/ambassador/pages/ambassador_list_page.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:simettrica/features/user/components/setting_container.dart';
import 'package:simettrica/features/user/components/setting_item.dart';
import 'package:simettrica/features/user/pages/email_verification_page.dart';
import 'package:simettrica/features/user/pages/login_page.dart';
import 'package:simettrica/features/user/pages/preferences_page.dart';
import 'package:simettrica/features/user/pages/profile_page.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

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
      // Embaixadoras devem ter email verificado para acessar o painel.
      final currentUser = context.read<UserProvider>();
      if (!(currentUser.emailVerified)) {
        if (mounted) {
          Navigator.of(context)
              .push(SlideRightRoute(page: const EmailVerificationPage()));
        }
        return;
      }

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
          child: Consumer<UserProvider>(
            builder: (context, userProvider, child) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SettingContainer(
                  margin: EdgeInsets.only(top: 20),
                  title: localization.account,
                  iconData: Icons.person_outline,
                  settingItems: [
                    SettingItem(
                        title: localization.profile, onTap: openProfile),
                    SettingItem(
                      title: localization.preferences,
                      onTap: openPreferences,
                    ),
                  ],
                ),
                Visibility(
                  visible: !userProvider.isPremium,
                  child: SettingContainer(
                    margin: EdgeInsets.only(top: 30),
                    title: localization.subscription,
                    iconData: Icons.credit_card_outlined,
                    settingItems: [
                      SettingItem(
                        title: localization.manageSubscription,
                        onTap: () async {
                          AnalyticsService.logUserEngagement(
                            action: 'settings',
                            category: 'monetization',
                          );

                          final Offering? offering = await getOffering(
                            context: context,
                            indicationCode: userProvider.user?.indicationCode,
                          );

                          final PaywallResult result =
                              await RevenueCatUI.presentPaywall(
                            displayCloseButton: true,
                            offering: offering,
                          );

                          await AnalyticsService.logPaywallResult(
                            source: 'settings',
                            result: result.name,
                          );

                          if (result == PaywallResult.purchased ||
                              result == PaywallResult.restored) {
                            await AnalyticsService.logPremiumUpgrade(
                              source: 'settings',
                            );
                            await userProvider.checkUserPermission();
                          }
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
                          title: localization.manage,
                          onTap: openAmbassadorList),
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
                // Anonymous users: show Sign-in CTA.
                // Authenticated users: show Logout (returns to anonymous).
                if (userProvider.isAnonymous) ...[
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
                      onPressed: () {
                        Navigator.of(context)
                            .push(SlideRightRoute(page: LoginPage()));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 9,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: Icon(
                        Icons.login,
                        color: Colors.white,
                      ),
                      label: Text(
                        localization.login,
                        style: textTheme.titleMedium!.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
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
                        if (context.mounted) {
                          context.read<CustomerProvider>().reset();
                          context.read<AmbassadorProvider>().reset();
                        }

                        await userProvider.signOut();
                        // AuthGate detects null user and re-signs in anonymously.
                        // Just pop back to root; routing is handled by AuthGate.
                        if (context.mounted) {
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).popUntil((route) => route.isFirst);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            colorScheme.error.withValues(alpha: 0.8),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
