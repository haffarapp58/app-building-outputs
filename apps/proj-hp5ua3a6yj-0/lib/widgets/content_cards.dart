import 'package:flutter/material.dart';

import '../models/dev_post.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'avatar.dart';
import 'buttons.dart';
import 'code_view.dart';
import 'tag_pill.dart';

class CodeCard extends StatelessWidget {
  const CodeCard({
    super.key,
    required this.post,
    required this.onOpen,
    required this.onLike,
    required this.onSave,
    this.featured = false,
  });

  final DevPost post;
  final VoidCallback onOpen;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(featured ? 28 : 24);
    final language = post.language ?? 'Dart';

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [p.codeSurface, p.codeSurfaceAlt],
        ),
        borderRadius: radius,
        border: Border.all(color: p.codeLine),
        boxShadow: [
          BoxShadow(
            color: p.shadow.withValues(alpha: featured ? 0.22 : 0.12),
            blurRadius: featured ? 28 : 16,
            offset: Offset(0, featured ? 14 : 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          splashColor: Colors.white.withValues(alpha: 0.06),
          highlightColor: Colors.white.withValues(alpha: 0.04),
          child: Padding(
            padding: EdgeInsets.all(featured ? 22 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _CodeBadge(featured: featured),
                          _LanguageBadge(label: language),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SaveButton(
                      saved: post.saved,
                      onPressed: onSave,
                      onDark: true,
                    ),
                  ],
                ),
                SizedBox(height: featured ? 18 : 14),
                Text(
                  post.title,
                  style: (featured ? t.headlineMedium : t.titleLarge)?.copyWith(
                    color: p.codeInk,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                  ),
                ),
                if (post.summary.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    post.summary,
                    style: t.bodyMedium?.copyWith(
                      color: p.codeMuted,
                      height: 1.55,
                    ),
                  ),
                ],
                SizedBox(height: featured ? 18 : 14),
                Container(height: 1, color: p.codeLine),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(Icons.terminal_rounded, size: 15, color: p.codeMuted),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '$language · ${lineCountLabel(post.lineCount)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelSmall?.copyWith(
                          color: p.codeMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                CodeLines(
                  code: post.content,
                  language: language,
                  maxLines: featured ? 7 : 4,
                  fontSize: featured ? 12.5 : 12,
                  lineHeight: 1.6,
                ),
                SizedBox(height: featured ? 18 : 14),
                Row(
                  children: [
                    AuthorAvatar(author: post.author, size: 34),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.author.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelMedium?.copyWith(
                              color: p.codeInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${post.author.handle} · ${post.createdLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelSmall?.copyWith(
                              color: p.codeMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    LikeButton(
                      liked: post.liked,
                      count: post.likes,
                      onPressed: onLike,
                      onDark: true,
                    ),
                  ],
                ),
                if (post.tags.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  TagWrap(tags: post.tags, onDark: true),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onOpen,
    required this.onLike,
    required this.onSave,
  });

  final DevPost post;
  final VoidCallback onOpen;
  final VoidCallback onLike;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(24);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: radius,
        border: Border.all(color: p.line),
        boxShadow: [
          BoxShadow(
            color: p.shadow.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AuthorAvatar(author: post.author, size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.author.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${post.author.handle} · ${post.createdLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelSmall?.copyWith(
                              color: p.inkMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const _PostBadge(),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  post.title,
                  style: t.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  post.content,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyMedium?.copyWith(
                    color: p.inkMuted,
                    height: 1.65,
                  ),
                ),
                if (post.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  TagWrap(tags: post.tags),
                ],
                const SizedBox(height: 16),
                Container(height: 1, color: p.line),
                const SizedBox(height: 10),
                Row(
                  children: [
                    LikeButton(
                      liked: post.liked,
                      count: post.likes,
                      onPressed: onLike,
                    ),
                    const Spacer(),
                    SaveButton(saved: post.saved, onPressed: onSave),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CodeBadge extends StatelessWidget {
  const _CodeBadge({required this.featured});

  final bool featured;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;

    if (featured) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: p.lime,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, size: 14, color: p.onLime),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                'مختار لك',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.labelSmall?.copyWith(
                  color: p.onLime,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.code_rounded, size: 14, color: p.codeInk),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              'كود',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.labelSmall?.copyWith(
                color: p.codeInk,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageBadge extends StatelessWidget {
  const _LanguageBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textDirection: TextDirection.ltr,
        style: t.labelSmall?.copyWith(
          color: p.codeMuted,
          fontWeight: FontWeight.w600,
          height: 1.15,
        ),
      ),
    );
  }
}

class _PostBadge extends StatelessWidget {
  const _PostBadge();

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: p.accentSoft,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.notes_rounded, size: 14, color: p.accent),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              'مشاركة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.labelSmall?.copyWith(
                color: p.accent,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
