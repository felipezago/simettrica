import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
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
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/model/customer_image.dart';
import 'package:simettrica/features/customer/pages/customers_list_page.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:simettrica/features/user/providers/screen_index.provider.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

abstract class SymmetryAnalyzerBase<T extends StatefulWidget> extends State<T> {
  final GlobalKey key = GlobalKey();

  final double line1InitialPosition = 150;
  final double line2InitialPosition = 200;
  final double line3InitialPosition = 250;
  final double line4InitialPosition = 300;

  PhotoViewController? photoController;

  double rotationAngle = 0.0;
  bool freezeImage = false;
  bool toggleLinesDirection = true;
  double lineThickness = 2;
  Orientation? lastOrientation;

  Customer? customer;
  XFile? img;

  void initializeState(Customer? initialCustomer) {
    customer = initialCustomer;

    photoController = PhotoViewController()
      ..outputStateStream.listen((state) {
        _limitPan(state);
      });
    disableScreenshots();
  }

  disposeState() {
    photoController?.dispose();
  }

  void _limitPan(PhotoViewControllerValue state) {
    final offset = state.position;

    const double maxPanX = 100;
    const double maxPanY = 100;

    double newX = offset.dx.clamp(-maxPanX, maxPanX);
    double newY = offset.dy.clamp(-maxPanY, maxPanY);

    if (newX != offset.dx || newY != offset.dy) {
      photoController?.updateMultiple(position: Offset(newX, newY));
    }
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
    setState(() => freezeImage = !freezeImage);
  }

  void showSettingsMenu(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surface,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, innerSetState) {
          return Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localization!.settings,
                      style: textTheme.titleLarge!.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      leading: Icon(
                        toggleLinesDirection
                            ? FontAwesomeIcons.gripLinesVertical
                            : FontAwesomeIcons.gripLines,
                        color: colorScheme.onSurface,
                      ),
                      title: Text(
                        localization.reverseLines,
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          toggleLinesDirection = !toggleLinesDirection;
                        });
                        Navigator.pop(context);
                      },
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: EdgeInsets.only(left: 20),
                      child: Text(
                        localization.linesSize +
                            lineThickness.toStringAsFixed(1),
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Slider(
                      value: lineThickness,
                      activeColor: colorScheme.primary,
                      overlayColor:
                          WidgetStatePropertyAll(colorScheme.onSurface),
                      secondaryActiveColor: colorScheme.onSurface,
                      inactiveColor:
                          colorScheme.onSurface.withValues(alpha: 0.5),
                      min: 1.0,
                      max: 3.0,
                      divisions: 4,
                      label: lineThickness.toStringAsFixed(1),
                      onChanged: (newValue) {
                        innerSetState(() {
                          lineThickness = newValue;
                        });

                        setState(() {
                          lineThickness = newValue;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          );
        });
      },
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
    final CustomerInfo customerInfo = await Purchases.getCustomerInfo();
    bool isPremiumUser = !userProvider.isRegularUser || customerInfo.entitlements.active.isNotEmpty;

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
        barrierColor: Colors.black.withValues(alpha: 0.9),
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context, setState) {
            return AlertDialog(
              title: Text(
                localization!.preview,
                style: textTheme.titleMedium!.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              backgroundColor: colorScheme.surface,
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 750,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Image.memory(
                          imageBytes!,
                          width: image!.width * 0.5,
                          height: image.height * 0.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (customer != null)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            getProfilePicture(customer!, readOnly: true),
                            const SizedBox(width: 10),
                            Text(
                              customer!.name,
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      if (customer != null) const SizedBox(height: 24),
                      Text(
                        localization.downloadPreferences,
                        style: textTheme.titleMedium!.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Row(
                        children: [
                          Checkbox(
                            side: BorderSide(color: colorScheme.onSurface),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            value: saveInGallery,
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => saveInGallery = value);
                              }
                            },
                          ),
                          Text(
                            localization.phoneGallery,
                            style: textTheme.bodyMedium!.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      Visibility(
                        visible: customer != null,
                        child: Row(
                          children: [
                            Checkbox(
                              side: BorderSide(
                                color: isPremiumUser
                                    ? colorScheme.onSurface
                                    : Colors.grey,
                              ),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              value: saveInCloud,
                              onChanged: isPremiumUser
                                  ? (value) {
                                      if (value != null) {
                                        setState(() => saveInCloud = value);
                                      }
                                    }
                                  : null,
                            ),
                            Row(
                              children: [
                                Text(
                                  localization.customerGallery,
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                if (!isPremiumUser)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8.0),
                                    child: Icon(
                                      FontAwesomeIcons.lock,
                                      size: 16,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          DropdownMenu<ImageQuality>(
                            label: Text(
                              localization.imgQuality,
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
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
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            trailingIcon: Icon(
                              Icons.arrow_drop_down,
                              color: colorScheme.onSurface,
                            ),
                            enabled: isPremiumUser,
                            textStyle: textTheme.bodyMedium!.copyWith(
                              color: colorScheme.onSurface,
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
                          if (!isPremiumUser)
                            Padding(
                              padding: const EdgeInsets.only(left: 10),
                              child: Icon(
                                FontAwesomeIcons.lock,
                                size: 16,
                                color: Colors.redAccent,
                              ),
                            ),
                        ],
                      ),
                      Visibility(
                        visible: !isPremiumUser,
                        child: const SizedBox(height: 30),
                      ),
                      Visibility(
                        visible: !isPremiumUser,
                        child: RichText(
                          text: TextSpan(
                            children: [
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  child: Icon(
                                    FontAwesomeIcons.circleInfo,
                                    color: Colors.grey,
                                    size: 14,
                                  ),
                                ),
                              ),
                              TextSpan(
                                text: localization.previewInfo1,
                                style: textTheme.bodySmall!.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  child: Icon(
                                    FontAwesomeIcons.lock,
                                    size: 14,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ),
                              TextSpan(
                                text: localization.previewInfo2,
                                style: textTheme.bodySmall!.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size(0, 0),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () async {
                                      RevenueCatUI.presentPaywall(
                                          displayCloseButton: true);

                                      /*await showModalBottomSheet(
                                        useRootNavigator: true,
                                        isDismissible: true,
                                        isScrollControlled: true,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(25.0)),
                                        ),
                                        context: context,
                                        builder: (BuildContext context) {
                                          return StatefulBuilder(builder:
                                              (BuildContext context,
                                                  StateSetter setModalState) {
                                            return PaywallView(
                                              displayCloseButton: true,
                                              onDismiss: () =>
                                                  Navigator.of(context).pop(),
                                            );
                                          });
                                        },
                                      );*/
                                    },
                                    child: Text(
                                      localization.findOutMore,
                                      style: TextStyle(
                                        color: Colors.blueAccent,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            backgroundColor: colorScheme.primary,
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

                            await enableScreenshots();

                            if (context.mounted) {
                              Navigator.of(context).pop(true);
                            }
                          },
                          child: Text(
                            localization.done,
                            style: textTheme.titleSmall!.copyWith(
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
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
