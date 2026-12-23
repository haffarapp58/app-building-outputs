import 'package:flutter/material.dart';

import '../screens/player_screen.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import 'cover_art.dart';
import 'common.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final track = state.currentTrack;
    if (track == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = track.durationSeconds <= 0 ? 1 : track.durationSeconds;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const PlayerScreen()),
                        );
                      },
                      child: Row(
                        children: [
                          CoverArt(
                            seed: track.seed,
                            title: track.title,
                            subtitle: track.subtitle,
                            label: track.kindLabel,
                            width: 44,
                            height: 44,
                            radius: 12,
                            square: true,
                            minimal: true,
                            showShadow: false,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(fontSize: 13.5),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  track.isPodcast ? track.subtitle : '${formatClock(state.positionSeconds)} من ${formatClock(track.durationSeconds)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5, color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: state.togglePlay,
                    tooltip: state.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                    icon: Icon(state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 28, color: scheme.primary),
                  ),
                  IconButton(
                    onPressed: state.stopAudio,
                    tooltip: 'إغلاق المشغل',
                    icon: Icon(Icons.close_rounded, size: 22, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            ThinProgress(value: state.positionSeconds / duration, height: 2.5, color: kGold),
          ],
        ),
      ),
    );
  }
}
