import 'package:flutter/material.dart';

import '../catalog.dart';
import '../models.dart';
import '../navigation.dart';
import '../podcasts.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/cover_art.dart';
import '../widgets/download_sheet.dart';
import '../widgets/shelf_sheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _tab = 0;

  static const _tabLabels = ['أتابعها', 'المفضلة', 'المحمّلة', 'رفوفي'];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final counts = [
      state.inProgressBooks.length,
      state.favorites.length,
      state.downloadedBooks.length,
      state.shelves.length,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('رفوفي'),
        actions: [
          IconButton(
            onPressed: () => _showSettingsSheet(context),
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _ProfileHeader(state: state),
          const SizedBox(height: 18),
          _ProfileTabs(
            labels: _tabLabels,
            counts: counts,
            selected: _tab,
            onSelected: (index) {
              if (_tab == index) return;
              state.selectionHaptic();
              setState(() => _tab = index);
            },
          ),
          const SizedBox(height: 14),
          ..._buildTabContent(context, state),
        ],
      ),
    );
  }

  List<Widget> _buildTabContent(BuildContext context, AppState state) {
    switch (_tab) {
      case 0:
        return _continueContent(context, state);
      case 1:
        return _favoritesContent(context, state);
      case 2:
        return _downloadsContent(context, state);
      default:
        return _shelvesContent(context, state);
    }
  }

  List<Widget> _continueContent(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final books = state.inProgressBooks;
    if (books.isEmpty) {
      return [
        EmptyState(
          compact: true,
          icon: Icons.auto_stories_outlined,
          title: 'لم تبدأ قراءة بعد',
          message: 'افتح أي كتاب وابدأ من صفحته الأولى؛ سنحفظ لك موضعك تلقائيًا لتعود إليه في أي وقت.',
          actionLabel: 'استكشف المكتبة',
          onAction: () => state.goToTab(1),
        ),
      ];
    }
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Text(
          'كتب بدأتها ولم تكملها بعد. اضغط على أي كتاب لتكمل من حيث توقفت.',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.65),
        ),
      ),
      for (final book in books)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: _ContinueBookTile(
            book: book,
            progress: state.progressFor(book)!,
          ),
        ),
    ];
  }

  List<Widget> _favoritesContent(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final books = state.favoriteBooks;
    if (books.isEmpty) {
      return [
        EmptyState(
          compact: true,
          icon: Icons.favorite_border_rounded,
          title: 'لا كتب في المفضلة',
          message: 'اضغط على القلب في صفحة أي كتاب ليظهر هنا، قريبًا منك دائمًا.',
          actionLabel: 'تصفّح المكتبة',
          onAction: () => state.goToTab(1),
        ),
      ];
    }
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Text(
          '${books.length} ${books.length == 1 ? 'كتاب' : 'كتب'} في مفضلتك. اضغط على القلب لإزالة أي كتاب.',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.65),
        ),
      ),
      for (final book in books)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Material(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: BookListTile(
              book: book,
              showDescription: false,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () => openBookDetails(context, book),
              trailing: IconButton(
                onPressed: () {
                  state.toggleFavorite(book);
                  showAppSnack(
                    context,
                    'أزيل «${book.title}» من المفضلة',
                    icon: Icons.heart_broken_rounded,
                  );
                },
                tooltip: 'إزالة من المفضلة',
                icon: const Icon(Icons.favorite_rounded, color: kCoral, size: 23),
              ),
            ),
          ),
        ),
    ];
  }

  List<Widget> _downloadsContent(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final books = state.downloadedBooks;
    if (books.isEmpty) {
      return [
        EmptyState(
          compact: true,
          icon: Icons.offline_pin_outlined,
          title: 'لا تنزيلات بعد',
          message: 'حمّل النسخ النصية أو الصوتية من صفحة أي كتاب لتقرأ وتستمع دون إنترنت.',
          actionLabel: 'تصفّح المكتبة',
          onAction: () => state.goToTab(1),
        ),
      ];
    }
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Text(
          'النسخ المحفوظة على جهازك للقراءة والاستماع دون إنترنت. اضغط على زر الإدارة لتعديل التنزيلات.',
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.65),
        ),
      ),
      for (final book in books)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: _DownloadedBookTile(book: book),
        ),
    ];
  }

  List<Widget> _shelvesContent(BuildContext context, AppState state) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shelves = state.shelves;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => showCreateShelfSheet(context),
            icon: const Icon(Icons.add_rounded, size: 21),
            label: const FittedBox(fit: BoxFit.scaleDown, child: Text('أنشئ رفًّا جديدًا')),
          ),
        ),
      ),
      if (shelves.isEmpty)
        const EmptyState(
          compact: true,
          icon: Icons.collections_bookmark_outlined,
          title: 'لا رفوف خاصة بعد',
          message: 'أنشئ رفوفًا تجمع فيها كتبك حسب مزاجك: قراءات الليل، كتب السفر، أو ما تحب أن تعيد قراءته.',
        )
      else ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Text(
            '${shelves.length} ${shelves.length == 1 ? 'رفّ خاص' : 'رفوف خاصة'}. اضغط على أي رفّ لعرض كتبه.',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.65),
          ),
        ),
        for (final shelf in shelves)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: _ShelfCard(
              shelf: shelf,
              onTap: () => _openShelf(context, shelf),
              onDelete: () => _confirmDeleteShelf(context, shelf),
            ),
          ),
      ],
    ];
  }

  void _openShelf(BuildContext context, Shelf shelf) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _ShelfDetailScreen(shelfId: shelf.id),
      ),
    );
  }

  Future<void> _confirmDeleteShelf(BuildContext context, Shelf shelf) async {
    final state = AppScope.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الرفّ؟'),
        content: Text('سيُحذف رفّ «${shelf.name}» من رفوفك. الكتب نفسها ستبقى في المكتبة.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف الرفّ'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      state.deleteShelf(shelf);
      showAppSnack(context, 'حُذف رفّ «${shelf.name}»', icon: Icons.delete_outline_rounded);
    }
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _AppSettingsSheet(),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stats = [
      _ProfileStatData(Icons.task_alt_rounded, 'كتب مكتملة', '${state.completedBooks.length}'),
      _ProfileStatData(Icons.menu_book_rounded, 'صفحات مقروءة', formatCount(state.pagesRead)),
      _ProfileStatData(Icons.favorite_rounded, 'في المفضلة', '${state.favorites.length}'),
      _ProfileStatData(Icons.collections_bookmark_rounded, 'رفوف خاصة', '${state.shelves.length}'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('رفّك الخاص', style: theme.textTheme.headlineSmall?.copyWith(fontSize: 23)),
          const SizedBox(height: 5),
          Text(
            'كل ما قرأته، وما تحب أن تعود إليه، في مكان واحد.',
            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color.alphaBlend(kGold.withValues(alpha: 0.16), scheme.surfaceContainer),
                  Color.alphaBlend(kTeal.withValues(alpha: 0.08), scheme.surfaceContainer),
                ],
              ),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.22)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            scheme.primary.withValues(alpha: 0.32),
                            scheme.secondary.withValues(alpha: 0.18),
                          ],
                        ),
                        border: Border.all(color: scheme.primary.withValues(alpha: 0.42)),
                      ),
                      child: Icon(Icons.person_rounded, color: scheme.primary, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('قارئ مكتبتي', style: theme.textTheme.titleLarge?.copyWith(fontSize: 18)),
                          const SizedBox(height: 2),
                          Text(
                            'رفوفك وعلاماتك وتقدّمك محفوظ هنا.',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontSize: 11.5,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final columns = width >= 560 ? 4 : 2;
                    const spacing = 10.0;
                    final cardWidth = (width - spacing * (columns - 1)) / columns;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        for (final stat in stats)
                          SizedBox(
                            width: cardWidth,
                            child: _ProfileStatCard(data: stat),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatData {
  const _ProfileStatData(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({required this.data});

  final _ProfileStatData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(data.icon, size: 16, color: scheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 11.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              data.value,
              maxLines: 1,
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 21, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTabs extends StatelessWidget {
  const _ProfileTabs({
    required this.labels,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final List<int> counts;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _ProfileTabChip(
              label: labels[i],
              count: counts[i],
              selected: selected == i,
              onTap: () => onSelected(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileTabChip extends StatelessWidget {
  const _ProfileTabChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.16) : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.55)
                  : scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  color: selected ? scheme.primary : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: selected ? scheme.primary.withValues(alpha: 0.22) : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  textScaler: TextScaler.noScaling,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueBookTile extends StatelessWidget {
  const _ContinueBookTile({required this.book, required this.progress});

  final Book book;
  final ReadingProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => startReading(context, book),
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              BookCover(book, width: 56, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ThinProgress(value: progress.fraction, height: 5),
                    const SizedBox(height: 6),
                    Text(
                      'توقفت عند الصفحة ${progress.pageIndex + 1} من ${progress.totalPages}  •  ${progress.percent}%',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.15),
                ),
                child: Icon(Icons.arrow_back_rounded, color: scheme.primary, size: 21),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DownloadedBookTile extends StatelessWidget {
  const _DownloadedBookTile({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasText = state.isDownloaded(book.title, audio: false);
    final hasAudio = state.isDownloaded(book.title, audio: true);

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openBookDetails(context, book),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              BookCover(book, width: 58, radius: 12),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 12),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (hasText)
                          SurfaceChip(
                            icon: Icons.menu_book_rounded,
                            label: 'نصية',
                            color: scheme.primary,
                          ),
                        if (hasAudio)
                          SurfaceChip(
                            icon: Icons.headphones_rounded,
                            label: 'صوتية',
                            color: scheme.secondary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: () => showDownloadSheet(context, book),
                tooltip: 'إدارة التنزيلات',
                style: IconButton.styleFrom(
                  fixedSize: const Size(42, 42),
                  minimumSize: const Size(42, 42),
                  padding: EdgeInsets.zero,
                ),
                icon: const Icon(Icons.tune_rounded, size: 21),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({
    required this.shelf,
    required this.onTap,
    required this.onDelete,
  });

  final Shelf shelf;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = shelf.books.length;
    final previews = shelf.books
        .take(3)
        .map(LibraryCatalog.find)
        .whereType<Book>()
        .toList();

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  kShelfIcons[shelf.iconIndex % kShelfIcons.length],
                  color: scheme.primary,
                  size: 24,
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
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 15.5),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$count ${count == 1 ? 'كتاب' : 'كتب'}',
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    if (previews.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final book in previews)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 4),
                              child: BookCover(
                                book,
                                width: 26,
                                radius: 6,
                                minimal: true,
                                showShadow: false,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'حذف الرفّ',
                icon: Icon(Icons.delete_outline_rounded, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShelfDetailScreen extends StatelessWidget {
  const _ShelfDetailScreen({required this.shelfId});

  final String shelfId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shelf = state.shelfById(shelfId);

    if (shelf == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('رفّ خاص')),
        body: EmptyState(
          icon: Icons.bookmarks_outlined,
          title: 'هذا الرفّ لم يعد موجودًا',
          message: 'ربما حُذف الرفّ. يمكنك إنشاء رفّ جديد من صفحة رفوفي.',
          actionLabel: 'رجوع',
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    final books = shelf.books.map(LibraryCatalog.find).whereType<Book>().toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(shelf.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            onPressed: () => _deleteShelf(context, state, shelf),
            tooltip: 'حذف الرفّ',
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: books.isEmpty
          ? EmptyState(
              icon: Icons.bookmarks_outlined,
              title: 'هذا الرفّ فارغ',
              message: 'أضف كتبًا من صفحة أي كتاب عبر زر «أضف لرفّ»، وستظهر هنا.',
              actionLabel: 'إلى المكتبة',
              onAction: () => state.goToTab(1),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Row(
                  children: [
                    Icon(
                      kShelfIcons[shelf.iconIndex % kShelfIcons.length],
                      size: 19,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${books.length} ${books.length == 1 ? 'كتاب' : 'كتب'} في هذا الرفّ',
                        style: theme.textTheme.titleMedium?.copyWith(fontSize: 14.5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final book in books)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(18),
                      clipBehavior: Clip.antiAlias,
                      child: BookListTile(
                        book: book,
                        showDescription: false,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        onTap: () => openBookDetails(context, book),
                        trailing: IconButton(
                          onPressed: () {
                            state.toggleBookInShelf(shelf, book);
                            showAppSnack(
                              context,
                              'أزيل «${book.title}» من رفّ «${shelf.name}»',
                              icon: Icons.bookmark_remove_rounded,
                            );
                          },
                          tooltip: 'إزالة من الرفّ',
                          icon: Icon(Icons.remove_circle_outline_rounded, color: scheme.onSurfaceVariant, size: 22),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _deleteShelf(BuildContext context, AppState state, Shelf shelf) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الرفّ؟'),
        content: Text('سيُحذف رفّ «${shelf.name}» من رفوفك. الكتب نفسها ستبقى في المكتبة.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف الرفّ'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      state.deleteShelf(shelf);
      showAppSnack(context, 'حُذف رفّ «${shelf.name}»', icon: Icons.delete_outline_rounded);
      Navigator.of(context).maybePop();
    }
  }
}

class _AppSettingsSheet extends StatelessWidget {
  const _AppSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(
              children: [
                Expanded(child: Text('الإعدادات', style: theme.textTheme.headlineSmall)),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'إغلاق',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'مظهر التطبيق ومعلومات سريعة عن مكتبتك.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.6),
            ),
            const SizedBox(height: 20),
            Text('مظهر التطبيق', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'الواجهة السوداء هي الافتراضية. يمكنك التبديل إلى الفاتح أو اتباع إعداد جهازك.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.65),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ThemeChoice(
                  icon: Icons.dark_mode_rounded,
                  label: 'داكن',
                  selected: state.themeMode == ThemeMode.dark,
                  onTap: () => _setTheme(state, ThemeMode.dark),
                ),
                _ThemeChoice(
                  icon: Icons.light_mode_rounded,
                  label: 'فاتح',
                  selected: state.themeMode == ThemeMode.light,
                  onTap: () => _setTheme(state, ThemeMode.light),
                ),
                _ThemeChoice(
                  icon: Icons.brightness_auto_rounded,
                  label: 'حسب النظام',
                  selected: state.themeMode == ThemeMode.system,
                  onTap: () => _setTheme(state, ThemeMode.system),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 18),
            Text('مكتبتك بالأرقام', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
              ),
              child: Column(
                children: [
                  _SettingInfoRow(
                    icon: Icons.menu_book_rounded,
                    label: 'الكتب في المكتبة',
                    value: '${LibraryCatalog.books.length}',
                  ),
                  Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.35)),
                  _SettingInfoRow(
                    icon: Icons.headphones_rounded,
                    label: 'الكتب الصوتية',
                    value: '${LibraryCatalog.audiobooks.length}',
                  ),
                  Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.35)),
                  _SettingInfoRow(
                    icon: Icons.podcasts_rounded,
                    label: 'البودكاست',
                    value: '${kPodcasts.length}',
                  ),
                  Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.35)),
                  _SettingInfoRow(
                    icon: Icons.collections_bookmark_rounded,
                    label: 'رفوفك الخاصة',
                    value: '${state.shelves.length}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: scheme.secondary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.secondary.withValues(alpha: 0.22)),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 20, color: scheme.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'تقدّم قراءتك ومفضلتك ورفوفك وتنزيلاتك تُحفظ تلقائيًا أثناء استخدام التطبيق.',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.65),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.check_rounded, size: 21),
                label: const Text('تم'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _setTheme(AppState state, ThemeMode mode) {
    state.selectionHaptic();
    state.setThemeMode(mode);
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.16) : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary.withValues(alpha: 0.55) : scheme.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: selected ? scheme.primary : scheme.onSurfaceVariant),
              const SizedBox(width: 7),
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  color: selected ? scheme.primary : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingInfoRow extends StatelessWidget {
  const _SettingInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 19, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14)),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}
