import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.background,
    required this.backgroundTint,
    required this.ring,
    required this.accent,
  });

  final int background;
  final int backgroundTint;
  final int ring;
  final int accent;
}

const List<_Palette> _palettes = [
  _Palette(
    background: 0x0D3B34,
    backgroundTint: 0x145045,
    ring: 0xF6F1E4,
    accent: 0xFFC65C,
  ),
  _Palette(
    background: 0x1B2A4A,
    backgroundTint: 0x273C68,
    ring: 0xF4F1E8,
    accent: 0xFFB07A,
  ),
  _Palette(
    background: 0x35203A,
    backgroundTint: 0x4A2D52,
    ring: 0xF8F1E7,
    accent: 0x7FE0C3,
  ),
  _Palette(
    background: 0x3B2A12,
    backgroundTint: 0x563D1B,
    ring: 0xF7F0DE,
    accent: 0xFFD166,
  ),
];

int _stableHash(String input) {
  var hash = 2166136261;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  return hash;
}

img.ColorRgb8 _rgb(int hex) {
  return img.ColorRgb8((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF);
}

img.ColorRgb8 _mix(img.Color a, img.Color b, double t) {
  return img.ColorRgb8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}

void _strokeArc(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double thickness,
  required double startAngle,
  required double sweepAngle,
  required img.Color color,
}) {
  final strokeRadius = (thickness / 2).round();
  final steps = math.max(1, (radius * sweepAngle.abs() / 3.5).ceil());
  for (var i = 0; i <= steps; i++) {
    final angle = startAngle + sweepAngle * i / steps;
    final x = (cx + radius * math.cos(angle)).round();
    final y = (cy + radius * math.sin(angle)).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: strokeRadius,
      color: color,
      antialias: true,
    );
  }
}

void _strokeLine(
  img.Image image, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required double thickness,
  required img.Color color,
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = math.sqrt(dx * dx + dy * dy);
  final radius = (thickness / 2).round();
  final steps = math.max(1, (length / 3.0).ceil());
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    img.fillCircle(
      image,
      x: (x1 + dx * t).round(),
      y: (y1 + dy * t).round(),
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

void _drawSymbol(
  img.Image image, {
  required double scale,
  required _Palette palette,
  required double rotationDegrees,
  required bool withBackdrop,
}) {
  const center = _size / 2;
  final ringColor = _rgb(palette.ring);
  final accentColor = _rgb(palette.accent);

  if (withBackdrop) {
    final base = _rgb(palette.background);
    final tint = _rgb(palette.backgroundTint);
    img.fill(image, color: base);
    img.fillCircle(
      image,
      x: center.round(),
      y: center.round(),
      radius: (500 * scale).round(),
      color: tint,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: center.round(),
      y: center.round(),
      radius: (405 * scale).round(),
      color: _mix(tint, base, 0.45),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: (center - 300 * scale).round(),
      y: (center - 320 * scale).round(),
      radius: (230 * scale).round(),
      color: _mix(base, _rgb(palette.accent), 0.08),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: (center + 310 * scale).round(),
      y: (center + 330 * scale).round(),
      radius: (260 * scale).round(),
      color: _mix(base, _rgb(palette.ring), 0.05),
      antialias: true,
    );
  }

  final arcRadius = 262.0 * scale;
  final arcThickness = 62.0 * scale;
  final rotation = rotationDegrees * math.pi / 180.0;
  final startAngle = (-15.0 * math.pi / 180.0) + rotation;
  const sweepAngle = 300.0 * math.pi / 180.0;

  _strokeArc(
    image,
    cx: center,
    cy: center,
    radius: arcRadius,
    thickness: arcThickness,
    startAngle: startAngle,
    sweepAngle: sweepAngle,
    color: ringColor,
  );

  final gapAngle = startAngle - 30.0 * math.pi / 180.0;
  img.fillCircle(
    image,
    x: (center + arcRadius * math.cos(gapAngle)).round(),
    y: (center + arcRadius * math.sin(gapAngle)).round(),
    radius: (23 * scale).round(),
    color: accentColor,
    antialias: true,
  );

  final checkThickness = 68.0 * scale;
  final left = (center - 118 * scale, center + 0 * scale);
  final joint = (center - 36 * scale, center + 86 * scale);
  final right = (center + 116 * scale, center - 98 * scale);

  _strokeLine(
    image,
    x1: left.$1,
    y1: left.$2,
    x2: joint.$1,
    y2: joint.$2,
    thickness: checkThickness,
    color: accentColor,
  );
  _strokeLine(
    image,
    x1: joint.$1,
    y1: joint.$2,
    x2: right.$1,
    y2: right.$2,
    thickness: checkThickness,
    color: accentColor,
  );
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <display name> <style>');
    exitCode = 64;
    return;
  }

  final name = args[0];
  final style = args[1];
  final seed = _stableHash('$name|$style');
  final palette = _palettes[seed % _palettes.length];
  const rotations = [-15.0, -5.0, 5.0, 15.0];
  final rotation = rotations[(seed ~/ 7) % rotations.length];

  final outputDir = Directory('assets/icon')..createSync(recursive: true);

  final opaque = img.Image(width: _size, height: _size, numChannels: 4);
  _drawSymbol(
    opaque,
    scale: 1.0,
    palette: palette,
    rotationDegrees: rotation,
    withBackdrop: true,
  );
  final opaqueFile = File('${outputDir.path}/app_icon.png');
  opaqueFile.writeAsBytesSync(img.encodePng(opaque), flush: true);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  _drawSymbol(
    foreground,
    scale: 0.9,
    palette: palette,
    rotationDegrees: rotation,
    withBackdrop: false,
  );
  final foregroundFile = File('${outputDir.path}/app_icon_foreground.png');
  foregroundFile.writeAsBytesSync(img.encodePng(foreground), flush: true);

  stdout.writeln('Wrote ${opaqueFile.path}');
  stdout.writeln('Wrote ${foregroundFile.path}');
}
