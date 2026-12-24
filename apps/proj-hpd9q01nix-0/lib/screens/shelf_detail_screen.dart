import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/library_state.dart';
import '../utils/helpers.dart';
import '../widgets/common.dart';
import '../widgets/shelf_sheets.dart';
import 'book_detail_screen.dart';
import 'search_screen.dart';

class ShelfDetailScreen extends StatelessWidget {
  const ShelfDetailScreen({
    super.key,
    required this.shelfId,
    required this.state,
  });

  final String shelfId;
  final LibraryState state;

  Future<void> _deleteShelf(BuildContext context, Shelf shelf) async {
    final bool confirmed = await confirmDeleteShelf(context, shelf);
    if (!confirmed || !context.mounted) return;
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    state.deleteShelf(shelf.id);
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('حُذف رف «${shelf.name}»، وبقيت كتبك في المكتبة'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final Shelf? shelf = state.shelfById(shelfId);
        if (shelf == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('الرف')),
            body: const EmptyState(
              icon: Icons.collections_bookmark_outlined,
              title: 'هذا الرف غير موجود',
              message: 'ربما حُذف الرف. يمكنك إنشاء رف جديد من صفحة رفوفي.',
            ),
          );
        }
        final List<Book> books = <Book>[
          for (final String id in shelf.bookIds)
            if (bookById(id) != null) bookById(id)!,
        ];
        final ColorScheme scheme = theme.colorScheme;

        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar(
                pinned: true,
                title: Text(
                  shelf.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                actions: <Widget>[
                  if (shelf.isCustom)
                    IconButton(
                      onPressed: () => _deleteShelf(context, shelf),
                      tooltip: 'حذف الرف',
                      icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
                    ),
                  const SizedBox(width: 4),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: <Color>[
                          scheme.primaryContainer.withValues(alpha: 0.75),
                          scheme.surfaceContainerLow,
                        ],
                      ),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.surface.withValues(alpha: 0.55),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: scheme.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            shelf.emoji,
                            style: const TextStyle(fontSize: 30),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                shelf.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${formatBookCount(books.length)} • ${shelf.isCustom ? 'رف خاص بك' : 'رف جاهز من المكتبة'}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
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
              if (books.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.collections_bookmark_outlined,
                    title: 'هذا الرف فارغ',
                    message:
                        'أضف كتبًا من صفحة أي كتاب عبر زر «أضف إلى رف»، أو اكتشف كتابًا جديدًا يناسب ذوقك.',
                    actionLabel: 'اكتشف كتابًا',
                    onAction: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (BuildContext context) =>
                              SearchScreen(state: state),
                        ),
                      );
                    },
                  ),
                )
              else ...<Widget>[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.touch_app_outlined,
                          size: 17,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            'اضغط على الكتاب لفتح تفاصيله، أو على أيقونة الإزالة لرفعه من الرف.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  sliver: SliverList.separated(
                    itemCount: books.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final Book book = books[index];
                      return BookListCard(
                        book: book,
                        isFavorite: state.isFavorite(book.id),
                        showFavorite: false,
                        progress: state.progressFor(book.id),
                        isDownloaded: state.isBookDownloaded(book.id),
                        onToggleFavorite: () {},
                        trailing: IconButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            state.removeBookFromShelf(shelf.id, book.id);
                            showAppSnack(
                              context,
                              'أُزيل «${book.title}» من الرف',
                              icon: Icons.remove_circle_outline_rounded,
                            );
                          },
                          tooltip: 'إزالة من الرف',
                          icon: Icon(
                            Icons.remove_circle_outline_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext context) =>
                                  BookDetailScreen(book: book, state: state),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
