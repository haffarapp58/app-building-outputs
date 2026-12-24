import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../state/library_state.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';

class CelebrationScreen extends StatefulWidget {
  const CelebrationScreen({
    super.key,
    required this.book,
    required this.state,
    required this.pages,
  });

  final Book book;
  final LibraryState state;
  final int pages;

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
      duration: const Duration(milliseconds: 2600),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool favorite = widget.state.isFavorite(widget.book.id);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.85),
                  radius: 1.15,
                  colors: <Color>[
                    scheme.primary.withValues(alpha: 0.2),
                    scheme.surface,
                    scheme.surface,
                  ],
                  stops: const <double>[0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, _) {
                  return CustomPaint(
                    painter: _ConfettiPainter(
                      progress: _controller.value,
                      colors: <Color>[
                        scheme.primary,
                        scheme.secondary,
                        scheme.tertiary,
                        const Color(0xFFFF8A65),
                        const Color(0xFF7C9CFF),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: 'إغلاق',
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
                    child: Column(
                      children: <Widget>[
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0.7, end: 1),
                          duration: const Duration(milliseconds: 650),
                          curve: Curves.easeOutBack,
                          builder: (BuildContext context, double scale, Widget? child) {
                            return Transform.scale(scale: scale, child: child);
                          },
                          child: Container(
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: <Color>[
                                  Color(0xFFF7D98C),
                                  Color(0xFFD6A74B),
                                  Color(0xFF9A6E1F),
                                ],
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: scheme.primary.withValues(alpha: 0.35),
                                  blurRadius: 34,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.emoji_events_rounded,
                              size: 58,
                              color: Color(0xFF2B1E05),
                            ),
                          ),
                        ),
                        const SizedBox(height: 26),
                        Text(
                          'أحسنت! أتممت الكتاب',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.book.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.book.author,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 26),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  BookCover(
                                    book: widget.book,
                                    width: 84,
                                    height: 122,
                                    showShadow: false,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        MiniTag(
                                          icon: Icons.workspace_premium_rounded,
                                          label: 'كتاب مكتمل',
                                          background: scheme.tertiaryContainer,
                                          foreground: scheme.onTertiaryContainer,
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'بلغت الصفحة الأخيرة، وأصبح الكتاب جزءًا من إنجازك القرائي.',
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 12),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 8,
                                          children: <Widget>[
                                            MiniTag(
                                              icon: Icons.auto_stories_rounded,
                                              label: '${widget.pages} صفحة',
                                            ),
                                            MiniTag(
                                              icon: Icons.schedule_rounded,
                                              label: widget.book.readingTimeLabel,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextButton.icon(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            final bool added =
                                widget.state.toggleFavorite(widget.book.id);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    added
                                        ? 'أُضيف الكتاب إلى المفضلة'
                                        : 'أُزيل الكتاب من المفضلة',
                                  ),
                                ),
                              );
                          },
                          icon: Icon(
                            favorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: favorite ? scheme.primary : null,
                          ),
                          label: Text(
                            favorite
                                ? 'الكتاب في مفضلتك'
                                : 'أضف الكتاب إلى المفضلة',
                          ),
                        ),
                        const SizedBox(height: 14),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                Navigator.of(context).maybePop();
                              },
                              icon: const Icon(Icons.local_library_rounded),
                              label: const Text('العودة إلى المكتبة'),
                            ),
                          ),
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

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random random = math.Random(2026);
    final Paint paint = Paint();
    for (int i = 0; i < 78; i++) {
      final double startX = random.nextDouble();
      final double offsetY = random.nextDouble();
      final double speed = 0.65 + random.nextDouble() * 1.15;
      final double delay = random.nextDouble() * 0.25;
      final double width = 5 + random.nextDouble() * 7;
      final double height = 8 + random.nextDouble() * 9;
      final double sway = (random.nextDouble() - 0.5) * 0.16;
      final double rotation = random.nextDouble() * math.pi * 2;
      final Color color = colors[random.nextInt(colors.length)];
      final double local = ((progress + offsetY - delay) * speed) % 1.0;
      final double y = -30 + local * (size.height + 60);
      final double x =
          (startX + math.sin((progress * speed + offsetY) * math.pi * 4) * sway) *
              size.width;
      final double fade = local < 0.08
          ? local / 0.08
          : local > 0.9
              ? (1 - local) / 0.1
              : 1;
      paint.color = color.withValues(alpha: (0.9 * fade).clamp(0.0, 0.9));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation + progress * 5 * (i.isEven ? 1 : -1));
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, width * 0.48, paint);
      } else if (i % 3 == 1) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: width, height: height),
            const Radius.circular(2),
          ),
          paint,
        );
      } else {
        final Path ribbon = Path()
          ..moveTo(-width, -height * 0.25)
          ..lineTo(width, -height * 0.5)
          ..lineTo(width, height * 0.2)
          ..lineTo(-width, height * 0.45)
          ..close();
        canvas.drawPath(ribbon, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
