import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _canvas = 2048;
const double _scale = 2.0;

final img.Color _deep = img.ColorRgba8(7, 72, 55, 255);
final img.Color _mid = img.ColorRgba8(42, 125, 101, 255);
final img.Color _soft = img.ColorRgba8(122, 166, 151, 255);
final img.Color _cream = img.ColorRgba8(248, 252, 247, 255);
final img.Color _amber = img.ColorRgba8(255, 200, 87, 255);

int _p(num value) => (value * _scale).round();

int _lerp(num from, num to, double t) => (from + (to - from) * t).round();

int _seedFor(String value) {
  var seed = 23;
  for (final int unit in value.codeUnits) {
    seed = (seed * 31 + unit) & 0x7fffffff;
  }
  return seed;
}

void _roundedRect(
  img.Image image, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required double radius,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: _p(x1),
    y1: _p(y1),
    x2: _p(x2),
    y2: _p(y2),
    radius: _p(radius),
    color: color,
  );
}

img.Image _buildBackground() {
  final img.Image background = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );

  for (var y = 0; y < _canvas; y++) {
    final double t = y / (_canvas - 1);
    final double eased = t * t * (3 - 2 * t);
    img.fillRect(
      background,
      x1: 0,
      y1: y,
      x2: _canvas - 1,
      y2: y,
      color: img.ColorRgba8(
        _lerp(3, 0, eased),
        _lerp(64, 116, eased),
        _lerp(50, 86, eased),
        255,
      ),
    );
  }

  img.fillCircle(
    background,
    x: _p(808),
    y: _p(190),
    radius: _p(432),
    color: img.ColorRgba8(255, 255, 255, 13),
    antialias: true,
  );
  img.fillCircle(
    background,
    x: _p(808),
    y: _p(190),
    radius: _p(304),
    color: img.ColorRgba8(255, 255, 255, 10),
    antialias: true,
  );
  img.fillCircle(
    background,
    x: _p(118),
    y: _p(920),
    radius: _p(360),
    color: img.ColorRgba8(0, 30, 24, 34),
    antialias: true,
  );
  img.drawLine(
    background,
    x1: _p(-90),
    y1: _p(866),
    x2: _p(1110),
    y2: _p(282),
    color: img.ColorRgba8(255, 255, 255, 12),
    thickness: _p(34),
  );
  img.drawLine(
    background,
    x1: _p(-90),
    y1: _p(944),
    x2: _p(1110),
    y2: _p(360),
    color: img.ColorRgba8(255, 255, 255, 8),
    thickness: _p(12),
  );

  return background;
}

img.Image _buildCardLayer() {
  final img.Image layer = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(layer, color: img.ColorRgba8(0, 0, 0, 0));

  _roundedRect(
    layer,
    x1: 268,
    y1: 238,
    x2: 744,
    y2: 800,
    radius: 62,
    color: img.ColorRgba8(0, 38, 29, 80),
  );
  _roundedRect(
    layer,
    x1: 262,
    y1: 222,
    x2: 738,
    y2: 778,
    radius: 62,
    color: _cream,
  );

  _roundedRect(
    layer,
    x1: 310,
    y1: 286,
    x2: 474,
    y2: 330,
    radius: 22,
    color: _amber,
  );
  img.fillCircle(
    layer,
    x: _p(446),
    y: _p(308),
    radius: _p(9),
    color: _deep,
    antialias: true,
  );

  _roundedRect(
    layer,
    x1: 310,
    y1: 366,
    x2: 678,
    y2: 398,
    radius: 16,
    color: _deep,
  );
  _roundedRect(
    layer,
    x1: 310,
    y1: 418,
    x2: 664,
    y2: 442,
    radius: 12,
    color: _mid,
  );
  _roundedRect(
    layer,
    x1: 310,
    y1: 462,
    x2: 588,
    y2: 486,
    radius: 12,
    color: _mid,
  );

  img.fillCircle(
    layer,
    x: _p(330),
    y: _p(548),
    radius: _p(18),
    color: _deep,
    antialias: true,
  );
  _roundedRect(
    layer,
    x1: 362,
    y1: 537,
    x2: 496,
    y2: 559,
    radius: 11,
    color: _soft,
  );

  return layer;
}

