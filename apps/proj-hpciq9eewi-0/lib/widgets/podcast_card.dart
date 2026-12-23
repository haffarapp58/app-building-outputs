import 'package:flutter/material.dart';

import '../models.dart';
import 'cover_art.dart';

class PodcastCard extends StatelessWidget {
  const PodcastCard({super.key, required this.podcast, required this.onTap, this.width = 276});

  final Podcast podcast;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox(
      width: width,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
            ),
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                PodcastArt(podcast, width: 86, radius: 16),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        podcast.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(fontSize: 15.5, height: 1.35),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        podcast.host,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 5,
                        runSpacing: 3,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Icon(Icons.podcasts_rounded, size: 13, color: scheme.secondary),
                          Text(
                            '${podcast.episodes.length} حلقات',
                            style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 11),
                          ),
                          Text('•', style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 11)),
                          Text(
                            podcast.category,
                            style: theme.textTheme.labelSmall?.copyWith(color: scheme.secondary, fontSize: 11, fontWeight: FontWeight.w700),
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
    );
  }
}
