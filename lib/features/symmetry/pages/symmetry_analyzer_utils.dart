import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gal/gal.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/enums/image_quality.dart';
import 'package:simettrica/core/enums/screen_index.dart';
import 'package:simettrica/core/pages/root.page.dart';
import 'package:simettrica/core/tools/image.dart';
import 'package:simettrica/core/tools/payment.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/model/customer_image.dart';
import 'package:simettrica/data/model/symmetry_settings.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/customer/pages/customers_list_page.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_settings_modal.dart';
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

  void initializeState(Customer? initialCustomer) {
    customer = initialCustomer;

    photoController = PhotoViewController();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProvider = context.read<UserProvider>();
      await userProvider.refreshUser();
      await userProvider.checkUserPermission();

      settings = userProvider.user?.symmetrySettings ?? SymmetrySettings();

      if (!userProvider.isPremium) {
        disableScreenshots();
      }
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
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    await userProvider.checkUserPermission();
    bool isPremiumUser = userProvider.isPremium;

    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    final image = await boundary?.toImage();
    final byteData = await image?.toByteData(format: ImageByteFormat.png);
    Uint8List? imageBytes = byteData?.buffer.asUint8List();
    bool saveInGallery = true;
    bool saveInCloud = isPremiumUser;
    ImageQuality quality = isPremiumUser ? ImageQuality.high : ImageQuality.low;

    if (imageBytes != null && mounted) {
      return await showDialog(
        barrierColor: Colors.black.withValues(alpha: 0.95),
        useSafeArea: false,
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.zero,
              child: Scaffold(
                backgroundColor: colorScheme.surface,
                appBar: AppBar(
                  backgroundColor: colorScheme.surface,
                  foregroundColor: colorScheme.onSurface,
                  title: Text(
                    localization!.preview,
                    style: textTheme.titleLarge!.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  leading: IconButton(
                    icon: Icon(Icons.close, color: colorScheme.onSurface),
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                  elevation: 0,
                ),
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Enhanced image preview section
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: InteractiveViewer(
                            minScale: 0.5,
                            maxScale: 3.0,
                            child: Image.memory(
                              imageBytes!,
                              width: double.infinity,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Customer info section
                      if (customer != null)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.primaryContainer,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              getProfilePicture(customer!, readOnly: true),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  customer!.name,
                                  style: textTheme.titleMedium!.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.person,
                                color: colorScheme.primary,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      if (customer != null) const SizedBox(height: 32),
                      // Save options section
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: colorScheme.outline.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.save_alt_rounded,
                                  color: colorScheme.primary,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  localization.downloadPreferences,
                                  style: textTheme.titleMedium!.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Phone gallery option
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: saveInGallery 
                                  ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                                  : colorScheme.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: saveInGallery 
                                    ? colorScheme.primary
                                    : colorScheme.outline.withValues(alpha: 0.3),
                                  width: saveInGallery ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    side: BorderSide(color: colorScheme.primary),
                                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    value: saveInGallery,
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() => saveInGallery = value);
                                      }
                                    },
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.photo_library_outlined,
                                    color: colorScheme.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      localization.phoneGallery,
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: colorScheme.onSurface,
                                        fontWeight: saveInGallery ? FontWeight.w500 : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Customer gallery option
                            Visibility(
                              visible: customer != null,
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: saveInCloud && isPremiumUser 
                                    ? colorScheme.primaryContainer.withValues(alpha: 0.3)
                                    : colorScheme.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: saveInCloud && isPremiumUser 
                                      ? colorScheme.primary
                                      : colorScheme.outline.withValues(alpha: 0.3),
                                    width: saveInCloud && isPremiumUser ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      side: BorderSide(
                                        color: isPremiumUser
                                            ? colorScheme.primary
                                            : Colors.grey,
                                      ),
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      value: saveInCloud,
                                      onChanged: isPremiumUser
                                          ? (value) {
                                              if (value != null) {
                                                setState(() => saveInCloud = value);
                                              }
                                            }
                                          : null,
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      Icons.cloud_upload_outlined,
                                      color: isPremiumUser ? colorScheme.primary : Colors.grey,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        localization.customerGallery,
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: isPremiumUser 
                                            ? colorScheme.onSurface 
                                            : Colors.grey,
                                          fontWeight: saveInCloud && isPremiumUser 
                                            ? FontWeight.w500 
                                            : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                    if (!isPremiumUser)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.orange.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.orange, width: 1),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              FontAwesomeIcons.lock,
                                              size: 12,
                                              color: Colors.orange,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Premium',
                                              style: textTheme.bodySmall!.copyWith(
                                                color: Colors.orange,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Image quality section
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: colorScheme.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colorScheme.outline.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.high_quality_outlined,
                                        color: isPremiumUser ? colorScheme.primary : Colors.grey,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        localization.imgQuality,
                                        style: textTheme.titleSmall!.copyWith(
                                          color: isPremiumUser 
                                            ? colorScheme.onSurface 
                                            : Colors.grey,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (!isPremiumUser)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.orange.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: Colors.orange, width: 1),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                FontAwesomeIcons.lock,
                                                size: 12,
                                                color: Colors.orange,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Premium',
                                                style: textTheme.bodySmall!.copyWith(
                                                  color: Colors.orange,
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 10,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  DropdownMenu<ImageQuality>(
                                    menuStyle: MenuStyle(
                                      backgroundColor:
                                          WidgetStatePropertyAll(colorScheme.surface),
                                    ),
                                    inputDecorationTheme: InputDecorationTheme(
                                      border: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: isPremiumUser 
                                            ? colorScheme.primary 
                                            : Colors.grey,
                                        ),
                                      ),
                                    ),
                                    trailingIcon: Icon(
                                      Icons.arrow_drop_down,
                                      color: isPremiumUser 
                                        ? colorScheme.onSurface 
                                        : Colors.grey,
                                    ),
                                    enabled: isPremiumUser,
                                    textStyle: textTheme.bodyMedium!.copyWith(
                                      color: isPremiumUser 
                                        ? colorScheme.onSurface 
                                        : Colors.grey,
                                    ),
                                    initialSelection: quality,
                                    onSelected: (ImageQuality? value) {
                                      setState(() {
                                        quality = value ?? ImageQuality.low;
                                      });
                                    },
                                    dropdownMenuEntries: ImageQuality.values
                                        .map((ImageQuality imgQuality) {
                                      return DropdownMenuEntry<ImageQuality>(
                                        value: imgQuality,
                                        label: imgQuality.getName(context),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Premium upsell section  
                      if (!isPremiumUser)
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.blue.withValues(alpha: 0.1),
                                Colors.purple.withValues(alpha: 0.1),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.blue.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      FontAwesomeIcons.crown,
                                      color: Colors.orange,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Desbloqueie Recursos Premium',
                                      style: textTheme.titleMedium!.copyWith(
                                        color: colorScheme.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: Icon(
                                          FontAwesomeIcons.circleInfo,
                                          color: Colors.blue,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    TextSpan(
                                      text: localization.previewInfo1,
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                                      ),
                                    ),
                                    WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4),
                                        child: Icon(
                                          FontAwesomeIcons.lock,
                                          size: 14,
                                          color: Colors.orange,
                                        ),
                                      ),
                                    ),
                                    TextSpan(
                                      text: localization.previewInfo2,
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () async {
                                    AnalyticsService.logUserEngagement(
                                      action: 'symmetry_analyzer',
                                      category: 'monetization',
                                    );

                                    final Offering? offering = await getOffering(
                                      context: context,
                                      indicationCode: userProvider.user?.indicationCode,
                                    );

                                    final PaywallResult result =
                                        await RevenueCatUI.presentPaywall(
                                      displayCloseButton: true,
                                      offering: offering,
                                    );

                                    if (result == PaywallResult.purchased ||
                                        result == PaywallResult.restored) {
                                      await AnalyticsService.logPremiumUpgrade(
                                        source: 'symmetry_analyzer',
                                      );
                                      await userProvider.checkUserPermission();
                                      isPremiumUser = userProvider.isPremium;
                                      setState(() {});
                                    }
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(FontAwesomeIcons.crown, size: 16),
                                      const SizedBox(width: 8),
                                      Text(
                                        localization.findOutMore,
                                        style: textTheme.titleSmall!.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (!isPremiumUser) const SizedBox(height: 32),
                      // Main action button
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () async {
                            if (saveInGallery || saveInCloud) {
                              imageBytes = await compressImageFromUint8List(
                                imageBytes!,
                                quality: quality.value,
                              );
                              await saveImage(
                                imageBytes!,
                                saveInGallery: saveInGallery,
                                saveInCloud: saveInCloud,
                              );
                            }

                            if (!isPremiumUser) {
                              await enableScreenshots();
                            }

                            await AnalyticsService.logSymmetryAnalysisCompleted();

                            if (context.mounted) {
                              Navigator.of(context).pop(true);
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                localization.done,
                                style: textTheme.titleMedium!.copyWith(
                                  color: colorScheme.onPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          });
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
