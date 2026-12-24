import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../state/library_state.dart';
import '../utils/helpers.dart';

const List<String> kShelfEmojis = <String>[
  '📚',
  '📖',
  '🌙',
  '✨',
  '🏛️',
  '🕯️',
  '☕',
  '🌿',
  '✈️',
  '💭',
  '🎧',
  '🔖',
];

Future<void> showAddToShelfSheet({
  required BuildContext context,
  required LibraryState state,
  required Book book,
}) {
  return showDetentSheet<void>(
    context: context,
    initialSize: 0.72,
    minSize: 0.5,
    maxSize: 0.95,
    builder: (BuildContext sheetContext, ScrollController controller) {
      return _ShelfPickerSheet(
        state: state,
        book: book,
        scrollController: controller,
      );
    },
  );
}

Future<Shelf?> showCreateShelfSheet({
  required BuildContext context,
  required LibraryState state,
}) {
  return showDetentSheet<Shelf>(
    context: context,
    initialSize: 0.62,
    minSize: 0.48,
    maxSize: 0.92,
    builder: (BuildContext sheetContext, ScrollController controller) {
      return _ShelfPickerSheet(
        state: state,
        scrollController: controller,
        closeOnCreate: true,
      );
    },
  );
}

class _ShelfPickerSheet extends StatefulWidget {
  const _ShelfPickerSheet({
    required this.state,
    required this.scrollController,
    this.book,
    this.closeOnCreate = false,
  });

  final LibraryState state;
  final ScrollController scrollController;
  final Book? book;
  final bool closeOnCreate;

  @override
  State<_ShelfPickerSheet> createState() => _ShelfPickerSheetState();
}

class _ShelfPickerSheetState extends State<_ShelfPickerSheet> {
  final TextEditingController _nameController = TextEditingController();
  String _emoji = '📚';
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _createShelf() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = 'اكتب اسمًا للرف أولًا';
      });
      return;
    }
    HapticFeedback.lightImpact();
    final Shelf shelf = widget.state.createShelf(
      name,
      _emoji,
      firstBookId: widget.book?.id,
    );
    if (widget.closeOnCreate) {
      Navigator.of(context).pop(shelf);
      return;
    }
    _nameController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      final int current = kShelfEmojis.indexOf(_emoji);
      _emoji = kShelfEmojis[(current + 3) % kShelfEmojis.length];
    });
    showAppSnack(
      context,
      'أُنشئ رف «${shelf.name}» وأُضيف إليه الكتاب',
      icon: Icons.collections_bookmark_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Book? book = widget.book;

    return ListenableBuilder(
      listenable: widget.state,
      builder: (BuildContext context, _) {
        return ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.only(bottom: 28),
          children: <Widget>[
            SheetHeader(
              title: book == null ? 'رف جديد' : 'أضف إلى رف',
              subtitle: book == null
                  ? 'اجمع كتبك المفضلة في رف يحمل اسمك ورمزك'
                  : '${book.title} • ${book.author}',
              icon: Icons.collections_bookmark_rounded,
            ),
            if (book != null) ...<Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                child: Column(
                  children: <Widget>[
                    for (final Shelf shelf in widget.state.shelves)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: scheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(16),
                          clipBehavior: Clip.antiAlias,
                          child: CheckboxListTile(
                            value: shelf.bookIds.contains(book.id),
                            onChanged: (_) {
                              HapticFeedback.selectionClick();
                              widget.state.toggleBookInShelf(shelf.id, book.id);
                            },
                            controlAffinity: ListTileControlAffinity.trailing,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: Row(
                              children: <Widget>[
                                Text(
                                  shelf.emoji,
                                  style: const TextStyle(fontSize: 20),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    shelf.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Text(formatBookCount(shelf.count)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 2),
                child: Row(
                  children: <Widget>[
                    Expanded(child: Divider(color: scheme.outlineVariant)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'أو أنشئ رفًا جديدًا',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: scheme.outlineVariant)),
                  ],
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextField(
                    controller: _nameController,
                    maxLength: 28,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _createShelf(),
                    onChanged: (_) {
                      if (_error != null) {
                        setState(() {
                          _error = null;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'اسم الرف',
                      hintText: 'مثل: قراءات الشتاء',
                      errorText: _error,
                      prefixIcon: const Icon(Icons.edit_outlined),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('اختر رمزًا للرف', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final String emoji in kShelfEmojis)
                        ChoiceChip(
                          selected: _emoji == emoji,
                          showCheckmark: false,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _emoji = emoji;
                            });
                          },
                          label: Text(
                            emoji,
                            style: const TextStyle(fontSize: 19),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _createShelf,
                      icon: Icon(
                        book == null
                            ? Icons.add_rounded
                            : Icons.playlist_add_rounded,
                      ),
                      label: Text(
                        book == null
                            ? 'إنشاء الرف'
                            : 'أنشئ الرف وأضف الكتاب',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

Future<bool> confirmDeleteShelf(
  BuildContext context,
  Shelf shelf,
) async {
  final bool? result = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: const Text('حذف الرف؟'),
        content: Text(
          'سيُحذف رف «${shelf.name}» فقط، وتبقى الكتب في مكتبتك كما هي.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            child: const Text('حذف الرف'),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
