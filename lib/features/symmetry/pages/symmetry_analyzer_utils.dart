import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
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
import 'package:simettrica/features/symmetry/components/symmetry_save_preview_screen.dart';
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
      return await Navigator.of(context).push<bool>(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => SymmetrySavePreviewScreen(
            imageBytes: imageBytes,
            customer: customer,
            isPremiumUser: isPremiumUser,
            initialSaveInGallery: saveInGallery,
            initialSaveInCloud: saveInCloud,
            initialQuality: quality,
            getProfilePicture: getProfilePicture,
            onCancel: () => Navigator.of(context).pop(false),
            onSave: (saveInGallery, saveInCloud, quality) async {
              Uint8List finalImageBytes = imageBytes;
              
              if (saveInGallery || saveInCloud) {
                finalImageBytes = await compressImageFromUint8List(
                  imageBytes,
                  quality: quality.value,
                );
                await saveImage(
                  finalImageBytes,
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
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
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
