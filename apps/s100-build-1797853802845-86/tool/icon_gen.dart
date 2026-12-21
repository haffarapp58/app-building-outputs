import 'dart:io';

import 'package:image/image.dart' as img;

class _Palette {
  _Palette({
    required this.background,
    required this.backgroundAccent,
    required this.card,
    required this.accent,
    required this.line,
    required this.lineStrong,
  });

  final img.Color background;
  final img.Color backgroundAccent;
  final img.Color card;
  final img.Color accent;
  final img.Color line;
  final img.Color lineStrong;
}

final List<_Palette> _palettes = <_Palette>[
  _Palette(
    background: img.ColorRgb8(49, 46, 129),
    backgroundAccent: img.ColorRgb8(67, 56, 202),
    card: img.ColorRgb8(248, 250, 252),
    accent: img.ColorRgb8(52, 211, 153),
    line: img.ColorRgb8(203, 213, 225),
    lineStrong: img.ColorRgb8(71, 85, 105),
  ),
  _Palette(
    background: img.ColorRgb8(19, 78, 74),
    backgroundAccent: img.ColorRgb8(15, 118, 110),
    card: img.ColorRgb8(248, 250, 252),
    accent: img.ColorRgb8(251, 191, 36),
    line: img.ColorRgb8(203, 213, 225),
    lineStrong: img.ColorRgb8(51, 65, 85),
  ),
  _Palette(
    background: img.ColorRgb8(76, 29, 149),
    backgroundAccent: img.ColorRgb8(109, 40, 217),
    card: img.ColorRgb8(250, 245, 255),
    accent: img.ColorRgb8(251, 113, 133),
    line: img.ColorRgb8(221, 214, 254),
    lineStrong: img.ColorRgb8(76, 29, 149),
  ),
  _Palette(
    background: img.ColorRgb8(23, 37, 84),
    backgroundAccent: img.ColorRgb8(29, 78, 216),
    card: img.ColorRgb8(248, 250, 252),
    accent: img.ColorRgb8(163, 230, 53),
    line: img.ColorRgb8(203, 213, 225),
    lineStrong: img.ColorRgb8(30, 41, 59),
  ),
];

int _seedFor(String value) {
  var hash = 0x811c9dc5;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

void _drawCheck(img.Image image, int cx, int cy, int boxRadius, img.Color color) {
  final thickness = (boxRadius * 0.3).round();
  final x1 = cx - (boxRadius * 0.42).round();
  final y1 = cy + (boxRadius * 0.02).round();
  final x2 = cx - (boxRadius * 0.08).round();
  final y2 = cy + (boxRadius * 0.34).round();
  final x3 = cx + (boxRadius * 0.44).round();
  final y3 = cy - (boxRadius * 0.32).round();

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
  img.drawLine(
    image,
    x1: x2,
    y1: y2,
    x2: x3,
    y2: y3,
    color: color,
    thickness: thickness,
    antialias: true,
  );

  final cap = (thickness / 2).round();
  for (final point in <List<int>>[
    <int>[x1, y1],
    <int>[x2, y2],
    <int>[x3, y3],
  ]) {
    img.fillCircle(
      image,
      x: point[0],
      y: point[1],
      radius: cap,
      color: color,
      antialias: true,
    );
  }
}

void _drawSymbol(
  img.Image image,
  _Palette palette,
  int center,
  int symbolSize, {
  required bool withBackground,
}) {
  if (withBackground) {
    img.fill(image, color: palette.background);
    img.fillCircle(
      image,
      x: center + 310,
      y: center - 330,
      radius: 300,
      color: palette.backgroundAccent,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: center - 340,
      y: center + 340,
      radius: 250,
      color: palette.backgroundAccent,
      antialias: true,
    );
  }

  final size = symbolSize;
  final left = center - size ~/ 2;
  final top = center - size ~/ 2;
  final radius = (size * 0.24).round();
  final shadowOffset = (size * 0.035).round();

  img.fillRect(
    image,
    x1: left + shadowOffset,
    y1: top + shadowOffset * 2,
    x2: left + size + shadowOffset,
    y2: top + size + shadowOffset * 2,
    radius: radius,
    color: img.ColorRgba8(15, 23, 42, 95),
  );
  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: left + size,
    y2: top + size,
    radius: radius,
    color: palette.card,
  );

  final rowSpacing = (size * 0.24).round();
  final rowYs = <int>[center - rowSpacing, center, center + rowSpacing];
  final boxX = left + (size * 0.21).round();
  final boxRadius = (size * 0.075).round();
  final lineStart = left + (size * 0.35).round();
  final lineEnd = left + (size * 0.79).round();
  final lineThickness = (size * 0.055).round();

  for (var i = 0; i < rowYs.length; i++) {
    final y = rowYs[i];
    if (i < 2) {
      img.fillCircle(
        image,
        x: boxX,
        y: y,
        radius: boxRadius,
        color: palette.accent,
        antialias: true,
      );
      _drawCheck(image, boxX, y, boxRadius, palette.card);
    } else {
      img.fillCircle(
        image,
        x: boxX,
        y: y,
        radius: boxRadius,
        color: palette.line,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: boxX,
        y: y,
        radius: boxRadius - (size * 0.018).round(),
        color: palette.card,
        antialias: true,
      );
    }

    img.fillRect(
      image,
      x1: lineStart,
      y1: y - lineThickness ~/ 2,
      x2: lineEnd,
      y2: y + lineThickness ~/ 2,
      radius: lineThickness ~/ 2,
      color: i < 2 ? palette.lineStrong : palette.line,
    );
  }
}

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Stress 86';
  final style = args.length > 1 ? args[1] : 'modern';
  final seed = _seedFor('$displayName|$style');
  final palette = _palettes[seed % _palettes.length];

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);

  final icon = img.Image(width: 1024, height: 1024, numChannels: 4);
  _drawSymbol(
    icon,
    palette,
    512,
    600,
    withBackground: true,
  );
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(
    foreground,
    palette,
    512,
    560,
    withBackground: false,
  );
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}
