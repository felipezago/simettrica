import 'dart:ui' as ui;
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gal/gal.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/pages/customers_list.page.dart';
import 'package:simettrica/pages/root.page.dart';
import 'package:simettrica/provider/customer_provider.dart';
import 'package:simettrica/provider/screen_index_provider.dart';
import 'package:simettrica/services/daily_usage_service.dart';
import 'package:simettrica/widgets/connected_horizontal_lines.dart';
import 'package:simettrica/widgets/connected_vertical_lines.dart';
import 'package:simettrica/widgets/horizontal_line.dart';
import 'package:simettrica/widgets/symmetry_image_picker.dart';
import 'package:simettrica/widgets/vertical_line.dart';
import 'package:simettrica/widgets/slide_route.dart';
import 'package:simettrica/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';

enum ImageQuality {
  low(10),
  high(100);

  final int value;
  const ImageQuality(this.value);

  String getName(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);

    switch (this) {
      case ImageQuality.low:
        return localization!.low;
      case ImageQuality.high:
        return localization!.high;
    }
  }
}

class SymmetryAnalyzer extends StatefulWidget {
  final Customer? customer;

  const SymmetryAnalyzer({super.key, this.customer});

  @override
  State<SymmetryAnalyzer> createState() => _SymmetryAnalyzerState();
}

class _SymmetryAnalyzerState extends State<SymmetryAnalyzer> {
  final GlobalKey key = GlobalKey();
  final DailyUsageService dailyUsageService = DailyUsageService();

  double _rotationAngle = 0.0;
  bool freezeImage = false;
  bool toggleLinesDirection = true;
  double lineThickness = 2;

  Customer? customer;
  int? imageHeight;
  int? imageWidth;

  XFile? img;

  @override
  void initState() {
    customer = widget.customer;
    super.initState();

    disableScreenshots();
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
    imageHeight = decodedImage.height;
    imageWidth = decodedImage.width;
    if (imageWidth! > imageHeight!) {
      rotateImage();
    }
  }

  void rotateImage() {
    setState(() {
      _rotationAngle += 90.0;
      if (_rotationAngle == 360.0) {
        _rotationAngle = 0.0;
      }
    });
  }

