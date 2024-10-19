import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gal/gal.dart';
import 'package:photo_view/photo_view.dart';
import 'package:symface/connected_overlay_lines.dart';
import 'package:symface/overlay_line.dart';
import 'package:symface/widgets/utils.dart';

class OverlaidImage extends StatefulWidget {
  final String img;

  const OverlaidImage({super.key, required this.img});

  @override
  OverlaidImageState createState() => OverlaidImageState();
}

class OverlaidImageState extends State<OverlaidImage> {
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
    if (imageBytes != null && key.currentContext != null) {
      Gal.putImageBytes(imageBytes);
      return showDialog(
          context: key.currentContext!,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Sucesso'),
              content: const Text('Foto salva com sucesso.'),
              actions: <Widget>[
                ElevatedButton(
                  child: const Text('Ok'),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ],
            );
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: getDefaultAppBar(ctx: context, title: "Editor"),
      body: Column(
        children: [
          Expanded(
            child: RepaintBoundary(
              key: key,
              child: Stack(
                children: [
                  PhotoView.customChild(
                    minScale: PhotoViewComputedScale.contained,
                    maxScale: PhotoViewComputedScale.covered * 3,
                    disableGestures: freezeImage,
                    enableRotation: true,
                    child: Transform.rotate(
                      angle: _rotationAngle * pi / 180,
                      child: Image.memory(base64Decode(widget.img)),
                    ),
                  ),
                  const ConnectedOverlayLines(),
                  const OverlayLine(position: 100),
                  const OverlayLine(position: 150),
                  const OverlayLine(position: 200),
                  const OverlayLine(position: 250, color: Colors.white),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Theme.of(context).colorScheme.secondary,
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
                      ? Theme.of(context).colorScheme.primary
                      : Colors.white,
                  onPressed: () {
                    setState(() {
                      freezeImage = !freezeImage;
                    });
                  },
                ),
                IconButton(
                  icon: const Icon(FontAwesomeIcons.download),
                  onPressed: saveImage,
                ),
                IconButton(
                  icon: const Icon(FontAwesomeIcons.rightFromBracket),
                  onPressed: () {
                    setState(() {
                      Navigator.of(context).pop();
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
