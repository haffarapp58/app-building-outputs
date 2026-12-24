// Generates the launcher icon set for the app.
//
// Usage:
//   dart run tool/icon_gen.dart "مكتبة الأدب العربي" "luxury"
//
// Outputs:
//   assets/icon/app_icon.png             1024x1024 opaque full-bleed icon
//   assets/icon/app_icon_foreground.png  1024x1024 transparent adaptive foreground
//
// The artwork is drawn procedurally (no external fonts or images) and is
// deterministic for a given name + style, while varying palette, ribbon,
// ornament count and layout so distinct names/styles get distinct icons.
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _outputSize = 1024;
const int _supersample = 2;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args.first : 'مكتبة الأدب العربي';
  final String style = args.length > 1 ? args[1] : 'luxury';
  final String outDir = args.length > 2 ? args[2] : 'assets/icon';

  final int seed = _fnv1a('${name.trim()}|${style.trim().toLowerCase()}');
  final math.Random random = math.Random(seed);
  final _Design design = _Design.create(name: name, style: style, random: random);

  final img.Image iconHi = img.Image(
    width: _outputSize * _supersample,
    height: _outputSize * _supersample,
    numChannels: 4,
  );
  final _Sketch iconSketch = _Sketch(iconHi, _supersample.toDouble());
  _drawBackground(iconSketch, design);
  _drawSymbol(iconSketch, design, withBackdrop: true);
  final img.Image icon = img.copyResize(
    iconHi,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
  );

  final img.Image fgHi = img.Image(
    width: _outputSize * _supersample,
    height: _outputSize * _supersample,
    numChannels: 4,
  );
  img.fill(fgHi, color: img.ColorRgba8(0, 0, 0, 0));
  final _Sketch fgSketch = _Sketch(fgHi, _supersample.toDouble());
  _drawSymbol(fgSketch, design, withBackdrop: false);
  final img.Image foreground = img.copyResize(
    fgHi,
    width: _outputSize,
    height: _outputSize,
    interpolation: img.Interpolation.cubic,
  );

  final Directory dir = Directory(outDir)..createSync(recursive: true);
  final File iconFile = File('${dir.path}/app_icon.png')
    ..writeAsBytesSync(img.encodePng(icon, level: 6));
  final File fgFile = File('${dir.path}/app_icon_foreground.png')
    ..writeAsBytesSync(img.encodePng(foreground, level: 6));

  stdout.writeln('seed=$seed  name="$name"  style="$style"');
  stdout.writeln('family=${design.palette.family}  ribbon=${design.ribbonHex}  lines=${design.pageLines}  ornaments=${design.sparkles.length}');
  stdout.writeln('wrote ${iconFile.path} (${icon.width}x${icon.height})');
  stdout.writeln('wrote ${fgFile.path} (${foreground.width}x${foreground.height})');
}

int _fnv1a(String input) {
  int hash = 0x811C9DC5;
  for (final int unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0x7FFFFFFF;
  }
  return hash == 0 ? 1 : hash;
}

class _Palette {
  const _Palette({
    required this.family,
    required this.bgTop,
    required this.bgBottom,
    required this.bgTint,
    required this.accent,
    required this.accentLight,
    required this.page,
    required this.pageShade,
    required this.ink,
    required this.spines,
  });

  final String family;
  final int bgTop;
  final int bgBottom;
  final int bgTint;
  final int accent;
  final int accentLight;
  final int page;
  final int pageShade;
  final int ink;
  final List<int> spines;
}

class _Spark {
  const _Spark({
    required this.angle,
    required this.radius,
    required this.size,
    required this.rotation,
    required this.kind,
  });

  final double angle;
  final double radius;
  final double size;
  final double rotation;
  final int kind; // 0 four-point star, 1 diamond, 2 dot
}

class _BgStar {
  const _BgStar(this.x, this.y, this.radius, this.alpha);

  final double x;
  final double y;
  final double radius;
  final double alpha;
}

class _Design {
  _Design({
    required this.palette,
    required this.ribbonHex,
    required this.pageLines,
    required this.ringVariant,
    required this.dotCount,
    required this.dotOffset,
    required this.sparkles,
    required this.bgStars,
  });

