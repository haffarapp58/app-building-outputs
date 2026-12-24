import 'package:flutter/material.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../screens/audio_player_screen.dart';
import 'common.dart';

class AudioArt extends StatelessWidget {
  const AudioArt({
    super.key,
    required this.title,
    required this.category,
    required this.seedKey,
    this.size = 64,
    this.radius = 16,
    this.icon,
    this.elevated = false,
  });

  final String title;
  final String category;
  final String seedKey;
  final double size;
  final double radius;
  final IconData? icon;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final palette = coverPaletteFor(seedKey, category);
    final c1 = Color(palette[0]);
    final c2 = Color(palette[1]);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c1, c2],
        ),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: c2.withValues(alpha: 0.35),
                  blurRadius: 26,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -size * 0.22,
            right: -size * 0.22,
            child: Container(
              width: size * 0.72,
              height: size * 0.72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            bottom: -size * 0.25,
            left: -size * 0.18,
            child: Container(
              width: size * 0.7,
              height: size * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.15),
              ),
            ),
          ),
          if (size >= 100)
            Positioned(
              left: size * 0.12,
              top: size * 0.12,
              right: size * 0.12,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: (size * 0.085).clamp(12.0, 22.0),
                  height: 1.35,
                ),
              ),
            ),
          Icon(
            icon ?? Icons.graphic_eq_rounded,
            color: Colors.white.withValues(alpha: 0.95),
            size: size * (size >= 100 ? 0.34 : 0.46),
          ),
        ],
      ),
    );
  }
}

class AudiobookTile extends StatelessWidget {
  const AudiobookTile({super.key, required this.audiobook});

  final Audiobook audiobook;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pos = appState.audioPosition(audiobook.id);
    final progress = (pos / audiobook.seconds).clamp(0.0, 1.0);
    final downloaded = appState.isDownloaded(audiobook.id);

    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => openPlayer(context, PlayerTrack.fromAudiobook(audiobook)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              AudioArt(
                title: audiobook.title,
                category: audiobook.category,
                seedKey: audiobook.id,
                size: 64,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      audiobook.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${audiobook.author} · ${audiobook.narrator}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 4,
                              backgroundColor: scheme.surfaceContainerHighest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatDuration(audiobook.seconds),
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: downloaded ? 'إزالة التحميل' : 'تحميل للاستماع دون إنترنت',
                onPressed: () {
                  appState.toggleDownload(audiobook.id);
                  showToast(
                    context,
                    appState.isDownloaded(audiobook.id)
                        ? 'تم التحميل، يمكنك الاستماع دون إنترنت'
                        : 'تم حذف التحميل',
                    tone: ToastTone.success,
                  );
                },
                icon: Icon(
                  downloaded
                      ? Icons.download_done_rounded
                      : Icons.download_for_offline_outlined,
                  color: downloaded ? scheme.primary : scheme.onSurfaceVariant,
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'استمع الآن',
                onPressed: () =>
                    openPlayer(context, PlayerTrack.fromAudiobook(audiobook)),
                icon: const Icon(Icons.play_arrow_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PodcastTile extends StatelessWidget {
  const PodcastTile({super.key, required this.episode});

  final PodcastEpisode episode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => openPlayer(context, PlayerTrack.fromPodcast(episode)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              AudioArt(
                title: episode.show,
                category: episode.category,
                seedKey: episode.id,
                size: 60,
                icon: Icons.podcasts_rounded,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      episode.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${episode.show} · ${episode.host}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${episode.category} · ${episode.seconds ~/ 60} دقيقة',
                      style: theme.textTheme.labelSmall
                          ?.copyWith(color: scheme.primary),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'تشغيل الحلقة',
                onPressed: () =>
                    openPlayer(context, PlayerTrack.fromPodcast(episode)),
                icon: const Icon(Icons.play_arrow_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
