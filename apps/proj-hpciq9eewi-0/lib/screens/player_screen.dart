import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/cover_art.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final track = state.currentTrack;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (track == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('المشغل')),
        body: EmptyState(
          icon: Icons.headphones_rounded,
          title: 'لا يوجد ما يُستمع إليه الآن',
          message: 'اختر كتابًا صوتيًا أو حلقة بودكاست من قسم استمع، وسيظهر المشغل هنا.',
          actionLabel: 'اذهب إلى استمع',
          onAction: () {
            state.goToTab(2);
          },
        ),
      );
    }

    final palette = kCoverPalettes[track.paletteIndex];
    final duration = track.durationSeconds <= 0 ? 1 : track.durationSeconds;
    final position = state.positionSeconds.clamp(0.0, duration.toDouble()).toDouble();
    final artSize = math.min(MediaQuery.sizeOf(context).width * 0.64, 280.0);
    final currentChapter = state.currentChapter(track);

    return Scaffold(
      backgroundColor: scheme.surface,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.36, 0.7],
            colors: [
              palette.b.withValues(alpha: 0.62),
              Color.alphaBlend(palette.b.withValues(alpha: 0.2), scheme.surface),
              scheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: 'رجوع',
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            'يُستمع الآن',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            track.kindLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(fontSize: 13.5),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        state.stopAudio();
                        Navigator.of(context).maybePop();
                      },
                      tooltip: 'إغلاق المشغل',
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
                  children: [
                    Center(
                      child: CoverArt(
                        seed: track.seed,
                        title: track.title,
                        subtitle: track.title,
                        label: track.kindLabel,
                        width: artSize,
                        height: artSize,
                        square: true,
                        radius: 28,
                        titleScale: 0.92,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      track.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      track.subtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 22),
                    Slider(
                      value: position,
                      max: duration.toDouble(),
                      onChanged: state.seekTo,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(formatClock(position), style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                          Text(
                            state.remainingSeconds > 0 ? 'متبقي ${formatClock(state.remainingSeconds)}' : 'انتهى',
                            style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          onPressed: () => state.skipBy(-10),
                          tooltip: 'رجوع 10 ثوانٍ',
                          iconSize: 27,
                          style: IconButton.styleFrom(fixedSize: const Size(56, 56)),
                          icon: const Icon(Icons.replay_10_rounded),
                        ),
                        const SizedBox(width: 20),
                        IconButton.filled(
                          onPressed: state.togglePlay,
                          tooltip: state.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                          iconSize: 38,
                          style: IconButton.styleFrom(
                            fixedSize: const Size(78, 78),
                            backgroundColor: scheme.primary,
                            foregroundColor: scheme.onPrimary,
                          ),
                          icon: Icon(state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        ),
                        const SizedBox(width: 20),
                        IconButton.filledTonal(
                          onPressed: () => state.skipBy(10),
                          tooltip: 'تقديم 10 ثوانٍ',
                          iconSize: 27,
                          style: IconButton.styleFrom(fixedSize: const Size(56, 56)),
                          icon: const Icon(Icons.forward_10_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        TextButton.icon(
                          onPressed: () => _showSpeedSheet(context, state),
                          icon: const Icon(Icons.speed_rounded, size: 19),
                          label: Text(_speedLabel(state.speed)),
                        ),
                        TextButton.icon(
                          onPressed: () => _showSleepSheet(context, state),
                          icon: const Icon(Icons.bedtime_outlined, size: 19),
                          label: Text(state.sleepTimerMinutes > 0 ? 'النوم بعد ${state.sleepTimerMinutes} دقيقة' : 'مؤقت النوم'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (track.chapters.isNotEmpty) ...[
                      Text('الفصول', style: theme.textTheme.titleLarge),
                      const SizedBox(height: 10),
                      ...track.chapters.map((chapter) {
                        final isCurrent = currentChapter?.title == chapter.title;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Material(
                            color: isCurrent ? scheme.primary.withValues(alpha: 0.11) : scheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(16),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                state.seekTo(chapter.startSeconds + 0.5);
                                if (!state.isPlaying) state.togglePlay();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isCurrent ? scheme.primary : scheme.surfaceContainerHighest,
                                        border: isCurrent ? null : Border.all(color: scheme.outlineVariant.withValues(alpha: 0.4)),
                                      ),
                                      child: Icon(
                                        isCurrent && state.isPlaying ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
                                        size: 20,
                                        color: isCurrent ? scheme.onPrimary : scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        chapter.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          color: isCurrent ? scheme.primary : scheme.onSurface,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      formatClock(chapter.durationSeconds),
                                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 18),
                    ],
                    Text(
                      track.isPodcast ? 'عن الحلقة' : 'عن الكتاب',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      track.description,
                      style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant, height: 1.8),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _speedLabel(double speed) {
    final text = speed == speed.roundToDouble() ? speed.toStringAsFixed(1) : speed.toString();
    return 'السرعة ${text}x';
  }

  void _showSpeedSheet(BuildContext context, AppState state) {
    const speeds = [0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('سرعة التشغيل', style: theme.textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'اختر الإيقاع الذي يناسبك أثناء القراءة أو الاستماع.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: speeds.map((value) {
                    final selected = (state.speed - value).abs() < 0.001;
                    return ChoiceChip(
                      label: Text('${value}x'),
                      selected: selected,
                      onSelected: (_) {
                        state.selectionHaptic();
                        state.setSpeed(value);
                        Navigator.of(sheetContext).pop();
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSleepSheet(BuildContext context, AppState state) {
    const options = [0, 15, 30, 45, 60];
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مؤقت النوم', style: theme.textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'سيتوقف الصوت تلقائيًا بعد المدة التي تختارها.',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: options.map((minutes) {
                    final selected = state.sleepTimerMinutes == minutes;
                    return ChoiceChip(
                      label: Text(minutes == 0 ? 'إلغاء' : '$minutes دقيقة'),
                      selected: selected,
                      onSelected: (_) {
                        state.selectionHaptic();
                        state.setSleepTimer(minutes);
                        Navigator.of(sheetContext).pop();
                        showAppSnack(
                          context,
                          minutes == 0 ? 'تم إلغاء مؤقت النوم' : 'سيتوقف الصوت بعد $minutes دقيقة',
                          icon: Icons.bedtime_outlined,
                        );
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