void _drawBall(img.Image layer) {
  const double cx = 686;
  const double cy = 650;

  img.fillCircle(
    layer,
    x: _p(cx),
    y: _p(cy + 12),
    radius: _p(155),
    color: img.ColorRgba8(0, 38, 29, 88),
    antialias: true,
  );
  img.fillCircle(
    layer,
    x: _p(cx),
    y: _p(cy),
    radius: _p(148),
    color: _deep,
    antialias: true,
  );
  img.fillCircle(
    layer,
    x: _p(cx),
    y: _p(cy),
    radius: _p(132),
    color: _cream,
    antialias: true,
  );

  final List<math.Point<double>> patches = <math.Point<double>>[];
  for (var index = 0; index < 5; index++) {
    final double angle = -math.pi / 2 + index * 2 * math.pi / 5;
    final math.Point<double> patch = math.Point<double>(
      cx + 104 * math.cos(angle),
      cy + 104 * math.sin(angle),
    );
    patches.add(patch);
    img.drawLine(
      layer,
      x1: _p(cx + 52 * math.cos(angle)),
      y1: _p(cy + 52 * math.sin(angle)),
      x2: _p(patch.x),
      y2: _p(patch.y),
      color: _deep,
      thickness: _p(10),
    );
  }

  for (final math.Point<double> patch in patches) {
    img.fillCircle(
      layer,
      x: _p(patch.x),
      y: _p(patch.y),
      radius: _p(26),
      color: _deep,
      antialias: true,
    );
  }

  final List<img.Point> center = <img.Point>[];
  for (var index = 0; index < 5; index++) {
    final double angle = -math.pi / 2 + index * 2 * math.pi / 5;
    center.add(
      img.Point(
        _p(cx + 55 * math.cos(angle)),
        _p(cy + 55 * math.sin(angle)),
      ),
    );
  }
  img.fillPolygon(layer, vertices: center, color: _deep);

  for (final math.Point<double> patch in patches) {
    final List<img.Point> inner = <img.Point>[];
    for (var index = 0; index < 5; index++) {
      final double angle = -math.pi / 2 + index * 2 * math.pi / 5;
      inner.add(
        img.Point(
          _p(patch.x + 9 * math.cos(angle)),
          _p(patch.y + 9 * math.sin(angle)),
        ),
      );
    }
    img.fillPolygon(layer, vertices: inner, color: _cream);
  }
}

img.Image _buildForeground(double tilt) {
  final img.Image symbol = img.Image(
    width: _canvas,
    height: _canvas,
    numChannels: 4,
  );
  img.fill(symbol, color: img.ColorRgba8(0, 0, 0, 0));

  final img.Image card = _buildCardLayer();
  final img.Image rotated = img.copyRotate(
    card,
    angle: tilt,
    interpolation: img.Interpolation.cubic,
  );
  final img.Image aligned = img.copyCrop(
    rotated,
    x: (rotated.width - _canvas) ~/ 2,
    y: (rotated.height - _canvas) ~/ 2,
    width: _canvas,
    height: _canvas,
  );
  img.compositeImage(symbol, aligned);
  _drawBall(symbol);

  return symbol;
}

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'تطبيق المباريات والأخبار';
  final String style = args.length > 1 ? args[1] : 'Modern';
  final double tilt = 4.0 + (_seedFor('$name|$style') % 4);

  final img.Image foregroundHigh = _buildForeground(tilt);
  final img.Image foreground = img.copyResize(
    foregroundHigh,
    width: 1024,
    height: 1024,
    interpolation: img.Interpolation.cubic,
  );

  final img.Image fullHigh = img.Image.from(_buildBackground());
  img.compositeImage(fullHigh, foregroundHigh);
  final img.Image full = img.copyResize(
    fullHigh,
    width: 1024,
    height: 1024,
    interpolation: img.Interpolation.cubic,
  );

  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File(
    '${output.path}/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));
}
