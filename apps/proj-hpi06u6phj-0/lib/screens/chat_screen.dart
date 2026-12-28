import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../formatters.dart';
import '../models.dart';
import '../widgets/brand_mark.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.controller,
    required this.onOpenSettings,
    required this.onNewChat,
  });

  final AppController controller;
  final VoidCallback onOpenSettings;
  final VoidCallback onNewChat;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const List<({IconData icon, String text})> _suggestions = [
    (icon: Icons.mail_outline_rounded, text: 'اكتب لي بريداً مهنياً قصيراً'),
    (
      icon: Icons.lightbulb_outline_rounded,
      text: 'اشرح لي الذكاء الاصطناعي ببساطة'
    ),
    (icon: Icons.event_note_rounded, text: 'اقترح خطة يومية لإنجاز مهامي'),
    (icon: Icons.restaurant_menu_rounded, text: 'أفكار عشاء سريعة وسهلة'),
  ];

  final TextEditingController _input = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  bool _canSend = false;
  int _seenEpoch = 0;
  String? _seenActiveId;
  int _seenMessageCount = 0;
  bool _seenSending = false;
  String? _seenError;
  bool _seenNeedsSettings = false;

  @override
  void initState() {
    super.initState();
    _seenEpoch = widget.controller.newChatEpoch;
    _seenActiveId = widget.controller.activeConversationId;
    _seenMessageCount = _messageCountOf(widget.controller);
    _seenSending = widget.controller.isActiveSending;
    _seenError = widget.controller.activeError?.message;
    _seenNeedsSettings = widget.controller.activeError?.needsSettings ?? false;
    _input.addListener(_handleInputChanged);
    _focusNode.addListener(_handleFocusChanged);
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _input.removeListener(_handleInputChanged);
    _focusNode.removeListener(_handleFocusChanged);
    _input.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int _messageCountOf(AppController controller) {
    final conversation = controller.activeConversation;
    return conversation?.messages.length ?? 0;
  }

  void _handleInputChanged() {
    final canSend = _input.text.trim().isNotEmpty;
    if (canSend != _canSend) {
      setState(() => _canSend = canSend);
    }
  }

  void _handleFocusChanged() {
    if (_focusNode.hasFocus) {
      _scheduleScrollToBottom(animated: true);
    }
  }

  void _handleControllerChanged() {
    final controller = widget.controller;
    var clearInput = false;

    if (controller.newChatEpoch != _seenEpoch) {
      _seenEpoch = controller.newChatEpoch;
      clearInput = true;
    }
    if (controller.activeConversationId != _seenActiveId) {
      _seenActiveId = controller.activeConversationId;
      clearInput = true;
    }
    if (clearInput && _input.text.isNotEmpty) {
      _input.clear();
    }

    final conversation = controller.activeConversation;
    final messageCount = conversation?.messages.length ?? 0;
    final sending = controller.isActiveSending;
    final error = controller.activeError;

    final changed = messageCount != _seenMessageCount ||
        sending != _seenSending ||
        error?.message != _seenError ||
        (error?.needsSettings ?? false) != _seenNeedsSettings;

    _seenMessageCount = messageCount;
    _seenSending = sending;
    _seenError = error?.message;
    _seenNeedsSettings = error?.needsSettings ?? false;

    if (clearInput || changed) {
      _scheduleScrollToBottom(animated: true);
    }
  }

  void _scheduleScrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      final target = position.maxScrollExtent;
      if ((position.pixels - target).abs() < 0.5) return;
      if (animated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scrollController.jumpTo(target);
      }
    });
  }

  void _handleSend() {
    final text = _input.text.trim();
    final controller = widget.controller;
    if (text.isEmpty || !controller.hasKey || controller.isActiveSending) {
      return;
    }
    HapticFeedback.lightImpact();
    _input.clear();
    unawaited(controller.sendMessage(text));
  }

  void _useSuggestion(String text) {
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focusNode.requestFocus();
  }

  Future<void> _copyMessage(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم نسخ الرد'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final scheme = Theme.of(context).colorScheme;
    final conversation = controller.activeConversation;
    final hasMessages =
        conversation != null && conversation.messages.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        leading: const Padding(
          padding: EdgeInsetsDirectional.only(start: 12),
          child: Center(child: BrandMark(size: 38)),
        ),
        leadingWidth: 56,
        titleSpacing: 8,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'رفيق AI',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              conversation?.title ?? 'محادثة جديدة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'محادثة جديدة',
            onPressed: widget.onNewChat,
            icon: const Icon(Icons.add_comment_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          if (!controller.hasKey && hasMessages) _buildKeyBanner(context),
          Expanded(
            child: hasMessages
                ? _buildMessageList(context)
                : _buildEmptyState(context),
          ),
          if (controller.hasKey)
            _buildComposer(context)
          else
            _buildLockedComposer(context),
        ],
      ),
    );
  }

  Widget _buildKeyBanner(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.key_off_outlined,
              size: 20, color: scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'أضف مفتاح API لمتابعة المحادثة.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
            ),
          ),
          TextButton(
            onPressed: widget.onOpenSettings,
            style: TextButton.styleFrom(
              foregroundColor: scheme.onSecondaryContainer,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Text('الإعدادات'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final controller = widget.controller;
    final hasKey = controller.hasKey;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, constraints.maxHeight - 40),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _EmptyStateHero(hasKey: hasKey),
                    const SizedBox(height: 20),
                    Text(
                      hasKey ? 'كيف أساعدك اليوم؟' : 'مرحباً بك في رفيق AI',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hasKey
                          ? 'اكتب سؤالك أو اختر فكرة من الأسفل، وسأجيبك مباشرة.'
                          : 'مساعدك الذكي للمحادثة. أضف مفتاح API مرة واحدة لتبدأ، وستبقى محادثاتك محفوظة على جهازك.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 24),
                    if (hasKey) ...[
                      FilledButton.icon(
                        onPressed: () => _focusNode.requestFocus(),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('ابدأ المحادثة'),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'أفكار للبدء',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 10),
                      for (final suggestion in _suggestions) ...[
                        _SuggestionTile(
                          icon: suggestion.icon,
                          text: suggestion.text,
                          onTap: () => _useSuggestion(suggestion.text),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ] else ...[
                      FilledButton.icon(
                        onPressed: widget.onOpenSettings,
                        icon: const Icon(Icons.key_rounded),
                        label: const Text('إضافة المفتاح'),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 16,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'محادثاتك تبقى على جهازك',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageList(BuildContext context) {
    final controller = widget.controller;
    final conversation = controller.activeConversation!;
    final messages = conversation.messages;
    final sending = controller.isSending(conversation.id);
    final error = controller.errorFor(conversation.id);
    final extra = (sending ? 1 : 0) + (error != null ? 1 : 0);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView.builder(
          controller: _scrollController,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          itemCount: messages.length + extra,
          itemBuilder: (context, index) {
            if (index < messages.length) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _MessageBubble(
                  message: messages[index],
                  onCopy: () => _copyMessage(messages[index].content),
                ),
              );
            }
            if (sending) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 14),
                child: _TypingBubble(),
              );
            }
            if (error != null) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _ErrorCard(
                  error: error,
                  onOpenSettings: widget.onOpenSettings,
                  onRetry: () {
                    HapticFeedback.selectionClick();
                    unawaited(controller.retryLast());
                  },
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildComposer(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sending = widget.controller.isActiveSending;
    final canSend = _canSend && !sending;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  focusNode: _focusNode,
                  minLines: 1,
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'اكتب رسالتك هنا...',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: scheme.outlineVariant.withValues(alpha: 0.65),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: scheme.primary, width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: canSend ? _handleSend : null,
                tooltip: 'إرسال',
                icon: const Icon(Icons.arrow_upward_rounded),
                style: IconButton.styleFrom(
                  minimumSize: const Size(50, 50),
                  fixedSize: const Size(50, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLockedComposer(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color:
                        scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'أضف المفتاح لبدء المحادثة',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: null,
                tooltip: 'إرسال',
                icon: const Icon(Icons.arrow_upward_rounded),
                style: IconButton.styleFrom(
                  minimumSize: const Size(50, 50),
                  fixedSize: const Size(50, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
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

class _EmptyStateHero extends StatelessWidget {
  const _EmptyStateHero({required this.hasKey});

  final bool hasKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              scheme.primaryContainer,
              scheme.tertiaryContainer,
            ],
          ),
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              hasKey
                  ? Icons.chat_bubble_outline_rounded
                  : Icons.auto_awesome_rounded,
              size: 48,
              color: scheme.onPrimaryContainer,
            ),
            Positioned(
              top: 24,
              right: 28,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 24,
                color: scheme.tertiary,
              ),
            ),
            Positioned(
              bottom: 24,
              left: 26,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: scheme.tertiary.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_back_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.onCopy});

  final ChatMessage message;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isUser) {
          return _buildUser(context, constraints);
        }
        return _buildAssistant(context, constraints);
      },
    );
  }

  Widget _buildUser(BuildContext context, BoxConstraints constraints) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxWidth = math.min(constraints.maxWidth * 0.82, 560.0);

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: const BorderRadiusDirectional.only(
                  topStart: Radius.circular(20),
                  topEnd: Radius.circular(20),
                  bottomStart: Radius.circular(20),
                  bottomEnd: Radius.circular(6),
                ),
              ),
              child: Text(
                message.content,
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                formatClock(message.createdAt),
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssistant(BuildContext context, BoxConstraints constraints) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final maxBubbleWidth = math.min(constraints.maxWidth - 40, 620.0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 17,
            color: scheme.onSecondaryContainer,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'رفيق AI',
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: const BorderRadiusDirectional.only(
                      topStart: Radius.circular(6),
                      topEnd: Radius.circular(20),
                      bottomStart: Radius.circular(20),
                      bottomEnd: Radius.circular(20),
                    ),
                  ),
                  child: Text(
                    message.content,
                    style: textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurface,
                      height: 1.65,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatClock(message.createdAt),
                    style: textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 2),
                  IconButton(
                    onPressed: onCopy,
                    tooltip: 'نسخ الرد',
                    visualDensity: VisualDensity.compact,
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                    padding: const EdgeInsets.all(8),
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 17,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 17,
            color: scheme.onSecondaryContainer,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(6),
                topEnd: Radius.circular(20),
                bottomStart: Radius.circular(20),
                bottomEnd: Radius.circular(20),
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'رفيق يفكر...',
                          style: textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 10,
                    width: 200,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 10,
                    width: 132,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.error,
    required this.onOpenSettings,
    required this.onRetry,
  });

  final ChatError error;
  final VoidCallback onOpenSettings;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: scheme.onErrorContainer,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  error.message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: error.needsSettings ? onOpenSettings : onRetry,
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.onErrorContainer,
              side: BorderSide(
                color: scheme.onErrorContainer.withValues(alpha: 0.35),
              ),
            ),
            icon: Icon(
              error.needsSettings ? Icons.key_rounded : Icons.refresh_rounded,
              size: 18,
            ),
            label: Text(
              error.needsSettings ? 'فتح الإعدادات' : 'إعادة المحاولة',
            ),
          ),
        ],
      ),
    );
  }
}
