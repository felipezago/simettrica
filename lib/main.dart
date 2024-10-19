import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:symface/overlaid_image.dart';
import 'package:symface/pages/login.dart';
import 'package:symface/pages/profile.dart';
import 'package:symface/provider/user_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const SymFace());
}

class SymFace extends StatelessWidget {
  const SymFace({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "SymFace",
      navigatorKey: navigatorKey,
      home: Scaffold(
        body: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => UserProvider(),
            )
          ],
          child: StreamBuilder(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (ctx, snapshot) {
              if (snapshot.connectionState == ConnectionState.active) {
                if (snapshot.hasData) {
                  return const ProfilePage();
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(snapshot.error.toString()),
                  );
                }
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              return const LoginPage();
            },
          ),
        ),
      ),
      theme: ThemeData.dark(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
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
          backgroundColor:
              WidgetStatePropertyAll(Theme.of(context).colorScheme.secondary),
          foregroundColor:
              WidgetStatePropertyAll(Theme.of(context).colorScheme.primary),
        ),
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