  final _Palette palette;
  final int ribbonHex;
  final int pageLines;
  final int ringVariant;
  final int dotCount;
  final double dotOffset;
  final List<_Spark> sparkles;
  final List<_BgStar> bgStars;

  factory _Design.create({
    required String name,
    required String style,
    required math.Random random,
  }) {
    final String s = style.toLowerCase();
    String family = 'luxury';
    if (_hasAny(s, <String>['modern', 'clean', 'contemporary', 'flat', 'عصر', 'حديث', 'مودرن'])) {
      family = 'modern';
    } else if (_hasAny(s, <String>['minimal', 'simple', 'mono', 'بسيط', 'مينيمال'])) {
      family = 'minimal';
    } else if (_hasAny(s, <String>['nature', 'green', 'emerald', 'forest', 'eco', 'طبيع', 'أخضر', 'اخضر'])) {
      family = 'nature';
    } else if (_hasAny(s, <String>['luxury', 'gold', 'royal', 'classic', 'elegant', 'black', 'فاخر', 'ذهب', 'ملكي', 'كلاسيك'])) {
      family = 'luxury';
    }

    final _Palette palette;
    switch (family) {
      case 'modern':
        palette = _pick(random, <_Palette>[
          _Palette(
            family: family,
            bgTop: 0x0C1222,
            bgBottom: 0x04060D,
            bgTint: 0x1F3358,
            accent: 0xE8C27A,
            accentLight: 0xFFF0C9,
            page: 0xFFF4DC,
            pageShade: 0xC3A06A,
            ink: 0x4D3B22,
            spines: <int>[0xF26D5B, 0x3CC6A5, 0x5B8DEF, 0xF2B84B, 0x8E7CF3, 0xE86A9A],
          ),
          _Palette(
            family: family,
            bgTop: 0x091716,
            bgBottom: 0x020606,
            bgTint: 0x154746,
            accent: 0xEAD08D,
            accentLight: 0x9BF0D8,
            page: 0xFBF1D9,
            pageShade: 0xB89A66,
            ink: 0x433822,
            spines: <int>[0xFF7A5C, 0x27B99F, 0x4F9BE8, 0xF5C04E, 0xA38BFA, 0xE5638F],
          ),
          _Palette(
            family: family,
            bgTop: 0x160D1D,
            bgBottom: 0x06030A,
            bgTint: 0x35205A,
            accent: 0xF2CE8A,
            accentLight: 0xE3D2FF,
            page: 0xFFF2DC,
            pageShade: 0xC2A273,
            ink: 0x473620,
            spines: <int>[0xF56D7F, 0x43C7BE, 0x748BFA, 0xF6BA55, 0xB487F2, 0xE98A54],
          ),
        ]);
      case 'minimal':
        palette = _pick(random, <_Palette>[
          _Palette(
            family: family,
            bgTop: 0x151515,
            bgBottom: 0x050505,
            bgTint: 0x262626,
            accent: 0xD9B46C,
            accentLight: 0xF6E7C6,
            page: 0xF6EBD5,
            pageShade: 0xB49B70,
            ink: 0x4B3D28,
            spines: <int>[0xC9604D, 0x3F8F85, 0x5673AD, 0xD3A04A, 0x8E6AA6],
          ),
          _Palette(
            family: family,
            bgTop: 0x101418,
            bgBottom: 0x040608,
            bgTint: 0x1D2A34,
            accent: 0xCFD4DB,
            accentLight: 0xF7F8FA,
            page: 0xF3F1EA,
            pageShade: 0xA8ABAE,
            ink: 0x3C4148,
            spines: <int>[0xD06A5A, 0x3E9C90, 0x5C7DB8, 0xD7A955, 0x9278B2],
          ),
          _Palette(
            family: family,
            bgTop: 0x141312,
            bgBottom: 0x060505,
            bgTint: 0x28231C,
            accent: 0xC6B28A,
            accentLight: 0xF4ECDC,
            page: 0xF4EAD6,
            pageShade: 0xAD9A76,
            ink: 0x453A29,
            spines: <int>[0xB96355, 0x4C8A80, 0x5F7194, 0xC79A4F, 0x8A6F8E],
          ),
        ]);
      case 'nature':
        palette = _pick(random, <_Palette>[
          _Palette(
            family: family,
            bgTop: 0x081713,
            bgBottom: 0x020806,
            bgTint: 0x14483A,
            accent: 0xE2C07B,
            accentLight: 0xC9F2D7,
            page: 0xFBF3DD,
            pageShade: 0xBBA274,
            ink: 0x423722,
            spines: <int>[0xE06A4F, 0x3FA37F, 0x4C86B8, 0xE7B451, 0x8C79C6, 0xD97B9B],
          ),
          _Palette(
            family: family,
            bgTop: 0x0C1A10,
            bgBottom: 0x030704,
            bgTint: 0x1D4D2C,
            accent: 0xEBD08C,
            accentLight: 0xD5F0B8,
            page: 0xFCF4DE,
            pageShade: 0xBFA678,
            ink: 0x443923,
            spines: <int>[0xE97455, 0x3BA574, 0x4E8CC0, 0xEBB855, 0x9A7FCB, 0xDE7E8E],
          ),
          _Palette(
            family: family,
            bgTop: 0x0A1616,
            bgBottom: 0x020707,
            bgTint: 0x154A4A,
            accent: 0xE6C783,
            accentLight: 0xBCEFE2,
            page: 0xF8F1DE,
            pageShade: 0xB6A076,
            ink: 0x403723,
            spines: <int>[0xE36F58, 0x35A895, 0x4B85C4, 0xE8B653, 0x8D79CD, 0xD87699],
          ),
        ]);
      default:
        palette = _pick(random, <_Palette>[
          _Palette(
            family: 'luxury',
            bgTop: 0x17130D,
            bgBottom: 0x050403,
            bgTint: 0x33260F,
            accent: 0xD9B46A,
            accentLight: 0xF8E3AE,
            page: 0xF7E8C8,
            pageShade: 0xB99A64,
            ink: 0x4C3A20,
            spines: <int>[0xC2563F, 0x2F8A78, 0x4A67AC, 0xD9A144, 0x8B5AA0, 0xC96F8C],
          ),
          _Palette(
            family: 'luxury',
            bgTop: 0x10161A,
            bgBottom: 0x030607,
            bgTint: 0x1C3038,
            accent: 0xE7C27C,
            accentLight: 0xFFF1CC,
            page: 0xF9EED8,
            pageShade: 0xBC9F6C,
            ink: 0x4B3B23,
            spines: <int>[0xCE5B45, 0x2E8E84, 0x4A6DB5, 0xDCA94B, 0x9063A8, 0xCC6E86],
          ),
          _Palette(
            family: 'luxury',
            bgTop: 0x190F0D,
            bgBottom: 0x050302,
            bgTint: 0x3A1F14,
            accent: 0xE3BC77,
            accentLight: 0xFFE9BD,
            page: 0xF8EACA,
            pageShade: 0xBA9962,
            ink: 0x4B3921,
            spines: <int>[0xD25B47, 0x36897C, 0x4B66A6, 0xDBA345, 0x8C5B9D, 0xCE6C86],
          ),
        ]);
    }

    final int rotation = random.nextInt(palette.spines.length);
    final List<int> rotatedSpines = <int>[
      for (int i = 0; i < palette.spines.length; i++)
        palette.spines[(i + rotation) % palette.spines.length],
    ];
    final _Palette finalPalette = _Palette(
      family: palette.family,
      bgTop: palette.bgTop,
      bgBottom: palette.bgBottom,
      bgTint: palette.bgTint,
      accent: palette.accent,
      accentLight: palette.accentLight,
      page: palette.page,
      pageShade: palette.pageShade,
      ink: palette.ink,
      spines: rotatedSpines,
    );

    final int sparkleCount = 3 + random.nextInt(3);
    final double startAngle = random.nextDouble() * math.pi * 2;
    final List<_Spark> sparkles = <_Spark>[
      for (int i = 0; i < sparkleCount; i++)
        _Spark(
          angle: startAngle + (i * math.pi * 2 / sparkleCount) + (random.nextDouble() - 0.5) * 0.34,
          radius: 300 + random.nextDouble() * 10,
          size: 14 + random.nextDouble() * 8,
          rotation: random.nextDouble() * math.pi,
          kind: random.nextDouble() < 0.58 ? 0 : (random.nextDouble() < 0.6 ? 1 : 2),
        ),
    ];

    final List<_BgStar> bgStars = <_BgStar>[];
    int guard = 0;
    while (bgStars.length < 18 && guard < 400) {
      guard++;
      final double x = 36 + random.nextDouble() * 952;
      final double y = 36 + random.nextDouble() * 952;
      final double dx = x - 512;
      final double dy = y - 470;
      if (math.sqrt(dx * dx + dy * dy) < 365) continue;
      bgStars.add(_BgStar(x, y, 2 + random.nextDouble() * 3.2, 0.16 + random.nextDouble() * 0.38));
    }

    return _Design(
      palette: finalPalette,
      ribbonHex: rotatedSpines[random.nextInt(rotatedSpines.length)],
      pageLines: 3 + random.nextInt(3),
      ringVariant: random.nextInt(3),
      dotCount: 14 + random.nextInt(3) * 4,
      dotOffset: random.nextDouble() * math.pi * 2,
      sparkles: sparkles,
      bgStars: bgStars,
    );
  }

