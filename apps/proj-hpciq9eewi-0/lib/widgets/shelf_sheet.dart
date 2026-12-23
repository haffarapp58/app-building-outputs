import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../theme.dart';
import 'common.dart';
import 'cover_art.dart';

Future<void> showAddToShelfSheet(BuildContext context, Book book) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AddToShelfSheet(book: book),
  );
}

class _AddToShelfSheet extends StatefulWidget {
  const _AddToShelfSheet({required this.book});

  final Book book;

  @override
  State<_AddToShelfSheet> createState() => _AddToShelfSheetState();
}

class _AddToShelfSheetState extends State<_AddToShelfSheet> {
  final TextEditingController _nameController = TextEditingController();
  int _iconIndex = 0;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _createShelf(AppState state) {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسمًا للرفّ أولًا');
      return;
    }
    if (name.length > 32) {
      setState(() => _error = 'اجعل الاسم أقصر من 32 حرفًا');
      return;
    }
    final shelf = state.createShelf(name, _iconIndex);
    state.toggleBookInShelf(shelf, widget.book);
    _nameController.clear();
    setState(() {
      _error = null;
      _iconIndex = 0;
    });
    showAppSnack(context, 'تم إنشاء رفّ «$name» وإضافة الكتاب إليه', icon: Icons.bookmark_added_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final book = widget.book;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
          children: [
            Row(
              children: [
                Expanded(child: Text('أضف إلى رفّ', style: theme.textTheme.headlineSmall)),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'إغلاق',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                BookCover(book, width: 42, radius: 9),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (state.shelves.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text('رفوفك', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              for (final shelf in state.shelves) ...[
                _ShelfToggleRow(
                  shelf: shelf,
                  book: book,
                  onTap: () {
                    final added = !state.isInShelf(shelf, book);
                    state.toggleBookInShelf(shelf, book);
                    showAppSnack(
                      context,
                      added ? 'أضيف الكتاب إلى رفّ «${shelf.name}»' : 'أزيل الكتاب من رفّ «${shelf.name}»',
                      icon: added ? Icons.bookmark_added_rounded : Icons.bookmark_remove_rounded,
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 22),
            Text('إنشاء رفّ جديد', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.done,
              maxLength: 32,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                hintText: 'اسم الرف، مثل: قراءات الليل',
                errorText: _error,
                counterText: '',
                prefixIcon: Icon(Icons.bookmark_add_outlined, color: scheme.primary),
              ),
            ),
            const SizedBox(height: 14),
            Text('اختر رمزًا للرفّ', style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < kShelfIcons.length; i++)
                  Semantics(
                    button: true,
                    selected: _iconIndex == i,
                    label: 'رمز الرفّ ${i + 1}',
                    child: InkWell(
                      onTap: () {
                        state.selectionHaptic();
                        setState(() => _iconIndex = i);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: _iconIndex == i ? scheme.primary.withValues(alpha: 0.18) : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _iconIndex == i ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.45),
                            width: _iconIndex == i ? 1.5 : 1,
                          ),
                        ),
                        child: Icon(
                          kShelfIcons[i],
                          size: 22,
                          color: _iconIndex == i ? scheme.primary : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _createShelf(state),
                icon: const Icon(Icons.playlist_add_rounded),
                label: const FittedBox(fit: BoxFit.scaleDown, child: Text('إنشاء الرف وإضافة الكتاب')),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ShelfToggleRow extends StatelessWidget {
  const _ShelfToggleRow({required this.shelf, required this.book, required this.onTap});

  final Shelf shelf;
  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = shelf.books.contains(book.title);
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.1) : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? scheme.primary.withValues(alpha: 0.45) : scheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: selected ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  kShelfIcons[shelf.iconIndex % kShelfIcons.length],
                  size: 21,
                  color: scheme.primary,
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
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
                    ),
                    Text(
                      '${shelf.books.length} ${shelf.books.length == 1 ? 'كتاب' : 'كتب'}',
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showCreateShelfSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _CreateShelfSheet(),
  );
}

class _CreateShelfSheet extends StatefulWidget {
  const _CreateShelfSheet();

  @override
  State<_CreateShelfSheet> createState() => _CreateShelfSheetState();
}

class _CreateShelfSheetState extends State<_CreateShelfSheet> {
  final TextEditingController _nameController = TextEditingController();
  int _iconIndex = 0;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _create(AppState state) {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'اكتب اسمًا للرفّ أولًا');
      return;
    }
    if (name.length > 32) {
      setState(() => _error = 'اجعل الاسم أقصر من 32 حرفًا');
      return;
    }
    final shelf = state.createShelf(name, _iconIndex);
    showAppSnack(context, 'تم إنشاء رفّ «${shelf.name}»', icon: Icons.bookmark_added_rounded);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.74,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
          children: [
            Row(
              children: [
                Expanded(child: Text('رفّ جديد', style: theme.textTheme.headlineSmall)),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'إغلاق',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'اجمع الكتب التي تحبها في رفّ يحمل اسمًا ورمزًا يشبهانك.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.65),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _nameController,
              autofocus: true,
              maxLength: 32,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _create(state),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                hintText: 'اسم الرفّ، مثل: قراءات الليل',
                errorText: _error,
                counterText: '',
                prefixIcon: Icon(Icons.bookmark_add_outlined, color: scheme.primary),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'رمز الرفّ',
              style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < kShelfIcons.length; i++)
                  Semantics(
                    button: true,
                    selected: _iconIndex == i,
                    label: 'رمز الرفّ ${i + 1}',
                    child: InkWell(
                      onTap: () {
                        state.selectionHaptic();
                        setState(() => _iconIndex = i);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: _iconIndex == i ? scheme.primary.withValues(alpha: 0.18) : scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _iconIndex == i ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.45),
                            width: _iconIndex == i ? 1.5 : 1,
                          ),
                        ),
                        child: Icon(
                          kShelfIcons[i],
                          size: 22,
                          color: _iconIndex == i ? scheme.primary : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _create(state),
                icon: const Icon(Icons.playlist_add_rounded),
                label: const FittedBox(fit: BoxFit.scaleDown, child: Text('إنشاء الرفّ')),
              ),
            ),
          ],
        );
      },
    );
  }
}
