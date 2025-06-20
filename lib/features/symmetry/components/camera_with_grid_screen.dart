import 'package:camerawesome/camerawesome_plugin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:simettrica/core/components/grid_painter.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/features/symmetry/components/photo_preview_screen.dart';

class CameraWithGridScreen extends StatefulWidget {
  final Customer? customer;

  const CameraWithGridScreen({super.key, this.customer});

  @override
  State<CameraWithGridScreen> createState() => _CameraWithGridScreenState();
}

class _CameraWithGridScreenState extends State<CameraWithGridScreen> {
  bool showGrid = true;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      body: CameraAwesomeBuilder.awesome(
        saveConfig: SaveConfig.photo(),
        sensorConfig: SensorConfig.single(
          sensor: Sensor.position(SensorPosition.back),
          aspectRatio: CameraAspectRatios.ratio_4_3,
        ),
        enablePhysicalButton: true,
        theme: AwesomeTheme(
          bottomActionsBackgroundColor: colorScheme.primary.withAlpha(50),
          buttonTheme: AwesomeButtonTheme(
            backgroundColor: colorScheme.primary.withValues(alpha: 0.5),
            foregroundColor: colorScheme.onPrimary,
          ),
        ),
        topActionsBuilder: (state) {
          return Container(
            color: colorScheme.primary.withAlpha(50),
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AwesomeFlashButton(state: state),
                if (state is PhotoCameraState)
                  AwesomeAspectRatioButton(state: state),
                IconButton(
                  onPressed: () => setState(() => showGrid = !showGrid),
                  icon: Icon(
                    showGrid ? Icons.grid_on : Icons.grid_off,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
          );
        },
        middleContentBuilder: (state) {
          return showGrid
              ? IgnorePointer(
                  child: CustomPaint(
                    painter: GridPainter(color: Colors.white, strokeWidth: 1.0),
                    child: const SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                )
              : const SizedBox.shrink();
        },
        onMediaCaptureEvent: (event) {
          if (event.status == MediaCaptureStatus.success) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => PhotoPreviewScreen(
                  imagePath: event.captureRequest.path!,
                  onRetake: () {
                    Navigator.of(context).pop();
                  },
                  onConfirm: () {
                    final xFile = XFile(event.captureRequest.path!);
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(xFile);
                  },
                ),
              ),
            );
          }
        },
        bottomActionsBuilder: (CameraState state) => Padding(
          padding: const EdgeInsets.only(bottom: 10.0, top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: Center(
                  child: AwesomeCameraSwitchButton(state: state),
                ),
              ),
              GestureDetector(
                onTap: () {
                  state.when(
                      onPhotoMode: (photoState) => photoState.takePhoto());
                },
                child: AwesomeCaptureButton(state: state),
              ),
              Expanded(
                child: Center(
                  child: SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
