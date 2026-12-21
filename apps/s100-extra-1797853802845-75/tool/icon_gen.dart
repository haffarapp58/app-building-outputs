import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _center = _size ~/ 2;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Stress 75';
  final String style = args.length > 1 ? args[1] : 'modern';
  final int seed = _stableHash('$name|$style');

  final img.Image background = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintBackground(background);
  _paintSymbol(background, seed);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintSymbol(foreground, seed);

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);
  File('${output.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated $name icon with the $style direction.');
}

void _paintBackground(img.Image image) {
  for (int y = 0; y < _size; y++) {
    final double t = y / (_size - 1);
    final int r = _lerp(13, 1, t);
    final int g = _lerp(126, 62, t);
    final int b = _lerp(109, 52, t);
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    image,
    x: 300,
    y: 250,
    radius: 620,
    color: img.ColorRgba8(112, 245, 214, 22),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 820,
    y: 850,
    radius: 420,
    color: img.ColorRgba8(0, 35, 30, 34),
    antialias: true,
  );
}

void _paintSymbol(img.Image image, int seed) {
  const int plateRadius = 328;
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: plateRadius + 6,
    color: img.ColorRgba8(126, 241, 212, 255),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: _center,
    y: _center,
    radius: plateRadius,
    color: img.ColorRgba8(0, 68, 59, 255),
    antialias: true,
  );

  const int ringRadius = 270;
  const int dotRadius = 10;
  const int completedDots = 45;
  final double startAngle = -math.pi / 2 + (seed % 5) * 0.018;

  for (int index = 0; index < 75; index++) {
    final double angle = startAngle + (math.pi * 2 / 75) * index;
    final int x = (_center + math.cos(angle) * ringRadius).round();
    final int y = (_center + math.sin(angle) * ringRadius).round();
    final bool completed = index < completedDots;
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: dotRadius,
      color: completed
          ? img.ColorRgba8(156, 247, 223, 255)
          : img.ColorRgba8(255, 255, 255, 150),
      antialias: true,
    );
  }

  img.compositeImage(image, _renderCheck());
}

img.Image _renderCheck() {
  const int scale = 3;
  final img.Image layer = img.Image(
    width: _size * scale,
    height: _size * scale,
    numChannels: 4,
  );
  img.fill(layer, color: img.ColorRgba8(0, 0, 0, 0));

  final img.Color checkColor = img.ColorRgba8(255, 255, 255, 255);
  img.drawLine(
    layer,
    x1: 390 * scale,
    y1: 512 * scale,
    x2: 474 * scale,
    y2: 598 * scale,
    color: checkColor,
    thickness: 60 * scale,
  );
  img.drawLine(
    layer,
    x1: 474 * scale,
    y1: 598 * scale,
    x2: 646 * scale,
    y2: 416 * scale,
    color: checkColor,
    thickness: 60 * scale,
  );

  return img.copyResize(
    layer,
    width: _size,
    height: _size,
    interpolation: img.Interpolation.average,
  );
}

int _lerp(int start, int end, double t) =>
    (start + (end - start) * t).round().clamp(0, 255).toInt();

int _stableHash(String value) {
  int hash = 17;
  for (final int codeUnit in value.codeUnits) {
    hash = (hash * 31 + codeUnit) & 0x7fffffff;
  }
  return hash;
}
