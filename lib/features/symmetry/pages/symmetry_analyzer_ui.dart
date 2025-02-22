import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_analyzer.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_image_picker.dart';
import 'package:simettrica/features/symmetry/widgets/connected_horizontal_lines.dart';
import 'package:simettrica/features/symmetry/widgets/connected_vertical_lines.dart';
import 'package:simettrica/features/symmetry/widgets/horizontal_line.dart';
import 'package:simettrica/features/symmetry/widgets/vertical_line.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'symmetry_analyzer_utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

mixin SymmetryAnalyzerUI on SymmetryAnalyzerBase<SymmetryAnalyzer> {
  DefaultAppBar buildAppBar(
      BuildContext context, Customer? customer, VoidCallback chooseCustomer) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return DefaultAppBar(
      actions: [
        Visibility(
          visible: customer == null,
          child: IconButton(
            icon: Icon(Icons.person_add_alt, color: colorScheme.onSurface),
            onPressed: chooseCustomer,
          ),
        ),
        if (customer != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              getProfilePicture(customer),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: chooseCustomer,
                child: Text(
                  customer.name,
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
      ],
    );
  }

  Widget buildBody(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;

        final bool shouldPop = await showBackDialog() ?? false;
        if (shouldPop) {
          backToHome();
        }
      },
      child: OrientationBuilder(
        builder: (context, orientation) {
          if (img != null && orientation != lastOrientation) {
            lastOrientation = orientation;
          }

          return orientation == Orientation.landscape
              ? buildLandscapeUI(context)
              : buildPortraitUI(context);
        },
      ),
    );
  }

  Widget buildLandscapeUI(BuildContext context) {
    return Row(
      children: [
        if (img == null) Expanded(child: buildAddImageButton(context)),
        if (img != null) buildSideMenu(context),
        if (img != null) Expanded(child: buildImageWithLines(context)),
      ],
    );
  }

  Widget buildPortraitUI(BuildContext context) {
    return Column(
      children: [
        if (img == null) Expanded(child: buildAddImageButton(context)),
        if (img != null) Expanded(child: buildImageWithLines(context)),
        if (img != null) buildBottomMenu(context),
      ],
    );
  }

  Widget buildSideMenu(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 50,
      color: colorScheme.surface,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: buildMenuItems(context),
      ),
    );
  }

  Widget buildBottomMenu(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 55,
      color: colorScheme.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: buildMenuItems(context),
      ),
    );
  }

  Widget buildImageWithLines(BuildContext context) {
    return RepaintBoundary(
      key: key,
      child: ClipRect(
        child: Stack(
          children: [
            PhotoView.customChild(
              controller: photoController,
              minScale: 0.5,
              enablePanAlways: true,
              initialScale: PhotoViewComputedScale.covered,
              maxScale: PhotoViewComputedScale.covered * 3,
              backgroundDecoration: const BoxDecoration(color: Colors.black12),
              disableGestures: freezeImage,
              enableRotation: true,
              basePosition: Alignment.center,
              child: Transform.rotate(
                angle: rotationAngle * pi / 180,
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
                  ConnectedHorizontalLines(thickness: lineThickness),
                  VerticalLine(
                    position: line1InitialPosition,
                    thickness: lineThickness,
                  ),
                  VerticalLine(
                    position: line2InitialPosition,
                    thickness: lineThickness,
                  ),
                  VerticalLine(
                    position: line3InitialPosition,
                    thickness: lineThickness,
                  ),
                  VerticalLine(
                    position: line4InitialPosition,
                    color: Colors.white,
                    thickness: lineThickness,
                  ),
                ],
              )
            else
              Stack(
                children: [
                  ConnectedVerticalLines(thickness: lineThickness),
                  HorizontalLine(
                    position: line1InitialPosition,
                    thickness: lineThickness,
                  ),
                  HorizontalLine(
                    position: line2InitialPosition,
                    thickness: lineThickness,
                  ),
                  HorizontalLine(
                    position: line3InitialPosition,
                    thickness: lineThickness,
                  ),
                  HorizontalLine(
                    position: line4InitialPosition,
                    color: Colors.white,
                    thickness: lineThickness,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget buildAddImageButton(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final UserProvider userProvider = context.read<UserProvider>();
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () async {
        final XFile? selectedImg =
            await SymmetryImagePicker.showSymmetryPicker(context);

        if (selectedImg != null) {
          await setImage(selectedImg);
          await userProvider.updateQty(1);
        }
      },
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              FontAwesomeIcons.plus,
              color: colorScheme.onSurface,
            ),
            const SizedBox(height: 10),
            Text(
              localization!.addImage,
              style: textTheme.bodyMedium!.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> buildMenuItems(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return [
      IconButton(
        icon: const Icon(Icons.tune),
        color: colorScheme.onSurface,
        onPressed: () => showSettingsMenu(context),
      ),
      IconButton(
        icon: const Icon(Icons.rotate_90_degrees_ccw_sharp),
        color: colorScheme.onSurface,
        onPressed: rotateImage,
      ),
      IconButton(
        icon: const Icon(FontAwesomeIcons.snowflake),
        color: freezeImage ? colorScheme.primary : colorScheme.onSurface,
        onPressed: toggleFreezeImage,
      ),
      IconButton(
        icon: const Icon(FontAwesomeIcons.check),
        color: colorScheme.onSurface,
        onPressed: () async {
          final bool shouldPop = await showSaveImagePreview() ?? false;
          if (shouldPop && context.mounted) {
            backToHome();
          }
        },
      ),
    ];
  }
}
