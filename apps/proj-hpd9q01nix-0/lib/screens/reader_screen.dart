import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../state/library_state.dart';
import '../utils/book_paginator.dart';
import 'celebration_screen.dart';
import 'settings_sheet.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({super.key, required this.book, required this.state});

  final Book book;
  final LibraryState state;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  PageController? _controller;
  List<String> _pages = const <String>[];
  String? _layoutKey;
  int _pageIndex = 0;
  bool _hasInitialPage = false;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _ensureLayout({
    required double width,
    required double height,
    required TextStyle style,
    required TextScaler textScaler,
    required ReaderSettings settings,
    required TextAlign textAlign,
  }) {
    final String key = <String>[
      widget.book.id,
      width.toStringAsFixed(1),
      height.toStringAsFixed(1),
      settings.fontSize.toStringAsFixed(1),
      settings.lineHeight.toStringAsFixed(2),
      settings.font.name,
      settings.justify.toString(),
      textScaler.scale(100).toStringAsFixed(1),
    ].join('|');
    if (_layoutKey == key) return;

    final List<String>? oldPages = _pages.isEmpty ? null : _pages;
    final double? anchor = (_hasInitialPage && oldPages != null)
        ? (_pageIndex + 0.5) / oldPages.length
        : null;

    final List<String> pages = BookPaginator.paginate(
      text: widget.book.fullText,
      style: style,
      width: width,
      height: height,
      textScaler: textScaler,
      textAlign: textAlign,
    );

    final int target;
    if (anchor != null) {
      target = (anchor * pages.length).floor().clamp(0, pages.length - 1);
    } else {
      final ReadingProgress? saved = widget.state.progressFor(widget.book.id);
      target = (saved?.pageIndex ?? 0).clamp(0, pages.length - 1);
      _hasInitialPage = true;
    }

    _layoutKey = key;
    _pages = pages;
    _pageIndex = target;
    final PageController? oldController = _controller;
    _controller = PageController(initialPage: target);
    if (oldController != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        oldController.dispose();
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _pages.isEmpty) return;
      widget.state.saveProgress(
        widget.book.id,
        _pageIndex,
        _pages.length,
      );
    });
  }

  void _onPageChanged(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _pageIndex = index;
    });
    widget.state.saveProgress(widget.book.id, index, _pages.length);
  }

  void _goToPage(int index) {
    if (_controller == null || index < 0 || index >= _pages.length) return;
    _controller!.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _finishBook() {
    HapticFeedback.mediumImpact();
    widget.state.markFinished(
      widget.book.id,
      math.max(0, _pages.length - 1),
      _pages.length,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => CelebrationScreen(
          book: widget.book,
          state: widget.state,
          pages: _pages.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (BuildContext context, _) {
        final ReaderSettings settings = widget.state.reader;
        final ReaderTheme readerTheme = settings.theme;
        final bool isFinished =
            widget.state.progressFor(widget.book.id)?.finished ?? false;
        final SystemUiOverlayStyle overlay = readerTheme == ReaderTheme.night
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: readerTheme.background,
          ),
          child: Scaffold(
            backgroundColor: readerTheme.background,
            body: SafeArea(
              child: Column(
                children: <Widget>[
                  _ReaderTopBar(
                    book: widget.book,
                    state: widget.state,
                    readerTheme: readerTheme,
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        final double horizontalPadding = constraints.maxWidth > 700
                            ? (constraints.maxWidth - 680) / 2
                            : 22;
                        final double textWidth = math.min(
                          680,
                          constraints.maxWidth - horizontalPadding * 2,
                        );
                        final double availableHeight =
                            math.max(80, constraints.maxHeight - 16);
                        final TextScaler textScaler =
                            MediaQuery.textScalerOf(context);
                        final TextAlign textAlign = settings.justify
                            ? TextAlign.justify
                            : TextAlign.start;
                        final TextStyle pageStyle = TextStyle(
                          color: readerTheme.textColor,
                          fontSize: settings.fontSize,
                          height: settings.lineHeight,
                          fontFamily: settings.font.family,
                          fontWeight: FontWeight.w500,
                        );

                        _ensureLayout(
                          width: textWidth,
                          height: availableHeight - 2,
                          style: pageStyle,
                          textScaler: textScaler,
                          settings: settings,
                          textAlign: textAlign,
                        );

                        return PageView.builder(
                          key: ValueKey<String?>(_layoutKey),
                          controller: _controller,
                          onPageChanged: _onPageChanged,
                          itemCount: _pages.length,
                          itemBuilder: (BuildContext context, int index) {
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                                vertical: 8,
                              ),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: textWidth,
                                  child: Text(
                                    _pages[index],
                                    textDirection: TextDirection.rtl,
                                    textAlign: textAlign,
                                    style: pageStyle,
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  _ReaderBottomBar(
                    pageIndex: _pageIndex,
                    totalPages: _pages.length,
                    readerTheme: readerTheme,
                    isFinished: isFinished,
                    onPrevious: _pageIndex > 0
                        ? () => _goToPage(_pageIndex - 1)
                        : null,
                    onNext: _pageIndex < _pages.length - 1
                        ? () => _goToPage(_pageIndex + 1)
                        : null,
                    onFinish: _finishBook,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({
    required this.book,
    required this.state,
    required this.readerTheme,
  });

  final Book book;
  final LibraryState state;
  final ReaderTheme readerTheme;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool favorite = state.isFavorite(book.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            tooltip: 'إغلاق القارئ',
            icon: Icon(Icons.close_rounded, color: readerTheme.textColor),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: readerTheme.textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  book.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: readerTheme.mutedColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              final bool added = state.toggleFavorite(book.id);
              HapticFeedback.selectionClick();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      added
                          ? 'أُضيف الكتاب إلى المفضلة'
                          : 'أُزيل الكتاب من المفضلة',
                    ),
                    duration: const Duration(milliseconds: 1600),
                  ),
                );
            },
            tooltip: favorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
            icon: Icon(
              favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: favorite
                  ? readerTheme.accentColor
                  : readerTheme.mutedColor,
            ),
          ),
          IconButton(
            onPressed: () => showSettingsSheet(context, state),
            tooltip: 'إعدادات القراءة',
            icon: Icon(Icons.tune_rounded, color: readerTheme.textColor),
          ),
        ],
      ),
    );
  }
}

class _ReaderBottomBar extends StatelessWidget {
  const _ReaderBottomBar({
    required this.pageIndex,
    required this.totalPages,
    required this.readerTheme,
    required this.isFinished,
    required this.onPrevious,
    required this.onNext,
    required this.onFinish,
  });

  final int pageIndex;
  final int totalPages;
  final ReaderTheme readerTheme;
  final bool isFinished;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int safeTotal = math.max(1, totalPages);
    final double fraction = ((pageIndex + 1) / safeTotal).clamp(0.0, 1.0);
    final bool isLast = pageIndex >= safeTotal - 1;

    return Container(
      decoration: BoxDecoration(
        color: readerTheme.background,
        border: Border(
          top: BorderSide(
            color: readerTheme.trackColor.withValues(alpha: 0.7),
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (isLast)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onFinish,
                  style: FilledButton.styleFrom(
                    backgroundColor: readerTheme.accentColor,
                    foregroundColor: readerTheme == ReaderTheme.night
                        ? const Color(0xFF1E1604)
                        : Colors.white,
                  ),
                  icon: const Icon(Icons.celebration_rounded),
                  label: Text(
                    isFinished ? 'تم إتمام القراءة' : 'أتممت القراءة',
                  ),
                ),
              ),
            ),
          Row(
            children: <Widget>[
              IconButton.outlined(
                onPressed: onPrevious,
                tooltip: 'الصفحة السابقة',
                style: IconButton.styleFrom(
                  foregroundColor: readerTheme.textColor,
                  side: BorderSide(color: readerTheme.trackColor),
                ),
                icon: const Icon(Icons.keyboard_arrow_right_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: fraction,
                        minHeight: 5,
                        color: readerTheme.accentColor,
                        backgroundColor: readerTheme.trackColor,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            'صفحة ${pageIndex + 1} من $safeTotal',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: readerTheme.mutedColor,
                            ),
                          ),
                        ),
                        Text(
                          '${(fraction * 100).round()}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: readerTheme.accentColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: onNext,
                tooltip: 'الصفحة التالية',
                style: IconButton.styleFrom(
                  backgroundColor:
                      readerTheme.accentColor.withValues(alpha: 0.18),
                  foregroundColor: readerTheme.accentColor,
                  disabledBackgroundColor:
                      readerTheme.trackColor.withValues(alpha: 0.4),
                  disabledForegroundColor: readerTheme.mutedColor,
                ),
                icon: const Icon(Icons.keyboard_arrow_left_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
