import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 56';
  final style = args.length > 1 ? args[1] : 'modern';
  final accent = _accentFor(style, name);

  final background = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(background, color: img.ColorRgba8(0x0B, 0x3B, 0x2E, 0xFF));
  img.fillCircle(
    background,
    x: 512,
    y: 512,
    radius: 430,
    color: img.ColorRgba8(0x10, 0x4A, 0x38, 0xFF),
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 786,
    y: 252,
    radius: 112,
    color: img.ColorRgba8(0x18, 0x5C, 0x45, 0xFF),
    antialias: true,
  );
  _drawChecklist(
    background,
    scale: 1.0,
    bar: img.ColorRgba8(0xD6, 0xF5, 0xE5, 0xFF),
    filled: accent,
    check: img.ColorRgba8(0x0B, 0x3B, 0x2E, 0xFF),
    outline: img.ColorRgba8(0x8F, 0xD9, 0xB6, 0xFF),
    emptyBar: img.ColorRgba8(0x6F, 0xB8, 0x94, 0xFF),
  );

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0x00, 0x00, 0x00, 0x00));
  _drawChecklist(
    foreground,
    scale: 0.74,
    bar: img.ColorRgba8(0x2E, 0x9E, 0x6B, 0xFF),
    filled: accent,
    check: img.ColorRgba8(0x0B, 0x3B, 0x2E, 0xFF),
    outline: img.ColorRgba8(0x2E, 0x9E, 0x6B, 0xFF),
    emptyBar: img.ColorRgba8(0x6F, 0xC2, 0x99, 0xFF),
  );

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated checklist icon for $name ($style).');
}

img.Color _accentFor(String style, String name) {
  final seed = '$style|$name'.codeUnits.fold<int>(
    7,
    (int hash, int unit) => (hash * 31 + unit) & 0x7fffffff,
  );
  final accents = <img.Color>[
    img.ColorRgba8(0xF2, 0xC1, 0x4E, 0xFF),
    img.ColorRgba8(0xF2, 0x9E, 0x6B, 0xFF),
    img.ColorRgba8(0x6F, 0xD1, 0xC8, 0xFF),
    img.ColorRgba8(0xC9, 0xA7, 0xF5, 0xFF),
    img.ColorRgba8(0x9B, 0xD8, 0x6B, 0xFF),
  ];
  return accents[seed % accents.length];
}

void _drawChecklist(
  img.Image image, {
  required double scale,
  required img.Color bar,
  required img.Color filled,
  required img.Color check,
  required img.Color outline,
  required img.Color emptyBar,
}) {
  int sx(num value) => (512 + (value - 512) * scale).round();
  int sy(num value) => (512 + (value - 512) * scale).round();
  int ss(num value) => (value * scale).round();

  const List<int> rowY = <int>[340, 512, 684];
  const List<int> barEnds = <int>[746, 682, 714];
  const int circleX = 330;
  const int barStart = 424;
  const int circleRadius = 54;

  for (var row = 0; row < rowY.length; row++) {
    final cy = rowY[row];
    final isDone = row < 2;

    _capsule(
      image,
      sx(barStart),
      sy(cy),
      sx(barEnds[row]),
      sy(cy),
      ss(23),
      isDone ? bar : emptyBar,
    );

    final cx = sx(circleX);
    final radius = ss(circleRadius);
    if (isDone) {
      img.fillCircle(
        image,
        x: cx,
        y: sy(cy),
        radius: radius,
        color: filled,
        antialias: true,
      );

      final List<List<int>> checkPoints = <List<int>>[
        <int>[circleX - 20, cy + 2],
        <int>[circleX - 4, cy + 20],
        <int>[circleX + 24, cy - 18],
      ];
      for (var i = 0; i < checkPoints.length - 1; i++) {
        img.drawLine(
          image,
          x1: sx(checkPoints[i][0]),
          y1: sy(checkPoints[i][1]),
          x2: sx(checkPoints[i + 1][0]),
          y2: sy(checkPoints[i + 1][1]),
          color: check,
          thickness: ss(11),
          antialias: true,
        );
      }
      for (final List<int> point in checkPoints) {
        img.fillCircle(
          image,
          x: sx(point[0]),
          y: sy(point[1]),
          radius: ss(5.5),
          color: check,
          antialias: true,
        );
      }
    } else {
      _ring(
        image,
        cx: cx,
        cy: sy(cy),
        radius: radius,
        thickness: ss(10),
        color: outline,
      );
    }
  }
}

void _ring(
  img.Image image, {
  required int cx,
  required int cy,
  required int radius,
  required int thickness,
  required img.Color color,
}) {
  const int segments = 720;
  final dotRadius = (thickness / 2).ceil();
  for (var i = 0; i < segments; i++) {
    final angle = (i / segments) * 2 * math.pi;
    img.fillCircle(
      image,
      x: cx + (radius * math.cos(angle)).round(),
      y: cy + (radius * math.sin(angle)).round(),
      radius: dotRadius,
      color: color,
    );
  }
}

void _capsule(
  img.Image image,
  int x1,
  int y1,
  int x2,
  int y2,
  int radius,
  img.Color color,
) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    color: color,
    thickness: radius * 2,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x1,
    y: y1,
    radius: radius,
    color: color,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: x2,
    y: y2,
    radius: radius,
    color: color,
    antialias: true,
  );
}
