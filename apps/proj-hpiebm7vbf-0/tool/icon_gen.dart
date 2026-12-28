import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _superSize = 2048;
const double _k = _superSize / 1024.0;

void main(List<String> args) {
  if (args.length < 2 || args[0].trim().isEmpty || args[1].trim().isEmpty) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart "<display name>" "<style>"');
    exitCode = 64;
    return;
  }

  final String name = args[0].trim();
  final String style = args[1].trim();
  final bool classic =
      style.toLowerCase().contains('classic') || style.contains('كلاسيك');

  stdout.writeln('Generating SODA BANK icon for "$name" in "$style" style...');

  final img.Image background = _buildBackground();
  final img.Image foreground = _buildForeground(classic: classic);
  img.compositeImage(background, foreground, blend: img.BlendMode.alpha);

  final img.Image icon = img.copyResize(
    background,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );
  final img.Image foregroundFinal = img.copyResize(
    foreground,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );

  final Directory outDir = Directory('assets/icon')..createSync(recursive: true);
  final File iconFile = File('${outDir.path}/app_icon.png');
  final File foregroundFile = File('${outDir.path}/app_icon_foreground.png');
  iconFile.writeAsBytesSync(img.encodePng(icon));
  foregroundFile.writeAsBytesSync(img.encodePng(foregroundFinal));

  stdout.writeln('Wrote ${iconFile.path} (${iconFile.lengthSync()} bytes, ${icon.width}x${icon.height})');
  stdout.writeln('Wrote ${foregroundFile.path} (${foregroundFile.lengthSync()} bytes, ${foregroundFinal.width}x${foregroundFinal.height})');
}

img.Image _buildBackground() {
  final img.Image image = img.Image(width: _superSize, height: _superSize, numChannels: 3);
  final img.ColorRgb8 top = img.ColorRgb8(7, 23, 46);
  final img.ColorRgb8 bottom = img.ColorRgb8(10, 33, 66);

  for (int y = 0; y < _superSize; y++) {
    final double t = y / (_superSize - 1);
    final int r = (top.r + (bottom.r - top.r) * t).round();
    final int g = (top.g + (bottom.g - top.g) * t).round();
    final int b = (top.b + (bottom.b - top.b) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _superSize - 1,
      y2: y,
      color: img.ColorRgb8(r, g, b),
    );
  }

  _radialGlow(
    image,
    cx: 210,
    cy: 170,
    radius: 720,
    rgb: const (36, 92, 156),
    steps: 18,
    alphaPerStep: 4,
  );
  _radialGlow(
    image,
    cx: 840,
    cy: 880,
    radius: 660,
    rgb: const (212, 165, 58),
    steps: 18,
    alphaPerStep: 3,
  );
  _radialGlow(
    image,
    cx: 512,
    cy: 512,
    radius: 390,
    rgb: const (242, 200, 102),
    steps: 16,
    alphaPerStep: 5,
  );
  return image;
}

img.Image _buildForeground({required bool classic}) {
  final img.Image image = img.Image(width: _superSize, height: _superSize, numChannels: 4);
  const int cx = 512;
  const int cy = 512;

  _radialGlow(
    image,
    cx: cx.toDouble(),
    cy: cy.toDouble(),
    radius: 302,
    rgb: const (242, 200, 102),
    steps: 14,
    alphaPerStep: 5,
  );

  final img.ColorRgba8 goldDeep = img.ColorRgba8(138, 98, 18, 255);
  final img.ColorRgba8 goldDark = img.ColorRgba8(111, 78, 16, 255);
  final img.ColorRgba8 goldMid = img.ColorRgba8(183, 137, 43, 255);
  final img.ColorRgba8 gold = img.ColorRgba8(212, 165, 58, 255);
  final img.ColorRgba8 goldLight = img.ColorRgba8(242, 200, 102, 255);
  final img.ColorRgba8 navy900 = img.ColorRgba8(7, 23, 46, 255);

  final int centerX = (cx * _k).round();
  final int centerY = (cy * _k).round();
  img.fillCircle(image, x: centerX, y: centerY, radius: (296 * _k).round(), color: goldDark);
  img.fillCircle(image, x: centerX, y: centerY, radius: (293 * _k).round(), color: goldMid);
  img.fillCircle(image, x: centerX, y: centerY, radius: (289 * _k).round(), color: gold);
  img.fillCircle(image, x: centerX, y: centerY, radius: (283 * _k).round(), color: goldLight);
  img.fillCircle(image, x: centerX, y: centerY, radius: (277 * _k).round(), color: goldDeep);
  img.fillCircle(image, x: centerX, y: centerY, radius: (272 * _k).round(), color: navy900);

  _radialGlow(
    image,
    cx: 512,
    cy: 484,
    radius: 230,
    rgb: const (36, 92, 156),
    steps: 14,
    alphaPerStep: 5,
  );

  _ring(image, cx: 512, cy: 512, radius: 252, thickness: 3.4, color: img.ColorRgba8(212, 165, 58, 215));

  const double sparkleMainX = 668;
  const double sparkleMainY = 352;
  const double sparkleSmallX = 382;
  const double sparkleSmallY = 678;
  for (int i = 0; i < 20; i++) {
    final double angle = -math.pi / 2 + i * (2 * math.pi / 20);
    final double dx = 512 + 234 * math.cos(angle);
    final double dy = 512 + 234 * math.sin(angle);
    final double mainDistance = math.sqrt(math.pow(dx - sparkleMainX, 2) + math.pow(dy - sparkleMainY, 2));
    final double smallDistance = math.sqrt(math.pow(dx - sparkleSmallX, 2) + math.pow(dy - sparkleSmallY, 2));
    if (mainDistance < 42 || smallDistance < 26) continue;
    img.fillCircle(
      image,
      x: (dx * _k).round(),
      y: (dy * _k).round(),
      radius: (4.2 * _k).round(),
      color: img.ColorRgba8(242, 200, 102, 150),
    );
  }

  final List<img.Point> monogram = <img.Point>[
    ..._cubic(612, 400, 582, 336, 490, 326, 432, 378),
    ..._cubic(432, 378, 368, 430, 402, 498, 512, 512),
    ..._cubic(512, 512, 622, 526, 660, 592, 594, 646),
    ..._cubic(594, 646, 532, 696, 448, 684, 404, 628),
  ];

  final double stroke = (classic ? 66 : 60) * _k;
  _stroke(
    image,
    monogram,
    thickness: stroke + 4 * _k,
    color: img.ColorRgba8(5, 15, 31, 165),
    offsetX: 0,
    offsetY: 11 * _k,
  );
  _stroke(image, monogram, thickness: stroke, color: gold);
  _stroke(
    image,
    monogram,
    thickness: 22 * _k,
    color: img.ColorRgba8(248, 231, 185, 230),
    offsetX: -3.5 * _k,
    offsetY: -5 * _k,
  );

  if (!classic) {
    _sparkle(image, cx: sparkleMainX, cy: sparkleMainY, outer: 28, inner: 8.5);
    _sparkle(image, cx: sparkleSmallX, cy: sparkleSmallY, outer: 14, inner: 4.5);
  }

  return image;
}

