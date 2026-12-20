import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const int _safeMin = 174;
const int _safeMax = 850;

img.ColorRgba8 _rgba(int r, int g, int b, [int a = 255]) {
  return img.ColorRgba8(r, g, b, a);
}

class _Palette {
  const _Palette({
    required this.bgStart,
    required this.bgMid,
    required this.bgEnd,
    required this.halo,
    required this.warm,
    required this.mintDot,
    required this.coralDot,
    required this.gold,
    required this.onGold,
    required this.coral,
    required this.onCoral,
    required this.cream,
    required this.ink,
    required this.inkSoft,
    required this.shadow,
  });

  final img.Color bgStart;
  final img.Color bgMid;
  final img.Color bgEnd;
  final img.Color halo;
  final img.Color warm;
  final img.Color mintDot;
  final img.Color coralDot;
  final img.Color gold;
  final img.Color onGold;
  final img.Color coral;
  final img.Color onCoral;
  final img.Color cream;
  final img.Color ink;
  final img.Color inkSoft;
  final img.Color shadow;
}

_Palette _paletteFor(String style) {
  final key = style.toLowerCase();
  if (key.contains('minimal') || key.contains('mono')) {
    return _Palette(
      bgStart: _rgba(14, 26, 22),
      bgMid: _rgba(26, 48, 40),
      bgEnd: _rgba(40, 76, 62),
      halo: _rgba(255, 255, 255, 26),
      warm: _rgba(255, 209, 102),
      mintDot: _rgba(255, 255, 255, 170),
      coralDot: _rgba(255, 209, 102),
      gold: _rgba(255, 209, 102),
      onGold: _rgba(20, 35, 30),
      coral: _rgba(255, 255, 255),
      onCoral: _rgba(20, 35, 30),
      cream: _rgba(250, 247, 240),
      ink: _rgba(22, 40, 34),
      inkSoft: _rgba(160, 178, 170),
      shadow: _rgba(0, 10, 8, 110),
    );
  }
  if (key.contains('playful') || key.contains('vibrant')) {
    return _Palette(
      bgStart: _rgba(47, 24, 92),
      bgMid: _rgba(88, 45, 146),
      bgEnd: _rgba(128, 66, 168),
      halo: _rgba(255, 196, 120, 64),
      warm: _rgba(255, 170, 92),
      mintDot: _rgba(126, 232, 210),
      coralDot: _rgba(255, 170, 92),
      gold: _rgba(255, 204, 92),
      onGold: _rgba(48, 28, 72),
      coral: _rgba(255, 122, 144),
      onCoral: _rgba(56, 24, 70),
      cream: _rgba(255, 249, 238),
      ink: _rgba(53, 31, 84),
      inkSoft: _rgba(182, 166, 196),
      shadow: _rgba(20, 8, 45, 110),
    );
  }
  return _Palette(
    bgStart: _rgba(6, 51, 40),
    bgMid: _rgba(11, 94, 71),
    bgEnd: _rgba(21, 132, 98),
    halo: _rgba(116, 226, 187, 64),
    warm: _rgba(255, 200, 87),
    mintDot: _rgba(126, 224, 186),
    coralDot: _rgba(255, 107, 94),
    gold: _rgba(255, 200, 87),
    onGold: _rgba(20, 63, 52),
    coral: _rgba(255, 107, 94),
    onCoral: _rgba(255, 248, 232),
    cream: _rgba(255, 248, 232),
    ink: _rgba(20, 63, 52),
    inkSoft: _rgba(157, 180, 169),
    shadow: _rgba(2, 27, 20, 110),
  );
}

int _channel(num a, num b, double t) {
  return (a + (b - a) * t).round().clamp(0, 255);
}

