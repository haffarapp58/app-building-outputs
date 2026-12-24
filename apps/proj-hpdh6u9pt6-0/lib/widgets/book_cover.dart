import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';

class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.title,
    required this.category,
    required this.seedKey,
    this.subtitle,
    this.width = 132,
    this.height = 190,
    this.radius = 16,
    this.elevated = true,
  });

  final String title;
  final String? subtitle;
  final String category;
  final String seedKey;
  final double width;
  final double height;
  final double radius;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final palette = coverPaletteFor(seedKey, category);
    final c1 = Color(palette[0]);
    final c2 = Color(palette[1]);
    final compact = width < 90;
    final titleSize = (width * 0.125).clamp(10.0, 19.0);
    final showCategory = width >= 110;
    final showSubtitle = width >= 100 && subtitle != null;

    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c1, c2],
        ),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: c2.withValues(alpha: 0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          Positioned(
            top: -height * 0.28,
            right: -width * 0.3,
            child: Container(
              width: width * 0.9,
              height: width * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.09),
              ),
            ),
          ),
          Positioned(
            bottom: -height * 0.22,
            left: -width * 0.35,
            child: Container(
              width: width * 1.0,
              height: width * 1.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.16),
              ),
            ),
          ),
          Positioned(
            left: width * 0.1,
            top: height * 0.08,
            child: Container(
              width: width * 0.22,
              height: 3,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          if (showCategory)
            Positioned(
              top: height * 0.085,
              right: width * 0.09,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: (width * 0.07).clamp(8.0, 11.0),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              width * 0.1,
              compact ? height * 0.14 : height * 0.22,
              width * 0.1,
              height * 0.09,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: titleSize,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                      shadows: const [
                        Shadow(
                          color: Color(0x66000000),
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                if (showSubtitle) ...[
                  SizedBox(height: height * 0.03),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: (width * 0.078).clamp(9.0, 12.0),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BookCoverTile extends StatelessWidget {
  const BookCoverTile({
    super.key,
    required this.book,
    this.width = 132,
    this.showAuthor = true,
    this.onTap,
  });

  final Book book;
  final double width;
  final bool showAuthor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CoverArt(
              title: book.title,
              subtitle: book.author,
              category: book.category,
              seedKey: book.id,
              width: width,
              height: width * 1.44,
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (showAuthor)
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class MiniCover extends StatelessWidget {
  const MiniCover({super.key, required this.title, required this.category, required this.seedKey});

  final String title;
  final String category;
  final String seedKey;

  @override
  Widget build(BuildContext context) {
    return CoverArt(
      title: title,
      category: category,
      seedKey: seedKey,
      width: 46,
      height: 64,
      radius: 9,
      elevated: false,
    );
  }
}
