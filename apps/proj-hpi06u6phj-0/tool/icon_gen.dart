import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

const _cream = (255, 248, 231);
const _amber = (255, 200, 87);
const _paleAmber = (255, 227, 163);
const _deepTeal = (0, 77, 70);

void main(List<String> args) {
  final name =
      args.isNotEmpty && args[0].trim().isNotEmpty ? args[0].trim() : 'رفيق AI';
  final style =
      args.length > 1 && args[1].trim().isNotEmpty ? args[1].trim() : 'modern';

  final directory = Directory('assets/icon')..createSync(recursive: true);
  final icon = _renderIcon();
  final foreground = _renderForeground();

  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated 1024x1024 launcher icons for "$name" ($style) in ${directory.path}',
  );
}

img.Image _renderIcon() {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);

  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final t = (x / (_size - 1)) * 0.42 + (y / (_size - 1)) * 0.58;
      final e = t * t * (3 - 2 * t);
      final g = (68 + (146 - 68) * e).round();
      final b = (63 + (130 - 63) * e).round();
      canvas.setPixelRgba(x, y, 0, g, b, 255);
    }
  }

  _circle(canvas, 842, 146, 300, 255, 255, 255, 18);
  _circle(canvas, 886, 220, 176, 255, 214, 130, 22);
  _circle(canvas, 86, 930, 340, 0, 42, 40, 36);
  _circle(canvas, 150, 842, 130, 255, 255, 255, 12);

  const scale = 650.0 / 640.0;
  const originX = (_size - 650.0) / 2;
  const originY = (_size - 618.0 * scale) / 2;
  _drawSymbol(
    canvas,
    originX: originX,
    originY: originY,
    scale: scale,
    outlined: false,
  );

  return canvas;
}

img.Image _renderForeground() {
  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));

  const scale = 600.0 / 640.0;
  const originX = (_size - 600.0) / 2;
  const originY = (_size - 618.0 * scale) / 2;
  _drawSymbol(
    canvas,
    originX: originX,
    originY: originY,
    scale: scale,
    outlined: true,
  );

  return canvas;
}

void _drawSymbol(
  img.Image canvas, {
  required double originX,
  required double originY,
  required double scale,
  required bool outlined,
}) {
  int x(num localX) => (originX + localX * scale).round();
  int y(num localY) => (originY + localY * scale).round();

  const bubbleWidth = 640.0;
  const bubbleHeight = 470.0;
  final bubbleRadius = (150 * scale).round();

  final cream = img.ColorRgba8(_cream.$1, _cream.$2, _cream.$3, 255);
  final outline = img.ColorRgba8(_deepTeal.$1, _deepTeal.$2, _deepTeal.$3, 255);
  final amber = img.ColorRgba8(_amber.$1, _amber.$2, _amber.$3, 255);
  final paleAmber =
      img.ColorRgba8(_paleAmber.$1, _paleAmber.$2, _paleAmber.$3, 255);

  final innerLeft = x(0);
  final innerTop = y(0);
  final innerRight = x(bubbleWidth);
  final innerBottom = y(bubbleHeight);
  final innerTail = [
    img.Point(x(150), y(bubbleHeight - 22)),
    img.Point(x(70), y(bubbleHeight + 148)),
    img.Point(x(332), y(bubbleHeight - 16)),
  ];

  if (outlined) {
    final border = math.max(18, (22 * scale).round());
    img.fillRect(
      canvas,
      x1: innerLeft - border,
      y1: innerTop - border,
      x2: innerRight + border,
      y2: innerBottom + border,
      radius: bubbleRadius + border,
      color: outline,
    );
    img.fillPolygon(
      canvas,
      vertices: [
        img.Point(x(128), y(bubbleHeight - 22)),
        img.Point(x(40), y(bubbleHeight + 176)),
        img.Point(x(354), y(bubbleHeight - 16)),
      ],
      color: outline,
    );
  }

  img.fillPolygon(canvas, vertices: innerTail, color: cream);
  img.fillRect(
    canvas,
    x1: innerLeft,
    y1: innerTop,
    x2: innerRight,
    y2: innerBottom,
    radius: bubbleRadius,
    color: cream,
  );

  _sparkle(
    canvas,
    centerX: x(296),
    centerY: y(258),
    radius: (164 * scale).round(),
    color: amber,
  );
  _sparkle(
    canvas,
    centerX: x(508),
    centerY: y(122),
    radius: (62 * scale).round(),
    color: paleAmber,
  );
  _sparkle(
    canvas,
    centerX: x(530),
    centerY: y(336),
    radius: (30 * scale).round(),
    color: amber,
  );
}

void _sparkle(
  img.Image canvas, {
  required int centerX,
  required int centerY,
  required int radius,
  required img.Color color,
}) {
  const pointCount = 160;
  final vertices = <img.Point>[];
  for (var i = 0; i < pointCount; i++) {
    final angle = (i / pointCount) * math.pi * 2;
    final cosValue = math.cos(angle);
    final sinValue = math.sin(angle);
    final px = centerX + radius * cosValue * cosValue * cosValue;
    final py = centerY + radius * sinValue * sinValue * sinValue;
    vertices.add(img.Point(px.round(), py.round()));
  }
  img.fillPolygon(canvas, vertices: vertices, color: color);
}

void _circle(
  img.Image canvas,
  int centerX,
  int centerY,
  int radius,
  int red,
  int green,
  int blue,
  int alpha,
) {
  img.fillCircle(
    canvas,
    x: centerX,
    y: centerY,
    radius: radius,
    color: img.ColorRgba8(red, green, blue, alpha),
    antialias: true,
  );
}
