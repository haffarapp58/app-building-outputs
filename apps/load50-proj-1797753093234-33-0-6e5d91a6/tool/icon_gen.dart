import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Load 33-0';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';

  final accent = _accentFor(displayName, style);

  final icon = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(icon);
  _paintSymbol(icon, accent);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: _rgba(0, 0, 0, 0));
  _paintSymbol(foreground, accent);

  final directory = Directory('assets/icon');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }

  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(icon));
  File(
    'assets/icon/app_icon_foreground.png',
  ).writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln(
    'Generated Load 33-0 icon for "$displayName" in style "$style".',
  );
}

img.Color _rgba(int r, int g, int b, [int a = 255]) {
  return img.ColorRgba8(r, g, b, a);
}

int _stableHash(String input) {
  var hash = 0x811C9DC5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

List<int> _accentFor(String displayName, String style) {
  const accents = <List<int>>[
    [255, 179, 138],
    [255, 210, 125],
    [218, 184, 255],
    [143, 214, 255],
    [255, 166, 196],
  ];
  final hash = _stableHash('$displayName|$style');
  return accents[hash % accents.length];
}

void _paintBackground(img.Image image) {
  const top = <int>[0, 62, 48];
  const bottom = <int>[0, 128, 98];

  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final r = (top[0] + (bottom[0] - top[0]) * t).round();
    final g = (top[1] + (bottom[1] - top[1]) * t).round();
    final b = (top[2] + (bottom[2] - top[2]) * t).round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: _rgba(r, g, b),
      alphaBlend: false,
    );
  }

  img.fillCircle(
    image,
    x: 892,
    y: 88,
    radius: 330,
    color: _rgba(255, 255, 255, 16),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 88,
    y: 948,
    radius: 350,
    color: _rgba(0, 34, 26, 58),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 102,
    y: 146,
    radius: 64,
    color: _rgba(140, 245, 208, 30),
    antialias: true,
  );
}

void _paintSymbol(img.Image image, List<int> accent) {
  final cream = _rgba(245, 255, 249);
  final mint = _rgba(124, 227, 189);
  final emerald = _rgba(0, 122, 94);
  final deepEmerald = _rgba(0, 98, 76);
  final pendingRing = _rgba(134, 183, 168);
  final pendingLine = _rgba(183, 216, 205);
  final accentColor = _rgba(accent[0], accent[1], accent[2]);

  // Deep rim keeps the cream card readable on any adaptive background.
  img.fillRect(
    image,
    x1: 234,
    y1: 178,
    x2: 790,
    y2: 834,
    radius: 124,
    color: deepEmerald,
  );

  // Mint backplate peeks out at the bottom-right for an expressive offset.
  img.fillRect(
    image,
    x1: 272,
    y1: 212,
    x2: 808,
    y2: 848,
    radius: 112,
    color: mint,
  );

  // Main checklist card.
  img.fillRect(
    image,
    x1: 244,
    y1: 188,
    x2: 780,
    y2: 824,
    radius: 116,
    color: cream,
  );

  // Three checklist rows, inspired by the Material Symbols checklist glyph.
  final rowCenters = <int>[334, 506, 678];
  final lineEnds = <int>[722, 662, 696];

  for (var row = 0; row < rowCenters.length; row++) {
    final cy = rowCenters[row];
    final checked = row < 2;
    final cx = 338;

    if (checked) {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 48,
        color: emerald,
        antialias: true,
      );
      _drawCheckMark(image, cx, cy, cream);
    } else {
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 48,
        color: pendingRing,
        antialias: true,
      );
      img.fillCircle(
        image,
        x: cx,
        y: cy,
        radius: 32,
        color: cream,
        antialias: true,
      );
    }

    img.fillRect(
      image,
      x1: 414,
      y1: cy - 22,
      x2: lineEnds[row],
      y2: cy + 22,
      radius: 22,
      color: checked ? deepEmerald : pendingLine,
    );
  }

  // Warm accent dot adds a playful, deterministic note.
  img.fillCircle(
    image,
    x: 806,
    y: 218,
    radius: 30,
    color: accentColor,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 797,
    y: 209,
    radius: 9,
    color: _rgba(255, 255, 255, 225),
    antialias: true,
  );
}

void _drawCheckMark(img.Image image, int cx, int cy, img.Color color) {
  const radius = 11.0;
  final points = <List<int>>[
    [cx - 25, cy + 2],
    [cx - 7, cy + 20],
    [cx + 26, cy - 20],
  ];

  for (var i = 0; i < points.length - 1; i++) {
    final ax = points[i][0].toDouble();
    final ay = points[i][1].toDouble();
    final bx = points[i + 1][0].toDouble();
    final by = points[i + 1][1].toDouble();
    final dx = bx - ax;
    final dy = by - ay;
    final lengthSquared = dx * dx + dy * dy;
    final minX = math.max(0, (math.min(ax, bx) - radius - 1).floor());
    final maxX = math.min(_size - 1, (math.max(ax, bx) + radius + 1).ceil());
    final minY = math.max(0, (math.min(ay, by) - radius - 1).floor());
    final maxY = math.min(_size - 1, (math.max(ay, by) + radius + 1).ceil());

    for (var y = minY; y <= maxY; y++) {
      for (var x = minX; x <= maxX; x++) {
        final t = lengthSquared == 0
            ? 0.0
            : (((x - ax) * dx + (y - ay) * dy) / lengthSquared).clamp(0.0, 1.0);
        final px = ax + dx * t;
        final py = ay + dy * t;
        final distance = math.sqrt(
          (x - px) * (x - px) + (y - py) * (y - py),
        );
        final coverage = (radius + 0.5 - distance).clamp(0.0, 1.0);
        if (coverage > 0) {
          img.drawPixel(image, x, y, color, alpha: coverage);
        }
      }
    }
  }
}
