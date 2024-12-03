import 'package:flutter/material.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/pages/symmetry_analyzer.page.dart';
import 'package:simettrica/components/slide_route.dart';
import 'package:iconsax/iconsax.dart';
import 'package:simettrica/tools/ads.dart';

enum LoadingState { initial, loading, loaded, error }

InputDecoration getFormFieldInputDecorationDefault({
  required BuildContext context,
  String label = "",
  String placeholder = "",
  Widget? trailing,
  Color? labelColor,
  Color? focusedBorderColor,
  Color? enabledBorderColor,
}) {
  final ColorScheme colorScheme = Theme.of(context).colorScheme;
  labelColor ??= colorScheme.onSurface;
  focusedBorderColor ??= colorScheme.primary;
  enabledBorderColor ??= colorScheme.secondary;

  return InputDecoration(
    labelText: label,
    hintText: placeholder,
    contentPadding: const EdgeInsets.only(left: 10),
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: enabledBorderColor),
    ),
    focusedBorder:
        UnderlineInputBorder(borderSide: BorderSide(color: focusedBorderColor)),
    errorBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: colorScheme.error),
    ),
    errorStyle: TextStyle(color: colorScheme.onError),
    labelStyle: TextStyle(color: labelColor, fontSize: 14),
    suffixIcon: trailing,
  );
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

Future<void> showError(BuildContext context, String description) async {
  final AppLocalizations? localization = AppLocalizations.of(context);
  final TextTheme textTheme = Theme.of(context).textTheme;
  final ColorScheme colorScheme = Theme.of(context).colorScheme;

  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(localization!.error),
        content: Text(
          description,
          style: textTheme.bodyMedium!.copyWith(
            color: colorScheme.onSurface,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localization.ok),
          ),
        ],
      );
    },
  );
}

Future<void> showLimitExceededDialog(
  BuildContext context, {
  bool isRewarded = false,
  required VoidCallback onRewarded,
}) async {
  final AppLocalizations? localization = AppLocalizations.of(context);
  final TextTheme textTheme = Theme.of(context).textTheme;
  final ColorScheme colorScheme = Theme.of(context).colorScheme;

  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(localization!.ops),
        content: Text(
          localization.limitExceededMsg +
              (!isRewarded ? localization.watchVideoMsg : ""),
          style: textTheme.bodyMedium!.copyWith(
            color: colorScheme.onSurface,
          ),
        ),
        actions: <Widget>[
          if (!isRewarded)
            ElevatedButton.icon(
              onPressed: () async {
                await loadAndShowRewardedAd(
                  context,
                  onRewarded: onRewarded,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.surface,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                  side: BorderSide(color: colorScheme.primary),
                ),
              ),
              label: Text(
                localization.watchVideo,
                style: TextStyle(color: Colors.green),
              ),
              icon: Icon(
                Iconsax.video,
                color: Colors.green,
              ),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              localization.cancel,
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ),
        ],
      );
    },
  );
}

void sendEmail({required String subject, String? body}) async {
  final Email email = Email(
    body: body ?? "",
    subject: subject,
    recipients: ['felipezago.dev@gmail.com'],
    isHTML: false,
  );

  await FlutterEmailSender.send(email);
}

void navigateToSymmetry(BuildContext context, {Customer? customer}) {
  Navigator.of(context).push(
    SlideRightRoute(
      page: SymmetryAnalyzer(customer: customer),
    ),
  );
}

ColorScheme getDefaultColorScheme() {
  return ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFD4AF37),
    surface: Color(0xFFFFEBDC),
    secondary: Colors.black,
    error: Colors.redAccent,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: Colors.black,
    onError: Colors.white,
  );
}

TextTheme getDefaultTextTheme(BuildContext context) {
  return TextTheme(
    bodyLarge: TextStyle(
      fontSize: 16,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      color: Theme.of(context).colorScheme.onSurface,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
    titleSmall: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
  );
}
