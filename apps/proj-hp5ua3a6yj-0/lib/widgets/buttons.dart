import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/motion.dart';
import '../utils/format.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool expand;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final style = FilledButton.styleFrom(
      backgroundColor: backgroundColor ?? p.primary,
      foregroundColor: foregroundColor ?? p.onPrimary,
      minimumSize: const Size(64, 56),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      textStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
    );

    final button = icon == null
        ? FilledButton(
            onPressed: onPressed,
            style: style,
            child: Text(label, textAlign: TextAlign.center),
          )
        : FilledButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: 20),
            label: Text(label, textAlign: TextAlign.center),
          );

    return SizedBox(width: expand ? double.infinity : null, child: button);
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.background,
    this.foreground,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Tooltip(
      message: label,
      child: Material(
        color: background ?? p.surfaceMuted,
        shape: CircleBorder(
          side: BorderSide(color: p.line.withValues(alpha: 0.7)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(icon, size: 22, color: foreground ?? p.ink),
          ),
        ),
      ),
    );
  }
}

class SaveButton extends StatefulWidget {
  const SaveButton({
    super.key,
    required this.saved,
    required this.onPressed,
    this.onDark = false,
  });

  final bool saved;
  final VoidCallback onPressed;
  final bool onDark;

  @override
  State<SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<SaveButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 1.16,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 36,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.16,
        end: 1,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 64,
    ),
  ]).animate(_controller);

  late final Animation<double> _tilt = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 0, end: -0.12), weight: 40),
    TweenSequenceItem(tween: Tween<double>(begin: -0.12, end: 0), weight: 60),
  ]).animate(_controller);

  @override
  void didUpdateWidget(covariant SaveButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.saved != widget.saved && !reduceMotion(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.saved) {
      HapticFeedback.selectionClick();
    } else {
      HapticFeedback.mediumImpact();
    }
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final saved = widget.saved;
    final onDark = widget.onDark;
    final foreground = saved
        ? (onDark ? p.onLime : p.onPrimary)
        : (onDark ? p.codeInk : p.ink);
    final background = saved
        ? (onDark ? p.lime : p.primary)
        : (onDark ? Colors.white.withValues(alpha: 0.10) : p.surfaceMuted);
    final side = onDark && !saved
        ? BorderSide(color: Colors.white.withValues(alpha: 0.16))
        : BorderSide.none;

    return Tooltip(
      message: saved ? 'إزالة من المحفوظات' : 'حفظ في المحفوظات',
      child: Semantics(
        button: true,
        toggled: saved,
        child: Material(
          color: background,
          shape: StadiumBorder(side: side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _handleTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _tilt.value,
                          child: Transform.scale(
                            scale: _scale.value,
                            child: child,
                          ),
                        );
                      },
                      child: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 19,
                        color: foreground,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      saved ? 'محفوظ' : 'حفظ',
                      style: t.labelMedium?.copyWith(
                        color: foreground,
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
      ),
    );
  }
}

class LikeButton extends StatelessWidget {
  const LikeButton({
    super.key,
    required this.liked,
    required this.count,
    required this.onPressed,
    this.onDark = false,
    this.showLabel = false,
  });

  final bool liked;
  final int count;
  final VoidCallback onPressed;
  final bool onDark;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final foreground = liked
        ? (onDark ? p.lime : p.accent)
        : (onDark ? p.codeInk : p.inkMuted);
    final background = liked
        ? (onDark ? Colors.white.withValues(alpha: 0.10) : p.accentSoft)
        : (onDark ? Colors.white.withValues(alpha: 0.08) : p.surfaceMuted);
    final side = onDark && !liked
        ? BorderSide(color: Colors.white.withValues(alpha: 0.14))
        : BorderSide.none;

    return Tooltip(
      message: liked ? 'إلغاء الإعجاب' : 'إعجاب',
      child: Semantics(
        button: true,
        toggled: liked,
        label: liked ? 'أعجبك، $count إعجاب' : 'إعجاب، $count إعجاب',
        excludeSemantics: true,
        child: Material(
          color: background,
          shape: StadiumBorder(side: side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onPressed();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: showLabel ? 14 : 12,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: reduceMotion(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: animation,
                          child:
                              FadeTransition(opacity: animation, child: child),
                        );
                      },
                      child: Icon(
                        liked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        key: ValueKey(liked),
                        size: 18,
                        color: foreground,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      arabicDigits(count),
                      style: t.labelMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    if (showLabel) ...[
                      const SizedBox(width: 6),
                      Text(
                        liked ? 'أعجبك' : 'أعجبني',
                        style: t.labelMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
