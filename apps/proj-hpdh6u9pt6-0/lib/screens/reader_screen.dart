import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'celebration_screen.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.book});

  final Book book;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _controller = ScrollController();
  Timer? _saveTimer;
  late double _fraction;
  double _savedFraction = 0;
  bool _celebrated = false;
  bool _restoring = false;

  Book get book => widget.book;

  @override
  void initState() {
    super.initState();
    final saved = appState.progressOf(book.id);
    _fraction = (saved?.fraction ?? 0).clamp(0.0, 1.0);
    _savedFraction = _fraction;
    _celebrated = appState.isCompleted(book.id);
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      if (_fraction > 0.005 && _fraction < 0.99) {
        _restoring = true;
        _controller.jumpTo(_fraction * _controller.position.maxScrollExtent);
        Timer.run(() => _restoring = false);
      }
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    if (!_celebrated && _controller.hasClients) {
      final fraction = _currentFraction;
      if ((fraction - _savedFraction).abs() > 0.002 && fraction > 0.004) {
        final chapter = _chapterFor(fraction);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          appState.saveProgress(book.id, fraction, chapter);
        });
      }
    }
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  double get _currentFraction {
    if (!_controller.hasClients) return _fraction;
    final max = _controller.position.maxScrollExtent;
    if (max <= 0) return 0;
    return (_controller.offset / max).clamp(0.0, 1.0);
  }

  int _chapterFor(double fraction) {
    final count = book.chapters.length;
    if (count == 0) return 0;
    return (fraction * count).floor().clamp(0, count - 1);
  }

  void _onScroll() {
    if (_restoring) return;
    final fraction = _currentFraction;
    if ((fraction - _fraction).abs() > 0.004 || fraction >= 0.99) {
      setState(() => _fraction = fraction);
    }
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _savedFraction = fraction;
      appState.saveProgress(book.id, fraction, _chapterFor(fraction));
    });
    if (fraction >= 0.985 && !_celebrated) {
      _celebrate();
    }
  }

  void _celebrate() {
    if (_celebrated) return;
    setState(() {
      _celebrated = true;
      _savedFraction = 1;
    });
    appState.markCompleted(book.id);
    HapticFeedback.heavyImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CelebrationScreen(book: book),
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'إعدادات القراءة',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'حجم الخط',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        IconButton.outlined(
                          tooltip: 'تصغير الخط',
                          onPressed: () => appState
                              .setReaderFontSize(appState.readerFontSize - 1),
                          icon: const Icon(Icons.text_decrease_rounded),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            appState.readerFontSize.round().toString(),
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton.outlined(
                          tooltip: 'تكبير الخط',
                          onPressed: () => appState
                              .setReaderFontSize(appState.readerFontSize + 1),
                          icon: const Icon(Icons.text_increase_rounded),
                        ),
                      ],
                    ),
                    Slider(
                      value: appState.readerFontSize,
                      min: 15,
                      max: 30,
                      divisions: 15,
                      onChanged: (v) => appState.setReaderFontSize(v),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'نوع الخط',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment<bool>(
                          value: true,
                          label: Text('نسخي أنيق'),
                          icon: Icon(Icons.history_edu_rounded),
                        ),
                        ButtonSegment<bool>(
                          value: false,
                          label: Text('حديث واضح'),
                          icon: Icon(Icons.notes_rounded),
                        ),
                      ],
                      selected: {appState.readerSerif},
                      onSelectionChanged: (s) =>
                          appState.setReaderSerif(s.first),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'وضع القراءة',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (var i = 0; i < kReaderStyles.length; i++) ...[
                          Expanded(
                            child: _ReaderStyleOption(
                              style: kReaderStyles[i],
                              selected: appState.readerTheme == i,
                              onTap: () => appState.setReaderTheme(i),
                            ),
                          ),
                          if (i != kReaderStyles.length - 1)
                            const SizedBox(width: 10),
                        ],
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.bookmark_rounded, color: scheme.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'نحفظ آخر صفحة تلقائيًا، وتعود إليها في أي وقت.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final style = kReaderStyles[appState.readerTheme];
        final fontSize = appState.readerFontSize;
        final textStyle = TextStyle(
          fontSize: fontSize,
          height: 1.95,
          color: style.text,
          fontFamily: appState.readerSerif ? 'serif' : null,
          letterSpacing: 0.1,
        );

        return Scaffold(
          backgroundColor: style.background,
          appBar: AppBar(
            backgroundColor: style.background,
            foregroundColor: style.text,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            title: Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: style.text,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'إعدادات القراءة',
                onPressed: _openSettings,
                icon: Icon(Icons.tune_rounded, color: style.accent),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(3),
              child: LinearProgressIndicator(
                value: _fraction,
                minHeight: 3,
                backgroundColor: style.text.withValues(alpha: 0.08),
                color: style.accent,
              ),
            ),
          ),
          body: ListView.builder(
            controller: _controller,
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 64),
            itemCount: 2 + book.chapters.length * 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _ReaderHeader(book: book, style: style);
              }
              final endIndex = 1 + book.chapters.length * 2;
              if (index == endIndex) {
                return _ReaderEndCard(
                  book: book,
                  style: style,
                  completed: _celebrated,
                  onCelebrate: _celebrate,
                  onBackToStart: () {
                    _controller.animateTo(
                      0,
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeInOut,
                    );
                  },
                );
              }
              final chapterIndex = (index - 1) ~/ 2;
              final chapter = book.chapters[chapterIndex];
              if ((index - 1).isEven) {
                return Padding(
                  padding: const EdgeInsets.only(top: 34, bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الفصل ${_arabicNumber(chapterIndex + 1)}',
                        style: TextStyle(
                          color: style.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        chapter.title,
                        style: TextStyle(
                          color: style.text,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          height: 1.4,
                          fontFamily: appState.readerSerif ? 'serif' : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: 44,
                        height: 3,
                        decoration: BoxDecoration(
                          color: style.accent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return Text(chapter.paragraphs.join('\n\n'), style: textStyle);
            },
          ),
        );
      },
    );
  }
}

