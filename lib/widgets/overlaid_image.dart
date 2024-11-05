import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gal/gal.dart';
import 'package:photo_view/photo_view.dart';
import 'package:symface/widgets/connected_overlay_lines.dart';
import 'package:symface/widgets/overlay_line.dart';
import 'package:symface/widgets/utils.dart';

class SymmetryAnalyzer extends StatefulWidget {
  final String img;

  const SymmetryAnalyzer({super.key, required this.img});

  @override
  State<SymmetryAnalyzer> createState() => _SymmetryAnalyzerState();
}

class _SymmetryAnalyzerState extends State<SymmetryAnalyzer> {
  final key = GlobalKey();
  double _rotationAngle = 0.0;
  bool freezeImage = false;

  void rotateImage() {
    setState(() {
      _rotationAngle += 90.0;
      if (_rotationAngle == 360.0) {
        _rotationAngle = 0.0;
      }
    });
  }

  void saveImage() async {
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    final image = await boundary?.toImage();
    final byteData = await image?.toByteData(format: ImageByteFormat.png);
    final imageBytes = byteData?.buffer.asUint8List();
    if (imageBytes != null && key.currentContext != null && mounted) {
      Gal.putImageBytes(imageBytes);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: getDefaultAppBar(ctx: context, title: "Editor"),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: RepaintBoundary(
              key: key,
              child: ClipRect(
                child: Stack(
                  children: [
                    PhotoView.customChild(
                      minScale: PhotoViewComputedScale.covered,
                      maxScale: PhotoViewComputedScale.covered * 3,
                      disableGestures: freezeImage,
                      enableRotation: true,
                      child: Transform.rotate(
                        angle: _rotationAngle * pi / 180,
                        child: Image.memory(base64Decode(widget.img)),
                      ),
                    ),
                    const ConnectedOverlayLines(),
                    const OverlayLine(position: 150),
                    const OverlayLine(position: 200),
                    const OverlayLine(position: 250),
                    const OverlayLine(position: 300, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.black.withOpacity(0.5), // Cor de fundo opcional
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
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
                    setState(() {
                      freezeImage = !freezeImage;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(FontAwesomeIcons.floppyDisk),
                  onPressed: saveImage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
