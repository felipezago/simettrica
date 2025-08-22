import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:photo_view/photo_view.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/enums/line_direction.dart';
import 'package:simettrica/core/tools/image.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_analyzer.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_image_picker.dart';
import 'package:simettrica/features/symmetry/widgets/connected_horizontal_lines.dart';
import 'package:simettrica/features/symmetry/widgets/connected_vertical_lines.dart';
import 'package:simettrica/features/symmetry/widgets/horizontal_line.dart';
import 'package:simettrica/features/symmetry/widgets/vertical_line.dart';
import 'package:simettrica/features/tutorial/pages/tutorial_welcome_screen.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

import 'symmetry_analyzer_utils.dart';

enum SymmetryAction {
  settings,
  rotate,
  tutorial,
}

mixin SymmetryAnalyzerUI on SymmetryAnalyzerBase<SymmetryAnalyzer> {
  PreferredSizeWidget buildAppBar(
    BuildContext context,
    Customer? customer,
    VoidCallback chooseCustomer,
  ) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return DefaultAppBar(
      backgroundColor: colorScheme.surface,
      actions: [
        Visibility(
          visible: img != null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (customer == null)
                IconButton(
                  icon: Icon(
                    Icons.person_add_alt,
                    color: colorScheme.onSurface,
                    size: 26,
                  ),
                  onPressed: chooseCustomer,
                )
              else
                GestureDetector(
                  onTap: chooseCustomer,
                  child: getProfilePicture(customer),
                ),
              const SizedBox(width: 10),
              buildMenu(context),
              const SizedBox(width: 10),
            ],
          ),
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
          await enableScreenshots();
          if (img != null) {
            await AnalyticsService.logSymmetryAnalysisCompleted();
          }
          backToHome();
        }
      },
      child: OrientationBuilder(
        builder: (context, orientation) {
          if (img != null && orientation != lastOrientation) {
            lastOrientation = orientation;
          }

          return orientation == Orientation.landscape
              ? Row(children: buildUI(context))
              : Column(children: buildUI(context));
        },
      ),
    );
  }

  List<Widget> buildUI(BuildContext context) {
    return [
      if (img == null) Expanded(child: buildAddImageButton(context)),
      if (img != null) Expanded(child: buildImageWithLines(context)),
    ];
  }

  Widget buildMenu(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 55,
      color: colorScheme.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              minScale: 0.1,
              enablePanAlways: true,
              initialScale: PhotoViewComputedScale.covered,
              maxScale: PhotoViewComputedScale.covered * 3,
              backgroundDecoration: const BoxDecoration(color: Colors.black12),
              disableGestures: settings.freezeImage,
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
            if (settings.showLines)
              if (settings.lineDirection == LineDirection.vertical)
                Stack(
                  children: [
                    ConnectedHorizontalLines(thickness: settings.lineThickness),
                    VerticalLine(
                      position: line1InitialPosition,
                      thickness: settings.lineThickness,
                    ),
                    VerticalLine(
                      position: line2InitialPosition,
                      thickness: settings.lineThickness,
                    ),
                    VerticalLine(
                      position: line3InitialPosition,
                      thickness: settings.lineThickness,
                    ),
                    VerticalLine(
                      position: line4InitialPosition,
                      color: Colors.white,
                      thickness: settings.lineThickness,
                    ),
                  ],
                )
              else
                Stack(
                  children: [
                    ConnectedVerticalLines(thickness: settings.lineThickness),
                    HorizontalLine(
                      position: line1InitialPosition,
                      thickness: settings.lineThickness,
                    ),
                    HorizontalLine(
                      position: line2InitialPosition,
                      thickness: settings.lineThickness,
                    ),
                    HorizontalLine(
                      position: line3InitialPosition,
                      thickness: settings.lineThickness,
                    ),
                    HorizontalLine(
                      position: line4InitialPosition,
                      color: Colors.white,
                      thickness: settings.lineThickness,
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
          await AnalyticsService.logSymmetryAnalysisStarted();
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
        icon: const Icon(FontAwesomeIcons.snowflake, size: 20),
        color:
            settings.freezeImage ? colorScheme.primary : colorScheme.onSurface,
        onPressed: toggleFreezeImage,
      ),
      PopupMenuButton<SymmetryAction>(
        tooltip: "Mais opções",
        color: colorScheme.surface,
        padding: EdgeInsets.zero,
        iconColor: colorScheme.onSurface,
        icon: const Icon(Icons.more_vert_rounded),
        onSelected: (action) {
          switch (action) {
            case SymmetryAction.settings:
              showSettingsMenu(context);
              break;
            case SymmetryAction.rotate:
              rotateImage();
              break;
            case SymmetryAction.tutorial:
              _openTutorial();
              break;
          }
        },
        itemBuilder: (ctx) => [
          PopupMenuItem(
            value: SymmetryAction.settings,
            child: _MenuItemRow(
              icon: FontAwesomeIcons.sliders,
              label: "Configurações",
            ),
          ),
          PopupMenuItem(
            value: SymmetryAction.rotate,
            child: _MenuItemRow(
              icon: FontAwesomeIcons.rotateRight,
              label: "Rotacionar",
            ),
          ),
          PopupMenuItem(
            value: SymmetryAction.tutorial,
            child: _MenuItemRow(
              icon: FontAwesomeIcons.graduationCap,
              label: "Tutorial",
            ),
          ),
        ],
      ),
      FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        icon: const Icon(Icons.check_rounded),
        label: const Text("Finalizar"),
        onPressed: () async {
          final bool shouldPop = await showSaveImagePreview() ?? false;
          if (shouldPop && context.mounted) {
            if (img != null) {
              await AnalyticsService.logSymmetryAnalysisCompleted();
            }
            backToHome();
          }
        },
      ),
    ];
  }

  void _openTutorial() {
    Navigator.of(context).push(
      SlideRightRoute(
        page: TutorialWelcomeScreen(onComplete: Navigator.pop),
      ),
    );
  }
}

class _MenuItemRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MenuItemRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium!.copyWith(color: colorScheme.onSurface),
          ),
        ),
      ],
    );
  }
}
