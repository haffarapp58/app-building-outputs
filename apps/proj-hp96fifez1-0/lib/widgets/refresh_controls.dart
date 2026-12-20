import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RefreshProgressController {
  RefreshProgressController({
    required TickerProvider vsync,
    required this.onCompleted,
  }) : _animation = AnimationController(
          vsync: vsync,
          duration: const Duration(milliseconds: 700),
        ) {
    _animation.addStatusListener(_handleStatus);
  }

  final VoidCallback onCompleted;
  final AnimationController _animation;

  Animation<double> get animation => _animation;

  bool get isRefreshing => _animation.isAnimating;

  double get value => _animation.value;

  void start() {
    if (isRefreshing) {
      return;
    }
    HapticFeedback.lightImpact();
    _animation.forward(from: 0);
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      onCompleted();
    }
  }

  void dispose() {
    _animation.removeStatusListener(_handleStatus);
    _animation.dispose();
  }
}

class RefreshActionButton extends StatelessWidget {
  const RefreshActionButton({
    super.key,
    required this.controller,
    required this.idleTooltip,
    required this.busyTooltip,
  });

  final RefreshProgressController controller;
  final String idleTooltip;
  final String busyTooltip;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller.animation,
      builder: (BuildContext context, Widget? child) {
        return IconButton(
          tooltip: controller.isRefreshing ? busyTooltip : idleTooltip,
          onPressed: controller.isRefreshing ? null : controller.start,
          icon: const Icon(Icons.refresh_rounded),
        );
      },
    );
  }
}

class RefreshProgressBar extends StatelessWidget {
  const RefreshProgressBar({
    super.key,
    required this.controller,
    required this.semanticsLabel,
  });

  final RefreshProgressController controller;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: controller.animation,
      builder: (BuildContext context, Widget? child) {
        final bool active = controller.isRefreshing;
        return AnimatedSize(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: active
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: controller.value.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: scheme.primary,
                      semanticsLabel: semanticsLabel,
                      semanticsValue: '${(controller.value * 100).round()}%',
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        );
      },
    );
  }
}
