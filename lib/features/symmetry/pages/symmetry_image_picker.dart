import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SymmetryImagePicker extends StatelessWidget {
  final Customer? customer;

  SymmetryImagePicker({super.key, this.customer});

  final picker = ImagePicker();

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
              XFile? image =
                  await picker.pickImage(source: ImageSource.gallery);
              if (context.mounted) {
                Navigator.of(context).pop(image);
              }
            },
          ),
          CupertinoActionSheetAction(
            child: Text(localization.takePicture),
            onPressed: () async {
              XFile? image = await picker.pickImage(source: ImageSource.camera);
              if (context.mounted) {
                Navigator.of(context).pop(image);
              }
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

  static Future<dynamic> showSymmetryPicker(BuildContext context) {
    return showCupertinoModalPopup(
      context: context,
      builder: (context) => SymmetryImagePicker(),
    );
  }
}
