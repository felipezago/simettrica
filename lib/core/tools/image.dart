import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:no_screenshot/no_screenshot.dart';
import 'package:simettrica/core/tools/logger_service.dart';

final _noScreenshot = NoScreenshot.instance;

/// Compress a `Uint8List` image.
Future<Uint8List?> compressImageFromUint8List(
  Uint8List inputImageData, {
  int quality = 50,
  int minWidth = 300,
  int minHeight = 300,
}) async {
  return await FlutterImageCompress.compressWithList(
    inputImageData,
    quality: quality,
    minWidth: minWidth,
    minHeight: minHeight,
    format: CompressFormat.jpeg,
  );
}  

Future<void> disableScreenshots() async {
  bool result = await _noScreenshot.screenshotOff();
  LoggerService.info('Screenshot Off: $result', tag: "SCREENSHOT");
}

Future<void> enableScreenshots() async {
  bool result = await _noScreenshot.screenshotOn();
  LoggerService.info('Screenshot On: $result', tag: "SCREENSHOT");
}
