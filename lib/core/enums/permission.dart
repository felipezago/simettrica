import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

enum Permission {
  regular(0),
  ambassador(1),
  admin(2);

  final int value;
  const Permission(this.value);

  String getName(BuildContext context) {
    final AppLocalizations localization = AppLocalizations.of(context)!;

    switch (this) {
      case Permission.regular:
        return localization.regular;
      case Permission.ambassador:
        return localization.ambassor;
      case Permission.admin:
        return localization.admin;
    }
  }
}
