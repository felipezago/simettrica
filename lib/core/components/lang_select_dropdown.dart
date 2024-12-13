import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/tools/locale.dart';
import 'package:simettrica/features/user/providers/language.provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LangSelectDropdown extends StatelessWidget {
  final void Function(Map<String, dynamic>?)? onChanged;
  final Color? textColor;
  final Color? backgroundColor;

  const LangSelectDropdown({
    super.key,
    this.onChanged,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final LanguageProvider langProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    Color? txtColor = textColor ?? colorScheme.onSurface;
    Color? bgColor = backgroundColor ?? colorScheme.surface;

    return DropdownSearch<Map<String, dynamic>>(
      items: (filter, t) => availableLanguages,
      dropdownBuilder: (context, item) => item == null
          ? Container()
          : ListTile(
              leading: Text(item['flag']),
              title: Text(
                item['name'],
                style: textTheme.bodyMedium!.copyWith(color: txtColor),
              ),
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
          labelStyle: textTheme.bodyMedium!.copyWith(
            color: txtColor,
          ),
          hintStyle: textTheme.bodyMedium!.copyWith(
            color: txtColor,
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: colorScheme.primary,
              width: 1.5,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: colorScheme.primary,
              width: 2.0,
            ),
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: colorScheme.primary,
              width: 1.5,
            ),
          ),
        ),
      ),
      popupProps: PopupProps.menu(
        menuProps: MenuProps(
          color: txtColor,
          backgroundColor: bgColor,
        ),
        itemBuilder: (context, item, isDisabled, isSelected) {
          return ListTile(
            leading: Text(
              item['flag'],
              style: textTheme.bodyMedium!.copyWith(
                color: txtColor,
              ),
            ),
            title: Text(
              item['name'],
              style: textTheme.bodyMedium!.copyWith(
                color: txtColor,
              ),
            ),
          );
        },
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          style: textTheme.bodyMedium!.copyWith(
            color: txtColor,
          ),
          decoration: InputDecoration(
            labelText: localization.search,
            labelStyle: textTheme.bodySmall!.copyWith(
              color: txtColor,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: txtColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
