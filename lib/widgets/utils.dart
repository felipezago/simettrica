import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/main.dart';
import 'package:simettrica/provider/language_provider.dart';

enum LoadingState { initial, loading, loaded, error }

AppBar getDefaultAppBar({
  required BuildContext ctx,
  required String title,
  List<Widget>? actions,
  Widget? leading,
  bool automaticallyImplyLeading = true,
  bool hasDrawer = false,
}) {
  return AppBar(
    title: Text(title),
    elevation: 0,
    actions: actions,
    automaticallyImplyLeading: automaticallyImplyLeading,
    bottom: PreferredSize(
      preferredSize: Size.fromHeight(4.0),
      child: Container(
        color: Colors.grey,
        height: 1,
      ),
    ),
    leading: hasDrawer
        ? Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              );
            },
          )
        : null,
  );
}

InputDecoration getFormFieldInputDecorationDefault({
  required BuildContext context,
  String label = "",
  String placeholder = "",
  Widget? trailing,
}) {
  return InputDecoration(
    labelText: label,
    hintText: placeholder,
    contentPadding: const EdgeInsets.only(left: 10),
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.secondary,
      ),
    ),
    focusedBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.secondary,
      ),
    ),
    errorBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.error,
      ),
    ),
    errorStyle: TextStyle(
      color: Theme.of(context).colorScheme.error,
    ),
    labelStyle: const TextStyle(
      color: Colors.white,
      fontSize: 14,
    ),
    suffixIcon: trailing,
  );
}

Future<AppLocalizations> loadLocalization() async {
  final LanguageProvider langProvider = Provider.of<LanguageProvider>(
    Simettrica.navigatorKey.currentContext!,
    listen: false,
  );
  return await AppLocalizations.delegate.load(langProvider.locale);
}

SnackBar getErrorSnackBar(String description) {
  return SnackBar(
    showCloseIcon: true,
    closeIconColor: Colors.white,
    content: Text(
      description,
      style: const TextStyle(color: Colors.white),
    ),
    backgroundColor: Colors.redAccent,
  );
}

SnackBar getSuccessSnackBar(String description) {
  return SnackBar(
    showCloseIcon: true,
    closeIconColor: Colors.white,
    content: Text(
      description,
      style: const TextStyle(color: Colors.white),
    ),
    backgroundColor: Colors.green,
  );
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
    "locale": const Locale.fromSubtags(languageCode: 'pt', countryCode: 'BR'),
    "name": "Português (BR)",
    "flag": countryCodeToEmoji("br")
  },
];

String countryCodeToEmoji(String countryCode) {
  // Converte o código de país para maiúsculas
  final code = countryCode.toUpperCase();
  // Calcula o emoji somando a base U+1F1E6 com o código ASCII de cada letra
  return String.fromCharCode(code.codeUnitAt(0) + 0x1F1E6 - 0x41) +
      String.fromCharCode(code.codeUnitAt(1) + 0x1F1E6 - 0x41);
}

Locale getSystemLang() {
  return getLocaleFromStr(Platform.localeName);
}

Locale getLocaleFromStr(String locale) {
  final List<String> nameSplitted = locale.split('_');
  if (nameSplitted.length == 1) {
    return Locale(nameSplitted[0]);
  }

  return Locale.fromSubtags(
    languageCode: nameSplitted[0],
    countryCode: nameSplitted[1],
  );
}
