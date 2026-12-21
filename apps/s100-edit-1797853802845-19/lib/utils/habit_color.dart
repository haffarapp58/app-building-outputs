import 'package:flutter/material.dart';

Color habitAccent(BuildContext context, int colorValue) {
  final hsl = HSLColor.fromColor(Color(colorValue));
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return hsl
      .withLightness(isDark ? 0.72 : 0.34)
      .withSaturation((hsl.saturation * 0.9).clamp(0.0, 1.0))
      .toColor();
}
