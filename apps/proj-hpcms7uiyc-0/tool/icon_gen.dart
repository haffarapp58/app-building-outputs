import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _finalSize = 1024;
const int _scale = 2;
const int _canvas = _finalSize * _scale;

int _px(num value) => (value * _scale).round();

int _hash(String input) {
  var hash = 17;
  for (final rune in input.runes) {
    hash = (hash * 31 + rune) & 0x7fffffff;
  }
  return hash;
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty
      ? args[0].trim()
      : 'Daily Spend';
  final style = args.length > 1 && args[1].trim().isNotEmpty
      ? args[1].trim()
      : 'signature';

  final full = _render(name, style, withBackground: true);
  final foreground = _render(name, style, withBackground: false);

  final outputDir = Directory('assets/icon')..createSync(recursive: true);
  final fullIcon = img.copyResize(
    full,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );
  final foregroundIcon = img.copyResize(
    foreground,
    width: _finalSize,
    height: _finalSize,
    interpolation: img.Interpolation.average,
  );

  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(fullIcon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foregroundIcon));

  stdout.writeln(
    'Generated Daily Spend icon for "$name" with style "$style" '
    'in ${outputDir.path}.',
  );
}

img.Image _render(String name, String style, {required bool withBackground}) {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);

  if (withBackground) {
    _paintBackground(image);
    _paintBackdropAccents(image);
  } else {
    _paintForegroundDisc(image);
  }

  final nameHash = _hash(name);
  final styleHash = _hash(style);
  final startAngle = -90.0 + ((nameHash % 9) - 4);
  final sweep = 243.0 + ((styleHash % 13) - 6);

  const centerX = 512.0;
  const centerY = 512.0;
  const ringRadius = 244.0;
  const ringThickness = 74.0;

  _drawArc(
    image,
    centerX: centerX,
    centerY: centerY,
    radius: ringRadius,
    startDegrees: 0,
    sweepDegrees: 360,
    thickness: ringThickness,
    startColor: const _Rgb(47, 110, 90),
    endColor: const _Rgb(47, 110, 90),
    stepDegrees: 1.0,
  );

  _drawArc(
    image,
    centerX: centerX,
    centerY: centerY,
    radius: ringRadius,
    startDegrees: startAngle,
    sweepDegrees: sweep,
    thickness: ringThickness,
    startColor: const _Rgb(246, 193, 104),
    endColor: const _Rgb(255, 122, 88),
    stepDegrees: 0.7,
  );

  _drawRoundBar(image,
      centerX: 512, centerY: 462, width: 186, color: const _Rgb(255, 249, 238));
  _drawRoundBar(image,
      centerX: 512, centerY: 512, width: 134, color: const _Rgb(255, 249, 238));
  _drawRoundBar(image,
      centerX: 512, centerY: 562, width: 90, color: const _Rgb(246, 193, 104));

  return image;
}

void _paintBackground(img.Image image) {
  const start = _Rgb(31, 94, 76);
  const end = _Rgb(7, 31, 24);
  const glowCenterX = 0.26;
  const glowCenterY = 0.18;

  for (var y = 0; y < _canvas; y++) {
    final ty = y / (_canvas - 1);
    for (var x = 0; x < _canvas; x++) {
      final tx = x / (_canvas - 1);
      final t = (tx * 0.46 + ty * 0.54).clamp(0.0, 1.0);
      var r = start.r + (end.r - start.r) * t;
      var g = start.g + (end.g - start.g) * t;
      var b = start.b + (end.b - start.b) * t;

      final dx = tx - glowCenterX;
      final dy = ty - glowCenterY;
      final distance = math.sqrt(dx * dx + dy * dy);
      final glow = math.max(0.0, 1.0 - distance / 0.78);
      final lift = glow * glow * 0.20;
      r += (255 - r) * lift;
      g += (244 - g) * lift;
      b += (214 - b) * lift;

      image.setPixelRgba(x, y, r.round(), g.round(), b.round(), 255);
    }
  }
}

void _paintForegroundDisc(img.Image image) {
  const start = _Rgb(32, 98, 80);
  const end = _Rgb(7, 31, 24);
  final center = _px(512);
  final radius = _px(302);

  for (var y = 0; y < _canvas; y++) {
    final dy = (y - center) / radius;
    for (var x = 0; x < _canvas; x++) {
      final dx = (x - center) / radius;
      if (dx * dx + dy * dy > 1.0) continue;
      final tx = x / (_canvas - 1);
      final ty = y / (_canvas - 1);
      final t = (tx * 0.46 + ty * 0.54).clamp(0.0, 1.0);
      final r = start.r + (end.r - start.r) * t;
      final g = start.g + (end.g - start.g) * t;
      final b = start.b + (end.b - start.b) * t;
      image.setPixelRgba(x, y, r.round(), g.round(), b.round(), 255);
    }
  }
}

void _paintBackdropAccents(img.Image image) {
  _drawArc(
    image,
    centerX: 512,
    centerY: 512,
    radius: 362,
    startDegrees: 0,
    sweepDegrees: 360,
    thickness: 3.5,
    startColor: const _Rgb(255, 255, 255, 34),
    endColor: const _Rgb(255, 255, 255, 34),
    stepDegrees: 1.2,
  );

  img.fillCircle(
    image,
    x: _px(818),
    y: _px(248),
    radius: _px(10),
    color: img.ColorRgba8(255, 138, 104, 224),
  );
  img.fillCircle(
    image,
    x: _px(206),
    y: _px(792),
    radius: _px(7),
    color: img.ColorRgba8(246, 193, 104, 200),
  );
}

void _drawArc(
  img.Image image, {
  required double centerX,
  required double centerY,
  required double radius,
  required double startDegrees,
  required double sweepDegrees,
  required double thickness,
  required _Rgb startColor,
  required _Rgb endColor,
  required double stepDegrees,
}) {
  final steps = math.max(1, (sweepDegrees.abs() / stepDegrees).ceil());
  final strokeRadius = _px(thickness / 2);

  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
    final angle = (startDegrees + sweepDegrees * t) * math.pi / 180.0;
    final x = _px(centerX + radius * math.cos(angle));
    final y = _px(centerY + radius * math.sin(angle));
    final color = _mix(startColor, endColor, t);
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: strokeRadius,
      color: img.ColorRgba8(color.r, color.g, color.b, color.a),
    );
  }
}

void _drawRoundBar(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int width,
  required _Rgb color,
}) {
  const height = 28;
  img.fillRect(
    image,
    x1: _px(centerX - width / 2),
    y1: _px(centerY - height / 2),
    x2: _px(centerX + width / 2),
    y2: _px(centerY + height / 2),
    radius: _px(height / 2),
    color: img.ColorRgba8(color.r, color.g, color.b, color.a),
  );
}

_Rgb _mix(_Rgb a, _Rgb b, double t) {
  return _Rgb(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    (a.a + (b.a - a.a) * t).round(),
  );
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b, [this.a = 255]);

  final int r;
  final int g;
  final int b;
  final int a;
}
