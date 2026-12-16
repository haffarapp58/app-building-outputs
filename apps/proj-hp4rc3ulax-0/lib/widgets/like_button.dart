import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/lens_theme.dart';
import '../utils/formatters.dart';

class SpringyLikeButton extends StatefulWidget {
  const SpringyLikeButton({
    super.key,
    required this.liked,
    required this.count,
    required this.onTap,
    this.vertical = false,
    this.idleColor,
    this.activeColor,
    this.textColor,
    this.showWord = true,
  });

  final bool liked;
  final int count;
  final VoidCallback onTap;
  final bool vertical;
  final Color? idleColor;
  final Color? activeColor;
  final Color? textColor;
  final bool showWord;

  @override
  State<SpringyLikeButton> createState() => _SpringyLikeButtonState();
}

class _SpringyLikeButtonState extends State<SpringyLikeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _scale = TweenSequence<double>(
      <TweenSequenceItem<double>>[
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 1, end: 1.32)
              .chain(CurveTween(curve: Curves.easeOutCubic)),
          weight: 36,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 1.32, end: 0.9)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 30,
        ),
        TweenSequenceItem<double>(
          tween: Tween<double>(begin: 0.9, end: 1)
              .chain(CurveTween(curve: Curves.easeOutBack)),
          weight: 34,
        ),
      ],
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!reduceMotion) {
      _controller.forward(from: 0);
    }
    HapticFeedback.lightImpact();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final LensColors lens = context.lensColors;
    final Color active = widget.activeColor ?? lens.liked;
    final Color idle = widget.idleColor ?? scheme.onSurfaceVariant;
    final Color labelColor = widget.textColor ?? scheme.onSurface;
    final String label = widget.liked ? 'إلغاء الإعجاب' : 'إعجاب';

    final Widget heart = AnimatedBuilder(
      animation: _scale,
      builder: (BuildContext context, Widget? child) {
        return Transform.scale(scale: _scale.value, child: child);
      },
      child: Icon(
        widget.liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: 22,
        color: widget.liked ? active : idle,
      ),
    );

    return Semantics(
      button: true,
      toggled: widget.liked,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: widget.vertical
                ? Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        heart,
                        const SizedBox(height: 2),
                        Text(
                          formatCount(widget.count),
                          style: TextStyle(
                            color: labelColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                        if (widget.showWord)
                          Text(
                            'إعجاب',
                            style: TextStyle(
                              color: labelColor.withValues(alpha: 0.82),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                      ],
                    ),
                  )
                : Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        heart,
                        const SizedBox(width: 6),
                        Text(
                          '${formatCount(widget.count)} ${widget.showWord ? 'إعجاب' : ''}'
                              .trim(),
                          maxLines: 1,
                          style: TextStyle(
                            color: labelColor,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
