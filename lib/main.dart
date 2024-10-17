import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:symface/overlaid_image.dart';

void main() {
  runApp(const SymFace());
}

class SymFace extends StatelessWidget {
  const SymFace({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          toolbarTextStyle: Theme.of(context).textTheme.bodyMedium,
          titleTextStyle: Theme.of(context).textTheme.titleLarge,
          title: const Text("SymFace"),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Color(0xFFA5C4D4),
        ),
        body: const SelectImage(),
      ),
      theme: ThemeData(
        primaryColor: const Color(0xFF2C3E50),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF2C3E50),
          secondary: const Color(0xFFA5C4D4),
        ),
        scaffoldBackgroundColor: const Color(0xFF2C3E50),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.black),
          titleLarge: TextStyle(color: Color(0xFF2C3E50)),
        ),
      ),
    );
  }
}

class SelectImage extends StatefulWidget {
  const SelectImage({super.key});

  @override
  State<SelectImage> createState() => _SelectImageState();
}

class _SelectImageState extends State<SelectImage> {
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

  void showOptions() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Escolher da Galeria'),
            onPressed: () async {
              String? image = await getImageFromGallery();
              if (image != null && context.mounted) {
                Navigator.of(context).pop(); // Fecha o modal
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OverlaidImage(img: image),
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
                Navigator.of(context).pop(); // Fecha o modal
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OverlaidImage(img: image),
                  ),
                );
              }
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancelar'),
          onPressed: () {
            Navigator.of(context).pop(); // Fecha o modal
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        style: ButtonStyle(
            backgroundColor: MaterialStatePropertyAll(
                Theme.of(context).colorScheme.secondary),
            foregroundColor: MaterialStatePropertyAll(
                Theme.of(context).colorScheme.primary)),
        icon: const Icon(Icons.camera_alt),
        label: Text(
          "Selecione uma Foto",
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        onPressed: showOptions,
      ),
    );
  }
}
