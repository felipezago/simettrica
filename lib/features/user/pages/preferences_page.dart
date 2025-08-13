import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/user/providers/language.provider.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:simettrica/core/components/lang_select_dropdown.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PreferencesPage extends StatefulWidget {
  const PreferencesPage({super.key});

  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  Locale? newLocale;
  ThemeMode? mode;

  @override
  void initState() {
    super.initState();

    loadUserMode();
    AnalyticsService.logScreenView(screenName: 'preferences_page');
  }

  loadUserMode() {
    mode = context.read<ThemeProvider>().currentTheme;
  }

  bool hasChangedPreferences() {
    return hasChangedLang() || hasChangedMode();
  }

  bool hasChangedLang() {
    final Locale userLocale = context.read<LanguageProvider>().locale;
    return (newLocale != null && newLocale != userLocale);
  }

  bool hasChangedMode() {
    final ThemeMode userMode = context.read<ThemeProvider>().currentTheme;
    return (mode != null && mode != userMode);
  }

  Future<void> updatePreferences() async {
    final loaderOverlay = context.loaderOverlay;

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final ThemeProvider themeProvider =
        Provider.of<ThemeProvider>(context, listen: false);

    loaderOverlay.show();

    if (userProvider.user != null && hasChangedLang()) {
      await langProvider.setLocale(newLocale!, userId: userProvider.user?.uid);
    }

    if (hasChangedMode()) {
      await themeProvider.setThemeMode(mode!, userId: userProvider.user?.uid);
    }

    loaderOverlay.hide();

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Icon getThemeIcon(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    switch (mode) {
      case ThemeMode.dark:
        return Icon(Icons.dark_mode_sharp, color: colorScheme.primary);
      case ThemeMode.light:
        return Icon(Icons.light_mode_sharp, color: colorScheme.primary);
      default:
        return Icon(Icons.settings, color: colorScheme.primary);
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
        title: localization!.preferences,
        actions: [
          Visibility(
            visible: hasChangedPreferences(),
            child: GestureDetector(
              onTap: updatePreferences,
              child: Icon(Icons.check, color: colorScheme.onSurface),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LangSelectDropdown(
                onChanged: (item) {
                  setState(() => newLocale = item?['locale']);
                },
              ),
              const SizedBox(height: 30),
              DropdownMenu<ThemeMode>(
                menuStyle: MenuStyle(
                  backgroundColor: WidgetStatePropertyAll(colorScheme.surface),
                ),
                inputDecorationTheme: InputDecorationTheme(
                  border: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                trailingIcon: Icon(
                  Icons.arrow_drop_down,
                  color: colorScheme.onSurface,
                ),
                leadingIcon: getThemeIcon(context),
                width: double.infinity,
                initialSelection: mode,
                onSelected: (ThemeMode? value) {
                  setState(() => mode = value!);
                },
                textStyle: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSurface,
                ),
                label: Text(
                  localization.chooseTheme,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                dropdownMenuEntries: ThemeMode.values
                    .map<DropdownMenuEntry<ThemeMode>>((ThemeMode value) {
                  String label;
                  switch (value) {
                    case ThemeMode.dark:
                      label = localization.dark;
                    case ThemeMode.light:
                      label = localization.light;
                    default:
                      label = localization.system;
                  }
                  return DropdownMenuEntry<ThemeMode>(
                    value: value,
                    label: label,
                  );
                }).toList(),
              )
            ],
          ),
        ),
      ),
    );
  }
}
