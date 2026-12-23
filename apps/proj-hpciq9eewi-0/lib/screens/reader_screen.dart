import 'package:flutter/material.dart';

import '../content.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'celebration_screen.dart';

class _ReaderFont {
  const _ReaderFont(this.label, this.family);
  final String label;
  final String? family;
}

const List<_ReaderFont> _readerFonts = [
  _ReaderFont('افتراضي', null),
  _ReaderFont('نسخي', 'serif'),
  _ReaderFont('هندسي', 'sans-serif'),
  _ReaderFont('أحادي', 'monospace'),
];

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.book,
    this.initialPage = 0,
  });

  final Book book;
  final int initialPage;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final List<ReaderPage> _pages;
  late final PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();
    _pages = buildReaderPages(widget.book);
    _currentPage = widget.initialPage.clamp(0, _pages.length - 1);
    _pageController = PageController(initialPage: _currentPage);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppScope.read(context).updateReading(widget.book, _currentPage, _pages.length);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    if (index == _currentPage) return;
    setState(() => _currentPage = index);
    AppScope.read(context).updateReading(widget.book, index, _pages.length);
  }

  void _goToPage(int index, {bool animate = true}) {
    final target = index.clamp(0, _pages.length - 1);
    if (target == _currentPage) return;
    if (animate) {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else {
      _pageController.jumpToPage(target);
    }
  }

  void _toggleBookmark() {
    final state = AppScope.read(context);
    final added = !state.isBookmarked(widget.book.title, _currentPage);
    state.toggleBookmark(widget.book.title, _currentPage);
    showAppSnack(
      context,
      added
          ? 'حُفظت علامة عند الصفحة ${_currentPage + 1}'
          : 'أزيلت العلامة عن الصفحة ${_currentPage + 1}',
      icon: added ? Icons.bookmark_added_rounded : Icons.bookmark_remove_rounded,
    );
  }

  Future<void> _showIndexSheet() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ReaderIndexSheet(
        book: widget.book,
        pages: _pages,
        currentPage: _currentPage,
      ),
    );
    if (selected != null && mounted) {
      _goToPage(selected, animate: false);
    }
  }

  void _showSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _ReaderSettingsSheet(),
    );
  }

  void _finishBook() {
    final state = AppScope.read(context);
    state.completeBook(widget.book, _pages.length);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CelebrationScreen(book: widget.book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final palette = kReaderPalettes[state.readerPaletteIndex % kReaderPalettes.length];
    final font = _readerFonts[state.readerFontIndex % _readerFonts.length];
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final toolbarHeight = 58 + (scale - 1) * 28;
    final isLast = _currentPage == _pages.length - 1;
    final bookmarked = state.isBookmarked(widget.book.title, _currentPage);

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        foregroundColor: palette.text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: toolbarHeight,
        leading: BackButton(color: palette.text),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: palette.text,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              'صفحة ${_currentPage + 1} من ${_pages.length}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: palette.muted,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _toggleBookmark,
            tooltip: bookmarked ? 'إزالة العلامة' : 'حفظ علامة',
            icon: Icon(
              bookmarked ? Icons.bookmark_added_rounded : Icons.bookmark_border_rounded,
              color: bookmarked ? palette.accent : palette.text,
            ),
          ),
          IconButton(
            onPressed: _showIndexSheet,
            tooltip: 'الفهرس والعلامات',
            icon: Icon(Icons.format_list_bulleted_rounded, color: palette.text),
          ),
          IconButton(
            onPressed: _showSettingsSheet,
            tooltip: 'إعدادات القراءة',
            icon: Icon(Icons.text_fields_rounded, color: palette.text),
          ),
          const SizedBox(width: 2),
        ],
      ),
      body: Column(
        children: [
          _ReaderProgressBar(
            value: (_currentPage + 1) / _pages.length,
            palette: palette,
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _pages.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                return _ReaderPageView(
                  book: widget.book,
                  page: _pages[index],
                  index: index,
                  total: _pages.length,
                  palette: palette,
                  fontFamily: font.family,
                  fontSize: state.readerFontSize,
                  lineHeight: state.readerLineHeight,
                  justify: state.readerJustify,
                );
              },
            ),
          ),
          _ReaderBottomBar(
            palette: palette,
            currentPage: _currentPage,
            totalPages: _pages.length,
            isLast: isLast,
            onPrevious: _currentPage > 0 ? () => _goToPage(_currentPage - 1) : null,
            onNext: isLast ? _finishBook : () => _goToPage(_currentPage + 1),
          ),
        ],
      ),
    );
  }
}

class _ReaderProgressBar extends StatelessWidget {
  const _ReaderProgressBar({required this.value, required this.palette});

