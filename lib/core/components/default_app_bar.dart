import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DefaultAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DefaultAppBar({
    super.key,
    this.actions,
    this.leading,
    this.titleColor,
    this.title = "",
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
    this.statusBarBrightness,
  });

  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Color? titleColor;
  final Color? backgroundColor;
  final Brightness? statusBarBrightness;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  AppBar build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final brightness = statusBarBrightness ?? colorScheme.brightness;

    return AppBar(
      title: Text(
        title,
        style: TextStyle(color: titleColor ?? colorScheme.primary),
      ),
      elevation: 0,
      leading: leading,
      backgroundColor: backgroundColor,
      surfaceTintColor: backgroundColor,
      foregroundColor: colorScheme.primary,
      actions: actions,
      automaticallyImplyLeading: automaticallyImplyLeading,
      /*systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: backgroundColor,
        statusBarIconBrightness:
            brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: brightness,
      ),*/
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(4.0),
        child: Container(color: colorScheme.primary, height: 1),
      ),
    );
  }
}
