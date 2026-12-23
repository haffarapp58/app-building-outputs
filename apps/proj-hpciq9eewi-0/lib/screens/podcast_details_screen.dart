import 'package:flutter/material.dart';

import '../content.dart';
import '../models.dart';
import '../navigation.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/cover_art.dart';
import 'player_screen.dart';

class PodcastDetailsScreen extends StatelessWidget {
  const PodcastDetailsScreen({super.key, required this.podcast});

  final Podcast podcast;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = kCoverPalettes[podcast.paletteIndex];
    final episodes = podcast.episodes;
    final totalMinutes = episodes.fold<int>(0, (sum, e) => sum + e.minutes);
    final latestTrack = audioTrackForEpisode(podcast, 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('بودكاست'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 36),
        children: [
          Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 300,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.alphaBlend(palette.b.withValues(alpha: 0.5), scheme.surface),
                          scheme.surface.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    PodcastArt(podcast, width: 168, radius: 26),
                    const SizedBox(height: 20),
                    Text(
                      podcast.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(fontSize: 25, height: 1.35),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'إعداد وتقديم ${podcast.host}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 13),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SurfaceChip(
                          icon: Icons.podcasts_rounded,
                          label: podcast.category,
                          color: scheme.secondary,
                        ),
                        SurfaceChip(
                          icon: Icons.library_music_rounded,
                          label: '${episodes.length} حلقات',
                        ),
                        SurfaceChip(
                          icon: Icons.schedule_rounded,
                          label: formatMinutes(totalMinutes),
                          color: kGold,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      podcast.description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.85,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => playTrackAndOpen(context, latestTrack),
                        icon: const Icon(Icons.play_arrow_rounded, size: 23),
                        label: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('استمع إلى أحدث حلقة'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SectionHeader(
            title: 'الحلقات',
            subtitle: 'اختر حلقة وابدأ الاستماع بهدوء',
          ),
          for (var i = 0; i < episodes.length; i++)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: _EpisodeTile(
                key: ValueKey('${podcast.id}-${episodes[i].number}'),
                podcast: podcast,
                index: i,
                state: state,
              ),
            ),
        ],
      ),
    );
  }
}

class _EpisodeTile extends StatelessWidget {
  const _EpisodeTile({
    super.key,
    required this.podcast,
    required this.index,
    required this.state,
  });

  final Podcast podcast;
  final int index;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final episode = podcast.episodes[index];
    final track = audioTrackForEpisode(podcast, index);
    final active = state.currentTrack?.id == track.id;
    final playing = active && state.isPlaying;
    final progress = active && track.durationSeconds > 0
        ? (state.positionSeconds / track.durationSeconds).clamp(0.0, 1.0).toDouble()
        : 0.0;

    void openOrStart() {
      if (active) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PlayerScreen()),
        );
      } else {
        playTrackAndOpen(context, track);
      }
    }

    return Material(
      color: active ? scheme.secondary.withValues(alpha: 0.08) : scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: openOrStart,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active
                  ? scheme.secondary.withValues(alpha: 0.45)
                  : scheme.outlineVariant.withValues(alpha: 0.38),
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: (active ? scheme.secondary : scheme.primary).withValues(alpha: 0.14),
                ),
                child: Text(
                  '${episode.number}',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: active ? scheme.secondary : scheme.primary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الحلقة ${episode.number}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: active ? scheme.secondary : scheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      episode.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 14.5,
                        height: 1.45,
                        color: active ? scheme.secondary : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      episode.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, size: 13.5, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text(
                          '${episode.minutes} دقيقة',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11.5,
                          ),
                        ),
                        if (active) ...[
                          const SizedBox(width: 9),
                          Icon(Icons.graphic_eq_rounded, size: 14, color: scheme.secondary),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              playing ? 'يُستمع الآن' : 'متوقف مؤقتًا',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.secondary,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (active) ...[
                      const SizedBox(height: 8),
                      ThinProgress(value: progress, height: 4, color: scheme.secondary),
                      const SizedBox(height: 4),
                      Text(
                        '${formatClock(state.positionSeconds)} من ${formatClock(track.durationSeconds)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () {
                  if (active) {
                    state.selectionHaptic();
                    state.togglePlay();
                  } else {
                    playTrackAndOpen(context, track);
                  }
                },
                tooltip: playing ? 'إيقاف مؤقت' : 'استمع إلى الحلقة',
                style: IconButton.styleFrom(
                  fixedSize: const Size(44, 44),
                  minimumSize: const Size(44, 44),
                  padding: EdgeInsets.zero,
                  backgroundColor: active
                      ? scheme.secondary.withValues(alpha: 0.2)
                      : scheme.primary.withValues(alpha: 0.14),
                  foregroundColor: active ? scheme.secondary : scheme.primary,
                ),
                icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 26),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
