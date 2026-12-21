import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 19';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final seed = <int>[...name.codeUnits, ...style.codeUnits]
      .fold<int>(0, (value, unit) => (value * 31 + unit) & 0x7fffffff);
  final accents = <img.Color>[
    img.ColorRgba8(242, 166, 90, 255),
    img.ColorRgba8(244, 195, 106, 255),
    img.ColorRgba8(196, 171, 245, 255),
  ];
  final accent = accents[seed % accents.length];

  final full = img.Image(width: _size, height: _size, numChannels: 4);
  _drawBackground(full);
  _drawSymbol(full, accent: accent, transparent: false);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  _drawSymbol(foreground, accent: accent, transparent: true);

  final directory = Directory('assets/icon');
  directory.createSync(recursive: true);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}

void _drawBackground(img.Image image) {
  final deep = img.ColorRgba8(6, 54, 49, 255);
  final mid = img.ColorRgba8(11, 86, 76, 255);
  final lift = img.ColorRgba8(18, 111, 97, 255);

  img.fill(image, color: deep);
  img.fillCircle(
    image,
    x: 842,
    y: 152,
    radius: 340,
    color: mid,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 118,
    y: 918,
    radius: 292,
    color: lift,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 842,
    y: 152,
    radius: 236,
    color: lift,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 842,
    y: 152,
    radius: 204,
    color: mid,
    antialias: true,
  );
}

void _drawSymbol(
  img.Image image, {
  required img.Color accent,
  required bool transparent,
}) {
  const left = 192;
  const top = 192;
  const right = 832;
  const bottom = 832;
  const radius = 168;
  final card = img.ColorRgba8(244, 251, 247, 255);
  final ink = img.ColorRgba8(9, 70, 62, 255);
  final softInk = img.ColorRgba8(194, 214, 206, 255);
  final openRing = img.ColorRgba8(170, 198, 188, 255);
  final shadow = transparent
      ? img.ColorRgba8(2, 30, 27, 80)
      : img.ColorRgba8(4, 43, 39, 255);

  img.fillRect(
    image,
    x1: left + 10,
    y1: top + 16,
    x2: right + 10,
    y2: bottom + 16,
    radius: radius,
    color: shadow,
  );
  img.fillRect(
    image,
    x1: left,
    y1: top,
    x2: right,
    y2: bottom,
    radius: radius,
    color: card,
  );

  final rows = <int>[356, 512, 668];
  for (var index = 0; index < rows.length; index++) {
    final y = rows[index];
    final done = index < 2;
    img.fillCircle(
      image,
      x: 300,
      y: y,
      radius: 48,
      color: done ? ink : card,
      antialias: true,
    );
    if (!done) {
      img.fillCircle(
        image,
        x: 300,
        y: y,
        radius: 48,
        color: openRing,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: 300,
        y: y,
        radius: 36,
        color: card,
        antialias: true,
      );
    } else {
      _drawCheck(image, centerX: 300, centerY: y);
    }

    img.fillRect(
      image,
      x1: 386,
      y1: y - 13,
      x2: index == 2 ? 672 : 714,
      y2: y + 13,
      radius: 13,
      color: done ? ink : softInk,
    );
  }

  _drawSparkle(image, x: 742, y: 294, color: accent);
  img.fillCircle(
    image,
    x: 686,
    y: 262,
    radius: 9,
    color: accent,
    antialias: true,
  );
}

void _drawCheck(img.Image image, {required int centerX, required int centerY}) {
  final white = img.ColorRgba8(244, 251, 247, 255);
  _drawCapsule(
    image,
    x1: centerX - 22,
    y1: centerY,
    x2: centerX - 5,
    y2: centerY + 18,
    radius: 8,
    color: white,
  );
  _drawCapsule(
    image,
    x1: centerX - 5,
    y1: centerY + 18,
    x2: centerX + 24,
    y2: centerY - 21,
    radius: 8,
    color: white,
  );
}

void _drawCapsule(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int radius,
  required img.Color color,
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final distance = math.sqrt(dx * dx + dy * dy);
  final steps = math.max(1, (distance / 2).ceil());
  for (var step = 0; step <= steps; step++) {
    final t = step / steps;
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

void _drawSparkle(
  img.Image image, {
  required int x,
  required int y,
  required img.Color color,
}) {
  const outer = 34;
  const inner = 8;
  final vertices = <img.Point>[
    img.Point(x, y - outer),
    img.Point(x + inner, y - inner),
    img.Point(x + outer, y),
    img.Point(x + inner, y + inner),
    img.Point(x, y + outer),
    img.Point(x - inner, y + inner),
    img.Point(x - outer, y),
    img.Point(x - inner, y - inner),
  ];
  img.fillPolygon(image, vertices: vertices, color: color);
}
