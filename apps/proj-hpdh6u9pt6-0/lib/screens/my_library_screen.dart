import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import '../widgets/shelf_picker.dart';
import '../theme.dart';
import 'book_detail_screen.dart';
import 'shelf_screen.dart';

class MyLibraryScreen extends StatelessWidget {
  const MyLibraryScreen({super.key, required this.onExplore});

  final VoidCallback onExplore;

  Future<void> _createShelf(BuildContext context) async {
    final shelf = await showCreateShelfDialog(context);
    if (shelf != null && context.mounted) {
      showToast(context, 'أُنشئ رف «${shelf.name}»', tone: ToastTone.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final inProgress = appState.inProgressBooks;
        final completed = appState.completedBooks;
        final favorites = appState.favoriteBooks;
        final shelves = appState.shelves;

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Text(
                  'رفوفي',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  'مكتبتك الخاصة: تقدمك، مفضلتك، ورفوفك',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 18),

                // Stats.
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        value: '${inProgress.length}',
                        label: 'قيد القراءة',
                        icon: Icons.auto_stories_rounded,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        value: '${completed.length}',
                        label: 'كتب أتممتها',
                        icon: Icons.celebration_rounded,
                        color: scheme.secondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        value: '${favorites.length}',
                        label: 'في المفضلة',
                        icon: Icons.favorite_rounded,
                        color: scheme.tertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                // Continue reading.
                const SectionHeader(title: 'متابعة القراءة'),
                if (inProgress.isEmpty)
                  EmptyState(
                    icon: Icons.auto_stories_rounded,
                    title: 'لم تبدأ القراءة بعد',
                    message:
                        'اختر كتابًا من المكتبة وسنحفظ لك آخر صفحة تلقائيًا لتعود إليها في أي وقت.',
                    actionLabel: 'استكشف المكتبة',
                    onAction: onExplore,
                    compact: true,
                  )
                else
                  for (final book in inProgress.take(5)) ...[
                    _ProgressTile(book: book),
                    const SizedBox(height: 10),
                  ],
                const SizedBox(height: 24),

                // Favorites.
                SectionHeader(
                  title: 'المفضلة',
                  actionLabel: favorites.isEmpty ? null : 'تصفح المكتبة',
                  onAction: favorites.isEmpty ? null : onExplore,
                ),
                if (favorites.isEmpty)
                  const EmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'لا كتب في المفضلة بعد',
                    message:
                        'اضغط على أيقونة القلب في صفحة أي كتاب ليظهر هنا للرجوع إليه سريعًا.',
                    compact: true,
                  )
                else
                  SizedBox(
                    height: 260,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: favorites.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 14),
                      itemBuilder: (context, i) => BookCoverTile(
                        book: favorites[i],
                        width: 124,
                        onTap: () => openBookDetail(context, favorites[i]),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),

                // Shelves.
                SectionHeader(
                  title: 'رفوفي الخاصة',
                  actionLabel: 'رف جديد',
                  onAction: () => _createShelf(context),
                ),
                if (shelves.isEmpty)
                  EmptyState(
                    icon: Icons.collections_bookmark_rounded,
                    title: 'لا توجد رفوف بعد',
                    message: 'أنشئ رفًا باسم يعجبك ورتّب فيه الكتب كما تحب.',
                    actionLabel: 'إنشاء رف جديد',
                    onAction: () => _createShelf(context),
                    compact: true,
                  )
                else
                  for (final shelf in shelves) ...[
                    _ShelfCard(shelf: shelf),
                    const SizedBox(height: 10),
                  ],
                const SizedBox(height: 24),

                // Completed books.
                if (completed.isNotEmpty) ...[
                  const SectionHeader(title: 'كتب أتممتها'),
                  Material(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < completed.length; i++) ...[
                          ListTile(
                            onTap: () =>
                                openBookDetail(context, completed[i]),
                            leading: MiniCover(
                              title: completed[i].title,
                              category: completed[i].category,
                              seedKey: completed[i].id,
                            ),
                            title: Text(
                              completed[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              completed[i].author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: Icon(
                              Icons.check_circle_rounded,
                              color: scheme.secondary,
                            ),
                          ),
                          if (i != completed.length - 1)
                            Divider(
                              height: 1,
                              indent: 72,
                              color:
                                  scheme.outlineVariant.withValues(alpha: 0.4),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ProgressTile extends StatelessWidget {
  const _ProgressTile({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = appState.progressOf(book.id);
    final fraction = progress?.fraction ?? 0;
    final chapter = ((progress?.chapter ?? 0) + 1)
        .clamp(1, book.chapters.length);

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => openReader(context, book),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              MiniCover(
                title: book.title,
                category: book.category,
                seedKey: book.id,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    BookProgressBar(value: fraction),
                    const SizedBox(height: 5),
                    Text(
                      '${(fraction * 100).round()}% · الفصل $chapter من ${book.chapters.length}',
                      style: theme.textTheme.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.play_circle_fill_rounded,
                  color: scheme.primary, size: 34),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({required this.shelf});

  final Shelf shelf;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = AppTheme.shelfColors[shelf.colorIndex % AppTheme.shelfColors.length];
    final books = shelf.bookIds
        .map(bookById)
        .whereType<Book>()
        .take(3)
        .toList();

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ShelfScreen(shelfId: shelf.id)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.collections_bookmark_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shelf.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${shelf.bookIds.length} كتب',
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              for (final b in books)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4),
                  child: CoverArt(
                    title: b.title,
                    category: b.category,
                    seedKey: b.id,
                    width: 30,
                    height: 42,
                    radius: 6,
                    elevated: false,
                  ),
                ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_back_ios_new_rounded,
                  size: 14, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
