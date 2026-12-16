import 'package:flutter/material.dart';

import '../state/lens_state.dart';
import '../theme/lens_theme.dart';
import '../widgets/compose_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/feed_top_bar.dart';
import '../widgets/post_card.dart';
import '../widgets/skeleton.dart';
import '../widgets/story_rail.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          const FeedTopBar(),
          Expanded(
            child: AnimatedSwitcher(
              duration: MediaQuery.maybeOf(context)?.disableAnimations ?? false
                  ? Duration.zero
                  : LensTokens.medium,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: state.isBooting
                  ? const _FeedSkeleton(key: ValueKey<String>('feed-loading'))
                  : state.posts.isEmpty
                      ? LensEmptyState(
                          key: const ValueKey<String>('feed-empty'),
                          icon: Icons.photo_camera_back_outlined,
                          emoji: '📷',
                          title: 'لا توجد لحظات بعد',
                          message:
                              'ابدأ أول خلاصة لك بلحظة من عدستك، وستظهر هنا فورًا.',
                          actionLabel: 'أنشئ لحظة',
                          onAction: () => showComposeSheet(context),
                        )
                      : RefreshIndicator(
                          key: const ValueKey<String>('feed-ready'),
                          onRefresh: state.refreshFeed,
                          color: scheme.primary,
                          backgroundColor: scheme.surface,
                          displacement: 18,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.only(bottom: 128),
                            itemCount: state.posts.length + 2,
                            itemBuilder: (BuildContext context, int index) {
                              if (index == 0) {
                                return const StoryRail();
                              }
                              if (index == 1) {
                                return const _FeedSectionHeader();
                              }
                              return PostCard(post: state.posts[index - 2]);
                            },
                          ),
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedSectionHeader extends StatelessWidget {
  const _FeedSectionHeader();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              'مختارة بعناية',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleLarge,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'من مجتمع LensFlow',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelSmall?.copyWith(
                  color: scheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 128),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Row(
            children: <Widget>[
              const SkeletonBlock(width: 96, height: 18, radius: 6),
              const Spacer(),
              const SkeletonBlock(width: 76, height: 12, radius: 6),
            ],
          ),
        ),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 5,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: 12),
            itemBuilder: (BuildContext context, int index) {
              return Column(
                children: <Widget>[
                  const SkeletonBlock(
                      width: 66, height: 66, shape: BoxShape.circle),
                  const SizedBox(height: 8),
                  SkeletonBlock(
                    width: 44,
                    height: 10,
                    radius: 5,
                    color: scheme.surfaceContainerHighest,
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Row(
            children: <Widget>[
              const SkeletonBlock(width: 118, height: 20, radius: 6),
              const Spacer(),
              SkeletonBlock(
                width: 112,
                height: 24,
                radius: 12,
                color: scheme.surfaceContainerHighest,
              ),
            ],
          ),
        ),
        for (int i = 0; i < 2; i++) ...<Widget>[
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(LensTokens.r28),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
                  child: Row(
                    children: <Widget>[
                      const SkeletonBlock(
                          width: 42, height: 42, shape: BoxShape.circle),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            SkeletonBlock(width: 104, height: 13, radius: 6),
                            SizedBox(height: 6),
                            SkeletonBlock(width: 132, height: 10, radius: 5),
                          ],
                        ),
                      ),
                      SkeletonBlock(
                        width: 68,
                        height: 34,
                        radius: 17,
                        color: scheme.surfaceContainerHighest,
                      ),
                    ],
                  ),
                ),
                const AspectRatio(
                  aspectRatio: 4 / 5,
                  child: SkeletonBlock(radius: 0),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const SkeletonBlock(width: 82, height: 22, radius: 8),
                          const SizedBox(width: 10),
                          const SkeletonBlock(width: 70, height: 22, radius: 8),
                          const Spacer(),
                          SkeletonBlock(
                            width: 54,
                            height: 22,
                            radius: 8,
                            color: scheme.surfaceContainerHighest,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const SkeletonBlock(width: 172, height: 20, radius: 6),
                      const SizedBox(height: 10),
                      const SkeletonBlock(height: 12, radius: 6),
                      const SizedBox(height: 7),
                      const SkeletonBlock(width: 230, height: 12, radius: 6),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
