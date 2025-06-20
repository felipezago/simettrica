import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/features/symmetry/components/camera_with_grid_screen.dart';

class SymmetryImagePicker extends StatefulWidget {
  final Customer? customer;

  const SymmetryImagePicker({super.key, this.customer});

  @override
  State<SymmetryImagePicker> createState() => _SymmetryImagePickerState();

  static Future<dynamic> showSymmetryPicker(BuildContext context) {
    return showCupertinoModalPopup(
      context: context,
      builder: (context) => SymmetryImagePicker(),
    );
  }
}

class _SymmetryImagePickerState extends State<SymmetryImagePicker> {
  bool showGrid = true;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return CupertinoTheme(
      data: CupertinoThemeData(
        primaryColor: colorScheme.onSurface,
        brightness: colorScheme.brightness,
      ),
      child: CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            child: Text(localization!.chooseFromGallery),
            onPressed: () async {
              final picker = ImagePicker();
              XFile? image =
                  await picker.pickImage(source: ImageSource.gallery);
              if (context.mounted) {
                Navigator.of(context).pop(image);
              }
            },
          ),
          CupertinoActionSheetAction(
            child: Text(localization.takePicture),
            onPressed: () {
              Navigator.of(context)
                  .push(
                MaterialPageRoute(
                  builder: (context) => CameraWithGridScreen(
                    customer: widget.customer,
                  ),
                ),
              )
                  .then((result) {
                if (result != null && context.mounted) {
                  Navigator.of(context).pop(result);
                }
              });
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: Text(localization.cancel),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
