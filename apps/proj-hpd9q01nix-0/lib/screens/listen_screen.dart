import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/library_state.dart';
import '../widgets/common.dart';
import 'audio_player_screen.dart';

class ListenScreen extends StatelessWidget {
  const ListenScreen({super.key, required this.state});

  final LibraryState state;

  void _openPlayer(BuildContext context, AudioWork work) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            AudioPlayerScreen(work: work, state: state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final AudioWork? lastWork = state.lastAudioWork;
        return Scaffold(
          body: CustomScrollView(
            slivers: <Widget>[
              SliverAppBar.large(
                title: const Text('الاستماع'),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    'كتب صوتية وبودكاست عربي ثقافي، اختر ما يناسب مزاجك واستمع في أي وقت.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.7,
                    ),
                  ),
                ),
              ),
              if (lastWork != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: _ContinueAudioCard(
                      work: lastWork,
                      state: state,
                      onTap: () => _openPlayer(context, lastWork),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'كتب صوتية كاملة',
                  subtitle: '${kAudiobooks.length} كتب صوتية من كلاسيكيات الأدب العربي',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: kAudiobooks.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final AudioWork work = kAudiobooks[index];
                    return AudioWorkCard(
                      work: work,
                      isDownloaded: state.isAudioDownloaded(work.id),
                      onTap: () => _openPlayer(context, work),
                      onToggleDownload: () {
                        HapticFeedback.selectionClick();
                        final bool added = state.toggleAudioDownload(work.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                added
                                    ? 'أصبح «${work.title}» متاحًا دون إنترنت'
                                    : 'أُزيل «${work.title}» من التحميل',
                              ),
                              duration: const Duration(milliseconds: 1600),
                            ),
                          );
                      },
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'بودكاست عربي ثقافي',
                  subtitle: '${kPodcasts.length} برامج في الأدب والفكر والحكايات',
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.separated(
                  itemCount: kPodcasts.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final AudioWork work = kPodcasts[index];
                    return AudioWorkCard(
                      work: work,
                      isDownloaded: state.isAudioDownloaded(work.id),
                      onTap: () => _openPlayer(context, work),
                      onToggleDownload: () {
                        HapticFeedback.selectionClick();
                        final bool added = state.toggleAudioDownload(work.id);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                added
                                    ? 'أصبح «${work.title}» متاحًا دون إنترنت'
                                    : 'أُزيل «${work.title}» من التحميل',
                              ),
                              duration: const Duration(milliseconds: 1600),
                            ),
                          );
                      },
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'المشغل في هذه النسخة تجريبي: يحفظ موضع استماعك ويتقدم مع الفصول، والتسجيلات الصوتية غير مضمّنة بعد.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContinueAudioCard extends StatelessWidget {
  const _ContinueAudioCard({
    required this.work,
    required this.state,
    required this.onTap,
  });

  final AudioWork work;
  final LibraryState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    const Color ink = Color(0xFFFFF6E3);
    final AudioPosition position = state.audioPositionFor(work.id);
    int before = 0;
    for (int i = 0; i < position.chapterIndex && i < work.chapters.length; i++) {
      before += work.chapters[i].seconds;
    }
    final double fraction =
        ((before + position.seconds) / work.totalSeconds).clamp(0.0, 1.0);
    final AudioChapter chapter =
        work.chapters[position.chapterIndex.clamp(0, work.chapters.length - 1)];

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[
                work.coverColors[0],
                work.coverColors[1],
                work.coverColors[2],
              ],
              stops: const <double>[0.0, 0.55, 1.0],
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.24),
                      shape: BoxShape.circle,
                      border: Border.all(color: ink.withValues(alpha: 0.25)),
                    ),
                    child: Icon(work.icon, color: ink, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'واصل الاستماع',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: ink.withValues(alpha: 0.8),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          work.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: ink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Color(0xFF1C1405),
                      size: 28,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                chapter.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ink.withValues(alpha: 0.86),
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 6,
                  color: ink,
                  backgroundColor: Colors.black.withValues(alpha: 0.25),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${work.unitLabel} ${position.chapterIndex + 1} من ${work.chapters.length} • ${(fraction * 100).round()}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: ink.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