  Future<Map<String, dynamic>?> showSaveImagePreview() async {
    final AppLocalizations? localization = AppLocalizations.of(context);

    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    final image = await boundary?.toImage();
    final byteData = await image?.toByteData(format: ui.ImageByteFormat.png);
    Uint8List? imageBytes = byteData?.buffer.asUint8List();
    bool isPremiumUser = false; //TODO: fix this
    bool saveImg = true;
    bool saveInGallery = true;
    bool saveInCloud = isPremiumUser;
    ImageQuality quality = isPremiumUser ? ImageQuality.high : ImageQuality.low;

    if (imageBytes != null && mounted) {
      return await showDialog(
        barrierColor: Colors.black.withOpacity(0.9),
        context: context,
        builder: (context) {
          return StatefulBuilder(builder: (context, setState) {
            return AlertDialog(
              title: Text(
                localization!.preview,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              content: SizedBox(
                width: 750,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Image.memory(imageBytes!, width: 200, height: 300),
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
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    if (customer != null) const SizedBox(height: 24),
                    Text(
                      localization.preferences,
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                    Row(
                      children: [
                        Checkbox(
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          value: saveImg,
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                saveImg = value;
                                if (!saveImg) {
                                  saveInCloud = false;
                                  saveInGallery = false;
                                }
                              });
                            }
                          },
                        ),
                        Text(localization.saveImg),
                      ],
                    ),
                    Visibility(
                      visible: saveImg,
                      child: Container(
                        margin: EdgeInsets.only(left: 30),
                        child: Row(
                          children: [
                            Checkbox(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              value: saveInGallery,
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => saveInGallery = value);
                                }
                              },
                            ),
                            Text(localization.phoneGallery),
                          ],
                        ),
                      ),
                    ),
                    Visibility(
                      visible: saveImg && customer != null,
                      child: Container(
                        margin: EdgeInsets.only(left: 30),
                        child: Row(
                          children: [
                            Checkbox(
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
                                Text(localization.customerGallery),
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
                    ),
                    const SizedBox(height: 10),
                    Visibility(
                      visible: saveImg,
                      child: Padding(
                        padding: EdgeInsets.only(left: 15),
                        child: Text(localization.imgQuality),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Visibility(
                      visible: saveImg,
                      child: Row(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(left: 15),
                            child: DropdownMenu<ImageQuality>(
                              enabled: isPremiumUser,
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
                              style:
                                  TextStyle(fontSize: 14, color: Colors.grey),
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
                              style:
                                  TextStyle(fontSize: 14, color: Colors.grey),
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
                                  onPressed: () {
                                    // Navegar para a tela de assinatura
                                  },
                                  child: Text(
                                    localization.findOutMore,
                                    style: TextStyle(
                                      color: Colors.blueAccent,
                                      fontSize: 14,
                                      decoration: TextDecoration.underline,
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
                          backgroundColor: Colors.deepPurple,
                        ),
                        onPressed: () async {
                          if (saveImg) {
                            if (!saveInGallery && !saveInCloud) {
                              await showError(
                                context,
                                localization.noSelectionError,
                              );
                              return;
                            }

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

                          await dailyUsageService.increaseUsage();

                          await enableScreenshots();

                          if (context.mounted) {
                            Navigator.of(context)
                              ..pop()
                              ..pop();
                          }
                        },
                        child: Text(localization.done),
                      ),
                    ),
                  ],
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

  void showSettingsMenu(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) {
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
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: Icon(toggleLinesDirection
                        ? FontAwesomeIcons.gripLinesVertical
                        : FontAwesomeIcons.gripLines),
                    title: Text(localization.reverseLines),
                    onTap: () {
                      setState(
                          () => toggleLinesDirection = !toggleLinesDirection);
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.line_weight_outlined),
                    title: lineThickness == 2
                        ? Text(localization.decreaseLines)
                        : Text(localization.increaseLines),
                    onTap: () {
                      setState(
                          () => lineThickness = lineThickness == 2 ? 1 : 2);
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> _showBackDialog() async {
    final AppLocalizations? localization = AppLocalizations.of(context);

    return await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localization!.areYouSure),
          content: Text(
            localization.goBackConfirmation,
          ),
          actions: <Widget>[
            TextButton(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelLarge,
              ),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(localization.no),
            ),
            TextButton(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelLarge,
              ),
              onPressed: backToHome,
              child: Text(localization.yes),
            ),
          ],
        );
      },
    );
  }

  void backToHome() {
    // ensure home is the current index
    context.read<ScreenIndexProvider>().updateIndex(ScreenIndex.home);
    // clear all routes and go back to home
    Navigator.of(context).pushAndRemoveUntil(
      SlideRightRoute(page: RootPage()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        await _showBackDialog();
      },
      child: Scaffold(
        appBar: getDefaultAppBar(
          ctx: context,
          title: "",
          actions: [
            Visibility(
              visible: customer == null,
              child: IconButton(
                icon: const Icon(Icons.person_add_alt),
                onPressed: chooseCustomer,
              ),
            ),
            if (customer != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  getProfilePicture(customer!),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: chooseCustomer,
                    child: Text(
                      customer!.name,
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
              ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Visibility(
              visible: img != null,
              child: Expanded(
                child: RepaintBoundary(
                  key: key,
                  child: ClipRect(
                    child: Stack(
                      children: [
                        if (img != null)
                          PhotoView.customChild(
                            minScale: PhotoViewComputedScale.covered,
                            initialScale: PhotoViewComputedScale.covered,
                            maxScale: PhotoViewComputedScale.covered * 5,
                            backgroundDecoration: const BoxDecoration(
                              color: Colors.black12,
                            ),
                            disableGestures: freezeImage,
                            enableRotation: true,
                            child: Transform.rotate(
                              angle: _rotationAngle * pi / 180,
                              child: SizedBox.expand(
                                child: FittedBox(
                                  fit: BoxFit.cover,
                                  child: Image.file(File(img!.path)),
                                ),
                              ),
                            ),
                          ),
                        if (toggleLinesDirection)
                          Stack(
                            children: [
                              ConnectedHorizontalLines(
                                thickness: lineThickness,
                              ),
                              VerticalLine(
                                position: 150,
                                thickness: lineThickness,
                              ),
                              VerticalLine(
                                position: 200,
                                thickness: lineThickness,
                              ),
                              VerticalLine(
                                position: 250,
                                thickness: lineThickness,
                              ),
                              VerticalLine(
                                position: 300,
                                color: Colors.white,
                                thickness: lineThickness,
                              ),
                            ],
                          )
                        else
                          Stack(
                            children: [
                              ConnectedVerticalLines(
                                thickness: lineThickness,
                              ),
                              HorizontalLine(
                                position: 150,
                                thickness: lineThickness,
                              ),
                              HorizontalLine(
                                position: 200,
                                thickness: lineThickness,
                              ),
                              HorizontalLine(
                                position: 250,
                                thickness: lineThickness,
                              ),
                              HorizontalLine(
                                position: 300,
                                color: Colors.white,
                                thickness: lineThickness,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: img == null,
              child: Expanded(
                child: GestureDetector(
                  onTap: () async {
                    final XFile? selectedImg =
                        await SymmetryImagePicker.showSymmetryPicker(context);

                    if (selectedImg != null) {
                      await setImage(selectedImg);
                    }
                  },
                  child: Center(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(FontAwesomeIcons.plus),
                        const SizedBox(height: 10),
                        Text(localization!.addImage),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Visibility(
              visible: img != null,
              child: Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.black.withOpacity(0.5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.tune),
                      onPressed: () => showSettingsMenu(context),
                    ),
                    IconButton(
                      icon: const Icon(Icons.rotate_90_degrees_ccw_sharp),
                      onPressed: rotateImage,
                    ),
                    IconButton(
                      icon: const Icon(FontAwesomeIcons.snowflake),
                      color: freezeImage
                          ? Colors.white
                          : Theme.of(context).colorScheme.primary,
                      onPressed: () {
                        setState(() => freezeImage = !freezeImage);
                      },
                    ),
                    IconButton(
                      icon: const Icon(FontAwesomeIcons.check),
                      onPressed: () => showSaveImagePreview(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
