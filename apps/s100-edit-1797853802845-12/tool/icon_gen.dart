import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Stress 12';
  final style = args.length > 1 ? args[1] : 'modern';

  final directory = Directory('assets/icon')..createSync(recursive: true);

  final icon = _render(name: name, style: style, transparent: false);
  File('${directory.path}/app_icon.png').writeAsBytesSync(img.encodePng(icon));

  final foreground = _render(name: name, style: style, transparent: true);
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

int _stableHash(String value) {
  var hash = 17;
  for (final unit in value.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

img.Image _render({
  required String name,
  required String style,
  required bool transparent,
}) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);

  final base = img.ColorRgba8(18, 58, 49, 255);
  final paper = img.ColorRgba8(246, 241, 230, 255);
  final accent = img.ColorRgba8(143, 213, 177, 255);
  final ink = img.ColorRgba8(38, 82, 68, 255);
  final mark = img.ColorRgba8(47, 111, 80, 255);
  final shadow = img.ColorRgba8(5, 26, 21, 80);

  if (transparent) {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  } else {
    img.fill(image, color: base);
    img.fillCircle(
      image,
      x: 96,
      y: 120,
      radius: 440,
      color: img.ColorRgba8(45, 108, 83, 115),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 960,
      y: 930,
      radius: 470,
      color: img.ColorRgba8(143, 213, 177, 36),
      antialias: true,
    );
    img.fillCircle(
      image,
      x: 940,
      y: 40,
      radius: 260,
      color: img.ColorRgba8(246, 241, 230, 18),
      antialias: true,
    );
  }

  final seed = _stableHash('$name|$style');
  final arcStart = -165.0 + (seed % 17).toDouble();

  _drawArc(
    image,
    centerX: 512,
    centerY: 512,
    radius: 330,
    startDegrees: arcStart,
    endDegrees: arcStart + 250,
    color: accent,
    thickness: 14,
  );
  _drawArc(
    image,
    centerX: 512,
    centerY: 512,
    radius: 330,
    startDegrees: arcStart + 290,
    endDegrees: arcStart + 338,
    color: paper,
    thickness: 14,
  );

  img.fillRect(
    image,
    x1: 296,
    y1: 246,
    x2: 728,
    y2: 818,
    radius: 78,
    color: shadow,
  );

  img.fillRect(
    image,
    x1: 296,
    y1: 228,
    x2: 728,
    y2: 800,
    radius: 78,
    color: paper,
  );

  img.fillRect(
    image,
    x1: 316,
    y1: 248,
    x2: 708,
    y2: 262,
    radius: 7,
    color: img.ColorRgba8(224, 235, 224, 210),
  );

  img.fillRect(
    image,
    x1: 408,
    y1: 190,
    x2: 616,
    y2: 262,
    radius: 36,
    color: accent,
  );
  img.fillRect(
    image,
    x1: 446,
    y1: 206,
    x2: 578,
    y2: 218,
    radius: 6,
    color: img.ColorRgba8(246, 241, 230, 120),
  );

  _drawChecklistRow(
    image,
    centerY: 386,
    lineEnd: 664,
    checked: true,
    paper: paper,
    ink: ink,
    mark: mark,
  );
  _drawChecklistRow(
    image,
    centerY: 512,
    lineEnd: 690,
    checked: true,
    paper: paper,
    ink: ink,
    mark: mark,
  );
  _drawChecklistRow(
    image,
    centerY: 638,
    lineEnd: 622,
    checked: false,
    paper: paper,
    ink: ink,
    mark: mark,
  );

  img.fillRect(
    image,
    x1: 340,
    y1: 716,
    x2: 684,
    y2: 738,
    radius: 11,
    color: img.ColorRgba8(38, 82, 68, 36),
  );
  img.fillRect(
    image,
    x1: 340,
    y1: 716,
    x2: 534,
    y2: 738,
    radius: 11,
    color: mark,
  );
  img.fillCircle(
    image,
    x: 684,
    y: 727,
    radius: 11,
    color: img.ColorRgba8(224, 235, 224, 255),
  );
  img.fillCircle(image, x: 684, y: 727, radius: 6, color: mark);

  return image;
}

void _drawChecklistRow(
  img.Image image, {
  required int centerY,
  required int lineEnd,
  required bool checked,
  required img.Color paper,
  required img.Color ink,
  required img.Color mark,
}) {
  const circleX = 374;
  const circleRadius = 34;

  if (checked) {
    img.fillCircle(
      image,
      x: circleX,
      y: centerY,
      radius: circleRadius,
      color: mark,
      antialias: true,
    );
    _drawPolyline(
      image,
      points: <img.Point>[
        img.Point(circleX - 17, centerY + 1),
        img.Point(circleX - 4, centerY + 15),
        img.Point(circleX + 20, centerY - 14),
      ],
      color: paper,
      thickness: 11,
    );
  } else {
    img.fillCircle(
      image,
      x: circleX,
      y: centerY,
      radius: circleRadius,
      color: ink,
      antialias: true,
    );
    img.fillCircle(
      image,
      x: circleX,
      y: centerY,
      radius: circleRadius - 7,
      color: paper,
      antialias: true,
    );
  }

  img.fillRect(
    image,
    x1: 438,
    y1: centerY - 14,
    x2: lineEnd,
    y2: centerY + 14,
    radius: 14,
    color: ink,
  );
}

void _drawPolyline(
  img.Image image, {
  required List<img.Point> points,
  required img.Color color,
  required int thickness,
}) {
  for (var index = 0; index < points.length - 1; index++) {
    final from = points[index];
    final to = points[index + 1];
    img.drawLine(
      image,
      x1: from.xi,
      y1: from.yi,
      x2: to.xi,
      y2: to.yi,
      color: color,
      thickness: thickness,
      antialias: true,
    );
  }
}

void _drawArc(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int radius,
  required double startDegrees,
  required double endDegrees,
  required img.Color color,
  required int thickness,
}) {
  final span = (endDegrees - startDegrees).abs();
  final steps = math.max(2, (span / 1.2).ceil());
  final dotRadius = thickness ~/ 2 + 1;
  for (var step = 0; step <= steps; step++) {
    final degrees = startDegrees + (endDegrees - startDegrees) * step / steps;
    final radians = degrees * math.pi / 180.0;
    final x = (centerX + math.cos(radians) * radius).round();
    final y = (centerY + math.sin(radians) * radius).round();
    img.fillCircle(
      image,
      x: x,
      y: y,
      radius: dotRadius,
      color: color,
      blend: img.BlendMode.direct,
    );
  }
}
