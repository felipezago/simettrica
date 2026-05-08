import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:no_screenshot/no_screenshot.dart';
import 'package:simettrica/core/tools/logger_service.dart';

final _noScreenshot = NoScreenshot.instance;

/// Compress a `Uint8List` image.
Future<Uint8List?> compressImageFromUint8List(
  Uint8List inputImageData, {
  int quality = 50,
}) async {
  // Se não quiser forçar redimensionamento, deixe minWidth/minHeight nulos
  return FlutterImageCompress.compressWithList(
    inputImageData,
    quality: quality,
    format: CompressFormat.jpeg,
  );
}

/// Process image for saving, using PNG for highest quality or JPEG with optimized compression
Future<Uint8List?> processImageForSaving(
  Uint8List inputImageData, {
  int quality = 50,
  int minWidth = 300,
  int minHeight = 300,
}) async {
  // For the highest quality setting (95%), use PNG format to avoid JPEG compression artifacts
  if (quality >= 95) {
    return await FlutterImageCompress.compressWithList(
      inputImageData,
      quality: 100,
      format: CompressFormat.png,
    );
  }

  // For other quality levels, use the enhanced JPEG compression
  return await compressImageFromUint8List(inputImageData, quality: quality);
}

Future<void> disableScreenshots() async {
  bool result = await _noScreenshot.screenshotOff();
  LoggerService.info('Screenshot Off: $result', tag: "SCREENSHOT");
}

Future<void> enableScreenshots() async {
  bool result = await _noScreenshot.screenshotOn();
  LoggerService.info('Screenshot On: $result', tag: "SCREENSHOT");
}

/// Composites the Simettrica logo over [imageBytes] at the center.
///
/// [opacity] controls logo transparency (0.0 = invisible, 1.0 = fully opaque).
/// Returns new PNG bytes with the logo applied, or null if any step fails.
Future<Uint8List?> applyLogoWatermark(
  Uint8List imageBytes, {
  double opacity = 0.2,
}) async {
  try {
    // Decode the source image.
    final srcCodec = await ui.instantiateImageCodec(imageBytes);
    final srcFrame = await srcCodec.getNextFrame();
    final srcImage = srcFrame.image;

    // Load and decode the logo asset.
    final logoData = await rootBundle.load('assets/icon/dark_transparent.png');
    final logoCodec =
        await ui.instantiateImageCodec(logoData.buffer.asUint8List());
    final logoFrame = await logoCodec.getNextFrame();
    final logoImage = logoFrame.image;

    final imgW = srcImage.width.toDouble();
    final imgH = srcImage.height.toDouble();

    // Logo occupies 40% of image width, keeping original aspect ratio.
    final logoDisplayW = imgW * 0.50;
    final logoDisplayH = logoDisplayW * logoImage.height / logoImage.width;
    // Position logo at center of image
    final logoLeft = (imgW - logoDisplayW) / 2;
    final logoTop = (imgH - logoDisplayH) / 2;

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    // Draw the original image.
    canvas.drawImage(srcImage, ui.Offset.zero, ui.Paint());

    // Draw logo as a white ghost watermark at target opacity.
    // The ColorFilter converts all logo pixels to white while preserving the
    // alpha channel (logo shape), so the background remains fully readable
    // through the watermark at any opacity level.
    canvas.saveLayer(
      null,
      ui.Paint()
        ..color = ui.Color.fromARGB((opacity * 255).round(), 255, 255, 255),
    );
    canvas.drawImageRect(
      logoImage,
      ui.Rect.fromLTWH(
        0,
        0,
        logoImage.width.toDouble(),
        logoImage.height.toDouble(),
      ),
      ui.Rect.fromLTWH(logoLeft, logoTop, logoDisplayW, logoDisplayH),
      ui.Paint()
        ..colorFilter = ui.ColorFilter.matrix(<double>[
          0, 0, 0, 0, 255, // R: force white
          0, 0, 0, 0, 255, // G: force white
          0, 0, 0, 0, 255, // B: force white
          0, 0, 0, 1, 0, //  A: preserve original alpha (logo shape)
        ]),
    );
    canvas.restore();

    final picture = recorder.endRecording();
    final resultImage = await picture.toImage(srcImage.width, srcImage.height);
    final byteData =
        await resultImage.toByteData(format: ui.ImageByteFormat.png);

    srcImage.dispose();
    logoImage.dispose();
    resultImage.dispose();

    return byteData?.buffer.asUint8List();
  } catch (e) {
    LoggerService.error('applyLogoWatermark failed: $e', tag: 'WATERMARK');
    return null;
  }
}
