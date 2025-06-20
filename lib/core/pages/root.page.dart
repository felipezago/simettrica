import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:simettrica/core/enums/screen_index.dart';

import 'package:simettrica/features/customer/pages/customers_list_page.dart';
import 'package:simettrica/core/pages/home.page.dart';
import 'package:simettrica/features/user/pages/settings_page.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';

import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RootPage extends StatefulWidget {
  final User? user;

  const RootPage({this.user, super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  List<Widget> get allPages => <Widget>[
        HomePage(user: widget.user),
        const CustomersList(),
        const SettingsPage(),
      ];
  late final List<GlobalKey<NavigatorState>> navigatorKeys;

  ScreenIndex selectedIndex = ScreenIndex.home;

  @override
  void initState() {
    super.initState();

    navigatorKeys = List<GlobalKey<NavigatorState>>.generate(
      allPages.length,
      (int index) => GlobalKey(),
    ).toList();
  }

  List<BottomNavigationBarItem> getNavigationItems(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);

    return <BottomNavigationBarItem>[
      BottomNavigationBarItem(
        icon: const Icon(Iconsax.home),
        label: localization!.home,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Iconsax.profile_2user),
        label: localization.customers,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Iconsax.setting_2),
        label: localization.settings,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ScreenIndexProvider screenIndexProvider =
        Provider.of<ScreenIndexProvider>(context);
    final colorScheme = Theme.of(context).colorScheme;

    selectedIndex = screenIndexProvider.currentIndex;

    return NavigatorPopHandler(
      onPopWithResult: (_) {
        final NavigatorState navigator =
            navigatorKeys[selectedIndex.value].currentState!;
        navigator.pop();
      },
      child: Scaffold(
        backgroundColor: selectedIndex == ScreenIndex.home
            ? colorScheme.primary
            : colorScheme.surface,
        extendBody: true,
        extendBodyBehindAppBar: true,
        body: SafeArea(
          child: allPages[selectedIndex.value],
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          elevation: 0,
          items: getNavigationItems(context),
          currentIndex: selectedIndex.value,
          onTap: (int index) async {
            screenIndexProvider.updateIndex(ScreenIndex.byIndex(index));
          },
          type: BottomNavigationBarType.fixed,
          unselectedItemColor: Theme.of(context).colorScheme.onPrimary,
          selectedItemColor: Theme.of(context).colorScheme.onPrimary,
          selectedFontSize: 16,
        ),
      ),
    );
  }
}
