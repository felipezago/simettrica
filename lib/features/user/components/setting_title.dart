import 'package:flutter/material.dart';

class SettingTitle extends StatelessWidget {
  final String name;
  final IconData iconData;
  final double iconSize;

  const SettingTitle(
      {super.key,
      required this.name,
      required this.iconData,
      this.iconSize = 24});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          iconData,
          color: colorScheme.primary,
          size: iconSize,
        ),
        const SizedBox(width: 10),
        Text(
          name,
          style: textTheme.titleLarge!.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
