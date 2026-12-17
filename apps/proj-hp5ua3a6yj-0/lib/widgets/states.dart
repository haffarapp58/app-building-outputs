import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'buttons.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.tone = 1,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final int tone;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.tone(tone),
              borderRadius: BorderRadius.circular(AppRadii.xl),
            ),
            child: Icon(icon, size: 38, color: p.ink),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: t.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 330),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(
                color: p.inkMuted,
                height: 1.6,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 22),
            PrimaryButton(
              label: actionLabel!,
              onPressed: onAction!,
              expand: false,
            ),
          ],
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.sync_problem_rounded,
      title: 'تعذّر تحميل المحتوى',
      message: 'حدث خلل غير متوقع أثناء تجهيز المنشورات. حاول مرة أخرى.',
      actionLabel: 'إعادة المحاولة',
      onAction: onRetry,
      tone: 0,
    );
  }
}

class FeedSkeleton extends StatelessWidget {
  const FeedSkeleton({
    super.key,
    this.includeHero = false,
    this.count = 2,
  });

  final bool includeHero;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'جارٍ تحميل المحتوى',
      container: true,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (includeHero) ...[
              _SkeletonCard(height: 360, radius: 28, strong: true),
              const SizedBox(height: 24),
            ],
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              const _SkeletonCard(height: 240, radius: 24),
            ],
          ],
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({
    required this.height,
    required this.radius,
    this.strong = false,
  });

  final double height;
  final double radius;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final base =
        strong ? Color.lerp(p.surface, p.primarySoft, 0.55)! : p.surface;
    final bar = strong ? p.primary.withValues(alpha: 0.16) : p.surfaceMuted;

    return Container(
      height: height,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SkeletonBar(width: 74, height: 24, color: bar),
              const SizedBox(width: 8),
              _SkeletonBar(width: 58, height: 24, color: bar),
              const Spacer(),
              _SkeletonBar(width: 76, height: 36, color: bar, radius: 18),
            ],
          ),
          const SizedBox(height: 20),
          _SkeletonBar(width: 220, height: 20, color: bar),
          const SizedBox(height: 10),
          _SkeletonBar(width: 160, height: 20, color: bar),
          const SizedBox(height: 16),
          _SkeletonBar(width: double.infinity, height: 12, color: bar),
          const SizedBox(height: 10),
          _SkeletonBar(width: 240, height: 12, color: bar),
          const Spacer(),
          Row(
            children: [
              _SkeletonBar(width: 34, height: 34, color: bar, radius: 17),
              const SizedBox(width: 10),
              _SkeletonBar(width: 110, height: 14, color: bar),
              const Spacer(),
              _SkeletonBar(width: 64, height: 36, color: bar, radius: 18),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.width,
    required this.height,
    required this.color,
    this.radius = 8,
  });

  final double width;
  final double height;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
