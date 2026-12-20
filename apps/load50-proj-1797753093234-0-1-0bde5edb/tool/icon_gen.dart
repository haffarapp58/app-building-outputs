import 'dart:io';

import 'package:image/image.dart' as img;

const int canvasSize = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);

  final img.Image appIcon = _renderIcon(withBackground: true);
  final img.Image foreground = _renderIcon(withBackground: false);

  final File appIconFile = File('${outDir.path}/app_icon.png');
  final File foregroundFile = File('${outDir.path}/app_icon_foreground.png');

  appIconFile.writeAsBytesSync(img.encodePng(appIcon));
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated $name ($style) icons: ${appIconFile.path}, '
    '${foregroundFile.path}',
  );
}

img.Image _renderIcon({required bool withBackground}) {
  final img.Image image = img.Image(
    width: canvasSize,
    height: canvasSize,
    numChannels: 4,
  );

  if (withBackground) {
    _paintBackground(image);
  }

  // A rounded checklist card floating over the background.
  const int cardLeft = 286;
  const int cardTop = 258;
  const int cardRight = 738;
  const int cardBottom = 766;
  const int cardRadius = 84;

  if (withBackground) {
    img.fillRect(
      image,
      x1: cardLeft + 4,
      y1: cardTop + 26,
      x2: cardRight - 4,
      y2: cardBottom + 26,
      radius: cardRadius,
      color: _color(0x04, 0x2A, 0x26),
    );
  }

  img.fillRect(
    image,
    x1: cardLeft,
    y1: cardTop,
    x2: cardRight,
    y2: cardBottom,
    radius: cardRadius,
    color: _color(0xE9, 0xFF, 0xFA),
  );

  const List<int> rowCenters = <int>[388, 512, 636];
  const int boxLeft = 344;
  const int boxSize = 78;
  const int boxRadius = 24;

  for (int row = 0; row < rowCenters.length; row++) {
    final int cy = rowCenters[row];
    final bool checked = row < 2;
    final int boxTop = cy - boxSize ~/ 2;
    final int boxRight = boxLeft + boxSize;
    final int boxBottom = boxTop + boxSize;

    if (checked) {
      img.fillRect(
        image,
        x1: boxLeft,
        y1: boxTop,
        x2: boxRight,
        y2: boxBottom,
        radius: boxRadius,
        color: _color(0x04, 0x6A, 0x5E),
      );
      _drawCheckMark(
        image,
        leftX: boxLeft + 19,
        middleX: boxLeft + 38,
        rightX: boxRight - 15,
        centerY: cy,
        thickness: 10,
        color: _color(0xFF, 0xFF, 0xFF),
      );
    } else {
      img.fillRect(
        image,
        x1: boxLeft,
        y1: boxTop,
        x2: boxRight,
        y2: boxBottom,
        radius: boxRadius,
        color: _color(0x8F, 0xD3, 0xC4),
      );
      img.fillRect(
        image,
        x1: boxLeft + 10,
        y1: boxTop + 10,
        x2: boxRight - 10,
        y2: boxBottom - 10,
        radius: boxRadius - 8,
        color: _color(0xD9, 0xF8, 0xF0),
      );
    }

    // Main checklist line.
    img.fillRect(
      image,
      x1: 456,
      y1: cy - 28,
      x2: 676,
      y2: cy + 2,
      radius: 15,
      color: checked ? _color(0x1C, 0x7E, 0x71) : _color(0x8F, 0xCF, 0xC3),
    );

    // Short secondary line under it.
    img.fillRect(
      image,
      x1: 456,
      y1: cy + 14,
      x2: 602,
      y2: cy + 30,
      radius: 8,
      color: checked ? _color(0x9A, 0xDC, 0xCF) : _color(0xBF, 0xE8, 0xE0),
    );
  }

  return image;
}

void _paintBackground(img.Image image) {
  final img.Color top = _color(0x04, 0x2E, 0x2B);
  final img.Color bottom = _color(0x0B, 0x70, 0x66);
  for (int y = 0; y < canvasSize; y++) {
    final double t = y / (canvasSize - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: canvasSize - 1,
      y2: y,
      color: _lerp(top, bottom, t),
    );
  }

  // Soft tonal halo behind the checklist.
  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 404,
    color: _color(0x0B, 0x59, 0x51),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 512,
    radius: 356,
    color: _color(0x0D, 0x65, 0x5B),
    antialias: true,
  );

  // Small deterministic accent dots.
  img.fillCircle(
    image,
    x: 826,
    y: 252,
    radius: 30,
    color: _color(0x7C, 0xE3, 0xCF),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 204,
    y: 798,
    radius: 22,
    color: _color(0x4C, 0xBF, 0xAC),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 224,
    y: 242,
    radius: 14,
    color: _color(0x3F, 0xB3, 0xA2),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 822,
    y: 800,
    radius: 16,
    color: _color(0x3F, 0xB3, 0xA2),
    antialias: true,
  );
}

void _drawCheckMark(
  img.Image image, {
  required int leftX,
  required int middleX,
  required int rightX,
  required int centerY,
  required int thickness,
  required img.Color color,
}) {
  final int startY = centerY + 1;
  final int middleY = centerY + 20;
  final int endY = centerY - 16;

  _thickLine(image, leftX, startY, middleX, middleY, thickness, color);
  _thickLine(image, middleX, middleY, rightX, endY, thickness, color);
}

void _thickLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int thickness,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: thickness,
    antialias: true,
  );
  final int capRadius = thickness ~/ 2;
  img.fillCircle(
    image,
    x: x1,
    y: y1,
    radius: capRadius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2,
    y: y2,
    radius: capRadius,
    color: color,
    antialias: true,
  );
}

img.Color _color(int r, int g, int b, [int a = 255]) =>
    img.ColorRgba8(r, g, b, a);

img.Color _lerp(img.Color a, img.Color b, double t) {
  return _color(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
  );
}
