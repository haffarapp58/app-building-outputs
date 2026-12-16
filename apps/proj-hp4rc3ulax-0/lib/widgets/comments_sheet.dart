import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lens_models.dart';
import '../state/lens_state.dart';
import '../theme/lens_theme.dart';
import 'avatar.dart';
import 'empty_state.dart';

Future<void> showCommentsSheet(BuildContext context, String momentId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (BuildContext sheetContext) {
      return CommentsSheet(momentId: momentId);
    },
  );
}

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({super.key, required this.momentId});

  final String momentId;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _canSend = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleTextChanged)
      ..dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    final bool next = _controller.text.trim().isNotEmpty;
    if (next != _canSend) {
      setState(() => _canSend = next);
    }
  }

  void _send() {
    final String text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    final LensState state = LensScope.read(context);
    state.addComment(widget.momentId, text);
    _controller.clear();
    HapticFeedback.lightImpact();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final bool reduceMotion =
          MediaQuery.maybeOf(context)?.disableAnimations ?? false;
      if (reduceMotion) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      } else {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<Comment> comments = state.commentsFor(widget.momentId);
    final Post? post = state.postById(widget.momentId);
    final Reel? reel = post == null ? state.reelById(widget.momentId) : null;
    final String title = post?.title ?? reel?.title ?? 'اللحظة';
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return AnimatedPadding(
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: FractionallySizedBox(
        heightFactor: 0.84,
        child: Material(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(LensTokens.r28),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 8, 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'التعليقات',
                            style: text.headlineSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'على «$title»',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('إغلاق'),
                    ),
                  ],
                ),
              ),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.6)),
              Expanded(
                child: comments.isEmpty
                    ? const LensEmptyState(
                        icon: Icons.chat_bubble_outline_rounded,
                        emoji: '💬',
                        title: 'لا تعليقات بعد',
                        message: 'كن أول من يترك كلمة لطيفة على هذه اللحظة.',
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        itemCount: comments.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 16),
                        itemBuilder: (BuildContext context, int index) {
                          final Comment comment = comments[index];
                          final Creator author =
                              state.creatorById(comment.authorId);
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              LensAvatar(creator: author, size: 38),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Flexible(
                                          child: Text(
                                            author.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: text.labelLarge,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          comment.timeLabel,
                                          style: text.labelSmall?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(comment.text, style: text.bodyMedium),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(
                    top: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        LensAvatar(creator: state.currentUser, size: 38),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            minLines: 1,
                            maxLines: 3,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _send(),
                            decoration: const InputDecoration(
                              hintText: 'اكتب ردًا لطيفًا',
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: _canSend ? _send : null,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(58, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: const Text('إرسال'),
                        ),
                      ],
                    ),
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
