import 'package:flutter/material.dart';

ColorScheme getDefaultColorScheme() {
  return ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF958B52),
    surface: Color(0xFFF9F6E4),
    secondary: Colors.black,
    error: Color(0xFFF73D3D),
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: Colors.black,
    onError: Colors.white,
  );
}