String _arabicNumber(int n) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) {
    final v = int.tryParse(c);
    return v == null ? c : digits[v];
  }).join();
}

class _ReaderHeader extends StatelessWidget {
  const _ReaderHeader({required this.book, required this.style});

  final Book book;
  final ReaderStyle style;

  @override
  Widget build(BuildContext context) {
    final serif = appState.readerSerif ? 'serif' : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Text(
          book.category,
          style: TextStyle(
            color: style.accent,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          book.title,
          style: TextStyle(
            color: style.text,
            fontSize: 30,
            fontWeight: FontWeight.w900,
            height: 1.35,
            fontFamily: serif,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          book.author,
          style: TextStyle(
            color: style.muted,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: serif,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(Icons.schedule_rounded, size: 16, color: style.muted),
            const SizedBox(width: 6),
            Text(
              'قراءة ${book.readingMinutes} دقيقة · ${_arabicNumber(book.chapters.length)} فصول',
              style: TextStyle(color: style.muted, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          height: 1,
          color: style.text.withValues(alpha: 0.12),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _ReaderEndCard extends StatelessWidget {
  const _ReaderEndCard({
    required this.book,
    required this.style,
    required this.completed,
    required this.onCelebrate,
    required this.onBackToStart,
  });

  final Book book;
  final ReaderStyle style;
  final bool completed;
  final VoidCallback onCelebrate;
  final VoidCallback onBackToStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 44),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: style.text.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: style.text.withValues(alpha: 0.12)),
        ),
        child: Column(
          children: [
            Icon(Icons.auto_stories_rounded, color: style.accent, size: 42),
            const SizedBox(height: 12),
            Text(
              'وصلت إلى نهاية «${book.title}»',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: style.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.5,
                fontFamily: appState.readerSerif ? 'serif' : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              completed
                  ? 'هذا الكتاب في قائمة إنجازاتك، يمكنك الاحتفال به من جديد.'
                  : 'أنهِ الكتاب ليُضاف إلى إنجازاتك وتظهر شاشة الاحتفال.',
              textAlign: TextAlign.center,
              style: TextStyle(color: style.muted, fontSize: 13, height: 1.7),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onCelebrate,
                icon: const Icon(Icons.celebration_rounded),
                label: Text(
                  completed ? 'الاحتفال مرة أخرى' : 'أنهِ الكتاب واحتفل',
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: onBackToStart,
              style: TextButton.styleFrom(foregroundColor: style.accent),
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('العودة إلى بداية الكتاب'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReaderStyleOption extends StatelessWidget {
  const _ReaderStyleOption({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final ReaderStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2.4 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              'أبجد',
              style: TextStyle(
                color: style.text,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (selected)
                  Icon(Icons.check_circle_rounded,
                      size: 14, color: style.accent),
                if (selected) const SizedBox(width: 4),
                Text(
                  style.label,
                  style: TextStyle(color: style.muted, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
