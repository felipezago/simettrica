import 'package:flutter/material.dart';

TextTheme getDefaultTextTheme(BuildContext context) {
  return TextTheme(
    bodyLarge: TextStyle(
      fontSize: 16,
      fontFamily: 'CenturyGothic',
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontFamily: 'CenturyGothic',
      color: Theme.of(context).colorScheme.onSurface,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontFamily: 'CenturyGothic',
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontFamily: 'CenturyGothic',
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontFamily: 'CenturyGothic',
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontFamily: 'CenturyGothic',
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    titleSmall: TextStyle(
      fontSize: 16,
      fontFamily: 'CenturyGothic',
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
  );
}
