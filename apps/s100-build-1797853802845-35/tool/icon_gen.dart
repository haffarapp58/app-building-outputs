import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _designSize = 1024;
const int _supersample = 2;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 35';
  final String style = args.length > 1 ? args[1] : 'Modern';
  final int variation = _stableHash('$name|$style');

  final Directory output = Directory('assets/icon')..createSync(recursive: true);
  final img.Image icon = _render(variation, foreground: false);
  final img.Image foreground = _render(variation, foreground: true);

  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated assets/icon/app_icon.png and app_icon_foreground.png for $name ($style).',
  );
}

img.Image _render(int variation, {required bool foreground}) {
  final int scale = _supersample;
  final img.Image canvas = img.Image(
    width: _designSize * scale,
    height: _designSize * scale,
    numChannels: 4,
  );

  if (foreground) {
    _drawPlate(canvas, scale);
  } else {
    _fillBackground(canvas, scale, variation);
  }
  _drawSymbol(canvas, scale);

  return img.copyResize(
    canvas,
    width: _designSize,
    height: _designSize,
    interpolation: img.Interpolation.average,
  );
}

void _fillBackground(img.Image canvas, int scale, int variation) {
  final int size = _designSize * scale;
  final int shift = variation % 48;

  img.fillRect(
    canvas,
    x1: 0,
    y1: 0,
    x2: size - 1,
    y2: size - 1,
    color: _c(0, 105, 92),
  );
  img.fillCircle(
    canvas,
    x: (120 + shift) * scale,
    y: (110 + shift ~/ 2) * scale,
    radius: 430 * scale,
    color: _c(13, 125, 111, 220),
  );
  img.fillCircle(
    canvas,
    x: (920 - shift) * scale,
    y: (960 - shift ~/ 2) * scale,
    radius: 460 * scale,
    color: _c(0, 72, 63, 235),
  );
  img.fillCircle(
    canvas,
    x: 90 * scale,
    y: 940 * scale,
    radius: 250 * scale,
    color: _c(255, 183, 77, 24),
  );
  img.fillCircle(
    canvas,
    x: 980 * scale,
    y: 40 * scale,
    radius: 200 * scale,
    color: _c(255, 255, 255, 16),
  );
}

void _drawPlate(img.Image canvas, int scale) {
  img.fillRect(
    canvas,
    x1: 192 * scale,
    y1: 192 * scale,
    x2: 832 * scale,
    y2: 832 * scale,
    radius: 168 * scale,
    color: _c(21, 138, 122),
  );
  img.fillRect(
    canvas,
    x1: 202 * scale,
    y1: 202 * scale,
    x2: 822 * scale,
    y2: 822 * scale,
    radius: 158 * scale,
    color: _c(0, 105, 92),
  );
}

void _drawSymbol(img.Image canvas, int scale) {
  final img.Color card = _c(244, 251, 246);
  final img.Color bullet = _c(0, 105, 92);
  final img.Color line = _c(17, 86, 77);
  final img.Color muted = _c(155, 190, 180);
  final img.Color mutedLine = _c(174, 201, 194);
  final img.Color amber = _c(255, 183, 77);
  final img.Color amberInk = _c(58, 42, 5);

  img.fillRect(
    canvas,
    x1: 274 * scale,
    y1: 368 * scale,
    x2: 678 * scale,
    y2: 782 * scale,
    radius: 100 * scale,
    color: _c(0, 48, 42, 80),
  );
  img.fillRect(
    canvas,
    x1: 264 * scale,
    y1: 350 * scale,
    x2: 664 * scale,
    y2: 770 * scale,
    radius: 100 * scale,
    color: card,
  );

  final List<int> rowCenters = <int>[454, 560, 666];
  for (int index = 0; index < 2; index++) {
    final int y = rowCenters[index];
    img.fillCircle(
      canvas,
      x: 334 * scale,
      y: y * scale,
      radius: 34 * scale,
      color: bullet,
    );
    _roundPolyline(
      canvas,
      scale,
      <_Pt>[_Pt(318, y + 2), _Pt(329, y + 13), _Pt(353, y - 12)],
      13,
      card,
    );
    _roundPolyline(
      canvas,
      scale,
      <_Pt>[_Pt(396, y.toDouble()), _Pt(index == 0 ? 608 : 582, y.toDouble())],
      34,
      line,
    );
  }

  final int lastY = rowCenters[2];
  img.fillCircle(
    canvas,
    x: 334 * scale,
    y: lastY * scale,
    radius: 31 * scale,
    color: muted,
  );
  img.fillCircle(
    canvas,
    x: 334 * scale,
    y: lastY * scale,
    radius: 21 * scale,
    color: card,
  );
  _roundPolyline(
    canvas,
    scale,
    <_Pt>[_Pt(396, lastY.toDouble()), _Pt(568, lastY.toDouble())],
    34,
    mutedLine,
  );

  img.fillCircle(
    canvas,
    x: 682 * scale,
    y: 354 * scale,
    radius: 98 * scale,
    color: _c(0, 48, 42, 72),
  );
  img.fillCircle(
    canvas,
    x: 670 * scale,
    y: 344 * scale,
    radius: 96 * scale,
    color: amber,
  );
  _roundPolyline(
    canvas,
    scale,
    <_Pt>[_Pt(632, 346), _Pt(660, 374), _Pt(714, 312)],
    30,
    amberInk,
  );
}

void _roundPolyline(
  img.Image canvas,
  int scale,
  List<_Pt> points,
  double width,
  img.Color color,
) {
  for (int index = 0; index < points.length - 1; index++) {
    _fillCapsule(canvas, scale, points[index], points[index + 1], width / 2, color);
  }
}

void _fillCapsule(
  img.Image canvas,
  int scale,
  _Pt start,
  _Pt end,
  double radius,
  img.Color color,
) {
  final double ax = start.x * scale;
  final double ay = start.y * scale;
  final double bx = end.x * scale;
  final double by = end.y * scale;
  final double r = radius * scale;
  final double dx = bx - ax;
  final double dy = by - ay;
  final double lengthSquared = dx * dx + dy * dy;

  final int minX = math.max(0, (math.min(ax, bx) - r - 1).floor());
  final int maxX = math.min(canvas.width - 1, (math.max(ax, bx) + r + 1).ceil());
  final int minY = math.max(0, (math.min(ay, by) - r - 1).floor());
  final int maxY = math.min(canvas.height - 1, (math.max(ay, by) + r + 1).ceil());

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double px = x.toDouble();
      final double py = y.toDouble();
      final double t = lengthSquared == 0
          ? 0
          : (((px - ax) * dx + (py - ay) * dy) / lengthSquared).clamp(0.0, 1.0);
      final double cx = ax + t * dx;
      final double cy = ay + t * dy;
      final double ox = px - cx;
      final double oy = py - cy;
      if (ox * ox + oy * oy <= r * r) {
        canvas.setPixelRgba(x, y, color.r, color.g, color.b, color.a);
      }
    }
  }
}

img.Color _c(int r, int g, int b, [int a = 255]) => img.ColorRgba8(r, g, b, a);

int _stableHash(String input) {
  int hash = 2166136261;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

class _Pt {
  const _Pt(this.x, this.y);

  final double x;
  final double y;
}
