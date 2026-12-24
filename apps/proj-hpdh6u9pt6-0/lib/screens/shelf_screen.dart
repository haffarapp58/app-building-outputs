import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'book_detail_screen.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key, required this.shelfId});

  final String shelfId;

  Shelf? _findShelf() {
    for (final s in appState.shelves) {
      if (s.id == shelfId) return s;
    }
    return null;
  }

  Future<void> _confirmDelete(BuildContext context, Shelf shelf) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الرف'),
        content: Text(
          'سيُحذف رف «${shelf.name}» فقط، أما الكتب فتبقى في المكتبة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      appState.deleteShelf(shelf.id);
      Navigator.of(context).pop();
      showToast(context, 'حُذف الرف «${shelf.name}»');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final shelf = _findShelf();
        if (shelf == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('الرف')),
            body: const Center(child: Text('هذا الرف لم يعد موجودًا')),
          );
        }
        final books = shelf.bookIds.map(bookById).whereType<Book>().toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(shelf.name),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'خيارات الرف',
                onSelected: (value) {
                  if (value == 'delete') _confirmDelete(context, shelf);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded),
                        SizedBox(width: 10),
                        Text('حذف الرف'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            top: false,
            child: books.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      EmptyState(
                        icon: Icons.collections_bookmark_outlined,
                        title: 'هذا الرف فارغ',
                        message:
                            'افتح أي كتاب واضغط زر «أضف إلى رف» ثم اختر «${shelf.name}» ليظهر هنا.',
                        actionLabel: 'تصفح روايات المكتبة',
                        onAction: () => Navigator.of(context).pop(),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                    children: [
                      Text(
                        '${books.length} كتب في هذا الرف',
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      for (final book in books) ...[
                        Material(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => openBookDetail(context, book),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          book.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w800),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${book.author} · ${book.category}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            _miniAction(
                                              context,
                                              icon: Icons.auto_stories_rounded,
                                              label: 'اقرأ',
                                              onTap: () =>
                                                  openReader(context, book),
                                            ),
                                            const SizedBox(width: 8),
                                            _miniAction(
                                              context,
                                              icon: Icons.bookmark_remove_outlined,
                                              label: 'إزالة',
                                              onTap: () {
                                                appState.removeFromShelf(
                                                    shelf.id, book.id);
                                                showToast(
                                                  context,
                                                  'أُزيل «${book.title}» من الرف',
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 14,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _miniAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: scheme.onSurface),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
