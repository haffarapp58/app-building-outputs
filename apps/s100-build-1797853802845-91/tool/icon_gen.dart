import 'dart:io';

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.glowWarm,
    required this.glowCool,
    required this.card,
    required this.ink,
    required this.accent,
    required this.mint,
    required this.soft,
  });

  final img.ColorRgba8 backgroundTop;
  final img.ColorRgba8 backgroundBottom;
  final img.ColorRgba8 glowWarm;
  final img.ColorRgba8 glowCool;
  final img.ColorRgba8 card;
  final img.ColorRgba8 ink;
  final img.ColorRgba8 accent;
  final img.ColorRgba8 mint;
  final img.ColorRgba8 soft;

  static _Palette forStyle(String style, String displayName) {
    final normalized = style.toLowerCase();
    if (normalized.contains('play') ||
        normalized.contains('vibrant') ||
        normalized.contains('bold')) {
      return _Palette(
        backgroundTop: img.ColorRgba8(54, 31, 84, 255),
        backgroundBottom: img.ColorRgba8(112, 56, 136, 255),
        glowWarm: img.ColorRgba8(255, 214, 122, 38),
        glowCool: img.ColorRgba8(255, 154, 190, 30),
        card: img.ColorRgba8(255, 249, 238, 255),
        ink: img.ColorRgba8(64, 38, 88, 255),
        accent: img.ColorRgba8(255, 201, 92, 255),
        mint: img.ColorRgba8(255, 160, 190, 255),
        soft: img.ColorRgba8(241, 231, 220, 255),
      );
    }
    if (normalized.contains('calm') ||
        normalized.contains('minimal') ||
        normalized.contains('serene')) {
      return _Palette(
        backgroundTop: img.ColorRgba8(22, 49, 76, 255),
        backgroundBottom: img.ColorRgba8(55, 106, 132, 255),
        glowWarm: img.ColorRgba8(255, 190, 126, 32),
        glowCool: img.ColorRgba8(154, 229, 218, 34),
        card: img.ColorRgba8(250, 248, 242, 255),
        ink: img.ColorRgba8(27, 61, 86, 255),
        accent: img.ColorRgba8(255, 184, 120, 255),
        mint: img.ColorRgba8(147, 224, 212, 255),
        soft: img.ColorRgba8(232, 235, 230, 255),
      );
    }
    final nameSeed =
        displayName.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
    final accent = nameSeed.isEven
        ? img.ColorRgba8(255, 138, 101, 255)
        : img.ColorRgba8(255, 201, 112, 255);
    return _Palette(
      backgroundTop: img.ColorRgba8(10, 54, 47, 255),
      backgroundBottom: img.ColorRgba8(21, 96, 80, 255),
      glowWarm: img.ColorRgba8(255, 142, 105, 27),
      glowCool: img.ColorRgba8(132, 224, 188, 34),
      card: img.ColorRgba8(255, 248, 236, 255),
      ink: img.ColorRgba8(27, 73, 63, 255),
      accent: accent,
      mint: img.ColorRgba8(137, 224, 189, 255),
      soft: img.ColorRgba8(241, 231, 214, 255),
    );
  }
}

img.ColorRgba8 _alpha(img.Color color, int alpha) {
  return img.ColorRgba8(
    color.r.toInt(),
    color.g.toInt(),
    color.b.toInt(),
    alpha,
  );
}

img.ColorRgba8 _blend(
    img.Color background, img.Color foreground, double amount) {
  return img.ColorRgba8(
    (background.r + (foreground.r - background.r) * amount).round(),
    (background.g + (foreground.g - background.g) * amount).round(),
    (background.b + (foreground.b - background.b) * amount).round(),
    255,
  );
}

void _roundLine(
  img.Image image, {
  required int x1,
  required int y1,
  required int x2,
  required int y2,
  required int thickness,
  required img.Color color,
}) {
  img.drawLine(
    image,
    x1: x1,
    y1: y1,
    x2: x2,
    y2: y2,
    thickness: thickness,
    color: color,
    antialias: true,
  );
  final radius = (thickness / 2).round();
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

void _drawCheck(
  img.Image image, {
  required int centerX,
  required int centerY,
  required img.Color color,
  required int thickness,
  required double scale,
}) {
  final leftX = centerX - (17 * scale).round();
  final midX = centerX - (4 * scale).round();
  final rightX = centerX + (22 * scale).round();
  final midY = centerY + (14 * scale).round();
  final rightY = centerY - (16 * scale).round();
  _roundLine(
    image,
    x1: leftX,
    y1: centerY,
    x2: midX,
    y2: midY,
    thickness: thickness,
    color: color,
  );
  _roundLine(
    image,
    x1: midX,
    y1: midY,
    x2: rightX,
    y2: rightY,
    thickness: thickness,
    color: color,
  );
}

void _paintBackground(img.Image image, _Palette palette) {
  for (var y = 0; y < _size; y++) {
    final t = y / (_size - 1);
    final red = (palette.backgroundTop.r +
            (palette.backgroundBottom.r - palette.backgroundTop.r) * t)
        .round();
    final green = (palette.backgroundTop.g +
            (palette.backgroundBottom.g - palette.backgroundTop.g) * t)
        .round();
    final blue = (palette.backgroundTop.b +
            (palette.backgroundBottom.b - palette.backgroundTop.b) * t)
        .round();
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: _size - 1,
      y2: y,
      color: img.ColorRgba8(red, green, blue, 255),
    );
  }
  img.fillCircle(
    image,
    x: 870,
    y: 116,
    radius: 372,
    color: palette.glowCool,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 128,
    y: 934,
    radius: 430,
    color: palette.glowWarm,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 512,
    y: 520,
    radius: 470,
    color: img.ColorRgba8(0, 28, 24, 46),
    antialias: true,
  );
}

