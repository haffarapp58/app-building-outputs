import 'package:flutter/material.dart';

import '../models/dev_post.dart';
import '../state/app_scope.dart';
import '../theme/motion.dart';
import '../utils/snack.dart';
import '../widgets/tactile_dock.dart';
import 'compose_sheet.dart';
import 'home_screen.dart';
import 'post_detail_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();
  int _tab = 0;

  void _selectTab(int index) {
    if (index == _tab) {
      if (index == 0) {
        _homeKey.currentState?.scrollToTop();
      }
      return;
    }
    setState(() => _tab = index);
  }

  void _openPost(String id) {
    Navigator.of(context).push(
      softRoute<void>(builder: (_) => PostDetailScreen(postId: id)),
    );
  }

  Future<void> _openComposer(
      {ContentKind initialKind = ContentKind.code}) async {
    final store = AppScope.read(context);
    final sheet = await showModalBottomSheet<PostDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      sheetAnimationStyle:
          reduceMotion(context) ? AnimationStyle.noAnimation : null,
      builder: (_) => ComposeSheet(initialKind: initialKind),
    );
    if (!mounted || sheet == null) return;

    final created = store.addPost(sheet);
    store.setFeedFilter(FeedFilter.all);
    setState(() => _tab = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _homeKey.currentState?.scrollToTop();
      showAppSnack(
        context,
        created.isCode
            ? 'تم نشر الكود في الرئيسية.'
            : 'تم نشر المشاركة في الرئيسية.',
        aboveDock: true,
        action: SnackBarAction(
          label: 'عرض',
          onPressed: () => _openPost(created.id),
        ),
      );
    });
  }

  void _explore(ContentKind kind) {
    final store = AppScope.read(context);
    store.setFeedFilter(
      kind == ContentKind.code ? FeedFilter.code : FeedFilter.post,
    );
    setState(() => _tab = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _homeKey.currentState?.scrollToTop();
    });
  }

  void _goHome() {
    final store = AppScope.read(context);
    store.setFeedFilter(FeedFilter.all);
    setState(() => _tab = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _homeKey.currentState?.scrollToTop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: _tab,
              children: [
                HomeScreen(
                  key: _homeKey,
                  onOpen: _openPost,
                  onCompose: () => _openComposer(),
                ),
                SavedScreen(
                  onOpen: _openPost,
                  onExplore: _explore,
                ),
                ProfileScreen(
                  onOpen: _openPost,
                  onCompose: () => _openComposer(initialKind: ContentKind.post),
                  onExplore: _goHome,
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottomInset + 12,
            child: TactileDock(
              index: _tab,
              onSelect: _selectTab,
              onShare: () => _openComposer(),
            ),
          ),
        ],
      ),
    );
  }
}
