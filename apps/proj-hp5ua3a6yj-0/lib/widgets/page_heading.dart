import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: title),
                TextSpan(
                  text: '.',
                  style: TextStyle(color: p.accent),
                ),
              ],
            ),
            style: t.displayMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: t.bodyMedium?.copyWith(
              color: p.inkMuted,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}
