import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String displayName = args.isNotEmpty ? args[0] : 'Stress 45';
  final String style = args.length > 1 ? args[1] : 'modern';
  stdout.writeln('Generating icon for "$displayName" in "$style" style');

  final img.Image icon = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintBackground(icon);
  _drawChecklist(
    icon,
    centerX: _size ~/ 2,
    centerY: _size ~/ 2,
    cardWidth: 560,
    cardHeight: 620,
    withShadow: true,
  );

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawChecklist(
    foreground,
    centerX: _size ~/ 2,
    centerY: _size ~/ 2,
    cardWidth: 500,
    cardHeight: 580,
    withShadow: false,
  );

  final Directory outputDir = Directory('assets/icon');
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }
  File('${outputDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File('${outputDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Wrote ${outputDir.path}/app_icon.png');
  stdout.writeln('Wrote ${outputDir.path}/app_icon_foreground.png');
}

void _paintBackground(img.Image image) {
  const int topR = 9;
  const int topG = 69;
  const int topB = 65;
  const int bottomR = 22;
  const int bottomG = 113;
  const int bottomB = 102;

  for (int y = 0; y < image.height; y++) {
    final double t = y / (image.height - 1);
    final int r = _mix(topR, bottomR, t);
    final int g = _mix(topG, bottomG, t);
    final int b = _mix(topB, bottomB, t);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    image,
    x: 842,
    y: 152,
    radius: 318,
    color: img.ColorRgba8(104, 199, 180, 42),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 118,
    y: 906,
    radius: 276,
    color: img.ColorRgba8(4, 42, 39, 86),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 880,
    y: 884,
    radius: 46,
    color: img.ColorRgba8(232, 103, 74, 230),
    antialias: true,
  );
}

void _drawChecklist(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int cardWidth,
  required int cardHeight,
  required bool withShadow,
}) {
  final int left = centerX - cardWidth ~/ 2;
  final int top = centerY - cardHeight ~/ 2;
  final int right = left + cardWidth - 1;
  final int bottom = top + cardHeight - 1;
  final int cornerRadius = (cardWidth * 0.17).round();

  final img.Color cardColor = img.ColorRgba8(248, 243, 231, 255);
  final img.Color shadowColor = img.ColorRgba8(4, 36, 33, 112);
  final img.Color lineColor = img.ColorRgba8(20, 86, 79, 255);
  final img.Color accentColor = img.ColorRgba8(232, 103, 74, 255);
  final img.Color checkColor = img.ColorRgba8(255, 248, 236, 255);

  if (withShadow) {
    final int offset = (cardHeight * 0.045).round();
    img.fillRect(
      image,
      x1: left,
      y1: top + offset,
      x2: right,
      y2: bottom + offset,
      color: shadowColor,
      radius: cornerRadius,
    );
  }

  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    color: cardColor,
    radius: cornerRadius,
  );

  final List<double> rowFractions = <double>[0.26, 0.50, 0.74];
  final List<double> lineFractions = <double>[0.455, 0.34, 0.40];
  final List<bool> checked = <bool>[true, true, false];

  final int circleRadius = (cardWidth * 0.093).round();
  final int circleCenterX = left + (cardWidth * 0.20).round();
  final int lineStartX = left + (cardWidth * 0.365).round();
  final int lineHeight = (cardWidth * 0.064).round();
  final int lineRadius = lineHeight ~/ 2;
  final int outlineWidth = (cardWidth * 0.014).round().clamp(5, 12);
  final int checkThickness = (cardWidth * 0.030).round();

  for (int row = 0; row < rowFractions.length; row++) {
    final int rowCenterY = top + (cardHeight * rowFractions[row]).round();

    if (checked[row]) {
      img.fillCircle(
        image,
        x: circleCenterX,
        y: rowCenterY,
        radius: circleRadius,
        color: accentColor,
        antialias: true,
      );
      _drawCheckMark(
        image,
        centerX: circleCenterX,
        centerY: rowCenterY,
        radius: circleRadius,
        thickness: checkThickness,
        color: checkColor,
      );
    } else {
      img.fillCircle(
        image,
        x: circleCenterX,
        y: rowCenterY,
        radius: circleRadius,
        color: lineColor,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: circleCenterX,
        y: rowCenterY,
        radius: circleRadius - outlineWidth,
        color: cardColor,
        antialias: true,
      );
    }

    final int lineWidth = (cardWidth * lineFractions[row]).round();
    img.fillRect(
      image,
      x1: lineStartX,
      y1: rowCenterY - lineHeight ~/ 2,
      x2: lineStartX + lineWidth,
      y2: rowCenterY - lineHeight ~/ 2 + lineHeight - 1,
      color: lineColor,
      radius: lineRadius,
    );
  }
}

void _drawCheckMark(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int radius,
  required int thickness,
  required img.Color color,
}) {
  final int p1x = centerX + (-0.46 * radius).round();
  final int p1y = centerY + (0.02 * radius).round();
  final int p2x = centerX + (-0.13 * radius).round();
  final int p2y = centerY + (0.34 * radius).round();
  final int p3x = centerX + (0.52 * radius).round();
  final int p3y = centerY + (-0.36 * radius).round();
  final int capRadius = thickness ~/ 2;

  _stampSegment(image, p1x, p1y, p2x, p2y, capRadius, color);
  _stampSegment(image, p2x, p2y, p3x, p3y, capRadius, color);
}

void _stampSegment(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  final double dx = (x2 - x1).toDouble();
  final double dy = (y2 - y1).toDouble();
  final int steps = (dx.abs() > dy.abs() ? dx.abs() : dy.abs()).ceil() + 1;
  for (int step = 0; step <= steps; step++) {
    final double t = step / steps;
    final int x = (x1 + dx * t).round();
    final int y = (y1 + dy * t).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: radius,
      color: color,
      antialias: true,
    );
  }
}

int _mix(int start, int end, double t) =>
    (start + (end - start) * t).round().clamp(0, 255);
