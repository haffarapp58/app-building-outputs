import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'book_cover.dart';
import 'common.dart';

Future<Shelf?> showCreateShelfDialog(BuildContext context) async {
  final controller = TextEditingController();
  var colorIndex = 2;
  final result = await showDialog<Shelf?>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final theme = Theme.of(context);
          return AlertDialog(
            title: const Text('رف جديد'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'اسم الرف، مثل: قراءات الشتاء',
                  ),
                  onSubmitted: (_) {},
                ),
                const SizedBox(height: 16),
                Text(
                  'لون الرف',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < AppTheme.shelfColors.length; i++)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: InkWell(
                          onTap: () => setDialogState(() => colorIndex = i),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppTheme.shelfColors[i],
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colorIndex == i
                                    ? theme.colorScheme.onSurface
                                    : Colors.transparent,
                                width: 2.4,
                              ),
                            ),
                            child: colorIndex == i
                                ? const Icon(Icons.check_rounded,
                                    color: Colors.white, size: 18)
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () {
                  final shelf = appState.createShelf(
                    controller.text,
                    colorIndex: colorIndex,
                  );
                  Navigator.of(dialogContext).pop(shelf);
                },
                child: const Text('إنشاء الرف'),
              ),
            ],
          );
        },
      );
    },
  );
  controller.dispose();
  return result;
}

Future<void> showShelfPicker(BuildContext context, Book book) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      return ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          final theme = Theme.of(context);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                              'أضف إلى رف',
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            Text(
                              book.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final shelf in appState.shelves)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: shelf.bookIds.contains(book.id),
                            activeColor: theme.colorScheme.primary,
                            title: Text(
                              shelf.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text('${shelf.bookIds.length} كتب'),
                            secondary: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AppTheme
                                    .shelfColors[shelf.colorIndex %
                                        AppTheme.shelfColors.length],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.collections_bookmark_rounded,
                                  color: Colors.white, size: 18),
                            ),
                            onChanged: (checked) {
                              if (checked == true) {
                                appState.addToShelf(shelf.id, book.id);
                                showToast(context, 'أُضيف إلى «${shelf.name}»',
                                    tone: ToastTone.success);
                              } else {
                                appState.removeFromShelf(shelf.id, book.id);
                                showToast(
                                    context, 'أُزيل من «${shelf.name}»');
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final navigator = Navigator.of(sheetContext);
                        final shelf = await showCreateShelfDialog(context);
                        if (shelf != null) {
                          appState.addToShelf(shelf.id, book.id);
                          navPop(navigator);
                          showToast(
                            context,
                            'أُنشئ رف «${shelf.name}» وأُضيف إليه الكتاب',
                            tone: ToastTone.success,
                          );
                        }
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('إنشاء رف جديد'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

void navPop(NavigatorState navigator) {
  if (navigator.mounted) navigator.pop();
}
