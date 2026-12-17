import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/dev_post.dart';
import '../state/app_scope.dart';
import '../state/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/snack.dart';
import '../widgets/avatar.dart';
import '../widgets/buttons.dart';
import '../widgets/code_view.dart';
import '../widgets/states.dart';
import '../widgets/tag_pill.dart';

class PostDetailScreen extends StatelessWidget {
  const PostDetailScreen({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final post = store.postById(postId);

    if (post == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'هذا المنشور لم يعد متاحاً',
              message: 'ربما حُذف أو لم يعد موجوداً في دفترك.',
              actionLabel: 'رجوع',
              onAction: () => Navigator.of(context).maybePop(),
              tone: 2,
            ),
          ),
        ),
      );
    }

    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_forward_rounded,
                    label: 'رجوع',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      post.isCode ? 'كود' : 'مشاركة',
                      style: t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SaveButton(
                    saved: post.saved,
                    onPressed: () => store.toggleSave(post.id),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MetaRow(post: post),
                    const SizedBox(height: 16),
                    Text(
                      post.title,
                      style: t.displayLarge?.copyWith(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    if (post.summary.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        post.summary,
                        style: t.bodyLarge?.copyWith(
                          color: p.inkMuted,
                          height: 1.65,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        AuthorAvatar(author: post.author, size: 42),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                post.author.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${post.author.handle} · ${post.createdLabel}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: t.labelSmall?.copyWith(
                                  color: p.inkMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        LikeButton(
                          liked: post.liked,
                          count: post.likes,
                          onPressed: () => store.toggleLike(post.id),
                          showLabel: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (post.isCode)
                      _CodePanel(post: post)
                    else
                      _PostBody(post: post),
                    if (post.tags.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      TagWrap(tags: post.tags),
                    ],
                    if (post.isMine) ...[
                      const SizedBox(height: 30),
                      Center(
                        child: TextButton.icon(
                          onPressed: () => _confirmDelete(context, store, post),
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: const Text('حذف المنشور'),
                          style: TextButton.styleFrom(
                            foregroundColor: p.error,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(
            color: p.background,
            border: Border(top: BorderSide(color: p.line)),
          ),
          child: PrimaryButton(
            label: post.isCode ? 'نسخ الكود' : 'نسخ النص',
            icon: Icons.copy_rounded,
            onPressed: () => _copy(context, post),
          ),
        ),
      ),
    );
  }

  Future<void> _copy(BuildContext context, DevPost post) async {
    await Clipboard.setData(ClipboardData(text: post.content));
    if (!context.mounted) return;
    HapticFeedback.lightImpact();
    showAppSnack(
      context,
      post.isCode ? 'تم نسخ الكود إلى الحافظة.' : 'تم نسخ النص إلى الحافظة.',
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppStore store,
    DevPost post,
  ) async {
    final p = AppPalette.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حذف المنشور؟'),
          content: const Text(
            'سيختفي المنشور من الرئيسية ومن ملفك، ولا يمكن التراجع عن هذا الإجراء.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: p.error),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final margin = EdgeInsets.fromLTRB(
      16,
      0,
      16,
      MediaQuery.paddingOf(context).bottom + 104,
    );
    HapticFeedback.mediumImpact();
    store.deletePost(post.id);
    navigator.pop();
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: const Text('تم حذف المنشور.'),
        margin: margin,
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.post});

  final DevPost post;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final chips = <(IconData, String)>[
      if (post.isCode) ...[
        (Icons.code_rounded, post.language ?? 'Dart'),
        (Icons.format_list_numbered_rounded, lineCountLabel(post.lineCount)),
      ] else ...[
        (Icons.notes_rounded, 'مشاركة'),
        (Icons.schedule_rounded, readingTimeLabel(post.content)),
      ],
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final chip in chips)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: p.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(chip.$1, size: 14, color: p.inkMuted),
                const SizedBox(width: 6),
                Text(
                  chip.$2,
                  style: t.labelSmall?.copyWith(
                    color: p.inkMuted,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CodePanel extends StatelessWidget {
  const _CodePanel({required this.post});

  final DevPost post;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final language = post.language ?? 'Dart';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [p.codeSurface, p.codeSurfaceAlt],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.codeLine),
        boxShadow: [
          BoxShadow(
            color: p.shadow.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: p.lime,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: p.codeKeyword,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: p.codeNumber,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  language,
                  textDirection: TextDirection.ltr,
                  style: t.labelSmall?.copyWith(
                    color: p.codeMuted,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ),
              Icon(Icons.terminal_rounded, size: 16, color: p.codeMuted),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: p.codeLine),
          const SizedBox(height: 14),
          CodeLines(
            code: post.content,
            language: language,
            fontSize: 13,
            lineHeight: 1.68,
            selectable: true,
          ),
        ],
      ),
    );
  }
}

class _PostBody extends StatelessWidget {
  const _PostBody({required this.post});

  final DevPost post;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final paragraphs = post.content
        .split(RegExp(r'\n\s*\n'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 4,
          decoration: BoxDecoration(
            color: p.accent,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < paragraphs.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == paragraphs.length - 1 ? 0 : 16,
            ),
            child: Text(
              paragraphs[i],
              style: t.bodyLarge?.copyWith(
                fontSize: 16.5,
                height: 1.75,
                color: p.ink,
              ),
            ),
          ),
      ],
    );
  }
}
