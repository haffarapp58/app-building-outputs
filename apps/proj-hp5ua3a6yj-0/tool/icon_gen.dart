import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const _canvas = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'أكواد ومشاركات';
  final style = args.length > 1 ? args[1] : 'Signature';

  final outputDir = Directory('assets/icon')..createSync(recursive: true);

  final appIcon = _render(withBackground: true);
  final foreground = _render(withBackground: false);

  File('${outputDir.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(appIcon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for "$name" in $style style.');
}

img.Image _render({required bool withBackground}) {
  final image = img.Image(width: _canvas, height: _canvas, numChannels: 4);

  if (withBackground) {
    _paintBackground(image);
  } else {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  }

  final shadow = img.ColorRgba8(0, 0, 0, 56);
  img.fillRect(
    image,
    x1: 246,
    y1: 302,
    x2: 798,
    y2: 792,
    radius: 96,
    color: shadow,
  );

  final cream = img.ColorRgba8(255, 249, 238, 255);
  img.fillRect(
    image,
    x1: 226,
    y1: 268,
    x2: 798,
    y2: 760,
    radius: 96,
    color: cream,
  );

  final ink = img.ColorRgba8(23, 63, 53, 255);
  _capsule(image, 438, 432, 350, 522, ink, 56);
  _capsule(image, 350, 522, 438, 612, ink, 56);
  _capsule(image, 586, 432, 674, 522, ink, 56);
  _capsule(image, 674, 522, 586, 612, ink, 56);

  final terracotta = img.ColorRgba8(224, 96, 58, 255);
  _capsule(image, 552, 398, 472, 646, terracotta, 54);

  img.fillRect(
    image,
    x1: 632,
    y1: 198,
    x2: 746,
    y2: 360,
    radius: 28,
    color: terracotta,
  );
  img.fillPolygon(
    image,
    vertices: [
      img.Point(632, 340),
      img.Point(746, 340),
      img.Point(746, 402),
      img.Point(689, 366),
      img.Point(632, 402),
    ],
    color: terracotta,
  );

  return image;
}

void _paintBackground(img.Image image) {
  final top = img.ColorRgba8(31, 79, 65, 255);
  final bottom = img.ColorRgba8(15, 43, 36, 255);

  for (var y = 0; y < _canvas; y++) {
    final t = y / (_canvas - 1);
    final color = img.ColorRgba8(
      (top.r + (bottom.r - top.r) * t).round(),
      (top.g + (bottom.g - top.g) * t).round(),
      (top.b + (bottom.b - top.b) * t).round(),
      255,
    );
    img.fillRect(image, x1: 0, y1: y, x2: _canvas - 1, y2: y, color: color);
  }

  img.fillCircle(
    image,
    x: 872,
    y: 128,
    radius: 310,
    color: img.ColorRgba8(215, 242, 123, 26),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 128,
    y: 924,
    radius: 300,
    color: img.ColorRgba8(255, 146, 112, 28),
    antialias: true,
  );

  for (var row = 0; row < 4; row++) {
    for (var column = 0; column < 5; column++) {
      img.fillCircle(
        image,
        x: 104 + column * 46,
        y: 742 + row * 46,
        radius: 7,
        color: img.ColorRgba8(255, 249, 238, 46),
        antialias: true,
      );
    }
  }
}

void _capsule(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  img.Color color,
  double thickness,
) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = (distance / 2).ceil();
  final radius = (thickness / 2).round();
  for (var i = 0; i <= steps; i++) {
    final t = steps == 0 ? 0.0 : i / steps;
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
