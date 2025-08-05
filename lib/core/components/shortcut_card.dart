import 'package:flutter/material.dart';

class ShortcutCard extends StatelessWidget {
  const ShortcutCard({
    super.key,
    this.onTap,
    this.title = "",
    this.description = "",
    this.leadingIcon = Icons.settings,
    this.isComingSoon = false,
    this.comingSoonText = "EM BREVE",
  });

  final void Function()? onTap;
  final String title;
  final String description;
  final IconData leadingIcon;
  final bool isComingSoon;
  final String comingSoonText;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: isComingSoon ? null : onTap,
      child: Container(
        decoration: BoxDecoration(
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 20.0,
              spreadRadius: 0.0001,
              offset: Offset(0, 32),
            )
          ],
          borderRadius: BorderRadius.circular(5),
        ),
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 20,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: isComingSoon
                    ? colorScheme.primary.withAlpha(150)
                    : colorScheme.primary,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    flex: 2,
                    child: Container(
                      alignment: Alignment.center,
                      child: Icon(
                        leadingIcon,
                        size: 20.0,
                        color: isComingSoon
                            ? colorScheme.onPrimary.withAlpha(150)
                            : colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: textTheme.titleMedium!.copyWith(
                            color: isComingSoon
                                ? colorScheme.onPrimary.withAlpha(150)
                                : colorScheme.onPrimary,
                          ),
                        ),
                        Text(
                          description,
                          style: textTheme.bodyMedium!.copyWith(
                            color: isComingSoon
                                ? colorScheme.onPrimary.withAlpha(150)
                                : colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Icon(
                      isComingSoon
                          ? Icons.lock_outline
                          : Icons.arrow_forward_ios,
                      size: 15.0,
                      color: isComingSoon
                          ? colorScheme.onPrimary.withAlpha(150)
                          : colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            // Banner diagonal simples no canto superior direito
            if (isComingSoon)
              Positioned(
                top: 8,
                right: -20,
                child: Transform.rotate(
                  angle: 0.785398, // 45 graus
                  child: Container(
                    width: 80,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Center(
                      child: Text(
                        comingSoonText,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall!.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 7,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
