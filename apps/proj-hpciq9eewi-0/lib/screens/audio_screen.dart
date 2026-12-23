import 'package:flutter/material.dart';

import '../catalog.dart';
import '../content.dart';
import '../models.dart';
import '../navigation.dart';
import '../podcasts.dart';
import '../state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/cover_art.dart';
import '../widgets/podcast_card.dart';

class AudioScreen extends StatefulWidget {
  const AudioScreen({super.key});

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final audioBooks = [...LibraryCatalog.audiobooks]
      ..sort((a, b) {
        final rating = b.rating.compareTo(a.rating);
        if (rating != 0) return rating;
        return a.title.compareTo(b.title);
      });
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('استمع'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 14),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _AudioTabButton(
                      label: 'كتب صوتية',
                      icon: Icons.menu_book_rounded,
                      selected: _tab == 0,
                      onTap: () => _selectTab(0),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _AudioTabButton(
                      label: 'بودكاست',
                      icon: Icons.podcasts_rounded,
                      selected: _tab == 1,
                      onTap: () => _selectTab(1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _tab == 0
                ? _AudiobooksList(books: audioBooks)
                : const _PodcastsList(),
          ),
          if (scale > 1.8) const SizedBox(height: 2),
        ],
      ),
    );
  }

  void _selectTab(int index) {
    if (_tab == index) return;
    AppScope.read(context).selectionHaptic();
    setState(() => _tab = index);
  }
}

class _AudioTabButton extends StatelessWidget {
  const _AudioTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.16) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? scheme.primary.withValues(alpha: 0.5) : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: selected ? scheme.primary : scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 14,
                      color: selected ? scheme.primary : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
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

class _AudiobooksList extends StatelessWidget {
  const _AudiobooksList({required this.books});

  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      itemCount: books.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ListenIntro(
              icon: Icons.headphones_rounded,
              title: '${books.length} كتابًا صوتيًا كاملًا',
              message: 'استمع إلى الكتب أثناء الطريق، أو قبل النوم، أو في أي وقت يناسبك. تشغيل هادئ وسرعات مرنة.',
              accent: kGold,
              palette: kCoverPalettes[0],
            ),
          );
        }
        return _AudioBookTile(book: books[index - 1]);
      },
    );
  }
}

class _AudioBookTile extends StatelessWidget {
  const _AudioBookTile({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final track = audioTrackForBook(book);
    final active = state.currentTrack?.id == track.id;
    final playing = active && state.isPlaying;
    final progress = active && track.durationSeconds > 0
        ? (state.positionSeconds / track.durationSeconds).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: active ? scheme.secondary.withValues(alpha: 0.08) : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active
                  ? scheme.secondary.withValues(alpha: 0.45)
                  : scheme.outlineVariant.withValues(alpha: 0.38),
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => openBookDetails(context, book),
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    children: [
                      BookCover(book, width: 60, radius: 12),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              book.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 14.5,
                                color: active ? scheme.secondary : scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              book.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Icon(Icons.headphones_rounded, size: 13.5, color: scheme.onSurfaceVariant),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    formatMinutes(book.audioMinutes),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(Icons.record_voice_over_rounded, size: 13.5, color: scheme.onSurfaceVariant),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    book.narrator,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (active) ...[
                              const SizedBox(height: 8),
                              ThinProgress(value: progress, height: 4, color: scheme.secondary),
                              const SizedBox(height: 4),
                              Text(
                                '${formatClock(state.positionSeconds)}  •  ${state.isPlaying ? 'يُستمع الآن' : 'متوقف مؤقتًا'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.secondary,
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: () {
                  if (active) {
                    state.selectionHaptic();
                    state.togglePlay();
                  } else {
                    playTrackAndOpen(context, track);
                  }
                },
                tooltip: playing ? 'إيقاف مؤقت' : 'استمع',
                style: IconButton.styleFrom(
                  fixedSize: const Size(46, 46),
                  minimumSize: const Size(46, 46),
                  padding: EdgeInsets.zero,
                  backgroundColor: active
                      ? scheme.secondary.withValues(alpha: 0.2)
                      : scheme.primary.withValues(alpha: 0.14),
                  foregroundColor: active ? scheme.secondary : scheme.primary,
                ),
                icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 27),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PodcastsList extends StatelessWidget {
  const _PodcastsList();

  @override
  Widget build(BuildContext context) {
    final episodeCount = kPodcasts.fold<int>(0, (sum, p) => sum + p.episodes.length);
    final totalMinutes = kPodcasts.fold<int>(
      0,
      (sum, p) => sum + p.episodes.fold<int>(0, (inner, e) => inner + e.minutes),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth - 40;
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          itemCount: kPodcasts.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _ListenIntro(
                  icon: Icons.podcasts_rounded,
                  title: '${kPodcasts.length} بودكاست عربي مختار',
                  message: '$episodeCount حلقة عن الأدب والفلسفة والمدن وعلم النفس والسفر، بمجموع ${formatMinutes(totalMinutes)} من الاستماع.',
                  accent: kTeal,
                  palette: kCoverPalettes[4],
                ),
              );
            }
            final podcast = kPodcasts[index - 1];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PodcastCard(
                podcast: podcast,
                width: cardWidth,
                onTap: () => openPodcast(context, podcast),
              ),
            );
          },
        );
      },
    );
  }
}

class _ListenIntro extends StatelessWidget {
  const _ListenIntro({
    required this.icon,
    required this.title,
    required this.message,
    required this.accent,
    required this.palette,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color accent;
  final CoverPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color.alphaBlend(palette.b.withValues(alpha: 0.5), scheme.surfaceContainer),
            scheme.surfaceContainer,
          ],
        ),
        border: Border.all(color: accent.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: accent.withValues(alpha: 0.16),
              border: Border.all(color: accent.withValues(alpha: 0.28)),
            ),
            child: Icon(icon, color: accent, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium?.copyWith(fontSize: 15.5, height: 1.4)),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
