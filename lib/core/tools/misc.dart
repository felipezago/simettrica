import 'dart:io';

import 'package:collection/collection.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/services/ad_service.dart';
import 'package:simettrica/data/services/tutorial_service.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_analyzer.dart';
import 'package:simettrica/features/tutorial/pages/tutorial_welcome_screen.dart';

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
    errorStyle: TextStyle(color: colorScheme.error),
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
        backgroundColor: colorScheme.surface,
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
        backgroundColor: colorScheme.surface,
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
                final bool rewarded = await AdService().showRewardedAd(
                  context,
                  placement: 'usage_limit_dialog',
                  onRewarded: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                    onRewarded();
                  },
                );

                if (!rewarded && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    getErrorSnackBar(localization.errorLoadingAd),
                  );
                }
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
    recipients: ['contato@omnisoftware.online'],
    isHTML: false,
  );

  await FlutterEmailSender.send(email);
}

Future<void> navigateToSymmetry(
  BuildContext context, {
  Customer? customer,
}) async {
  // Check if tutorial should be shown first
  final hasTutorialBeenSeen = await TutorialService.hasTutorialBeenSeen();
  if (!context.mounted) return;

  if (hasTutorialBeenSeen) {
    _goToSymmetry(context, customer: customer);
  } else {
    Navigator.of(context).push(
      SlideRightRoute(
        page: TutorialWelcomeScreen(
          customer: customer,
          onComplete: (ctx) => _goToSymmetry(ctx, customer: customer),
        ),
      ),
    );
  }
}

void _goToSymmetry(BuildContext context, {Customer? customer}) {
  Navigator.of(context).push(
    SlideRightRoute(
      page: SymmetryAnalyzer(customer: customer),
    ),
  );
}

Future<String?> getDeviceId() async {
  final deviceInfo = DeviceInfoPlugin();
  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.id;
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    return iosInfo.identifierForVendor;
  }
  return null;
}

Future<String?> getDeviceName() async {
  final deviceInfo = DeviceInfoPlugin();
  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.device;
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    return iosInfo.name;
  }
  return null;
}

Future<LottieComposition?> lottieDecoder(List<int> bytes) {
  return LottieComposition.decodeZip(bytes, filePicker: (files) {
    return files.firstWhereOrNull(
        (f) => f.name.startsWith('animations/') && f.name.endsWith('.json'));
  });
}
