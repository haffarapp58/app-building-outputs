import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.accent,
    required this.card,
    required this.muted,
    required this.orb,
  });

  final int backgroundTop;
  final int backgroundBottom;
  final int accent;
  final int card;
  final int muted;
  final int orb;
}

const List<_Palette> _palettes = <_Palette>[
  _Palette(
    backgroundTop: 0xFF163F33,
    backgroundBottom: 0xFF2F6B4F,
    accent: 0xFF2F6B4F,
    card: 0xFFF8F4E8,
    muted: 0xFFD7CFBD,
    orb: 0xFFA7D8BC,
  ),
  _Palette(
    backgroundTop: 0xFF203D2C,
    backgroundBottom: 0xFF4A6B3D,
    accent: 0xFF426837,
    card: 0xFFF7F2E3,
    muted: 0xFFD8D0BC,
    orb: 0xFFC3D9A8,
  ),
  _Palette(
    backgroundTop: 0xFF173D3A,
    backgroundBottom: 0xFF2C6A61,
    accent: 0xFF2C6A61,
    card: 0xFFF3F5EC,
    muted: 0xFFD3D7C8,
    orb: 0xFFA9D8CE,
  ),
];

int _stableHash(String value) {
  var hash = 2166136261;
  for (final unit in value.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash;
}

int _channel(int color, int shift) => (color >> shift) & 0xFF;

img.ColorRgba8 _rgb(int color, [int alpha = 255]) {
  return img.ColorRgba8(
    _channel(color, 16),
    _channel(color, 8),
    _channel(color, 0),
    alpha,
  );
}

img.ColorRgba8 _lerpColor(int start, int end, double t) {
  return img.ColorRgba8(
    (_channel(start, 16) + (_channel(end, 16) - _channel(start, 16)) * t)
        .round(),
    (_channel(start, 8) + (_channel(end, 8) - _channel(start, 8)) * t).round(),
    (_channel(start, 0) + (_channel(end, 0) - _channel(start, 0)) * t).round(),
    255,
  );
}

void _paintBackground(img.Image image, _Palette palette, int seed) {
  for (var y = 0; y < image.height; y += 1) {
    final t = y / (image.height - 1);
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: image.width - 1,
      y2: y,
      color: _lerpColor(palette.backgroundTop, palette.backgroundBottom, t),
      alphaBlend: false,
    );
  }

  final orbX = 820 + (seed % 3) * 42;
  final orbY = 120 + ((seed ~/ 3) % 3) * 38;
  img.fillCircle(
    image,
    x: orbX,
    y: orbY,
    radius: 280,
    color: _rgb(palette.orb, 24),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 130 + ((seed ~/ 7) % 2) * 46,
    y: 900,
    radius: 310,
    color: img.ColorRgba8(4, 28, 20, 42),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 836,
    y: 862,
    radius: 74,
    color: _rgb(palette.orb, 22),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 188,
    y: 196,
    radius: 38,
    color: _rgb(palette.card, 28),
    antialias: true,
  );
}

void _drawCheck(img.Image image, int centerX, int centerY, img.ColorRgba8 color) {
  const radius = 8;
  final startX = centerX - 22;
  final startY = centerY + 1;
  final pivotX = centerX - 6;
  final pivotY = centerY + 17;
  final endX = centerX + 22;
  final endY = centerY - 19;

  void stampSegment(int x1, int y1, int x2, int y2) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final steps = dx.abs() > dy.abs() ? dx.abs() : dy.abs();
    for (var step = 0; step <= steps; step += 1) {
      final t = steps == 0 ? 0.0 : step / steps;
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

  stampSegment(startX, startY, pivotX, pivotY);
  stampSegment(pivotX, pivotY, endX, endY);
}

void _drawChecklist(img.Image image, _Palette palette, {required bool withShadow}) {
  const cardLeft = 248;
  const cardTop = 208;
  const cardRight = 776;
  const cardBottom = 808;
  const cardRadius = 96;

  if (withShadow) {
    img.fillRect(
      image,
      x1: cardLeft + 4,
      y1: cardTop + 22,
      x2: cardRight + 4,
      y2: cardBottom + 22,
      radius: cardRadius,
      color: img.ColorRgba8(4, 24, 18, 58),
    );
  }

  img.fillRect(
    image,
    x1: cardLeft,
    y1: cardTop,
    x2: cardRight,
    y2: cardBottom,
    radius: cardRadius,
    color: _rgb(palette.card),
  );

  img.fillRect(
    image,
    x1: 316,
    y1: 284,
    x2: 424,
    y2: 306,
    radius: 11,
    color: _rgb(palette.accent),
  );
  img.fillRect(
    image,
    x1: 440,
    y1: 288,
    x2: 516,
    y2: 302,
    radius: 7,
    color: _rgb(palette.muted),
  );

  const rowCenters = <int>[398, 530, 662];
  const barEnds = <int>[704, 652, 678];
  const completed = <bool>[true, true, false];

  for (var index = 0; index < rowCenters.length; index += 1) {
    final centerY = rowCenters[index];
    final centerX = 336;

    final barColor = completed[index]
        ? _rgb(palette.accent, 78)
        : _rgb(palette.muted);
    img.fillRect(
      image,
      x1: 422,
      y1: centerY - 15,
      x2: barEnds[index],
      y2: centerY + 15,
      radius: 15,
      color: barColor,
    );

    if (completed[index]) {
      img.fillCircle(
        image,
        x: centerX,
        y: centerY,
        radius: 44,
        color: _rgb(palette.accent),
        antialias: true,
      );
      _drawCheck(image, centerX, centerY, _rgb(palette.card));
    } else {
      img.fillCircle(
        image,
        x: centerX,
        y: centerY,
        radius: 44,
        color: _rgb(palette.muted),
        antialias: true,
      );
      img.fillCircle(
        image,
        x: centerX,
        y: centerY,
        radius: 33,
        color: _rgb(palette.card),
        antialias: true,
      );
    }
  }
}

void _drawAccentDot(img.Image image, _Palette palette) {
  img.fillCircle(
    image,
    x: 696,
    y: 734,
    radius: 22,
    color: _rgb(palette.accent, 235),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 632,
    y: 734,
    radius: 9,
    color: _rgb(palette.muted),
    antialias: true,
  );
}

img.Image _buildFullIcon(_Palette palette, int seed) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(image, palette, seed);
  _drawChecklist(image, palette, withShadow: true);
  _drawAccentDot(image, palette);
  return image;
}

img.Image _buildForeground(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  _drawChecklist(image, palette, withShadow: true);
  _drawAccentDot(image, palette);
  return image;
}

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final seed = _stableHash('$displayName|$style');
  final palette = _palettes[seed % _palettes.length];

  final outputDirectory = Directory('assets/icon');
  if (!outputDirectory.existsSync()) {
    outputDirectory.createSync(recursive: true);
  }

  File('${outputDirectory.path}/app_icon.png').writeAsBytesSync(
    img.encodePng(_buildFullIcon(palette, seed)),
    flush: true,
  );
  File('${outputDirectory.path}/app_icon_foreground.png').writeAsBytesSync(
    img.encodePng(_buildForeground(palette)),
    flush: true,
  );
}
