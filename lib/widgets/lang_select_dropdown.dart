import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/provider/language_provider.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LangSelectDropdown extends StatelessWidget {
  final void Function(Map<String, dynamic>?)? onChanged;

  const LangSelectDropdown({super.key, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    return DropdownSearch<Map<String, dynamic>>(
      items: (filter, t) => availableLanguages,
      dropdownBuilder: (context, item) => item == null
          ? Container()
          : ListTile(
              leading: Text(item['flag']),
              title: Text(item['name']),
            ),
      compareFn: (item, selectedItem) =>
          item['locale'] == selectedItem['locale'],
      itemAsString: (item) => "${item['flag']} \t ${item['name']}",
      onChanged: onChanged,
      selectedItem: availableLanguages.firstWhere(
        (item) => item['locale'] == langProvider.locale,
        orElse: () => availableLanguages[0],
      ),
      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(
          labelText: localization!.selectLang,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
