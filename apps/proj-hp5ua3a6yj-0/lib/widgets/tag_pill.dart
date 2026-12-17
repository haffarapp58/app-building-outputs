import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class TagWrap extends StatelessWidget {
  const TagWrap({super.key, required this.tags, this.onDark = false});

  final List<String> tags;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tag in tags)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: onDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : p.surfaceMuted,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              '#$tag',
              style: t.labelSmall?.copyWith(
                color: onDark ? p.codeMuted : p.inkMuted,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ),
      ],
    );
  }
}
