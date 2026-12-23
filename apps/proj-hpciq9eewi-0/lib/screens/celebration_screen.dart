import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../content.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/cover_art.dart';

class CelebrationScreen extends StatefulWidget {
  const CelebrationScreen({super.key, required this.book});

  final Book book;

  @override
  State<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<CelebrationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final book = widget.book;
    final palette = kCoverPalettes[book.paletteIndex];
    final pageCount = buildReaderPages(book).length;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.46, 1.0],
                  colors: [
                    Color.alphaBlend(palette.b.withValues(alpha: 0.55), scheme.surface),
                    scheme.surface,
                    scheme.surface,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _ConfettiPainter(
                    progress: _controller.value,
                    seed: book.seed,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => Navigator.of(context).maybePop(),
                        tooltip: 'إغلاق',
                        style: IconButton.styleFrom(
                          fixedSize: const Size(44, 44),
                          minimumSize: const Size(44, 44),
                          padding: EdgeInsets.zero,
                        ),
                        icon: const Icon(Icons.close_rounded, size: 22),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 26),
                    child: Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                kGold.withValues(alpha: 0.28),
                                scheme.secondary.withValues(alpha: 0.16),
                              ],
                            ),
                            border: Border.all(color: kGold.withValues(alpha: 0.55), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: kGold.withValues(alpha: 0.2),
                                blurRadius: 28,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.celebration_rounded, size: 46, color: kGold),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'أحسنت!',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall?.copyWith(fontSize: 34),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'أكملت قراءة الكتاب',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(color: palette.accent),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '«${book.title}»',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(fontSize: 24, height: 1.45),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'كل صفحة أضافت شيئًا إلى مكتبتك الداخلية. يمكنك الآن أن تفتح كتابًا جديدًا، أو تعود إلى أي كتاب متوقف من حيث توقفت.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.85,
                          ),
                        ),
                        const SizedBox(height: 24),
                        BookCover(book, width: 146, radius: 20, minimal: true),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainer.withValues(alpha: 0.86),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.42)),
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _CelebrationStat(
                                    icon: Icons.menu_book_rounded,
                                    value: '$pageCount',
                                    label: 'صفحات الكتاب',
                                  ),
                                ),
                                _StatSeparator(color: scheme.outlineVariant),
                                Expanded(
                                  child: _CelebrationStat(
                                    icon: Icons.task_alt_rounded,
                                    value: '${state.completedBooks.length}',
                                    label: 'كتبك المكتملة',
                                  ),
                                ),
                                _StatSeparator(color: scheme.outlineVariant),
                                Expanded(
                                  child: _CelebrationStat(
                                    icon: Icons.auto_stories_rounded,
                                    value: formatCount(state.pagesRead),
                                    label: 'صفحة قرأتها',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () {
                              state.selectionHaptic();
                              state.goToTab(1);
                            },
                            icon: const Icon(Icons.explore_rounded, size: 21),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('اكتشف كتابًا جديدًا'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded, size: 19),
                          label: Text('العودة إلى صفحة «${book.title}»'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatSeparator extends StatelessWidget {
  const _StatSeparator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: color.withValues(alpha: 0.45),
    );
  }
}

class _CelebrationStat extends StatelessWidget {
  const _CelebrationStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 19, color: scheme.primary),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontSize: 11.2,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress, required this.seed});

  final double progress;
  final int seed;

  static const _colors = <Color>[
    kGold,
    kTeal,
    kCoral,
    Color(0xFFFFE9B8),
    Color(0xFFB9A7FF),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final rng = math.Random(seed ^ 0x5f3759df);
    final w = size.width;
    final h = size.height;
    final paint = Paint()..style = PaintingStyle.fill;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var i = 0; i < 78; i++) {
      final startX = rng.nextDouble() * w;
      final drift = (rng.nextDouble() - 0.5) * w * 0.32;
      final delay = rng.nextDouble() * 0.2;
      final speed = 0.9 + rng.nextDouble() * 0.35;
      final phase = rng.nextDouble() * math.pi * 2;
      final spin = (rng.nextDouble() - 0.5) * 9;
      final baseColor = _colors[rng.nextInt(_colors.length)];
      final pieceW = 5 + rng.nextDouble() * 6;
      final pieceH = 8 + rng.nextDouble() * 8;
      final round = rng.nextDouble() > 0.72;
      final sway = 12 + rng.nextDouble() * 18;

      final t = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final y = -24 + t * t * (h + 90) * speed;
      if (y > h + 20) continue;
      final x = startX + drift * t + math.sin(t * math.pi * 2.2 + phase) * sway;
      final opacity = ((1.0 - (t - 0.78) / 0.22)).clamp(0.0, 1.0);
      if (opacity <= 0.01) continue;

      paint.color = baseColor.withValues(alpha: opacity);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(phase + t * spin);
      if (round) {
        canvas.drawCircle(Offset.zero, pieceW * 0.55, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: pieceW, height: pieceH),
            const Radius.circular(2.2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.seed != seed;
}
