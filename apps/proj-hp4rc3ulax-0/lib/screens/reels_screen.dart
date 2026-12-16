import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lens_models.dart';
import '../state/lens_state.dart';
import '../theme/lens_theme.dart';
import '../widgets/avatar.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/follow_button.dart';
import '../widgets/like_button.dart';
import '../widgets/moment_action.dart';
import '../widgets/photo_art.dart';
import '../widgets/share_sheet.dart';

class ReelsScreen extends StatefulWidget {
  const ReelsScreen({super.key});

  @override
  State<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends State<ReelsScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    if (state.isBooting) {
      return const _ReelsLoading();
    }
    if (state.reels.isEmpty) {
      return SafeArea(
        bottom: false,
        child: LensEmptyState(
          icon: Icons.play_circle_outline_rounded,
          emoji: '🎬',
          title: 'لا توجد ريلز بعد',
          message: 'أول مقطع قصير من عدستك سيظهر هنا.',
          actionLabel: 'استكشف اللحظات',
          onAction: () => state.setTab(2),
        ),
      );
    }

    return ColoredBox(
      color: const Color(0xFF090B0E),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            physics: const BouncingScrollPhysics(),
            itemCount: state.reels.length,
            onPageChanged: (int index) {
              HapticFeedback.selectionClick();
              setState(() => _currentIndex = index);
            },
            itemBuilder: (BuildContext context, int index) {
              return _ReelPage(reel: state.reels[index]);
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: _ReelsTopBar(
                index: _currentIndex + 1, total: state.reels.length),
          ),
        ],
      ),
    );
  }
}

class _ReelsTopBar extends StatelessWidget {
  const _ReelsTopBar({required this.index, required this.total});

  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(LensTokens.r28),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.34),
                borderRadius: BorderRadius.circular(LensTokens.r28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LensTokens.brandGradient,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Color(0xFFFFF8F2),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text(
                          'الريلز',
                          style: TextStyle(
                            color: Color(0xFFFFF8F2),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        Text(
                          'لحظات تتحرك معك',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                                const Color(0xFFFFF8F2).withValues(alpha: 0.78),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.32),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.auto_awesome_rounded,
                          size: 13,
                          color: Color(0xFFD7F171),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$index من $total',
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReelPage extends StatelessWidget {
  const _ReelPage({required this.reel});

  final Reel reel;

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    final LensColors lens = context.lensColors;
    final Creator creator = state.creatorById(reel.creatorId);
    final bool liked = state.isLiked(reel.id);
    final bool saved = state.isSaved(reel.id);
    const Color cream = Color(0xFFFFF8F2);

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        PhotoArt(scene: reel.scene, showEmoji: false),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                Colors.black.withValues(alpha: 0.6),
                Colors.transparent,
                Colors.transparent,
                Colors.black.withValues(alpha: 0.86),
              ],
              stops: const <double>[0, 0.24, 0.52, 1],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 88,
          bottom: 126,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  LensAvatar(
                    creator: creator,
                    size: 42,
                    showRing: true,
                    ringColor: Colors.white.withValues(alpha: 0.85),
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
                          style: const TextStyle(
                            color: cream,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          creator.handle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: cream.withValues(alpha: 0.82),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  FollowPill(creatorId: creator.id, onImage: true),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                reel.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: cream,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                reel.caption,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: cream.withValues(alpha: 0.9),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.36),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.music_note_rounded,
                        size: 14, color: cream),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '${reel.sound}  •  صوت أصلي',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: cream,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '#${reel.tag}',
                style: TextStyle(
                  color: lens.lime,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 10,
          bottom: 124,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SpringyLikeButton(
                liked: liked,
                count: reel.likes,
                vertical: true,
                idleColor: cream,
                activeColor: const Color(0xFFFF8A70),
                textColor: cream,
                onTap: () => state.toggleLike(reel.id),
              ),
              const SizedBox(height: 6),
              MomentAction(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'تعليق',
                color: cream,
                vertical: true,
                onTap: () => showCommentsSheet(context, reel.id),
              ),
              const SizedBox(height: 6),
              MomentAction(
                icon: Icons.bookmark_border_rounded,
                activeIcon: Icons.bookmark_rounded,
                active: saved,
                toggled: saved,
                label: saved ? 'محفوظ' : 'حفظ',
                color: cream,
                activeColor: lens.lime,
                vertical: true,
                onTap: () => state.toggleSave(reel.id),
              ),
              const SizedBox(height: 6),
              MomentAction(
                icon: Icons.share_outlined,
                label: 'مشاركة',
                color: cream,
                vertical: true,
                onTap: () => showShareSheet(context, reel.title),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReelsLoading extends StatelessWidget {
  const _ReelsLoading();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF0D0F12),
            Color(0xFF22143D),
            Color(0xFF0D0F12)
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            right: -70,
            top: 120,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFB8321B).withValues(alpha: 0.25),
              ),
            ),
          ),
          Positioned(
            left: -60,
            bottom: 160,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD7F171).withValues(alpha: 0.1),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 128),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      LensMark(size: 44),
                      SizedBox(width: 12),
                      Text(
                        'نحضّر لك الريلز',
                        style: TextStyle(
                          color: Color(0xFFFFF8F2),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 190,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: 240,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 150,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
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
