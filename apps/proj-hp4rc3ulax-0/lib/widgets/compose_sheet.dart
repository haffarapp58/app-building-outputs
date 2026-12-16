import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lens_models.dart';
import '../state/lens_state.dart';
import '../theme/lens_theme.dart';
import '../utils/formatters.dart';
import 'photo_art.dart';

Future<void> showComposeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (BuildContext sheetContext) {
      return const ComposeSheet();
    },
  );
}

class ComposeSheet extends StatefulWidget {
  const ComposeSheet({super.key});

  @override
  State<ComposeSheet> createState() => _ComposeSheetState();
}

class _ComposeSheetState extends State<ComposeSheet> {
  static const List<PhotoScene> _scenes = <PhotoScene>[
    PhotoScene.golden,
    PhotoScene.portrait,
    PhotoScene.neon,
    PhotoScene.coast,
    PhotoScene.desert,
    PhotoScene.bloom,
    PhotoScene.street,
    PhotoScene.studio,
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();
  final FocusNode _captionFocus = FocusNode();
  PhotoScene _scene = PhotoScene.golden;

  @override
  void dispose() {
    _titleController.dispose();
    _captionController.dispose();
    _tagsController.dispose();
    _captionFocus.dispose();
    super.dispose();
  }

  void _publish() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final LensState state = LensScope.read(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    state.publishPost(
      title: _titleController.text,
      caption: _captionController.text,
      scene: _scene,
      category: _scene.category,
      tags: parseTags(_tagsController.text),
    );
    HapticFeedback.mediumImpact();
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('نُشرت لحظتك في الخلاصة')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final LensColors lens = context.lensColors;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return AnimatedPadding(
      duration:
          reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: FractionallySizedBox(
        heightFactor: 0.93,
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
                padding: const EdgeInsets.fromLTRB(20, 10, 8, 6),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('لحظة جديدة', style: text.headlineSmall),
                          const SizedBox(height: 2),
                          Text(
                            'اعرض ما تراه بعينك',
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('إلغاء'),
                    ),
                  ],
                ),
              ),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.6)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        AspectRatio(
                          aspectRatio: 16 / 10,
                          child: PhotoArt(
                            scene: _scene,
                            emojiSize: 42,
                            borderRadius: BorderRadius.circular(LensTokens.r20),
                            overlay: Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.48),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 13,
                                      color: Color(0xFFFFF8F2),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      _scene.category,
                                      style: const TextStyle(
                                        color: Color(0xFFFFF8F2),
                                        fontSize: 11.5,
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
                        const SizedBox(height: 16),
                        Text('اختر المزاج البصري', style: text.labelLarge),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            itemCount: _scenes.length,
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const SizedBox(width: 10),
                            itemBuilder: (BuildContext context, int index) {
                              final PhotoScene scene = _scenes[index];
                              final bool selected = scene == _scene;
                              return _SceneChoice(
                                scene: scene,
                                selected: selected,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _scene = scene);
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _titleController,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) => _captionFocus.requestFocus(),
                          maxLength: 48,
                          decoration: const InputDecoration(
                            labelText: 'عنوان اللحظة',
                            hintText: 'مثال: ضوء على الرصيف',
                            counterText: '',
                          ),
                          validator: (String? value) {
                            if (value == null || value.trim().length < 2) {
                              return 'أضف عنوانًا يليق باللحظة';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _captionController,
                          focusNode: _captionFocus,
                          minLines: 2,
                          maxLines: 4,
                          maxLength: 220,
                          decoration: const InputDecoration(
                            labelText: 'احكِ الحكاية',
                            hintText: 'ماذا حدث قبل أن تضغط على الزر؟',
                            alignLabelWithHint: true,
                            counterText: '',
                          ),
                          validator: (String? value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'أضف سطرًا واحدًا على الأقل';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _tagsController,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _publish(),
                          decoration: const InputDecoration(
                            labelText: 'وسوم (اختياري)',
                            hintText: 'ضوء ذهبي، شارع',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Icon(
                              Icons.visibility_outlined,
                              size: 17,
                              color: lens.lime,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'ستظهر لحظتك في الخلاصة واستكشف وملفك مباشرة.',
                                style: text.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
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
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _publish,
                        icon: const Icon(Icons.camera_alt_rounded, size: 20),
                        label: const Text('انشر اللحظة'),
                      ),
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

class _SceneChoice extends StatelessWidget {
  const _SceneChoice({
    required this.scene,
    required this.selected,
    required this.onTap,
  });

  final PhotoScene scene;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'مزاج ${scene.label}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            width: 104,
            height: 98,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2.4,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  PhotoArt(scene: scene, showEmoji: false),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.72),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 8,
                    right: 8,
                    bottom: 8,
                    child: Row(
                      children: <Widget>[
                        ExcludeSemantics(
                          child: Text(
                            scene.emoji,
                            style: const TextStyle(fontSize: 16, height: 1),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            scene.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFF8F2),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: scheme.primary,
                          border: Border.all(
                            color: const Color(0xFFFFF8F2),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: scheme.onPrimary,
                        ),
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
