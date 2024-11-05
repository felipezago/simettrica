import 'package:flutter/material.dart';

class LanguageProvider with ChangeNotifier {
  Locale _locale =
      const Locale.fromSubtags(languageCode: 'pt', countryCode: 'br');

  Locale get locale => _locale;

  Future<void> setLocale(Locale newLocale) async {
    _locale = newLocale;

    notifyListeners();
  }
}
