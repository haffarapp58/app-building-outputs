import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Habit Tracker';
  final String style = args.length > 1 ? args[1] : 'modern';
  final _Palette palette = _paletteFor(style);

  final img.Image opaque = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintBackground(opaque, palette);
  _paintSymbol(opaque, palette);

  final img.Image foreground = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  _paintSymbol(foreground, palette);

  final Directory output = Directory('assets/icon');
  output.createSync(recursive: true);
  File('${output.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${output.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated launcher icons for $name ($style).');
}

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.card,
    required this.ink,
    required this.accent,
  });

  final img.ColorRgba8 bgTop;
  final img.ColorRgba8 bgBottom;
  final img.ColorRgba8 card;
  final img.ColorRgba8 ink;
  final img.ColorRgba8 accent;
}

_Palette _paletteFor(String style) {
  final String value = style.toLowerCase();
  if (value.contains('playful') || value.contains('warm')) {
    return _Palette(
      bgTop: _rgb(0x3B1D5A),
      bgBottom: _rgb(0xB0437A),
      card: _rgb(0xFFF6EE),
      ink: _rgb(0x5A2A62),
      accent: _rgb(0xFFB020),
    );
  }
  if (value.contains('calm') ||
      value.contains('nature') ||
      value.contains('wellness')) {
    return _Palette(
      bgTop: _rgb(0x0E3B33),
      bgBottom: _rgb(0x2E7D6B),
      card: _rgb(0xF4FFF9),
      ink: _rgb(0x145247),
      accent: _rgb(0xFFC857),
    );
  }
  return _Palette(
    bgTop: _rgb(0x16204C),
    bgBottom: _rgb(0x3D5AFE),
    card: _rgb(0xF7F8FF),
    ink: _rgb(0x26347A),
    accent: _rgb(0x00D6BE),
  );
}

img.ColorRgba8 _rgb(int hex, [int alpha = 255]) {
  return img.ColorRgba8(
    (hex >> 16) & 0xFF,
    (hex >> 8) & 0xFF,
    hex & 0xFF,
    alpha,
  );
}

img.ColorRgba8 _mix(img.ColorRgba8 a, img.ColorRgba8 b, double t) {
  return img.ColorRgba8(
    (a.r + (b.r - a.r) * t).round(),
    (a.g + (b.g - a.g) * t).round(),
    (a.b + (b.b - a.b) * t).round(),
    (a.a + (b.a - a.a) * t).round(),
  );
}

void _paintBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final double t = (x + y) / (2 * (_size - 1));
      final img.ColorRgba8 color = _mix(palette.bgTop, palette.bgBottom, t);
      image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
    }
  }

  final img.ColorRgba8 glowA = _mix(palette.bgTop, palette.bgBottom, 0.18);
  final img.ColorRgba8 glowB = _mix(palette.bgTop, palette.bgBottom, 0.12);
  img.fillCircle(image, x: 118, y: 878, radius: 236, color: glowA);
  img.fillCircle(image, x: 912, y: 132, radius: 268, color: glowB);
  img.fillCircle(
    image,
    x: 916,
    y: 906,
    radius: 92,
    color: _rgb(0xFFFFFF, 18),
  );
}

void _paintSymbol(img.Image image, _Palette palette) {
  const int cardX = 262;
  const int cardY = 254;
  const int cardW = 500;
  const int cardH = 520;
  const int radius = 118;

  _fillRoundedRect(
    image,
    cardX + 10,
    cardY + 26,
    cardW,
    cardH,
    radius,
    _rgb(0x000000, 64),
  );
  _fillRoundedRect(
    image,
    cardX,
    cardY,
    cardW,
    cardH,
    radius,
    palette.card,
  );

  _fillRoundedRect(image, 432, 202, 160, 100, 42, palette.accent);
  _fillRoundedRect(image, 466, 236, 92, 30, 15, palette.card);

  final img.ColorRgba8 muted = _mix(palette.card, palette.ink, 0.34);

  const List<int> rowY = <int>[422, 552, 682];
  for (var i = 0; i < rowY.length; i++) {
    final int y = rowY[i];
    if (i == 0) {
      img.fillCircle(
        image,
        x: 360,
        y: y,
        radius: 36,
        color: palette.accent,
      );
      _drawCheck(
        image,
        cx: 360,
        cy: y,
        scale: 62,
        color: palette.card,
        thickness: 13,
      );
      img.drawLine(
        image,
        x1: 426,
        y1: y,
        x2: 646,
        y2: y,
        color: _mix(palette.card, palette.accent, 0.55),
        thickness: 18,
      );
    } else {
      img.fillCircle(
        image,
        x: 360,
        y: y,
        radius: 34,
        color: muted,
      );
      img.fillCircle(
        image,
        x: 360,
        y: y,
        radius: 22,
        color: palette.card,
      );
      img.drawLine(
        image,
        x1: 426,
        y1: y,
        x2: 646,
        y2: y,
        color: muted,
        thickness: 18,
      );
    }
  }
}

void _fillRoundedRect(
  img.Image image,
  int x,
  int y,
  int width,
  int height,
  int radius,
  img.Color color,
) {
  img.fillRect(
    image,
    x1: x + radius,
    y1: y,
    x2: x + width - radius,
    y2: y + height,
    color: color,
  );
  img.fillRect(
    image,
    x1: x,
    y1: y + radius,
    x2: x + width,
    y2: y + height - radius,
    color: color,
  );
  img.fillCircle(
    image,
    x: x + radius,
    y: y + radius,
    radius: radius,
    color: color,
  );
  img.fillCircle(
    image,
    x: x + width - radius,
    y: y + radius,
    radius: radius,
    color: color,
  );
  img.fillCircle(
    image,
    x: x + radius,
    y: y + height - radius,
    radius: radius,
    color: color,
  );
  img.fillCircle(
    image,
    x: x + width - radius,
    y: y + height - radius,
    radius: radius,
    color: color,
  );
}

void _drawCheck(
  img.Image image, {
  required int cx,
  required int cy,
  required int scale,
  required img.Color color,
  required num thickness,
}) {
  final int x1 = (cx - scale * 0.34).round();
  final int y1 = (cy + scale * 0.02).round();
  final int x2 = (cx - scale * 0.08).round();
  final int y2 = (cy + scale * 0.30).round();
  final int x3 = (cx + scale * 0.38).round();
  final int y3 = (cy - scale * 0.26).round();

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
}
