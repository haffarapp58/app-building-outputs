import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lens_models.dart';
import '../state/lens_state.dart';
import '../theme/lens_theme.dart';
import 'avatar.dart';
import 'compose_sheet.dart';
import 'photo_art.dart';

class StoryRail extends StatelessWidget {
  const StoryRail({super.key});

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: Text(
                  'قصص اليوم',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: Text(
                  'تتجدّد مع كل ضوء',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style:
                      text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: state.creators.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: 12),
            itemBuilder: (BuildContext context, int index) {
              final Creator creator = state.creators[index];
              final bool mine = creator.id == state.currentUserIdValue;
              final bool seen = state.isStorySeen(creator.id);
              return _StoryBubble(
                creator: creator,
                mine: mine,
                seen: seen,
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (mine) {
                    showComposeSheet(context);
                  } else {
                    showStoryViewer(context, creator);
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StoryBubble extends StatelessWidget {
  const _StoryBubble({
    required this.creator,
    required this.mine,
    required this.seen,
    required this.onTap,
  });

  final Creator creator;
  final bool mine;
  final bool seen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final LensColors lens = context.lensColors;
    final Color ringColor =
        seen ? scheme.outlineVariant : (mine ? scheme.primary : lens.liked);
    final String label = mine ? 'قصتك' : creator.name.split(' ').first;

    return Semantics(
      button: true,
      label: mine ? 'أضف إلى قصتك' : 'شاهد قصة ${creator.name}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            width: 70,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                LensAvatar(
                  creator: creator,
                  size: 66,
                  showRing: !seen,
                  ringColor: ringColor,
                  addBadge: mine,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: seen ? scheme.onSurfaceVariant : scheme.onSurface,
                    fontSize: 11.5,
                    fontWeight: mine ? FontWeight.w800 : FontWeight.w600,
                    height: 1.2,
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

Future<void> showStoryViewer(BuildContext context, Creator creator) {
  final LensState state = LensScope.read(context);
  state.markStorySeen(creator.id);
  final bool reduceMotion =
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'إغلاق القصة',
    barrierColor: Colors.black,
    transitionDuration:
        reduceMotion ? Duration.zero : const Duration(milliseconds: 260),
    pageBuilder: (BuildContext dialogContext, Animation<double> animation,
        Animation<double> secondaryAnimation) {
      return _StoryViewer(creatorId: creator.id);
    },
    transitionBuilder: (BuildContext context, Animation<double> animation,
        Animation<double> secondaryAnimation, Widget child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}

class _StoryViewer extends StatelessWidget {
  const _StoryViewer({required this.creatorId});

  final String creatorId;

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    final Creator creator = state.creatorById(creatorId);
    const Color cream = Color(0xFFFFF8F2);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          PhotoArt(scene: creator.storyScene, showEmoji: false),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withValues(alpha: 0.6),
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.78),
                ],
                stops: const <double>[0, 0.25, 0.55, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: 1,
                            minHeight: 3,
                            backgroundColor: cream.withValues(alpha: 0.28),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(cream),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: 0,
                            minHeight: 3,
                            backgroundColor: cream.withValues(alpha: 0.28),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(cream),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: 0,
                            minHeight: 3,
                            backgroundColor: cream.withValues(alpha: 0.28),
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(cream),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      LensAvatar(creator: creator, size: 42),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              creator.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: cream,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              '${creator.handle}  الآن',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: cream.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text('إغلاق'),
                        style: TextButton.styleFrom(
                          foregroundColor: cream,
                          backgroundColor: Colors.black.withValues(alpha: 0.36),
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    creator.storyLine,
                    style: const TextStyle(
                      color: cream,
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'من قصة ${creator.name}',
                    style: TextStyle(
                      color: cream.withValues(alpha: 0.82),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
