import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/widgets/symmetry_analyzer.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SymmetryImagePicker extends StatelessWidget {
  final Customer? customer;

  SymmetryImagePicker({super.key, this.customer});

  final picker = ImagePicker();

  Future<String?> getImageFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      return base64Encode(await pickedFile.readAsBytes());
    }
    return null;
  }

  Future<String?> getImageFromCamera() async {
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      return base64Encode(await pickedFile.readAsBytes());
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations? localization = AppLocalizations.of(context);

    return CupertinoActionSheet(
      actions: [
        CupertinoActionSheetAction(
          child: Text(localization!.chooseFromGallery),
          onPressed: () async {
            String? image = await getImageFromGallery();
            if (image != null && context.mounted) {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SymmetryAnalyzer(
                    img: image,
                    customer: customer,
                  ),
                ),
              );
            }
          },
        ),
        CupertinoActionSheetAction(
          child: Text(localization.takePicture),
          onPressed: () async {
            String? image = await getImageFromCamera();
            if (image != null && context.mounted) {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SymmetryAnalyzer(
                    img: image,
                    customer: customer,
                  ),
                ),
              );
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
    );
  }

  static void showSymmetryPicker(BuildContext context, {Customer? customer}) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => SymmetryImagePicker(customer: customer),
    );
  }
}
