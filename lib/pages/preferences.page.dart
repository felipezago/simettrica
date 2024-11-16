import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/provider/language_provider.dart';
import 'package:simettrica/provider/user_provider.dart';
import 'package:simettrica/widgets/lang_select_dropdown.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PreferencesPage extends StatefulWidget {
  const PreferencesPage({super.key});

  @override
  State<PreferencesPage> createState() => _PreferencesPageState();
}

class _PreferencesPageState extends State<PreferencesPage> {
  Locale? newLocale;

  bool hasChangedPreferences(LanguageProvider provider) {
    return (newLocale != null && newLocale != provider.locale);
  }

  updatePreferences() {
    final LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);

    if (userProvider.user != null &&
        newLocale != null &&
        newLocale != langProvider.locale) {
      userProvider
          .update(userProvider.user!.copyWith(preferredLang: newLocale!));
      langProvider.setLocale(newLocale!);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: localization!.preferences,
        actions: [
          Visibility(
            visible: hasChangedPreferences(langProvider),
            child: GestureDetector(
              onTap: updatePreferences,
              child: const Icon(Icons.check),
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
            ],
          ),
        ),
      ),
    );
  }
}
