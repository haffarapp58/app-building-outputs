import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'fireworks_controller.dart';
import 'ui_parts.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({
    super.key,
    required this.controller,
    required this.onStartShow,
  });

  final FireworksController controller;
  final VoidCallback onStartShow;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        if (controller.totalLaunched == 0) {
          return _EmptyStats(onStartShow: onStartShow);
        }
        return _PopulatedStats(controller: controller, onStartShow: onStartShow);
      },
    );
  }
}

class _EmptyStats extends StatelessWidget {
  const _EmptyStats({required this.onStartShow});

  final VoidCallback onStartShow;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome,
                  size: 42,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'لم تنطلق أي مفرقعة بعد',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'المس السماء في صفحة العرض، أو اضغط الزر أدناه لتبدأ أول عرض لك.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  onStartShow();
                },
                icon: const Icon(Icons.celebration),
                label: const Text('ابدأ العرض'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PopulatedStats extends StatelessWidget {
  const _PopulatedStats({required this.controller, required this.onStartShow});

  final FireworksController controller;
  final VoidCallback onStartShow;

  String _formatTime(DateTime time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int total = controller.totalLaunched;
    final List<MapEntry<int, int>> active =
        <MapEntry<int, int>>[
          for (int i = 0; i < kFireworkColors.length; i++)
            if (controller.countFor(i) > 0) MapEntry<int, int>(i, controller.countFor(i)),
        ];
    final List<LaunchRecord> recent =
        controller.history.reversed.take(6).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[scheme.primaryContainer, scheme.tertiaryContainer],
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'إجمالي المفرقعات',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$total',
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      total == 1
                          ? 'مفرقعة واحدة أُطلقت في هذه الجلسة'
                          : 'مفرقعة أُطلقت في هذه الجلسة',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome,
                  size: 32,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'التوزيع حسب اللون',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < active.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(height: 16),
                _ColorBreakdownRow(
                  entry: kFireworkColors[active[i].key],
                  count: active[i].value,
                  total: total,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'آخر الإطلاقات',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < recent.length; i++) ...<Widget>[
                if (i > 0) const Divider(indent: 16, endIndent: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: <Widget>[
                      ColorDot(
                        color: kFireworkColors[recent[i].colorIndex].color,
                        size: 16,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'مفرقعة ${kFireworkColors[recent[i].colorIndex].name}',
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatTime(recent[i].at),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () {
            HapticFeedback.mediumImpact();
            onStartShow();
          },
          icon: const Icon(Icons.celebration),
          label: const Text('أطلق عرضاً جديداً'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            HapticFeedback.mediumImpact();
            controller.resetStats();
          },
          icon: const Icon(Icons.restart_alt),
          label: const Text('إعادة تعيين الإحصائيات'),
        ),
      ],
    );
  }
}

class _ColorBreakdownRow extends StatelessWidget {
  const _ColorBreakdownRow({
    required this.entry,
    required this.count,
    required this.total,
  });

  final FireworkColor entry;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double fraction = total == 0 ? 0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            ColorDot(color: entry.color, size: 14),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                entry.name,
                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '$count',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 8),
            Text(
              '${(fraction * 100).round()}%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 8,
            color: entry.color,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}
