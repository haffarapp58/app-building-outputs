import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'Modern';
  final seed = _stableHash('$name|$style|habit-checklist-v1');

  const accents = <List<int>>[
    <int>[94, 234, 212],
    <int>[252, 211, 77],
    <int>[253, 164, 175],
    <int>[125, 211, 252],
    <int>[196, 181, 253],
  ];
  final accentRgb = accents[seed % accents.length];
  final accent = img.ColorRgba8(accentRgb[0], accentRgb[1], accentRgb[2], 255);

  final arcStart = -math.pi / 2 + ((seed % 5) - 2) * 0.08;
  final arcSweep = 1.5 * math.pi + (((seed ~/ 5) % 3) - 1) * 0.12;

  final background = _buildBackground(_size);
  _drawMark(
    background,
    cx: _size / 2,
    cy: _size / 2,
    scale: 1.1,
    accent: accent,
    arcStart: arcStart,
    arcSweep: arcSweep,
  );

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  _drawMark(
    foreground,
    cx: _size / 2,
    cy: _size / 2,
    scale: 1.0,
    accent: accent,
    arcStart: arcStart,
    arcSweep: arcSweep,
  );

  final dir = Directory('assets/icon')..createSync(recursive: true);
  final iconFile = File('${dir.path}/app_icon.png');
  final foregroundFile = File('${dir.path}/app_icon_foreground.png');
  iconFile.writeAsBytesSync(img.encodePng(background));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated $iconFile and $foregroundFile for "$name" ($style).',
  );
}

int _stableHash(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

img.Image _buildBackground(int size) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  const topLeft = <int>[30, 22, 80];
  const middle = <int>[59, 47, 179];
  const bottomRight = <int>[91, 52, 214];

  for (var y = 0; y < size; y++) {
    final ty = y / (size - 1);
    for (var x = 0; x < size; x++) {
      final tx = x / (size - 1);
      var t = (tx * 0.55 + ty * 0.45).clamp(0.0, 1.0);
      t = t * t * (3 - 2 * t);
      final List<int> rgb;
      if (t < 0.55) {
        rgb = _lerpRgb(topLeft, middle, t / 0.55);
      } else {
        rgb = _lerpRgb(middle, bottomRight, (t - 0.55) / 0.45);
      }
      image.setPixelRgba(x, y, rgb[0], rgb[1], rgb[2], 255);
    }
  }

  img.fillCircle(
    image,
    x: (size * 0.82).round(),
    y: (size * 0.16).round(),
    radius: (size * 0.36).round(),
    color: img.ColorRgba8(165, 180, 252, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: (size * 0.12).round(),
    y: (size * 0.9).round(),
    radius: (size * 0.32).round(),
    color: img.ColorRgba8(94, 234, 212, 20),
    antialias: true,
  );
  return image;
}

List<int> _lerpRgb(List<int> a, List<int> b, double t) {
  final clamped = t.clamp(0.0, 1.0);
  return <int>[
    (a[0] + (b[0] - a[0]) * clamped).round(),
    (a[1] + (b[1] - a[1]) * clamped).round(),
    (a[2] + (b[2] - a[2]) * clamped).round(),
  ];
}

void _drawMark(
  img.Image image, {
  required double cx,
  required double cy,
  required double scale,
  required img.Color accent,
  required double arcStart,
  required double arcSweep,
}) {
  final radius = 292.0 * scale;
  final stroke = 70.0 * scale;

  _drawRing(
    image,
    cx: cx,
    cy: cy,
    radius: radius,
    stroke: stroke,
    color: img.ColorRgba8(255, 255, 255, 46),
  );
  _drawRing(
    image,
    cx: cx,
    cy: cy,
    radius: radius,
    stroke: stroke,
    color: accent,
    startAngle: arcStart,
    sweep: arcSweep,
  );

  final check = img.ColorRgba8(255, 255, 255, 255);
  final thickness = 78.0 * scale;
  final ax = cx - 114 * scale;
  final ay = cy + 10 * scale;
  final bx = cx - 34 * scale;
  final by = cy + 90 * scale;
  final dx = cx + 126 * scale;
  final dy = cy - 84 * scale;

  _drawCapsule(image, ax, ay, bx, by, thickness, check);
  _drawCapsule(image, bx, by, dx, dy, thickness, check);
}

void _drawCapsule(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  final radius = (thickness / 2).round();
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (length / (thickness * 0.16)).ceil());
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

void _drawRing(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double stroke,
  required img.Color color,
  double startAngle = 0,
  double sweep = math.pi * 2,
}) {
  final half = stroke / 2;
  final fullCircle = sweep >= math.pi * 2 - 1e-6;
  final startX = cx + radius * math.cos(startAngle);
  final startY = cy + radius * math.sin(startAngle);
  final endX = cx + radius * math.cos(startAngle + sweep);
  final endY = cy + radius * math.sin(startAngle + sweep);
  final outer = radius + half + 1.5;

  final x0 = math.max(0, (cx - outer).floor());
  final x1 = math.min(image.width - 1, (cx + outer).ceil());
  final y0 = math.max(0, (cy - outer).floor());
  final y1 = math.min(image.height - 1, (cy + outer).ceil());

  final sr = color.r.toDouble();
  final sg = color.g.toDouble();
  final sb = color.b.toDouble();
  final sa = color.a / 255.0;

  for (var y = y0; y <= y1; y++) {
    final py = y + 0.5;
    final dy = py - cy;
    for (var x = x0; x <= x1; x++) {
      final px = x + 0.5;
      final dx = px - cx;
      final dist = math.sqrt(dx * dx + dy * dy);

      var coverage = (half + 0.5 - (dist - radius).abs()).clamp(0.0, 1.0);

      if (!fullCircle) {
        if (coverage > 0) {
          var rel = (math.atan2(dy, dx) - startAngle) % (math.pi * 2);
          if (rel < 0) rel += math.pi * 2;
          if (rel > sweep) coverage = 0;
        }
        final startCap = (half + 0.5 - _distance(px, py, startX, startY))
            .clamp(0.0, 1.0);
        final endCap = (half + 0.5 - _distance(px, py, endX, endY))
            .clamp(0.0, 1.0);
        if (startCap > coverage) coverage = startCap;
        if (endCap > coverage) coverage = endCap;
      }

      if (coverage <= 0) continue;

      final pixel = image.getPixel(x, y);
      final destA = pixel.a / 255.0;
      final srcA = sa * coverage;
      final outA = srcA + destA * (1 - srcA);
      if (outA <= 0) continue;

      final outR =
          (sr * srcA + pixel.r * destA * (1 - srcA)) / outA;
      final outG =
          (sg * srcA + pixel.g * destA * (1 - srcA)) / outA;
      final outB =
          (sb * srcA + pixel.b * destA * (1 - srcA)) / outA;
      image.setPixelRgba(
        x,
        y,
        outR.round(),
        outG.round(),
        outB.round(),
        (outA * 255).round(),
      );
    }
  }
}

double _distance(double x1, double y1, double x2, double y2) {
  final dx = x1 - x2;
  final dy = y1 - y2;
  return math.sqrt(dx * dx + dy * dy);
}
