import 'dart:io';

import 'package:image/image.dart' as img;

const int _canvas = 1024;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exit(64);
  }
  final String name = args[0];
  final String style = args[1];
  final bool darkStyle = style.toLowerCase().contains('dark');

  final img.Image icon = _renderIcon(darkStyle: darkStyle, background: true);
  final img.Image foreground =
      _renderIcon(darkStyle: darkStyle, background: false);

  final Directory output = Directory('assets/icon')
    ..createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated icon for $name ($style).');
}

img.ColorRgba8 _rgb(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

img.Image _renderIcon({required bool darkStyle, required bool background}) {
  final img.Image image =
      img.Image(width: _canvas, height: _canvas, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  if (background) {
    _fillVerticalGradient(
      image,
      darkStyle ? 0xFF2B2F8F : 0xFF5B67E8,
      darkStyle ? 0xFF151950 : 0xFF343AA6,
    );
    img.fillCircle(
      image,
      x: 838,
      y: 168,
      radius: 250,
      color: img.ColorRgba8(255, 255, 255, 22),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 152,
      y: 884,
      radius: 178,
      color: img.ColorRgba8(95, 224, 168, 46),
      antialias: true,
    );

    _roundedRect(
      image,
      244,
      226,
      780,
      834,
      76,
      _rgb(0x252B8A),
    );
  }

  _roundedRect(image, 244, 208, 780, 816, 76, _rgb(0xF6F7FF));

  _drawRow(
    image,
    centerY: 320,
    lineEndX: 692,
    checked: true,
  );
  _drawRow(
    image,
    centerY: 512,
    lineEndX: 704,
    checked: true,
  );
  _drawRow(
    image,
    centerY: 704,
    lineEndX: 650,
    checked: false,
  );

  return image;
}

void _drawRow(
  img.Image image, {
  required int centerY,
  required int lineEndX,
  required bool checked,
}) {
  const int circleX = 356;
  const int circleRadius = 44;
  final img.ColorRgba8 primary = _rgb(0x4F5BD5);

  if (checked) {
    final img.ColorRgba8 success = _rgb(0x1F7A4D);
    img.fillCircle(
      image,
      x: circleX,
      y: centerY,
      radius: circleRadius,
      color: success,
      antialias: true,
    );
    _thickLine(
      image,
      circleX - 21,
      centerY,
      circleX - 6,
      centerY + 15,
      _rgb(0xFFFFFF),
      14,
    );
    _thickLine(
      image,
      circleX - 6,
      centerY + 15,
      circleX + 23,
      centerY - 18,
      _rgb(0xFFFFFF),
      14,
    );
  } else {
    img.fillCircle(
      image,
      x: circleX,
      y: centerY,
      radius: 40,
      color: primary,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: circleX,
      y: centerY,
      radius: 30,
      color: _rgb(0xF6F7FF),
      antialias: true,
    );
  }

  _roundedRect(
    image,
    436,
    centerY - 17,
    lineEndX,
    centerY + 17,
    17,
    checked ? _rgb(0xC4C8F0) : _rgb(0xB3BAF1),
  );
}

void _fillVerticalGradient(img.Image image, int topHex, int bottomHex) {
  final img.ColorRgba8 top = _rgb(topHex);
  final img.ColorRgba8 bottom = _rgb(bottomHex);
  for (var y = 0; y < image.height; y++) {
    final double t = y / (image.height - 1);
    final img.ColorRgba8 row = img.ColorRgba8(
      (top.r + (bottom.r - top.r) * t).round(),
      (top.g + (bottom.g - top.g) * t).round(),
      (top.b + (bottom.b - top.b) * t).round(),
      255,
    );
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: row,
    );
  }
}

void _roundedRect(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  img.fillRect(image,
      x1: x1 + radius, y1: y1, x2: x2 - radius, y2: y2, color: color);
  img.fillRect(image,
      x1: x1, y1: y1 + radius, x2: x2, y2: y2 - radius, color: color);
  img.fillCircle(
    image,
    x: x1 + radius,
    y: y1 + radius,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2 - radius,
    y: y1 + radius,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x1 + radius,
    y: y2 - radius,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2 - radius,
    y: y2 - radius,
    radius: radius,
    color: color,
    antialias: true,
  );
}

void _thickLine(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  img.Color color,
  int thickness,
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
