import 'package:flutter/material.dart';

import '../models/lens_models.dart';
import '../state/lens_state.dart';
import '../theme/lens_theme.dart';
import '../utils/formatters.dart';
import 'avatar.dart';
import 'comments_sheet.dart';
import 'follow_button.dart';
import 'like_button.dart';
import 'moment_action.dart';
import 'photo_art.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    this.sheetMode = false,
  });

  final Post post;
  final bool sheetMode;

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final LensColors lens = context.lensColors;
    final TextTheme text = Theme.of(context).textTheme;
    final Creator creator = state.creatorById(post.creatorId);
    final bool liked = state.isLiked(post.id);
    final bool saved = state.isSaved(post.id);

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
          child: Row(
            children: <Widget>[
              LensAvatar(
                creator: creator,
                size: 42,
                showRing: true,
                ringColor: scheme.outlineVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      creator.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(fontSize: 14.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${creator.handle}  ${post.timeLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              FollowPill(creatorId: creator.id),
            ],
          ),
        ),
        Stack(
          children: <Widget>[
            AspectRatio(
              aspectRatio: 4 / 5,
              child: PhotoArt(scene: post.scene, emojiSize: 38),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.48),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 13,
                      color: Color(0xFFFFF8F2),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      post.category,
                      style: const TextStyle(
                        color: Color(0xFFFFF8F2),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 4,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  SpringyLikeButton(
                    liked: liked,
                    count: post.likes,
                    onTap: () => state.toggleLike(post.id),
                  ),
                  MomentAction(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: post.comments.isEmpty
                        ? 'تعليق'
                        : 'تعليق ${formatCount(post.comments.length)}',
                    onTap: () => showCommentsSheet(context, post.id),
                  ),
                  MomentAction(
                    icon: Icons.bookmark_border_rounded,
                    activeIcon: Icons.bookmark_rounded,
                    active: saved,
                    toggled: saved,
                    activeColor: lens.saved,
                    label: saved ? 'محفوظ' : 'حفظ',
                    onTap: () => state.toggleSave(post.id),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(post.title, style: text.headlineSmall),
                    const SizedBox(height: 6),
                    Text(
                      post.caption,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.86),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: post.tags
                          .map(
                            (String tag) => Text(
                              '#$tag',
                              style: text.labelMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: <Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.place_outlined,
                              size: 15,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              post.location,
                              style: text.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                scheme.onSurfaceVariant.withValues(alpha: 0.7),
                          ),
                        ),
                        Text(
                          post.timeLabel,
                          style: text.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (sheetMode) {
      return ColoredBox(color: scheme.surface, child: content);
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(LensTokens.r28),
        border: Border.all(color: lens.hairline.withValues(alpha: 0.55)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}

Future<void> showPostSheet(BuildContext context, String postId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (BuildContext sheetContext) {
      final LensState state = LensScope.read(sheetContext);
      final ColorScheme scheme = Theme.of(sheetContext).colorScheme;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.55,
        maxChildSize: 0.97,
        builder: (BuildContext context, ScrollController scrollController) {
          final Post? post = state.postById(postId);
          if (post == null) {
            return const SizedBox.shrink();
          }
          return Material(
            color: scheme.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(LensTokens.r28),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.only(bottom: 24),
              children: <Widget>[
                const SizedBox(height: 10),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 8, 4),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'لحظة من LensFlow',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: const Text('إغلاق'),
                      ),
                    ],
                  ),
                ),
                PostCard(post: post, sheetMode: true),
              ],
            ),
          );
        },
      );
    },
  );
}
