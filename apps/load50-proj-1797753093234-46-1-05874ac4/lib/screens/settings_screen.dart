import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});

  final HabitTrackerState state;

  Future<void> _confirmReset(BuildContext context) async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.restart_alt_rounded),
          title: const Text('Start today fresh?'),
          content: const Text(
            "This clears today's check marks. Your past days stay in Insights.",
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
    if (shouldReset != true || !context.mounted) {
      return;
    }
    if (state.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    state.resetToday();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text("Today's checklist is fresh again")),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return CustomScrollView(
      slivers: <Widget>[
        const SliverAppBar.large(title: Text('Settings')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 36),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              const _SectionLabel('Preferences'),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: _SettingsIcon(
                        icon: Icons.contrast_rounded,
                        color: scheme.primary,
                      ),
                      title: const Text('Appearance'),
                      subtitle: const Text(
                        'Follows your device light or dark setting',
                      ),
                      trailing: Text(
                        'System',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Divider(indent: 72, endIndent: 16),
                    SwitchListTile(
                      secondary: _SettingsIcon(
                        icon: Icons.vibration_rounded,
                        color: scheme.primary,
                      ),
                      title: const Text('Haptic feedback'),
                      subtitle: const Text(
                        'A gentle tap when you check off a habit',
                      ),
                      value: state.hapticsEnabled,
                      onChanged: (value) {
                        if (value) {
                          HapticFeedback.selectionClick();
                        }
                        state.setHapticsEnabled(value);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionLabel('Today'),
              Card(
                child: ListTile(
                  leading: _SettingsIcon(
                    icon: Icons.restart_alt_rounded,
                    color: scheme.primary,
                  ),
                  title: const Text("Reset today's checklist"),
                  subtitle: Text(
                    '${state.completedToday} of ${state.habits.length} habits checked',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _confirmReset(context),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: state.completedToday == 0
                    ? null
                    : () => _confirmReset(context),
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text("Reset today's checklist"),
              ),
              const SizedBox(height: 24),
              const _SectionLabel('About'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          Icons.checklist_rounded,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Load 46-1',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'A calm daily checklist for small, repeatable habits. Version 1.0.0.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
