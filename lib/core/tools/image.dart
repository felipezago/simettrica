import 'dart:typed_data';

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
