import 'package:flutter/material.dart';

class DefaultAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DefaultAppBar({
    super.key,
    this.actions,
    this.leading,
    this.titleColor,
    this.title = "",
    this.automaticallyImplyLeading = true,
    this.backgroundColor,
  });

  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Color? titleColor;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  AppBar build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return AppBar(
      title: Text(
        title,
        style: TextStyle(color: titleColor ?? colorScheme.onSurface),
      ),
      elevation: 0,
      leading: leading,
      backgroundColor: backgroundColor ?? colorScheme.surface,
      actions: actions,
      automaticallyImplyLeading: automaticallyImplyLeading,
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(4.0),
        child: Container(color: colorScheme.primary, height: 1),
      ),
    );
  }
}