void _drawSymbol(img.Image image, _Palette palette,
    {required bool transparent}) {
  const cardLeft = 240;
  const cardTop = 214;
  const cardRight = 784;
  const cardBottom = 806;
  const cardRadius = 104;

  img.fillRect(
    image,
    x1: cardLeft,
    y1: cardTop + 22,
    x2: cardRight,
    y2: cardBottom + 22,
    radius: cardRadius,
    color: img.ColorRgba8(0, 24, 20, transparent ? 72 : 96),
  );
  img.fillRect(
    image,
    x1: cardLeft,
    y1: cardTop,
    x2: cardRight,
    y2: cardBottom,
    radius: cardRadius,
    color: palette.card,
  );

  const circleX = 352;
  const rowOneY = 376;
  const rowTwoY = 504;
  const rowThreeY = 632;
  const circleRadius = 38;
  const lineStart = 430;
  const lineThickness = 28;

  img.fillCircle(
    image,
    x: circleX,
    y: rowOneY,
    radius: circleRadius,
    color: palette.accent,
    antialias: true,
  );
  _drawCheck(
    image,
    centerX: circleX,
    centerY: rowOneY,
    color: palette.card,
    thickness: 11,
    scale: 1,
  );
  _roundLine(
    image,
    x1: lineStart,
    y1: rowOneY,
    x2: 700,
    y2: rowOneY,
    thickness: lineThickness,
    color: palette.ink,
  );

  img.fillCircle(
    image,
    x: circleX,
    y: rowTwoY,
    radius: circleRadius,
    color: palette.mint,
    antialias: true,
  );
  _drawCheck(
    image,
    centerX: circleX,
    centerY: rowTwoY,
    color: palette.ink,
    thickness: 11,
    scale: 1,
  );
  _roundLine(
    image,
    x1: lineStart,
    y1: rowTwoY,
    x2: 664,
    y2: rowTwoY,
    thickness: lineThickness,
    color: palette.ink,
  );

  img.fillCircle(
    image,
    x: circleX,
    y: rowThreeY,
    radius: circleRadius,
    color: _alpha(palette.ink, 70),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: circleX,
    y: rowThreeY,
    radius: circleRadius - 9,
    color: palette.card,
    antialias: true,
  );
  final incompleteLine = _blend(palette.card, palette.ink, 0.38);
  _roundLine(
    image,
    x1: lineStart,
    y1: rowThreeY,
    x2: 620,
    y2: rowThreeY,
    thickness: lineThickness,
    color: incompleteLine,
  );

  const badgeX = 750;
  const badgeY = 256;
  img.fillCircle(
    image,
    x: badgeX,
    y: badgeY + 8,
    radius: 72,
    color: img.ColorRgba8(0, 24, 20, transparent ? 44 : 58),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: badgeX,
    y: badgeY,
    radius: 72,
    color: palette.card,
    antialias: true,
  );
  img.fillCircle(
    image,
    x: badgeX,
    y: badgeY,
    radius: 62,
    color: palette.accent,
    antialias: true,
  );
  _drawCheck(
    image,
    centerX: badgeX,
    centerY: badgeY,
    color: palette.card,
    thickness: 15,
    scale: 1.4,
  );
}

img.Image _buildIcon(_Palette palette, {required bool transparent}) {
  final image = img.Image(
    width: _size,
    height: _size,
    numChannels: 4,
  );
  if (transparent) {
    img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));
  } else {
    _paintBackground(image, palette);
  }
  _drawSymbol(image, palette, transparent: transparent);
  return image;
}

void main(List<String> args) {
  final displayName = args.isNotEmpty ? args[0] : 'Stress 91';
  final style = args.length > 1 ? args[1] : 'Modern';
  final palette = _Palette.forStyle(style, displayName);

  final outputDirectory = Directory('assets/icon')..createSync(recursive: true);
  final icon = _buildIcon(palette, transparent: false);
  final foreground = _buildIcon(palette, transparent: true);

  File('${outputDirectory.path}/app_icon.png')
      .writeAsBytesSync(img.encodePng(icon), flush: true);
  File('${outputDirectory.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground), flush: true);

  stdout.writeln(
    'Generated $displayName icon ($style) in ${outputDirectory.path}',
  );
}
