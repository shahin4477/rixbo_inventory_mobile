import 'package:flutter/material.dart';

class HexColor extends Color {
  HexColor(final String hexColor)
      : super(_getColorFromHex(hexColor));

  static int _getColorFromHex(String hexColor) {
    final cleaned = hexColor.replaceFirst('#', '');

    if (cleaned.length == 6) {
      // Only RGB, prepend 'FF' for full opacity
      return int.parse('FF$cleaned', radix: 16);
    } else if (cleaned.length == 8) {
      // ARGB format already
      return int.parse(cleaned, radix: 16);
    } else {
      throw FormatException("Invalid hex color: $hexColor");
    }
  }
}
