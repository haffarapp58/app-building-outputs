import 'package:flutter/material.dart';

Color habitAccent(BuildContext context, Color color) {
  if (Theme.of(context).brightness == Brightness.dark) {
    return Color.lerp(color, Colors.white, 0.36)!;
  }
  return color;
}
