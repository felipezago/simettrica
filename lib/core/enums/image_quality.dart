import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

enum ImageQuality {
  low(10),
  high(100);

  final int value;
  const ImageQuality(this.value);

  String getName(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);

    switch (this) {
      case ImageQuality.low:
        return localization!.low;
      case ImageQuality.high:
        return localization!.high;
    }
  }
}