  static bool _hasAny(String source, List<String> needles) =>
      needles.any(source.contains);

  static _Palette _pick(math.Random random, List<_Palette> options) =>
      options[random.nextInt(options.length)];
}

class _Sketch {
  _Sketch(this.image, this.scale);

  final img.Image image;
  final double scale;

  int px(num value) => (value * scale).round();

  img.Color color(int hex, [double alpha = 1]) {
    final int a = (alpha.clamp(0.0, 1.0) * 255).round();
    return img.ColorRgba8((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF, a);
  }

  img.Color mix(img.Color a, img.Color b, double t) {
    final double k = t.clamp(0.0, 1.0);
    return img.ColorRgba8(
      (a.r * (1 - k) + b.r * k).round(),
      (a.g * (1 - k) + b.g * k).round(),
      (a.b * (1 - k) + b.b * k).round(),
      (a.a * (1 - k) + b.a * k).round(),
    );
  }

  void rect(double x1, double y1, double x2, double y2, img.Color c, {double radius = 0}) {
    img.fillRect(
      image,
      x1: px(x1),
      y1: px(y1),
      x2: px(x2),
      y2: px(y2),
      color: c,
      radius: px(radius),
    );
  }

  void poly(List<List<double>> points, img.Color c) {
    img.fillPolygon(
      image,
      vertices: <img.Point>[
        for (final List<double> p in points) img.Point(px(p[0]), px(p[1])),
      ],
      color: c,
    );
  }

  void disc(double cx, double cy, double radius, img.Color c, {bool antialias = true}) {
    if (radius <= 0) return;
    img.fillCircle(
      image,
      x: px(cx),
      y: px(cy),
      radius: px(radius),
      color: c,
      antialias: antialias,
    );
  }

  void line(
    double x1,
    double y1,
    double x2,
    double y2,
    img.Color c, {
    double thickness = 2,
  }) {
    img.drawLine(
      image,
      x1: px(x1),
      y1: px(y1),
      x2: px(x2),
      y2: px(y2),
      color: c,
      thickness: math.max(1, px(thickness)),
      antialias: true,
    );
  }

  void roundLine(
    double x1,
    double y1,
    double x2,
    double y2,
    img.Color c, {
    double thickness = 8,
  }) {
    line(x1, y1, x2, y2, c, thickness: thickness);
    if (thickness > 3) {
      disc(x1, y1, thickness / 2, c, antialias: true);
      disc(x2, y2, thickness / 2, c, antialias: true);
    }
  }

  void ring(double cx, double cy, double radius, double thickness, img.Color c) {
    final int r = px(radius);
    final int t = math.max(1, px(thickness));
    final int start = r - t ~/ 2;
    for (int rr = start; rr < start + t; rr++) {
      if (rr <= 0) continue;
      img.drawCircle(image, x: px(cx), y: px(cy), radius: rr, color: c, antialias: true);
    }
  }
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

List<double> _lerpPoint(List<double> a, List<double> b, double t) =>
    <double>[_lerp(a[0], b[0], t), _lerp(a[1], b[1], t)];

List<double> _mirror(List<double> p) => <double>[1024 - p[0], p[1]];

void _drawBackground(_Sketch k, _Design d) {
  final _Palette p = d.palette;
  final img.Color top = k.color(p.bgTop);
  final img.Color bottom = k.color(p.bgBottom);
  for (int y = 0; y < _outputSize; y++) {
    k.rect(
      0,
      y.toDouble(),
      (_outputSize - 1).toDouble(),
      y.toDouble(),
      k.mix(top, bottom, y / (_outputSize - 1)),
    );
  }

  // Large soft tinted glow from two opposite corners.
  for (int i = 0; i < 8; i++) {
    k.disc(190, 150, 540 - i * 48, k.color(p.bgTint, 0.045), antialias: false);
    k.disc(870, 880, 500 - i * 48, k.color(p.bgTint, 0.032), antialias: false);
  }

  // Warm halo behind the emblem.
  for (int i = 0; i < 7; i++) {
    k.disc(512, 486, 470 - i * 42, k.color(p.accent, 0.028), antialias: false);
  }

  // Architectural rings tucked into the corners.
  k.ring(905, 108, 305, 3.2, k.color(p.accent, 0.20));
  k.ring(905, 108, 252, 2, k.color(p.accent, 0.09));
  k.ring(88, 936, 250, 3, k.color(p.accent, 0.15));
  k.ring(88, 936, 202, 1.8, k.color(p.accent, 0.07));

  // Fine diagonal light rays.
  k.line(-40, 832, 800, -44, k.color(p.accentLight, 0.07), thickness: 3);
  k.line(1044, 232, 252, 1064, k.color(p.accentLight, 0.055), thickness: 2.4);
  k.line(-40, 920, 940, -48, k.color(p.accentLight, 0.035), thickness: 1.6);

  // Deterministic dust of small stars.
  for (final _BgStar star in d.bgStars) {
    k.disc(star.x, star.y, star.radius, k.color(p.accentLight, star.alpha), antialias: true);
  }

  // Subtle inner vignette border for a premium, framed feel.
  k.ring(512, 512, 492, 4, k.color(p.accent, 0.16));
  k.ring(512, 512, 474, 1.6, k.color(p.accentLight, 0.08));
}

void _drawSymbol(_Sketch k, _Design d, {required bool withBackdrop}) {
  final _Palette p = d.palette;
  final String fam = p.family;

  if (withBackdrop) {
    k.disc(512, 500, 338, k.color(0x000000, 0.30));
    for (int i = 0; i < 5; i++) {
      k.disc(512, 500, 336 - i * 30, k.color(p.bgTop, 0.10), antialias: false);
    }
    // Soft accent bloom around the book on the opaque icon.
    for (int i = 0; i < 5; i++) {
      k.disc(512, 520, 300 - i * 34, k.color(p.accent, 0.035), antialias: false);
    }
  }

  // Ornamental ring(s).
  final double ringRadius = 292;
  k.ring(512, 500, ringRadius, 12, k.color(0x000000, withBackdrop ? 0.30 : 0.22));
  k.ring(512, 500, ringRadius, fam == 'minimal' ? 5 : 7, k.color(p.accent, 0.95));
  k.ring(512, 500, ringRadius - 12, 1.8, k.color(p.accentLight, 0.55));
  if (d.ringVariant != 0) {
    k.ring(512, 500, ringRadius - 30, d.ringVariant == 1 ? 2.6 : 1.8, k.color(p.accent, 0.55));
  }

  // Dots or tiny tick jewels on the ring.
  if (d.ringVariant == 0 || d.ringVariant == 2) {
    final int count = d.ringVariant == 0 ? d.dotCount : 16;
    for (int i = 0; i < count; i++) {
      final double a = d.dotOffset + i * math.pi * 2 / count;
      final double x = 512 + math.cos(a) * ringRadius;
      final double y = 500 + math.sin(a) * ringRadius;
      if (d.ringVariant == 0) {
        k.disc(x, y, 4.4, k.color(p.accentLight, 0.95), antialias: true);
      } else {
        _drawStar(k, x, y, 7.5, a + math.pi / 4, p.accentLight, 0.95, 4);
      }
    }
  }

  // Four-point sparkles orbiting the ring.
  for (final _Spark spark in d.sparkles) {
    final double x = 512 + math.cos(spark.angle) * spark.radius;
    final double y = 500 + math.sin(spark.angle) * spark.radius;
    if (spark.kind == 0) {
      _drawStar(k, x, y, spark.size, spark.rotation, p.accentLight, 0.96, 8);
    } else if (spark.kind == 1) {
      _drawStar(k, x, y, spark.size * 0.82, spark.rotation + math.pi / 4, p.accentLight, 0.92, 4);
    } else {
      k.disc(x, y, spark.size * 0.42, k.color(p.accentLight, 0.95), antialias: true);
    }
  }

  // Book shadow.
  final List<List<double>> cover = <List<double>>[
    <double>[232, 678],
    <double>[306, 330],
    <double>[512, 376],
    <double>[718, 330],
    <double>[792, 678],
    <double>[512, 780],
  ];
  k.poly(<List<double>>[
    for (final List<double> pt in cover) <double>[pt[0], pt[1] + 16],
  ], k.color(0x000000, 0.38));

  // Cover slab.
  final img.Color coverWarm = k.mix(k.color(0x1A1410), k.color(p.spines[0]), 0.16);
  k.poly(cover, coverWarm);
  k.poly(<List<double>>[
    <double>[306, 330],
    <double>[512, 376],
    <double>[512, 470],
    <double>[260, 520],
  ], k.color(p.accent, 0.08));
  k.poly(<List<double>>[
    <double>[512, 470],
    <double>[718, 330],
    <double>[792, 678],
    <double>[512, 780],
  ], k.color(0x000000, 0.16));

  // Gold cover edges.
  final img.Color goldEdge = k.color(p.accent, 0.96);
  for (int i = 0; i < cover.length; i++) {
    final List<double> a = cover[i];
    final List<double> b = cover[(i + 1) % cover.length];
    k.line(a[0], a[1], b[0], b[1], goldEdge, thickness: 8);
  }
  for (final List<double> pt in cover) {
    k.disc(pt[0], pt[1], 5.2, goldEdge, antialias: true);
  }
  // Inner gold tooling along the lower cover edges.
  k.line(292, 654, 474, 732, k.color(p.accent, 0.5), thickness: 3);
  k.line(732, 654, 550, 732, k.color(p.accent, 0.5), thickness: 3);
  k.line(318, 372, 470, 408, k.color(p.accentLight, 0.35), thickness: 2.2);
  k.line(706, 372, 554, 408, k.color(p.accentLight, 0.35), thickness: 2.2);

  // Stacked pages, from the darkest outer layer to the top page.
  final img.Color pageShade = k.color(p.pageShade);
  final img.Color page = k.color(p.page);
  for (int layer = 3; layer >= 0; layer--) {
    final double grow = layer * 1.0;
    final double dxOuter = grow * 8;
    final double dyTop = grow * 3.2;
    final double dyBottom = grow * 4.4;
    final img.Color layerColor = k.mix(pageShade, page, 1 - layer / 3);
    final List<List<double>> left = <List<double>>[
      <double>[326 - dxOuter, 352 - dyTop],
      <double>[410 - dxOuter * 0.25, 370 - dyTop * 0.6],
      <double>[500, 402 - dyTop * 0.2],
      <double>[500, 736 + dyBottom],
      <double>[402, 708 + dyBottom * 0.72],
      <double>[288 - dxOuter, 642 + dyBottom * 0.35],
    ];
    final List<List<double>> right = left.map(_mirror).toList();
    k.poly(left, layerColor);
    k.poly(right, layerColor);
  }

  // Highlight across the top of the open pages.
  k.poly(<List<double>>[
    <double>[322, 354],
    <double>[406, 372],
    <double>[500, 404],
    <double>[500, 438],
    <double>[402, 414],
    <double>[306, 392],
  ], k.color(0xFFFFFF, 0.20));
  k.poly(<List<double>>[
    <double>[702, 354],
    <double>[618, 372],
    <double>[524, 404],
    <double>[524, 438],
    <double>[622, 414],
    <double>[718, 392],
  ], k.color(0xFFFFFF, 0.28));

  // Page edge shadows along the outer rims.
  k.line(288, 642, 402, 708, k.color(p.ink, 0.24), thickness: 3.4);
  k.line(402, 708, 500, 736, k.color(p.ink, 0.20), thickness: 3.4);
  k.line(736, 642, 622, 708, k.color(p.ink, 0.24), thickness: 3.4);
  k.line(622, 708, 524, 736, k.color(p.ink, 0.20), thickness: 3.4);

  // Gutter between the pages.
  k.line(512, 384, 512, 748, k.color(0x000000, 0.55), thickness: 14);
  k.line(506, 402, 506, 736, k.color(p.ink, 0.35), thickness: 3);
  k.line(518, 402, 518, 736, k.color(p.ink, 0.35), thickness: 3);
  k.line(512, 392, 512, 742, k.color(p.accent, 0.42), thickness: 2.2);

  // Text lines, following the perspective of each page.
  final img.Color textInk = k.color(p.ink, 0.52);
  final int lineCount = d.pageLines;
  for (int j = 0; j < lineCount; j++) {
    final double t = (j + 1) / (lineCount + 1);
    final List<double> outer = _lerpPoint(<double>[350, 392], <double>[312, 618], t);
    final List<double> inner = _lerpPoint(<double>[474, 436], <double>[474, 702], t);
    final double shorten = (j % 3 == lineCount - 1 || (j == 1 && lineCount == 5)) ? 28 : 0;
    final List<double> end = <double>[inner[0] - shorten, inner[1] - shorten * 0.29];
    k.roundLine(outer[0], outer[1], end[0], end[1], textInk, thickness: 9.4);
    final List<double> outerR = _mirror(outer);
    final List<double> endR = _mirror(end);
    k.roundLine(outerR[0], outerR[1], endR[0], endR[1], textInk, thickness: 9.4);
  }

  // Small chapter ornaments on the upper inner corners.
  _drawStar(k, 462, 446, 8.5, 0, p.pageShade, 0.8, 4);
  _drawStar(k, 562, 446, 8.5, 0, p.pageShade, 0.8, 4);

  // Bookmark ribbon.
  final img.Color ribbon = k.color(d.ribbonHex);
  final img.Color ribbonLight = k.mix(ribbon, k.color(0xFFFFFF), 0.26);
  k.poly(<List<double>>[
    <double>[492, 714],
    <double>[532, 714],
    <double>[532, 820],
    <double>[512, 796],
    <double>[492, 820],
  ], ribbon);
  k.poly(<List<double>>[
    <double>[512, 714],
    <double>[532, 714],
    <double>[532, 820],
    <double>[512, 796],
  ], k.color(0x000000, 0.24));
  k.line(498, 730, 498, 798, ribbonLight, thickness: 3);
  k.line(492, 730, 532, 730, k.color(p.accentLight, 0.9), thickness: 5);
  k.line(492, 706, 492, 716, k.color(0x000000, 0.25), thickness: 3);
  k.line(532, 706, 532, 716, k.color(0x000000, 0.25), thickness: 3);

  // Tiny gold jewel at the crown of the cover.
  _drawStar(k, 512, 352, 12, 0, p.accentLight, 0.95, 4);
  k.disc(512, 352, 3.2, k.color(0xFFFFFF, 0.85), antialias: true);
}

void _drawStar(
  _Sketch k,
  double cx,
  double cy,
  double outer,
  double rotation,
  int hex,
  double alpha,
  int points,
) {
  final int n = points;
  final img.Color c = k.color(hex, alpha);
  if (n == 4) {
    final List<List<double>> vertices = <List<double>>[];
    for (int i = 0; i < 4; i++) {
      final double a = rotation + i * math.pi / 2;
      vertices.add(<double>[cx + math.cos(a) * outer, cy + math.sin(a) * outer]);
    }
    k.poly(vertices, c);
    return;
  }
  final List<List<double>> vertices = <List<double>>[];
  for (int i = 0; i < n; i++) {
    final double a = rotation + i * math.pi * 2 / n;
    final double r = i.isEven ? outer : outer * 0.26;
    vertices.add(<double>[cx + math.cos(a) * r, cy + math.sin(a) * r]);
  }
  k.poly(vertices, c);
}
