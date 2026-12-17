import 'package:flutter/material.dart';

import '../models/dev_post.dart';
import '../state/app_scope.dart';
import '../state/app_store.dart';
import '../utils/format.dart';
import '../utils/snack.dart';
import '../widgets/content_cards.dart';
import '../widgets/ink_segmented.dart';
import '../widgets/page_heading.dart';
import '../widgets/states.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.onOpen,
    required this.onExplore,
  });

  final ValueChanged<String> onOpen;
  final ValueChanged<ContentKind> onExplore;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final kind = store.savedKind;
    final items = store.savedBy(kind);
    final loading = store.isLoading;
    final hasError = store.loadError != null;
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 124;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
        children: [
          const PageHeading(
            title: 'المحفوظات',
            subtitle: 'كل ما أردت الرجوع إليه، مرتّباً كما ينبغي.',
          ),
          InkSegmented<ContentKind>(
            segments: [
              InkSegment(
                value: ContentKind.code,
                label: 'أكواد',
                icon: Icons.code_rounded,
                count: loading
                    ? null
                    : arabicDigits(store.savedBy(ContentKind.code).length),
              ),
              InkSegment(
                value: ContentKind.post,
                label: 'مشاركات',
                icon: Icons.notes_rounded,
                count: loading
                    ? null
                    : arabicDigits(store.savedBy(ContentKind.post).length),
              ),
            ],
            selected: kind,
            onChanged: store.setSavedKind,
          ),
          const SizedBox(height: 20),
          if (loading)
            const FeedSkeleton(count: 2)
          else if (hasError)
            ErrorState(onRetry: store.load)
          else if (items.isEmpty)
            EmptyState(
              icon: kind == ContentKind.code
                  ? Icons.data_object_rounded
                  : Icons.sticky_note_2_outlined,
              title: kind == ContentKind.code
                  ? 'لا أكواد محفوظة بعد'
                  : 'لا مشاركات محفوظة بعد',
              message: kind == ContentKind.code
                  ? 'اضغط «حفظ» على أي كود ليستقر هنا، جاهزاً للنسخ وقت ما تحتاجه.'
                  : 'المشاركات التي تعجبك وتريد العودة إليها ستظهر هنا مرتّبة.',
              actionLabel: kind == ContentKind.code
                  ? 'استكشف الأكواد'
                  : 'استكشف المشاركات',
              onAction: () => onExplore(kind),
              tone: kind == ContentKind.code ? 1 : 0,
            )
          else
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: 16),
              _savedCard(context, store, items[i]),
            ],
        ],
      ),
    );
  }

  Widget _savedCard(BuildContext context, AppStore store, DevPost post) {
    void toggleSave() {
      final wasSaved = post.saved;
      store.toggleSave(post.id);
      if (wasSaved) {
        showAppSnack(context, 'أُزيل من المحفوظات.', aboveDock: true);
      }
    }

    if (post.isCode) {
      return CodeCard(
        key: ValueKey('saved-${post.id}'),
        post: post,
        onOpen: () => onOpen(post.id),
        onLike: () => store.toggleLike(post.id),
        onSave: toggleSave,
      );
    }
    return PostCard(
      key: ValueKey('saved-${post.id}'),
      post: post,
      onOpen: () => onOpen(post.id),
      onLike: () => store.toggleLike(post.id),
      onSave: toggleSave,
    );
  }
}