  final double value;
  final ReaderPalette palette;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(color: palette.divider.withValues(alpha: 0.55)),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AnimatedFractionallySizedBox(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              widthFactor: value.clamp(0.0, 1.0),
              heightFactor: 1,
              child: ColoredBox(color: palette.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderPageView extends StatelessWidget {
  const _ReaderPageView({
    required this.book,
    required this.page,
    required this.index,
    required this.total,
    required this.palette,
    required this.fontFamily,
    required this.fontSize,
    required this.lineHeight,
    required this.justify,
  });

  final Book book;
  final ReaderPage page;
  final int index;
  final int total;
  final ReaderPalette palette;
  final String? fontFamily;
  final double fontSize;
  final double lineHeight;
  final bool justify;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = index == total - 1;

    return SingleChildScrollView(
      key: PageStorageKey<String>('reader-${book.title}-$index'),
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (page.chapterStart) ...[
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.divider),
                ),
                child: Text(
                  page.chapterLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.accent,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              page.chapterTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: palette.text,
                fontSize: 24,
                height: 1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Center(
              child: Container(
                width: 42,
                height: 3,
                decoration: BoxDecoration(
                  color: palette.accent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 22),
          ] else ...[
            Row(
              children: [
                Container(
                  width: 4,
                  height: 16,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${page.chapterLabel}: ${page.chapterTitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: palette.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${index + 1} / $total',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
          ],
          Text(
            page.paragraphs.join('\n\n'),
            textDirection: TextDirection.rtl,
            textAlign: justify ? TextAlign.justify : TextAlign.start,
            style: TextStyle(
              color: palette.text,
              fontSize: fontSize,
              height: lineHeight,
              fontFamily: fontFamily,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
          ),
          if (isLast) ...[
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.divider),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: palette.accent, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'وصلت إلى آخر صفحة. اضغط على «أنهيت الكتاب» لتضيفه إلى قائمة المكتملات وتظهر لك شاشة الاحتفال.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.muted,
                        fontSize: 12.5,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReaderBottomBar extends StatelessWidget {
  const _ReaderBottomBar({
    required this.palette,
    required this.currentPage,
    required this.totalPages,
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
  });

  final ReaderPalette palette;
  final int currentPage;
  final int totalPages;
  final bool isLast;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPrevious,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.text,
                    disabledForegroundColor: palette.muted.withValues(alpha: 0.4),
                    side: BorderSide(color: palette.divider),
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  icon: const Icon(Icons.chevron_right_rounded, size: 20),
                  label: const FittedBox(fit: BoxFit.scaleDown, child: Text('السابق')),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '${currentPage + 1} / $totalPages',
                  maxLines: 1,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: palette.muted,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: palette.background,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  icon: Icon(
                    isLast ? Icons.check_circle_rounded : Icons.chevron_left_rounded,
                    size: 19,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(isLast ? 'أنهيت الكتاب' : 'التالي'),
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

class _ReaderIndexSheet extends StatelessWidget {
  const _ReaderIndexSheet({
    required this.book,
    required this.pages,
    required this.currentPage,
  });

  final Book book;
  final List<ReaderPage> pages;
  final int currentPage;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final marked = state
        .bookmarkedPages(book.title)
        .where((page) => page >= 0 && page < pages.length)
        .toSet();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.86,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('الفهرس والعلامات', style: theme.textTheme.headlineSmall),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'إغلاق',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.42)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bookmark_rounded, size: 19, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${marked.length} ${marked.length == 1 ? 'علامة محفوظة' : 'علامات محفوظة'}',
                          style: theme.textTheme.titleSmall?.copyWith(fontSize: 13.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'أنت الآن في الصفحة ${currentPage + 1} من ${pages.length}. اضغط على أي صفحة للانتقال إليها، أو استخدم رمز العلامة لحفظها.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 12,
                      height: 1.65,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < pages.length; i++) ...[
              _IndexRow(
                page: pages[i],
                pageIndex: i,
                selected: i == currentPage,
                bookmarked: marked.contains(i),
                onTap: () => Navigator.of(context).pop(i),
                onToggleBookmark: () => state.toggleBookmark(book.title, i),
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _IndexRow extends StatelessWidget {
  const _IndexRow({
    required this.page,
    required this.pageIndex,
    required this.selected,
    required this.bookmarked,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final ReaderPage page;
  final int pageIndex;
  final bool selected;
  final bool bookmarked;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.11) : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.45)
                  : scheme.outlineVariant.withValues(alpha: 0.38),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? scheme.primary : scheme.surfaceContainerHighest,
                ),
                child: Text(
                  '${pageIndex + 1}',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${page.chapterLabel}  •  صفحة ${pageIndex + 1}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected ? scheme.primary : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      page.chapterTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 13.5,
                        color: selected ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleBookmark,
                tooltip: bookmarked ? 'إزالة العلامة' : 'حفظ علامة',
                icon: Icon(
                  bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  size: 21,
                  color: bookmarked ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReaderSettingsSheet extends StatelessWidget {
  const _ReaderSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = kReaderPalettes[state.readerPaletteIndex % kReaderPalettes.length];
    final font = _readerFonts[state.readerFontIndex % _readerFonts.length];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.96,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('إعدادات القراءة', style: theme.textTheme.headlineSmall),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'إغلاق',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'اضبط الصفحة كما يريح عينك. نحفظ اختياراتك لكل الكتب.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.6),
            ),
            const SizedBox(height: 20),
            Text('لون الصفحة', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < kReaderPalettes.length; i++)
                  _PaletteChoice(
                    palette: kReaderPalettes[i],
                    selected: state.readerPaletteIndex == i,
                    onTap: () {
                      state.selectionHaptic();
                      state.setReaderPalette(i);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(child: Text('حجم الخط', style: theme.textTheme.titleMedium)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${state.readerFontSize.round()}',
                    style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed: state.readerFontSize > 16
                      ? () {
                          state.selectionHaptic();
                          state.setReaderFontSize(state.readerFontSize - 1);
                        }
                      : null,
                  tooltip: 'تصغير الخط',
                  icon: const Icon(Icons.remove_rounded),
                ),
                Expanded(
                  child: Slider(
                    value: state.readerFontSize.clamp(16.0, 30.0),
                    min: 16,
                    max: 30,
                    divisions: 14,
                    label: '${state.readerFontSize.round()}',
                    onChanged: state.setReaderFontSize,
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: state.readerFontSize < 30
                      ? () {
                          state.selectionHaptic();
                          state.setReaderFontSize(state.readerFontSize + 1);
                        }
                      : null,
                  tooltip: 'تكبير الخط',
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('نوع الخط', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _readerFonts.length; i++)
                  ChoiceChip(
                    label: Text(
                      _readerFonts[i].label,
                      style: TextStyle(fontFamily: _readerFonts[i].family),
                    ),
                    selected: state.readerFontIndex == i,
                    onSelected: (_) {
                      state.selectionHaptic();
                      state.setReaderFontIndex(i);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(child: Text('تباعد الأسطر', style: theme.textTheme.titleMedium)),
                Text(
                  state.readerLineHeight.toStringAsFixed(1),
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            Slider(
              value: state.readerLineHeight.clamp(1.5, 2.6),
              min: 1.5,
              max: 2.6,
              divisions: 11,
              label: state.readerLineHeight.toStringAsFixed(1),
              onChanged: state.setReaderLineHeight,
            ),
            const SizedBox(height: 12),
            Text('محاذاة النص', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  avatar: Icon(
                    Icons.format_align_justify_rounded,
                    size: 18,
                    color: state.readerJustify ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  label: const Text('ضبط الجانبين'),
                  selected: state.readerJustify,
                  onSelected: (_) {
                    state.selectionHaptic();
                    state.setReaderJustify(true);
                  },
                ),
                ChoiceChip(
                  avatar: Icon(
                    Icons.format_align_right_rounded,
                    size: 18,
                    color: !state.readerJustify ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  label: const Text('بداية السطر'),
                  selected: !state.readerJustify,
                  onSelected: (_) {
                    state.selectionHaptic();
                    state.setReaderJustify(false);
                  },
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('معاينة', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.divider),
              ),
              child: Text(
                'في القراءة الهادئة تصبح التفاصيل الصغيرة بابًا إلى معنى أكبر، وتصير الكلمات مساحةً للتنفس.',
                textDirection: TextDirection.rtl,
                textAlign: state.readerJustify ? TextAlign.justify : TextAlign.start,
                style: TextStyle(
                  color: palette.text,
                  fontSize: state.readerFontSize,
                  height: state.readerLineHeight,
                  fontFamily: font.family,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.check_rounded, size: 21),
                label: const Text('تم'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PaletteChoice extends StatelessWidget {
  const _PaletteChoice({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final ReaderPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? palette.accent.withValues(alpha: 0.12) : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? palette.accent : scheme.outlineVariant.withValues(alpha: 0.45),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.background,
                  border: Border.all(color: palette.accent, width: 2),
                ),
                child: selected
                    ? Icon(Icons.check_rounded, size: 14, color: palette.accent)
                    : null,
              ),
              const SizedBox(width: 7),
              Text(
                palette.name,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected ? palette.accent : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