void _paintBackground(img.Image image, _Palette palette) {
  final start = palette.bgStart;
  final mid = palette.bgMid;
  final end = palette.bgEnd;

  for (var y = 0; y < _size; y++) {
    final ty = y / (_size - 1);
    for (var x = 0; x < _size; x++) {
      final tx = x / (_size - 1);
      final t = (tx * 0.44 + ty * 0.56).clamp(0.0, 1.0);
      final int r;
      final int g;
      final int b;
      if (t < 0.5) {
        final k = t / 0.5;
        r = _channel(start.r, mid.r, k);
        g = _channel(start.g, mid.g, k);
        b = _channel(start.b, mid.b, k);
      } else {
        final k = (t - 0.5) / 0.5;
        r = _channel(mid.r, end.r, k);
        g = _channel(mid.g, end.g, k);
        b = _channel(mid.b, end.b, k);
      }
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }

  img.fillCircle(
    image,
    x: 902,
    y: 82,
    radius: 360,
    color: palette.halo,
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 74,
    y: 968,
    radius: 270,
    color: palette.warm,
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 142,
    y: 208,
    radius: 28,
    color: palette.coralDot,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 202,
    y: 142,
    radius: 11,
    color: palette.cream,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 870,
    y: 864,
    radius: 34,
    color: palette.mintDot,
    antialias: true,
  );
}

void _drawThickSegment(
  img.Image image, {
  required double x1,
  required double y1,
  required double x2,
  required double y2,
  required img.Color color,
  required int stroke,
}) {
  final dx = x2 - x1;
  final dy = y2 - y1;
  final length = math.sqrt(dx * dx + dy * dy);
  final half = stroke / 2;
  final nx = -dy / length * half;
  final ny = dx / length * half;

  img.fillPolygon(
    image,
    vertices: [
      img.Point(x1 + nx, y1 + ny),
      img.Point(x2 + nx, y2 + ny),
      img.Point(x2 - nx, y2 - ny),
      img.Point(x1 - nx, y1 - ny),
    ],
    color: color,
  );
}

void _drawCheck(
  img.Image image, {
  required int centerX,
  required int centerY,
  required img.Color color,
  int stroke = 22,
}) {
  final points = [
    (centerX - 27, centerY + 1),
    (centerX - 7, centerY + 21),
    (centerX + 31, centerY - 25),
  ];

  for (var index = 0; index < points.length - 1; index++) {
    final from = points[index];
    final to = points[index + 1];
    _drawThickSegment(
      image,
      x1: from.$1.toDouble(),
      y1: from.$2.toDouble(),
      x2: to.$1.toDouble(),
      y2: to.$2.toDouble(),
      color: color,
      stroke: stroke,
    );
  }

  for (final point in points) {
    img.fillCircle(
      image,
      x: point.$1,
      y: point.$2,
      radius: stroke ~/ 2,
      color: color,
      antialias: true,
    );
  }
}

void _drawFourPointStar(
  img.Image image, {
  required int centerX,
  required int centerY,
  required double outerRadius,
  required double innerRadius,
  required img.Color color,
}) {
  final vertices = <img.Point>[];
  for (var index = 0; index < 8; index++) {
    final angle = -math.pi / 2 + index * math.pi / 4;
    final radius = index.isEven ? outerRadius : innerRadius;
    vertices.add(
      img.Point(
        centerX + math.cos(angle) * radius,
        centerY + math.sin(angle) * radius,
      ),
    );
  }
  img.fillPolygon(image, vertices: vertices, color: color);
}

void _paintSymbol(img.Image image, _Palette palette) {
  img.fillRect(
    image,
    x1: 224,
    y1: 202,
    x2: 800,
    y2: 830,
    radius: 96,
    color: palette.shadow,
  );

  img.fillRect(
    image,
    x1: 224,
    y1: 188,
    x2: 800,
    y2: 812,
    radius: 96,
    color: palette.cream,
  );

  const rowCenters = [330, 492, 654];
  const lineWidths = [272, 212, 252];

  for (var index = 0; index < rowCenters.length; index++) {
    final centerY = rowCenters[index];
    final top = centerY - 55;
    final bottom = centerY + 55;

    if (index == 0) {
      img.fillRect(
        image,
        x1: 286,
        y1: top,
        x2: 396,
        y2: bottom,
        radius: 32,
        color: palette.gold,
      );
      _drawCheck(
        image,
        centerX: 341,
        centerY: centerY,
        color: palette.onGold,
      );
    } else if (index == 1) {
      img.fillRect(
        image,
        x1: 286,
        y1: top,
        x2: 396,
        y2: bottom,
        radius: 32,
        color: palette.coral,
      );
      _drawCheck(
        image,
        centerX: 341,
        centerY: centerY,
        color: palette.onCoral,
      );
    } else {
      img.fillRect(
        image,
        x1: 286,
        y1: top,
        x2: 396,
        y2: bottom,
        radius: 32,
        color: palette.ink,
      );
      img.fillRect(
        image,
        x1: 299,
        y1: top + 13,
        x2: 383,
        y2: bottom - 13,
        radius: 20,
        color: palette.cream,
      );
    }

    img.fillRect(
      image,
      x1: 438,
      y1: centerY - 16,
      x2: 438 + lineWidths[index],
      y2: centerY + 16,
      radius: 16,
      color: index < 2 ? palette.inkSoft : palette.ink,
    );
  }

  _drawFourPointStar(
    image,
    centerX: 790,
    centerY: 230,
    outerRadius: 52,
    innerRadius: 20,
    color: palette.gold,
  );
}

void _fitsSafeZone(img.Image image) {
  var minX = _size;
  var minY = _size;
  var maxX = -1;
  var maxY = -1;

  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final pixel = image.getPixel(x, y);
      if (pixel.a > 8) {
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
  }

  if (minX < _safeMin || minY < _safeMin || maxX > _safeMax || maxY > _safeMax) {
    throw StateError(
      'Foreground bounds ($minX, $minY)-($maxX, $maxY) leave the safe zone.',
    );
  }
}

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Usage: dart run tool/icon_gen.dart <name> <style>');
    exitCode = 64;
    return;
  }

  final displayName = args[0];
  final style = args[1];
  final palette = _paletteFor(style);

  final icon = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(icon, palette);
  _paintSymbol(icon, palette);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _rgba(0, 0, 0, 0));
  _paintSymbol(foreground, palette);
  _fitsSafeZone(foreground);

  final directory = Directory('assets/icon')..createSync(recursive: true);
  File('${directory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon, level: 6));
  File('${directory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln(
    'Generated launcher icon for $displayName using $style direction.',
  );
}
