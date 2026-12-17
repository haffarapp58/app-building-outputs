import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../models/dev_post.dart';
import '../state/app_scope.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/avatar.dart';
import '../widgets/content_cards.dart';
import '../widgets/ink_segmented.dart';
import '../widgets/page_heading.dart';
import '../widgets/states.dart';

enum _ProfileTab { mine, liked }

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onOpen,
    required this.onCompose,
    required this.onExplore,
  });

  final ValueChanged<String> onOpen;
  final VoidCallback onCompose;
  final VoidCallback onExplore;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  _ProfileTab _tab = _ProfileTab.mine;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final loading = store.isLoading;
    final hasError = store.loadError != null;
    final items = _tab == _ProfileTab.mine ? store.myPosts : store.likedPosts;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 124;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
        children: [
          const PageHeading(
            title: 'ملفي',
            subtitle: 'مساحتك الخاصة بين الأكواد والمشاركات.',
          ),
          _ProfileCard(
            postCount: store.myPosts.length,
            savedCount: store.savedCount,
            likesReceived: store.likesReceived,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.palette_outlined,
                      size: 19,
                      color: p.inkMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'مظهر التطبيق',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        switch (store.themeMode) {
                          ThemeMode.system => 'يتبع الجهاز',
                          ThemeMode.light => 'فاتح',
                          ThemeMode.dark => 'داكن',
                        },
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: t.labelSmall?.copyWith(
                          color: p.inkMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                InkSegmented<ThemeMode>(
                  segments: const [
                    InkSegment(
                      value: ThemeMode.system,
                      label: 'تلقائي',
                      icon: Icons.brightness_auto_rounded,
                    ),
                    InkSegment(
                      value: ThemeMode.light,
                      label: 'فاتح',
                      icon: Icons.light_mode_rounded,
                    ),
                    InkSegment(
                      value: ThemeMode.dark,
                      label: 'داكن',
                      icon: Icons.dark_mode_rounded,
                    ),
                  ],
                  selected: store.themeMode,
                  onChanged: store.setThemeMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          InkSegmented<_ProfileTab>(
            segments: [
              InkSegment(
                value: _ProfileTab.mine,
                label: 'مشاركاتي',
                icon: Icons.edit_note_rounded,
                count: loading ? null : arabicDigits(store.myPosts.length),
              ),
              InkSegment(
                value: _ProfileTab.liked,
                label: 'أعجبتني',
                icon: Icons.favorite_border_rounded,
                count: loading ? null : arabicDigits(store.likedPosts.length),
              ),
            ],
            selected: _tab,
            onChanged: (value) => setState(() => _tab = value),
          ),
          const SizedBox(height: 20),
          if (loading)
            const FeedSkeleton(count: 2)
          else if (hasError)
            ErrorState(onRetry: store.load)
          else if (items.isEmpty)
            _emptyState()
          else
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              _buildCard(store, items[i]),
            ],
        ],
      ),
    );
  }

  Widget _emptyState() {
    if (_tab == _ProfileTab.mine) {
      return EmptyState(
        icon: Icons.edit_note_rounded,
        title: 'لم تنشر شيئاً بعد',
        message: 'أول كود تشاركه قد يوفّر على غيرك ساعة كاملة. ابدأ بسطر واحد.',
        actionLabel: 'شارك الآن',
        onAction: widget.onCompose,
        tone: 1,
      );
    }
    return EmptyState(
      icon: Icons.favorite_border_rounded,
      title: 'لم تعجبك مشاركة بعد',
      message:
          'اضغط القلب على أي كود أو مشاركة يستحق، وستجده هنا للرجوع السريع.',
      actionLabel: 'استكشف الرئيسية',
      onAction: widget.onExplore,
      tone: 0,
    );
  }

  Widget _buildCard(AppStore store, DevPost post) {
    if (post.isCode) {
      return CodeCard(
        key: ValueKey('profile-${post.id}'),
        post: post,
        onOpen: () => widget.onOpen(post.id),
        onLike: () => store.toggleLike(post.id),
        onSave: () => store.toggleSave(post.id),
      );
    }
    return PostCard(
      key: ValueKey('profile-${post.id}'),
      post: post,
      onOpen: () => widget.onOpen(post.id),
      onLike: () => store.toggleLike(post.id),
      onSave: () => store.toggleSave(post.id),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.postCount,
    required this.savedCount,
    required this.likesReceived,
  });

  final int postCount;
  final int savedCount;
  final int likesReceived;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.line),
        boxShadow: [
          BoxShadow(
            color: p.shadow.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const AuthorAvatar(author: currentUser, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentUser.name,
                      style: t.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentUser.handle,
                      textDirection: TextDirection.ltr,
                      style: t.labelMedium?.copyWith(
                        color: p.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'أبني واجهات هادئة، وأدوّن ما أتعلّمه على الطريق.',
                      style: t.bodySmall?.copyWith(
                        color: p.inkMuted,
                        height: 1.55,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: p.line),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Stat(value: postCount, label: 'مشاركاتي'),
              ),
              _StatDivider(color: p.line),
              Expanded(
                child: _Stat(value: savedCount, label: 'محفوظات'),
              ),
              _StatDivider(color: p.line),
              Expanded(
                child: _Stat(value: likesReceived, label: 'إعجابات'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          arabicDigits(value),
          style: t.headlineSmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: t.labelSmall?.copyWith(
            color: p.inkMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      color: color,
      margin: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}