void _radialGlow(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required (int, int, int) rgb,
  required int steps,
  required int alphaPerStep,
}) {
  final img.ColorRgba8 color = img.ColorRgba8(rgb.$1, rgb.$2, rgb.$3, alphaPerStep);
  for (int i = steps; i >= 1; i--) {
    final double t = i / steps;
    img.fillCircle(
      image,
      x: (cx * _k).round(),
      y: (cy * _k).round(),
      radius: (radius * t * _k).round(),
      color: color,
    );
  }
}

void _ring(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double thickness,
  required img.Color color,
}) {
  final int centerX = (cx * _k).round();
  final int centerY = (cy * _k).round();
  final int baseRadius = (radius * _k).round();
  final int halfThickness = math.max(1, (thickness * _k / 2).round());
  for (int d = -halfThickness; d <= halfThickness; d++) {
    img.drawCircle(image, x: centerX, y: centerY, radius: baseRadius + d, color: color);
  }
}

List<img.Point> _cubic(
  double x0,
  double y0,
  double x1,
  double y1,
  double x2,
  double y2,
  double x3,
  double y3, {
  int steps = 28,
  bool skipFirst = false,
}) {
  final List<img.Point> points = <img.Point>[];
  for (int i = skipFirst ? 1 : 0; i <= steps; i++) {
    final double t = i / steps;
    final double u = 1 - t;
    final double x = u * u * u * x0 + 3 * u * u * t * x1 + 3 * u * t * t * x2 + t * t * t * x3;
    final double y = u * u * u * y0 + 3 * u * u * t * y1 + 3 * u * t * t * y2 + t * t * t * y3;
    points.add(img.Point(x * _k, y * _k));
  }
  return points;
}

void _stroke(
  img.Image image,
  List<img.Point> points, {
  required double thickness,
  required img.Color color,
  double offsetX = 0,
  double offsetY = 0,
}) {
  final int radius = (thickness / 2).round();
  for (int i = 0; i < points.length; i++) {
    final img.Point p = points[i];
    final int x = (p.x + offsetX).round();
    final int y = (p.y + offsetY).round();
    if (i > 0) {
      final img.Point previous = points[i - 1];
      img.drawLine(
        image,
        x1: (previous.x + offsetX).round(),
        y1: (previous.y + offsetY).round(),
        x2: x,
        y2: y,
        color: color,
        thickness: thickness,
      );
    }
    img.fillCircle(image, x: x, y: y, radius: radius, color: color);
  }
}

void _sparkle(
  img.Image image, {
  required double cx,
  required double cy,
  required double outer,
  required double inner,
}) {
  final img.ColorRgba8 glow = img.ColorRgba8(248, 231, 185, 34);
  img.fillCircle(
    image,
    x: (cx * _k).round(),
    y: (cy * _k).round(),
    radius: (outer * 1.15 * _k).round(),
    color: glow,
  );
  final List<img.Point> vertices = <img.Point>[
    img.Point(cx * _k, (cy - outer) * _k),
    img.Point((cx + inner) * _k, (cy - inner) * _k),
    img.Point((cx + outer) * _k, cy * _k),
    img.Point((cx + inner) * _k, (cy + inner) * _k),
    img.Point(cx * _k, (cy + outer) * _k),
    img.Point((cx - inner) * _k, (cy + inner) * _k),
    img.Point((cx - outer) * _k, cy * _k),
    img.Point((cx - inner) * _k, (cy - inner) * _k),
  ];
  img.fillPolygon(
    image,
    vertices: vertices,
    color: img.ColorRgba8(248, 231, 185, 255),
  );
}
