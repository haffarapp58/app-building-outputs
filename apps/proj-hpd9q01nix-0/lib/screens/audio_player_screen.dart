import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../state/library_state.dart';
import '../widgets/common.dart';

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({
    super.key,
    required this.work,
    required this.state,
  });

  final AudioWork work;
  final LibraryState state;

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  Timer? _timer;
  int _chapterIndex = 0;
  double _seconds = 0;
  bool _playing = false;
  double _speed = 1;

  AudioWork get _work => widget.work;
  AudioChapter get _chapter => _work.chapters[_chapterIndex];

  @override
  void initState() {
    super.initState();
    final AudioPosition saved = widget.state.audioPositionFor(_work.id);
    _chapterIndex =
        saved.chapterIndex.clamp(0, _work.chapters.length - 1);
    _seconds = saved.seconds.clamp(
      0.0,
      _work.chapters[_chapterIndex].seconds.toDouble(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.state.saveAudioPosition(_work.id, _chapterIndex, _seconds);
    super.dispose();
  }

  void _save({bool notify = false}) {
    widget.state.saveAudioPosition(
      _work.id,
      _chapterIndex,
      _seconds,
      notify: notify,
    );
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _play() {
    final AudioChapter current = _chapter;
    if (_chapterIndex == _work.chapters.length - 1 &&
        _seconds >= current.seconds - 0.5) {
      _chapterIndex = 0;
      _seconds = 0;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _playing = true;
    });
    _save();
    _startTimer();
  }

  void _pause({bool notify = true}) {
    _timer?.cancel();
    _timer = null;
    if (_playing && mounted) {
      setState(() {
        _playing = false;
      });
    } else {
      _playing = false;
    }
    _save(notify: notify);
  }

  void _togglePlay() {
    if (_playing) {
      _pause();
    } else {
      _play();
    }
  }

  void _tick() {
    if (!mounted || !_playing) return;
    final AudioChapter current = _chapter;
    double next = _seconds + _speed;
    if (next >= current.seconds) {
      if (_chapterIndex < _work.chapters.length - 1) {
        _chapterIndex++;
        _seconds = 0;
        HapticFeedback.selectionClick();
      } else {
        _seconds = current.seconds.toDouble();
        _playing = false;
        _timer?.cancel();
        _timer = null;
        HapticFeedback.mediumImpact();
      }
    } else {
      if (next < 0) next = 0;
      _seconds = next;
    }
    _save();
    if (mounted) setState(() {});
  }

  void _seek(double value) {
    final double target =
        value.clamp(0.0, _chapter.seconds.toDouble()).toDouble();
    setState(() {
      _seconds = target;
    });
    _save();
  }

  void _skip(int delta) {
    final AudioChapter current = _chapter;
    final double target = _seconds + delta;
    if (target >= current.seconds) {
      if (_chapterIndex < _work.chapters.length - 1) {
        _chapterIndex++;
        _seconds = 0;
      } else {
        _seconds = current.seconds.toDouble();
        _timer?.cancel();
        _timer = null;
        _playing = false;
      }
    } else if (target < 0) {
      if (_chapterIndex > 0) {
        _chapterIndex--;
        _seconds = math.max(0, _chapter.seconds + target).toDouble();
      } else {
        _seconds = 0;
      }
    } else {
      _seconds = target;
    }
    HapticFeedback.selectionClick();
    setState(() {});
    _save(notify: true);
  }

  void _selectChapter(int index) {
    if (index == _chapterIndex) {
      setState(() {
        _seconds = 0;
      });
      _play();
      return;
    }
    _timer?.cancel();
    _timer = null;
    HapticFeedback.lightImpact();
    setState(() {
      _chapterIndex = index;
      _seconds = 0;
      _playing = true;
    });
    _save(notify: true);
    _startTimer();
  }

  void _close() {
    _timer?.cancel();
    _timer = null;
    if (_playing && mounted) {
      setState(() {
        _playing = false;
      });
    }
    _save();
    Navigator.of(context).maybePop();
  }

  int get _overallSeconds {
    int total = 0;
    for (int i = 0; i < _chapterIndex; i++) {
      total += _work.chapters[i].seconds;
    }
    return total + _seconds.round();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) return;
        _timer?.cancel();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _save(notify: true);
        });
      },
      child: ListenableBuilder(
        listenable: widget.state,
        builder: (BuildContext context, _) {
          final ThemeData theme = Theme.of(context);
          final ColorScheme scheme = theme.colorScheme;
          final bool isDark = theme.brightness == Brightness.dark;
          final bool downloaded = widget.state.isAudioDownloaded(_work.id);
          final int chapterSeconds = _chapter.seconds;
          final double fraction =
              (_seconds / chapterSeconds).clamp(0.0, 1.0).toDouble();
          final double overallFraction =
              (_overallSeconds / _work.totalSeconds).clamp(0.0, 1.0).toDouble();

          return Scaffold(
            body: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    _work.coverColors[0].withValues(alpha: isDark ? 0.5 : 0.3),
                    _work.coverColors[1].withValues(alpha: isDark ? 0.14 : 0.1),
                    scheme.surface,
                    scheme.surface,
                  ],
                  stops: const <double>[0.0, 0.36, 0.72, 1.0],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
                      child: Row(
                        children: <Widget>[
                          IconButton(
                            onPressed: _close,
                            tooltip: 'إغلاق المشغل',
                            icon: const Icon(Icons.keyboard_arrow_down_rounded),
                          ),
                          Expanded(
                            child: Column(
                              children: <Widget>[
                                Text(
                                  _work.kindLabel,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  _work.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              final bool added =
                                  widget.state.toggleAudioDownload(_work.id);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      added
                                          ? 'أصبح الاستماع متاحًا دون إنترنت'
                                          : 'أُزيل التحميل',
                                    ),
                                    duration: const Duration(milliseconds: 1700),
                                  ),
                                );
                            },
                            tooltip: downloaded
                                ? 'إزالة التحميل'
                                : 'تحميل للاستماع دون إنترنت',
                            icon: Icon(
                              downloaded
                                  ? Icons.download_done_rounded
                                  : Icons.download_for_offline_outlined,
                              color: downloaded ? scheme.tertiary : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                        children: <Widget>[
                          Center(child: _Artwork(work: _work, playing: _playing)),
                          const SizedBox(height: 22),
                          Text(
                            _work.title,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _work.creator,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              MiniTag(
                                icon: _work.isPodcast
                                    ? Icons.podcasts_rounded
                                    : Icons.headphones_rounded,
                                label: _work.episodesLabel,
                              ),
                              MiniTag(
                                icon: Icons.schedule_rounded,
                                label: _work.durationLabel,
                              ),
                              if (downloaded)
                                MiniTag(
                                  icon: Icons.offline_pin_rounded,
                                  label: 'دون إنترنت',
                                  background: scheme.secondaryContainer,
                                  foreground: scheme.onSecondaryContainer,
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Container(
                                        width: 30,
                                        height: 30,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: scheme.primaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '${_chapterIndex + 1}',
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                            color: scheme.onPrimaryContainer,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          _chapter.title,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_chapter.summary != null) ...<Widget>[
                                    const SizedBox(height: 8),
                                    Text(
                                      _chapter.summary!,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Slider(
                                    value: _seconds
                                        .clamp(0.0, chapterSeconds.toDouble())
                                        .toDouble(),
                                    max: chapterSeconds.toDouble(),
                                    onChanged: _seek,
                                    semanticFormatterCallback: (double value) =>
                                        '${formatClock(value.round())} من ${formatClock(chapterSeconds)}',
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Text(
                                          formatClock(_seconds.round()),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: scheme.primary,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          formatClock(chapterSeconds),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      IconButton.outlined(
                                        onPressed: () => _skip(-10),
                                        tooltip: 'للخلف 10 ثوانٍ',
                                        icon: const Icon(Icons.replay_10_rounded),
                                      ),
                                      const SizedBox(width: 14),
                                      IconButton.filled(
                                        onPressed: _togglePlay,
                                        tooltip: _playing
                                            ? 'إيقاف مؤقت'
                                            : 'تشغيل',
                                        iconSize: 38,
                                        style: IconButton.styleFrom(
                                          minimumSize: const Size(72, 72),
                                          backgroundColor: scheme.primary,
                                          foregroundColor: scheme.onPrimary,
                                          shape: const CircleBorder(),
                                        ),
                                        icon: Icon(
                                          _playing
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      IconButton.outlined(
                                        onPressed: () => _skip(10),
                                        tooltip: 'للأمام 10 ثوانٍ',
                                        icon:
                                            const Icon(Icons.forward_10_rounded),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      PopupMenuButton<double>(
                                        tooltip: 'سرعة التشغيل',
                                        initialValue: _speed,
                                        onSelected: (double value) {
                                          HapticFeedback.selectionClick();
                                          setState(() {
                                            _speed = value;
                                          });
                                        },
                                        itemBuilder: (BuildContext context) {
                                          const List<(double, String)> options =
                                              <(double, String)>[
                                            (1, 'سرعة عادية'),
                                            (1.25, 'أسرع قليلًا 1.25x'),
                                            (1.5, 'أسرع 1.5x'),
                                            (2, 'سريع 2x'),
                                          ];
                                          return <PopupMenuEntry<double>>[
                                            for (final (double value, String label)
                                                in options)
                                              PopupMenuItem<double>(
                                                value: value,
                                                child: Row(
                                                  children: <Widget>[
                                                    Icon(
                                                      _speed == value
                                                          ? Icons.check_circle_rounded
                                                          : Icons
                                                              .radio_button_unchecked_rounded,
                                                      size: 20,
                                                      color: _speed == value
                                                          ? scheme.primary
                                                          : scheme.onSurfaceVariant,
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Text(label),
                                                  ],
                                                ),
                                              ),
                                          ];
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: scheme.surfaceContainerHighest,
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              const Icon(
                                                Icons.speed_rounded,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'السرعة ${_speed == 1 ? '1.0' : _speed}x',
                                                style:
                                                    theme.textTheme.labelMedium,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: scheme.outlineVariant.withValues(
                                  alpha: isDark ? 0.6 : 1,
                                ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 20,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'نسخة تجريبية من المشغل: يتقدم المؤشر ويُحفظ موضع استماعك، أما التسجيل الصوتي فغير مضمّن بعد.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: <Widget>[
                              Text(
                                _work.isPodcast ? 'الحلقات' : 'الفصول',
                                style: theme.textTheme.titleLarge,
                              ),
                              const Spacer(),
                              Text(
                                '${(_overallSeconds / _work.totalSeconds * 100).clamp(0, 100).round()}% من ${_work.kindLabel}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: overallFraction,
                              minHeight: 4,
                              backgroundColor: scheme.outlineVariant
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (int i = 0; i < _work.chapters.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _ChapterTile(
                                index: i,
                                chapter: _work.chapters[i],
                                current: i == _chapterIndex,
                                playing: i == _chapterIndex && _playing,
                                progress: i == _chapterIndex
                                    ? fraction
                                    : (i < _chapterIndex ? 1 : 0),
                                isPodcast: _work.isPodcast,
                                onTap: () => _selectChapter(i),
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            _work.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.75,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.work, required this.playing});

  final AudioWork work;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    const Color ink = Color(0xFFFFF6E3);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double size = math.min(constraints.maxWidth, 286);
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                work.coverColors[0],
                work.coverColors[1],
                work.coverColors[2],
              ],
              stops: const <double>[0.0, 0.55, 1.0],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: work.coverColors[0].withValues(alpha: 0.5),
                blurRadius: 38,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(31),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Positioned(
                  top: -size * 0.22,
                  left: -size * 0.16,
                  child: Container(
                    width: size * 0.74,
                    height: size * 0.74,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ink.withValues(alpha: 0.09),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -size * 0.28,
                  right: -size * 0.18,
                  child: Container(
                    width: size * 0.8,
                    height: size * 0.8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ink.withValues(alpha: 0.14),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: size * 0.46,
                  height: size * 0.46,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                    border: Border.all(color: ink.withValues(alpha: 0.28)),
                  ),
                  child: Icon(work.icon, size: size * 0.22, color: ink),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: size * 0.13,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      for (final double height in <double>[
                        if (playing) ...[15, 29, 21, 37, 24, 17, 31]
                        else ...[9, 15, 11, 19, 12, 9, 16],
                      ])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOut,
                            width: 5,
                            height: height,
                            decoration: BoxDecoration(
                              color: ink.withValues(alpha: 0.82),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ink.withValues(alpha: 0.22)),
                    ),
                    child: Text(
                      work.kindLabel,
                      style: TextStyle(
                        color: ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChapterTile extends StatelessWidget {
  const _ChapterTile({
    required this.index,
    required this.chapter,
    required this.current,
    required this.playing,
    required this.progress,
    required this.isPodcast,
    required this.onTap,
  });

  final int index;
  final AudioChapter chapter;
  final bool current;
  final bool playing;
  final double progress;
  final bool isPodcast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Material(
      color: current
          ? scheme.primaryContainer.withValues(
              alpha: theme.brightness == Brightness.dark ? 0.55 : 0.7,
            )
          : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: current
                  ? scheme.primary.withValues(alpha: 0.5)
                  : scheme.outlineVariant.withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.7 : 1,
                    ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: current
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                ),
                child: current
                    ? Icon(
                        playing
                            ? Icons.graphic_eq_rounded
                            : Icons.play_arrow_rounded,
                        size: 22,
                        color: scheme.onPrimary,
                      )
                    : Text(
                        '${index + 1}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      chapter.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: current ? scheme.onPrimaryContainer : null,
                      ),
                    ),
                    if (isPodcast && chapter.summary != null) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        chapter.summary!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: current
                              ? scheme.onPrimaryContainer.withValues(alpha: 0.8)
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Text(
                      current && progress > 0
                          ? '${formatClock((chapter.seconds * progress).round())} من ${formatClock(chapter.seconds)}'
                          : formatClock(chapter.seconds),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: current
                            ? scheme.onPrimaryContainer.withValues(alpha: 0.85)
                            : scheme.onSurfaceVariant,
                        fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (current) ...<Widget>[
                const SizedBox(width: 8),
                Icon(
                  playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                  color: scheme.primary,
                  size: 26,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
