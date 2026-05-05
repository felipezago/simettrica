import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/enums/image_quality.dart';
import 'package:simettrica/core/enums/screen_index.dart';
import 'package:simettrica/core/pages/root.page.dart';
import 'package:simettrica/core/tools/image.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/model/customer_image.dart';
import 'package:simettrica/data/model/symmetry_settings.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/remote_config_service.dart';
import 'package:simettrica/features/customer/pages/customers_list_page.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:simettrica/features/symmetry/components/symmetry_save_preview_screen.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_settings_modal.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_success_page.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

abstract class SymmetryAnalyzerBase<T extends StatefulWidget> extends State<T> {
  final GlobalKey key = GlobalKey();

  final double line1InitialPosition = 150;
  final double line2InitialPosition = 200;
  final double line3InitialPosition = 250;
  final double line4InitialPosition = 300;

  PhotoViewController? photoController;

  SymmetrySettings settings = SymmetrySettings();
  double rotationAngle = 0.0;
  Orientation? lastOrientation;

  Customer? customer;
  XFile? img;

  bool isRewarded = false;

  void initializeState(Customer? initialCustomer) {
    customer = initialCustomer;

    photoController = PhotoViewController();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProvider = context.read<UserProvider>();
      await userProvider.refreshUser();
      await userProvider.checkUserPermission();

      settings = userProvider.user?.symmetrySettings ?? SymmetrySettings();
    });
  }

  disposeState() {
    photoController?.dispose();
  }

  Future<void> setImage(XFile image) async {
    final loaderOverlay = context.loaderOverlay;
    loaderOverlay.show();
    await preProcessImage(image);
    loaderOverlay.hide();
    setState(() => img = image);
  }

  Future<void> preProcessImage(XFile image) async {
    final decodedImage = await decodeImageFromList(await image.readAsBytes());
    if (decodedImage.width > decodedImage.height) {
      rotateImage();
    }
  }

  void rotateImage() {
    setState(() {
      rotationAngle += 90.0;
      if (rotationAngle == 360.0) {
        rotationAngle = 0.0;
      }
    });
  }

  void toggleFreezeImage() {
    setState(
      () => settings = settings.copyWith(freezeImage: !settings.freezeImage),
    );
  }

  void showSettingsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SymmetrySettingsModal(
        settings: settings,
        onApply: (newSettings) {
          setState(() => settings = newSettings);
          context.read<UserProvider>().saveSymmetrySettings(newSettings);
        },
      ),
    );
  }

  GestureDetector getProfilePicture(
    Customer customer, {
    bool readOnly = false,
  }) {
    Widget? child;
    ImageProvider? img;

    if (customer.profilePicture != null) {
      img = Image.memory(base64Decode(customer.profilePicture!)).image;
    } else {
      child = Text(
        customer.name[0],
        style: TextStyle(fontSize: 16),
      );
    }

    return GestureDetector(
      onTap: readOnly ? null : chooseCustomer,
      child: CircleAvatar(
        backgroundImage: img,
        radius: 16,
        child: child,
      ),
    );
  }

  void chooseCustomer() async {
    final selectedCustomer = await Navigator.of(context).push(
      SlideRightRoute(
        page: CustomersList(
          hasIcon: false,
          onSelectCustomer: (BuildContext ctx, Customer customer) =>
              Navigator.of(ctx).pop(customer),
        ),
      ),
    );
    setState(() => customer = selectedCustomer);
  }

  Future<bool?> showSaveImagePreview() async {
    final loaderOverlay = context.loaderOverlay;

    loaderOverlay.show();

    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    await userProvider.checkUserPermission();
    bool isPremiumUser = userProvider.isPremium;
    ImageQuality quality =
        isPremiumUser || isRewarded ? ImageQuality.high : ImageQuality.low;

    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    final image = await boundary?.toImage(
        pixelRatio: quality == ImageQuality.high ? 2.5 : 1.0);
    final byteData = await image?.toByteData(format: ImageByteFormat.png);
    Uint8List? imageBytes = byteData?.buffer.asUint8List();

    bool saveInGallery = true;
    bool saveInCloud = isPremiumUser;

    loaderOverlay.hide();

    if (imageBytes != null && mounted) {
      await showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) {
          return SymmetrySavePreviewScreen(
            imageBytes: imageBytes,
            customer: customer,
            isPremiumUser: isPremiumUser,
            hasWatchedAdForQuality: isRewarded,
            initialSaveInGallery: saveInGallery,
            initialSaveInCloud: saveInCloud,
            initialQuality: quality,
            getProfilePicture: getProfilePicture,
            onRewarded: () => isRewarded = true,
            onSave: (saveInGallery, saveInCloud, quality) async {
              Uint8List? finalImageBytes = imageBytes;

              final loaderOverlay = context.loaderOverlay;
              loaderOverlay.show();

              if (saveInGallery || saveInCloud) {
                // Apply logo watermark for free users before compression.
                final bool applyWatermark = RemoteConfigService
                        .watermarkEnabled &&
                    (!isPremiumUser || !RemoteConfigService.watermarkFreeOnly);

                if (applyWatermark) {
                  final watermarked = await applyLogoWatermark(imageBytes);
                  if (watermarked != null) {
                    finalImageBytes = watermarked;
                    await AnalyticsService.logWatermarkApplied(
                      quality: quality.name,
                      reason: 'free_user',
                    );
                  }
                }

                finalImageBytes = await processImageForSaving(
                  finalImageBytes,
                  quality: quality.value,
                );

                await saveImage(
                  finalImageBytes!,
                  saveInGallery: saveInGallery,
                  saveInCloud: saveInCloud,
                );
              }

              await AnalyticsService.logSymmetryAnalysisCompleted();

              loaderOverlay.hide();

              // Supondo que você ainda está dentro de um State com acesso a context e imageBytes
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  PageRouteBuilder(
                    transitionDuration: const Duration(milliseconds: 350),
                    pageBuilder: (_, __, ___) => SymmetrySuccessPage(
                      onBack: backToHome,
                    ),
                    transitionsBuilder: (_, anim, __, child) {
                      final curved = CurvedAnimation(
                          parent: anim, curve: Curves.easeOutCubic);
                      return FadeTransition(
                        opacity: curved,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.98, end: 1)
                              .animate(curved),
                          child: child,
                        ),
                      );
                    },
                  ),
                );
              }
            },
          );
        },
      );
    }

    return null;
  }

  Future<void> saveImage(
    Uint8List imageBytes, {
    bool saveInCloud = false,
    bool saveInGallery = true,
  }) async {
    if (saveInGallery) {
      Gal.putImageBytes(imageBytes);
    }

    if (saveInCloud) {
      final CustomerProvider customerProvider =
          Provider.of<CustomerProvider>(context, listen: false);
      if (customer != null) {
        final CustomerImage customerImg =
            CustomerImage(image: base64Encode(imageBytes));
        await customerProvider.saveImage(customer!.uid!, customerImg);
      }
    }
  }

  void backToHome() async {
    // ensure home is the current index
    context.read<ScreenIndexProvider>().updateIndex(ScreenIndex.home);
    // clear all routes and go back to home
    Navigator.of(context).pushAndRemoveUntil(
      SlideRightRoute(page: RootPage()),
      (Route<dynamic> route) => false,
    );
  }

  Future<bool?> showBackDialog() {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localization!.areYouSure),
          backgroundColor: colorScheme.surface,
          content: Text(
            localization.goBackConfirmation,
            style: textTheme.bodyMedium!.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                localization.no,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                localization.yes,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
