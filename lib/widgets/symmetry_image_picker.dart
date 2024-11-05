import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:symface/widgets/overlaid_image.dart';

class SymmetryImagePicker extends StatelessWidget {
  SymmetryImagePicker({super.key});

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
    return CupertinoActionSheet(
      actions: [
        CupertinoActionSheetAction(
          child: const Text('Escolher da Galeria'),
          onPressed: () async {
            String? image = await getImageFromGallery();
            if (image != null && context.mounted) {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SymmetryAnalyzer(img: image),
                ),
              );
            }
          },
        ),
        CupertinoActionSheetAction(
          child: const Text('Tirar Foto'),
          onPressed: () async {
            String? image = await getImageFromCamera();
            if (image != null && context.mounted) {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SymmetryAnalyzer(img: image),
                ),
              );
            }
          },
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        child: const Text('Cancelar'),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
    );
  }

  // Função para mostrar o dialog com background transparente
  static void showSymmetryPicker(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => SymmetryImagePicker(),
    );
  }
}
