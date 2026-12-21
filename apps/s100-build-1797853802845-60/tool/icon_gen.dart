import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _supersample = 2;
const int _canvasSize = _outputSize * _supersample;

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln(
      'Usage: dart run tool/icon_gen.dart <display name> <design style>',
    );
    exitCode = 64;
    return;
  }
  final displayName = args[0].trim();
  final designStyle = args[1].trim();

  Directory('assets/icon').createSync(recursive: true);
  final appIcon = _finish(_renderAppIcon());
  final foreground = _finish(_renderForeground());
  File(
    'assets/icon/app_icon.png',
  ).writeAsBytesSync(img.encodePng(appIcon));
  File(
    'assets/icon/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated the $displayName icon in $designStyle style: '
    'assets/icon/app_icon.png and assets/icon/app_icon_foreground.png',
  );
}

img.Image _renderAppIcon() {
  final image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 3,
  );
  img.fill(image, color: _rgb(0x0B5B50));
  _disc(image, 900, 80, 430, _rgb(0x0F665A));
  _disc(image, 60, 1010, 450, _rgb(0x084A41));
  _disc(image, 120, 110, 150, _rgb(0x137467));

  _disc(image, 512, 512, 392, _rgb(0x0F6D5F));
  _arcStroke(
    image,
    cx: 512,
    cy: 512,
    radius: 378,
    thickness: 10,
    startDeg: 0,
    endDeg: 360,
    color: _rgb(0x238475),
  );
  _drawMotif(image, 1.15);
  return image;
}

img.Image _renderForeground() {
  final image = img.Image(
    width: _canvasSize,
    height: _canvasSize,
    numChannels: 4,
  );
  img.fill(image, color: img.ColorRgba8(15, 109, 95, 0));

  _disc(image, 512, 512, 320, _rgb(0x0F6D5F));
  _arcStroke(
    image,
    cx: 512,
    cy: 512,
    radius: 311,
    thickness: 7,
    startDeg: 0,
    endDeg: 360,
    color: _rgb(0x238475),
  );
  _drawMotif(image, 0.95);
  return image;
}

void _drawMotif(img.Image image, double factor) {
  const center = 512.0;

  _arcStroke(
    image,
    cx: center,
    cy: center,
    radius: 262 * factor,
    thickness: 56 * factor,
    startDeg: -60,
    endDeg: 240,
    color: _rgb(0x8FE3CF),
  );

  _disc(
    image,
    center,
    center - 262 * factor,
    25 * factor,
    _rgb(0xFFC857),
  );

  final halfWidth = 144 * factor;
  final halfHeight = 160 * factor;
  _roundRect(
    image,
    left: center - halfWidth,
    top: center - halfHeight + 12 * factor,
    right: center + halfWidth,
    bottom: center + halfHeight + 12 * factor,
    radius: 46 * factor,
    color: _rgb(0x0A4F45),
  );
  _roundRect(
    image,
    left: center - halfWidth,
    top: center - halfHeight,
    right: center + halfWidth,
    bottom: center + halfHeight,
    radius: 46 * factor,
    color: _rgb(0xFFF6E8),
  );

  const rowOffsets = [-84.0, 0.0, 84.0];
  const lineLengths = [148.0, 122.0, 136.0];

  for (var index = 0; index < rowOffsets.length; index++) {
    final rowY = center + rowOffsets[index] * factor;
    final checkX = center - 90 * factor;
    final isChecked = index < 2;

    if (isChecked) {
      _disc(image, checkX, rowY, 23 * factor, _rgb(0x0E7667));
      _thickLine(
        image,
        checkX - 10 * factor,
        rowY + 1 * factor,
        checkX - 3 * factor,
        rowY + 8 * factor,
        6.5 * factor,
        _rgb(0xFFFBF2),
      );
      _thickLine(
        image,
        checkX - 3 * factor,
        rowY + 8 * factor,
        checkX + 11 * factor,
        rowY - 8 * factor,
        6.5 * factor,
        _rgb(0xFFFBF2),
      );
    } else {
      _disc(image, checkX, rowY, 23 * factor, _rgb(0x6FA69B));
      _disc(image, checkX, rowY, 14 * factor, _rgb(0xFFF6E8));
    }

    final lineStart = center - 48 * factor;
    final lineEnd = lineStart + lineLengths[index] * factor;
    _thickLine(
      image,
      lineStart,
      rowY,
      lineEnd,
      rowY,
      22 * factor,
      isChecked ? _rgb(0x2C6F63) : _rgb(0xC2DAD2),
    );
  }
}

img.Image _finish(img.Image canvas) {
  return img.copyResize(
    canvas,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.average,
    maintainAspect: true,
  );
}

img.Color _rgb(int hex) {
  return img.ColorRgb8((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF);
}

void _disc(
    img.Image image, double cx, double cy, double radius, img.Color color) {
  img.fillCircle(
    image,
    x: (cx * _supersample).round(),
    y: (cy * _supersample).round(),
    radius: (radius * _supersample).round(),
    color: color,
    antialias: true,
  );
}

void _arcStroke(
  img.Image image, {
  required double cx,
  required double cy,
  required double radius,
  required double thickness,
  required double startDeg,
  required double endDeg,
  required img.Color color,
}) {
  final scaledRadius = radius * _supersample;
  final halfThickness = thickness * _supersample / 2;
  final sweep = (endDeg - startDeg).abs() * math.pi / 180;
  final steps = math.max(
    1,
    (scaledRadius * sweep / (halfThickness * 0.55)).ceil(),
  );

  for (var step = 0; step <= steps; step++) {
    final angle =
        (startDeg + (endDeg - startDeg) * step / steps) * math.pi / 180;
    final x = cx * _supersample + scaledRadius * math.cos(angle);
    final y = cy * _supersample + scaledRadius * math.sin(angle);
    img.fillCircle(
      image,
      x: x.round(),
      y: y.round(),
      radius: halfThickness.round(),
      color: color,
      antialias: true,
    );
  }
}

void _thickLine(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double thickness,
  img.Color color,
) {
  final scaledX1 = x1 * _supersample;
  final scaledY1 = y1 * _supersample;
  final scaledX2 = x2 * _supersample;
  final scaledY2 = y2 * _supersample;
  final scaledThickness = thickness * _supersample;
  final cap = (scaledThickness / 2).round();

  img.drawLine(
    image,
    x1: scaledX1.round(),
    y1: scaledY1.round(),
    x2: scaledX2.round(),
    y2: scaledY2.round(),
    color: color,
    thickness: scaledThickness,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: scaledX1.round(),
    y: scaledY1.round(),
    radius: cap,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: scaledX2.round(),
    y: scaledY2.round(),
    radius: cap,
    color: color,
    antialias: true,
  );
}

void _roundRect(
  img.Image image, {
  required double left,
  required double top,
  required double right,
  required double bottom,
  required double radius,
  required img.Color color,
}) {
  img.fillRect(
    image,
    x1: (left * _supersample).round(),
    y1: (top * _supersample).round(),
    x2: (right * _supersample).round(),
    y2: (bottom * _supersample).round(),
    radius: radius * _supersample,
    color: color,
  );
}
