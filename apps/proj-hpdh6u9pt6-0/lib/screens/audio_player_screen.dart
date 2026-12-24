import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/library_data.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../widgets/audio_tiles.dart';
import '../widgets/common.dart';

class PlayerTrack {
  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String description;
  final int duration;
  final bool isPodcast;

  const PlayerTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.description,
    required this.duration,
    required this.isPodcast,
  });

  factory PlayerTrack.fromAudiobook(Audiobook a) => PlayerTrack(
        id: a.id,
        title: a.title,
        subtitle: '${a.author} · ${a.narrator}',
        category: a.category,
        description: a.description,
        duration: a.seconds,
        isPodcast: false,
      );

  factory PlayerTrack.fromPodcast(PodcastEpisode p) => PlayerTrack(
        id: p.id,
        title: p.title,
        subtitle: '${p.show} · ${p.host}',
        category: p.category,
        description: p.description,
        duration: p.seconds,
        isPodcast: true,
      );
}

void openPlayer(BuildContext context, PlayerTrack track) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => AudioPlayerScreen(track: track)),
  );
}

class AudioPlayerScreen extends StatefulWidget {
  const AudioPlayerScreen({super.key, required this.track});

  final PlayerTrack track;

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  static const List<double> _speeds = [1.0, 1.25, 1.5, 1.75, 2.0];

  Timer? _timer;
  late double _position;
  double _speed = 1.0;
  double _accumulator = 0;
  bool _playing = false;
  int _saveTick = 0;

  @override
  void initState() {
    super.initState();
    _position = appState
        .audioPosition(widget.track.id)
        .clamp(0, widget.track.duration)
        .toDouble();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _position < widget.track.duration) _togglePlay();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    final position = _position.round();
    final trackId = widget.track.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      appState.setAudioPosition(trackId, position);
    });
    super.dispose();
  }

  void _togglePlay() {
    if (_playing) {
      _pause();
    } else {
      _play();
    }
  }

  void _play() {
    if (_position >= widget.track.duration) {
      _position = 0;
    }
    HapticFeedback.selectionClick();
    setState(() => _playing = true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _accumulator += _speed;
        final step = _accumulator.floor();
        _accumulator -= step;
        _position = (_position + step).clamp(0, widget.track.duration.toDouble());
        _saveTick++;
      });
      if (_position >= widget.track.duration) {
        _pause();
        if (mounted) {
          showToast(
            context,
            widget.track.isPodcast ? 'انتهت الحلقة' : 'انتهى الكتاب الصوتي',
            tone: ToastTone.success,
          );
        }
      } else if (_saveTick % 5 == 0) {
        appState.setAudioPosition(widget.track.id, _position.round());
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    _timer = null;
    _accumulator = 0;
    appState.setAudioPosition(widget.track.id, _position.round());
    if (mounted) setState(() => _playing = false);
  }

  void _seek(double value) {
    setState(() {
      _position = value.clamp(0, widget.track.duration.toDouble());
    });
  }

  void _skip(int seconds) {
    HapticFeedback.selectionClick();
    setState(() {
      _position = (_position + seconds)
          .clamp(0, widget.track.duration.toDouble());
    });
    appState.setAudioPosition(widget.track.id, _position.round());
  }

  void _cycleSpeed() {
    final idx = _speeds.indexOf(_speed);
    setState(() => _speed = _speeds[(idx + 1) % _speeds.length]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final track = widget.track;
    final screen = MediaQuery.sizeOf(context);
    final artSize = (screen.height * 0.33).clamp(180.0, 290.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(track.isPodcast ? 'بودكاست' : 'كتاب صوتي'),
        actions: [
          ListenableBuilder(
            listenable: appState,
            builder: (context, _) {
              final done = appState.isDownloaded(track.id);
              return IconButton(
                tooltip: done ? 'إزالة التحميل' : 'تحميل للاستماع دون إنترنت',
                onPressed: () {
                  appState.toggleDownload(track.id);
                  showToast(
                    context,
                    appState.isDownloaded(track.id)
                        ? 'تم التحميل، يمكنك الاستماع دون إنترنت'
                        : 'تم حذف التحميل',
                    tone: ToastTone.success,
                  );
                },
                icon: Icon(
                  done
                      ? Icons.download_done_rounded
                      : Icons.download_for_offline_outlined,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            children: [
              Center(
                child: AudioArt(
                  title: track.title,
                  category: track.category,
                  seedKey: track.id,
                  size: artSize,
                  radius: 28,
                  elevated: true,
                  icon: track.isPodcast
                      ? Icons.podcasts_rounded
                      : Icons.headphones_rounded,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                track.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                track.subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  Tag(
                    label: track.category,
                    icon: categoryIcon(track.category),
                    highlight: true,
                  ),
                  Tag(
                    label: track.isPodcast ? 'بودكاست' : 'كتاب صوتي كامل',
                    icon: track.isPodcast
                        ? Icons.podcasts_rounded
                        : Icons.auto_stories_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Slider(
                value: _position.clamp(0, track.duration.toDouble()),
                max: track.duration.toDouble(),
                onChanged: _seek,
                onChangeEnd: (v) =>
                    appState.setAudioPosition(track.id, v.round()),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatClock(_position.round()),
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    Text(
                      formatClock(track.duration),
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _cycleSpeed,
                    child: Text(
                      _speed == _speed.roundToDouble()
                          ? '${_speed.toInt()}x'
                          : '${_speed}x',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: 'إرجاع 10 ثوان',
                    iconSize: 32,
                    onPressed: () => _skip(-10),
                    icon: const Icon(Icons.replay_10_rounded),
                  ),
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: FilledButton(
                      onPressed: _togglePlay,
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                      ),
                      child: Icon(
                        _playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 42,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'تقديم 30 ثانية',
                    iconSize: 32,
                    onPressed: () => _skip(30),
                    icon: const Icon(Icons.forward_30_rounded),
                  ),
                  SizedBox(
                    width: 64,
                    child: Center(
                      child: Icon(
                        _playing
                            ? Icons.graphic_eq_rounded
                            : Icons.spatial_audio_off_rounded,
                        color: _playing
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Text(
                      track.description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _playing
                          ? 'يُشغَّل الآن · سرعة ${_speed}x'
                          : (_position > 0 ? 'متوقف مؤقتًا · سيكمل من حيث توقفت' : 'جاهز للتشغيل'),
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: scheme.primary),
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
}
