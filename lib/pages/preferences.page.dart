import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symface/provider/language_provider.dart';
import 'package:symface/widgets/utils.dart';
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

  updatePreferences(LanguageProvider provider) {
    if (newLocale != null && newLocale != provider.locale) {
      provider.setLocale(newLocale!);
    }
    Navigator.of(context).pop();
  }

  final List<Map<String, dynamic>> availableLanguages = [
    {
      "locale": const Locale("en"),
      "name": "English",
      "flag": countryCodeToEmoji("USA")
    },
    {
      "locale": const Locale("pt"),
      "name": "Português (PT)",
      "flag": countryCodeToEmoji("pt")
    },
    {
      "locale": const Locale.fromSubtags(languageCode: 'pt', countryCode: 'br'),
      "name": "Português (BR)",
      "flag": countryCodeToEmoji("br")
    },
  ];

  @override
  Widget build(BuildContext context) {
    AppLocalizations? localization = AppLocalizations.of(context);
    LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: localization!.preferences,
        actions: [
          Visibility(
            visible: hasChangedPreferences(langProvider),
            child: GestureDetector(
              onTap: () => updatePreferences(langProvider),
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
              DropdownSearch<Map<String, dynamic>>(
                items: (filter, t) => availableLanguages,
                dropdownBuilder: _customDropDown,
                compareFn: (item, selectedItem) =>
                    item['locale'] == selectedItem['locale'],
                itemAsString: (item) => "${item['flag']} \t ${item['name']}",
                onChanged: (item) {
                  setState(() => newLocale = item?['locale']);
                },
                selectedItem: availableLanguages.firstWhere(
                  (item) => item['locale'] == langProvider.locale,
                  orElse: () => availableLanguages[0],
                ),
                decoratorProps: DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: localization.selectLang,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customDropDown(BuildContext context, Map<String, dynamic>? item) {
    if (item == null) return Container();

    return ListTile(
      leading: Text(item['flag']),
      title: Text(item['name']),
    );
  }
}
