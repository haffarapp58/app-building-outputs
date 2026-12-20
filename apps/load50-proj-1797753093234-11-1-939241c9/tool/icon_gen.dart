import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Habit';
  final style = args.length > 1 ? args[1] : 'modern';

  final palette = _paletteFor(style);

  final full = img.Image(width: _size, height: _size, numChannels: 4);
  _paintBackground(full, palette);
  _paintSymbol(full, palette, 320);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _paintSymbol(foreground, palette, 300);

  final dir = Directory('assets/icon')..createSync(recursive: true);
  File('${dir.path}/app_icon.png').writeAsBytesSync(img.encodePng(full));
  File('${dir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated icon for "$name" using the "$style" style.');
}

class _Palette {
  const _Palette({
    required this.bgTop,
    required this.bgBottom,
    required this.symbol,
    required this.ink,
    required this.accent,
  });

  final int bgTop;
  final int bgBottom;
  final int symbol;
  final int ink;
  final int accent;
}

_Palette _paletteFor(String style) {
  final key = style.toLowerCase();
  if (key.contains('sun') || key.contains('warm')) {
    return const _Palette(
      bgTop: 0xFF6A4E2A,
      bgBottom: 0xFFB07A3C,
      symbol: 0xFFFFF3E0,
      ink: 0xFF5A3B1A,
      accent: 0xFFFFD180,
    );
  }
  if (key.contains('cool') || key.contains('blue')) {
    return const _Palette(
      bgTop: 0xFF1D3B5C,
      bgBottom: 0xFF2F6B8F,
      symbol: 0xFFEAF5FF,
      ink: 0xFF17324D,
      accent: 0xFF9FD3F5,
    );
  }
  return const _Palette(
    bgTop: 0xFF1E4D3A,
    bgBottom: 0xFF2F6B4F,
    symbol: 0xFFEAF5EE,
    ink: 0xFF1B4332,
    accent: 0xFFA8D5BA,
  );
}

img.ColorRgba8 _rgb(int hex, [int alpha = 255]) => img.ColorRgba8(
      (hex >> 16) & 0xFF,
      (hex >> 8) & 0xFF,
      hex & 0xFF,
      alpha,
    );

int _lerp(int a, int b, double t) => (a + (b - a) * t).round();

void _paintBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final r = _lerp((palette.bgTop >> 16) & 0xFF, (palette.bgBottom >> 16) & 0xFF, t);
    final g = _lerp((palette.bgTop >> 8) & 0xFF, (palette.bgBottom >> 8) & 0xFF, t);
    final b = _lerp(palette.bgTop & 0xFF, palette.bgBottom & 0xFF, t);
    img.drawLine(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(r, g, b, 255),
    );
  }

  img.fillCircle(
    image,
    x: _size ~/ 2,
    y: _size ~/ 2,
    radius: 372,
    color: _rgb(palette.accent, 40),
  );
}

void _paintSymbol(img.Image image, _Palette palette, int radius) {
  final cx = _size ~/ 2;
  final cy = _size ~/ 2;

  img.fillCircle(
    image,
    x: cx,
    y: cy,
    radius: radius,
    color: _rgb(palette.symbol),
  );

  final stroke = (radius * 0.22).round();
  final p1 = _Offset(cx - (radius * 0.44).round(), cy + (radius * 0.02).round());
  final p2 = _Offset(cx - (radius * 0.10).round(), cy + (radius * 0.34).round());
  final p3 = _Offset(cx + (radius * 0.46).round(), cy - (radius * 0.34).round());
  final ink = _rgb(palette.ink);

  void segment(_Offset a, _Offset b) {
    img.drawLine(
      image,
      x1: a.x,
      y1: a.y,
      x2: b.x,
      y2: b.y,
      color: ink,
      thickness: stroke,
      antialias: true,
    );
  }

  segment(p1, p2);
  segment(p2, p3);

  final cap = (stroke / 2).round();
  for (final point in <_Offset>[p1, p2, p3]) {
    img.fillCircle(image, x: point.x, y: point.y, radius: cap, color: ink);
  }
}

class _Offset {
  const _Offset(this.x, this.y);

  final int x;
  final int y;
}
