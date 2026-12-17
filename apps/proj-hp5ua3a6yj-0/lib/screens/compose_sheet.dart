import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/dev_post.dart';
import '../theme/app_theme.dart';
import '../widgets/buttons.dart';
import '../widgets/ink_segmented.dart';

class ComposeSheet extends StatefulWidget {
  const ComposeSheet({super.key, this.initialKind = ContentKind.code});

  final ContentKind initialKind;

  @override
  State<ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends State<ComposeSheet> {
  static const _languages = [
    'Dart',
    'TypeScript',
    'JavaScript',
    'Python',
    'SQL',
    'CSS',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();

  late ContentKind _kind = widget.initialKind;
  String _language = 'Dart';
  bool _submitted = false;

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _changeKind(ContentKind value) {
    if (value == _kind) return;
    setState(() {
      _kind = value;
      _submitted = false;
    });
  }

  List<String> _parseTags(String raw) {
    final parts = raw.split(RegExp(r'[,،]'));
    final tags = <String>[];
    for (final part in parts) {
      var tag = part.trim();
      while (tag.startsWith('#')) {
        tag = tag.substring(1).trim();
      }
      tag = tag.replaceAll(RegExp(r'\s+'), ' ');
      if (tag.isNotEmpty && !tags.contains(tag)) {
        tags.add(tag);
      }
      if (tags.length == 4) break;
    }
    return tags;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      HapticFeedback.selectionClick();
      return;
    }
    final draft = PostDraft(
      kind: _kind,
      title: _titleController.text.trim(),
      summary: _kind == ContentKind.code ? _summaryController.text.trim() : '',
      content: _contentController.text.trim(),
      language: _kind == ContentKind.code ? _language : null,
      tags: _parseTags(_tagsController.text),
    );
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final isCode = _kind == ContentKind.code;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.92),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadii.xl),
            ),
            border: Border(top: BorderSide(color: p.line)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'شارك شيئاً جديداً',
                              style: t.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'اكتب مرة، واستفد منها مرات.',
                              style: t.bodySmall?.copyWith(
                                color: p.inkMuted,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      RoundIconButton(
                        icon: Icons.close_rounded,
                        label: 'إغلاق',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _submitted
                          ? AutovalidateMode.onUserInteraction
                          : AutovalidateMode.disabled,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkSegmented<ContentKind>(
                            segments: const [
                              InkSegment(
                                value: ContentKind.code,
                                label: 'كود',
                                icon: Icons.code_rounded,
                              ),
                              InkSegment(
                                value: ContentKind.post,
                                label: 'مشاركة',
                                icon: Icons.edit_note_rounded,
                              ),
                            ],
                            selected: _kind,
                            onChanged: _changeKind,
                          ),
                          const SizedBox(height: 20),
                          _buildLabel(context, 'العنوان', required: true),
                          TextFormField(
                            controller: _titleController,
                            textInputAction: TextInputAction.next,
                            maxLength: 72,
                            style: t.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'عنوان واضح لما تشاركه',
                              counterText: '',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'أضف عنواناً واضحاً';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          if (isCode) ...[
                            _buildLabel(context, 'اللغة', required: true),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final language in _languages)
                                  _LanguageOption(
                                    label: language,
                                    selected: _language == language,
                                    onTap: () {
                                      if (_language == language) return;
                                      HapticFeedback.selectionClick();
                                      setState(() => _language = language);
                                    },
                                  ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _buildLabel(context, 'وصف قصير'),
                            TextFormField(
                              controller: _summaryController,
                              textInputAction: TextInputAction.next,
                              minLines: 2,
                              maxLines: 3,
                              maxLength: 140,
                              style: t.bodyMedium,
                              decoration: const InputDecoration(
                                hintText: 'ما الذي يختصره هذا الكود؟',
                                counterText: '',
                              ),
                            ),
                            const SizedBox(height: 18),
                            _buildLabel(context, 'الكود', required: true),
                            _buildCodeField(context),
                          ] else ...[
                            _buildLabel(context, 'نص المشاركة', required: true),
                            TextFormField(
                              controller: _contentController,
                              keyboardType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              minLines: 6,
                              maxLines: null,
                              style: t.bodyLarge?.copyWith(height: 1.7),
                              decoration: const InputDecoration(
                                hintText: 'اكتب فكرتك كما تحب أن تُقرأ',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'اكتب نص المشاركة أولاً';
                                }
                                return null;
                              },
                            ),
                          ],
                          const SizedBox(height: 18),
                          _buildLabel(context, 'الوسوم'),
                          TextFormField(
                            controller: _tagsController,
                            textInputAction: TextInputAction.done,
                            maxLength: 80,
                            onFieldSubmitted: (_) => _submit(),
                            style: t.bodyMedium,
                            decoration: const InputDecoration(
                              hintText: 'واجهات، أداء، نصائح',
                              helperText: 'حتى ٤ وسوم، افصل بينها بفاصلة.',
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: p.surface,
                    border: Border(top: BorderSide(color: p.line)),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isCode
                            ? 'سيظهر الكود في الرئيسية وفي ملفك.'
                            : 'ستظهر المشاركة في الرئيسية وفي ملفك.',
                        textAlign: TextAlign.center,
                        style: t.labelSmall?.copyWith(
                          color: p.inkMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      PrimaryButton(
                        label: isCode ? 'انشر الكود' : 'انشر المشاركة',
                        icon: Icons.send_rounded,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(
    BuildContext context,
    String text, {
    bool required = false,
  }) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: text),
            if (required)
              TextSpan(
                text: ' *',
                style: TextStyle(color: p.accent, fontWeight: FontWeight.w800),
              ),
          ],
        ),
        style: t.labelMedium?.copyWith(
          color: p.ink,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildCodeField(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: TextFormField(
        controller: _contentController,
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        minLines: 7,
        maxLines: null,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.left,
        style: TextStyle(
          fontFamily: 'monospace',
          fontFamilyFallback: const ['Courier New', 'Courier'],
          fontSize: 13,
          height: 1.65,
          fontWeight: FontWeight.w500,
          color: p.ink,
        ),
        decoration: InputDecoration(
          hintText: 'اكتب الكود هنا',
          hintStyle: TextStyle(
            fontFamily: 'monospace',
            fontFamilyFallback: const ['Courier New', 'Courier'],
            fontSize: 13,
            color: p.inkMuted.withValues(alpha: 0.76),
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'اكتب الكود أولاً';
          }
          return null;
        },
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final foreground = selected ? p.onPrimary : p.ink;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? p.primary : p.surfaceMuted,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? p.primary : p.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Icon(Icons.check_rounded, size: 16, color: p.onPrimary),
                    const SizedBox(width: 5),
                  ],
                  Text(
                    label,
                    textDirection: TextDirection.ltr,
                    style: t.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
