import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/features/user/providers/theme.provider.dart';

class SettingItem extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Function()? onTap;

  const SettingItem(
      {super.key, required this.title, this.onTap, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final ThemeProvider themeProvider = Provider.of<ThemeProvider>(context);
    bool isDarkMode = themeProvider.currentTheme == ThemeMode.dark;
    if (themeProvider.currentTheme == ThemeMode.system) {
      isDarkMode =
        MediaQuery.of(context).platformBrightness == Brightness.dark;
    }

    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.white.withValues(alpha: 0.2)
                : Colors.black.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onTap,
        child: ListTile(
          title: Text(title),
          subtitle: subtitle != null
              ? Text(
                  subtitle!,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSurface,
                  ),
                )
              : null,
          trailing: Icon(
            Icons.arrow_forward_ios,
            color: colorScheme.primary,
          ),
        ),
      ),
    );
  }
}