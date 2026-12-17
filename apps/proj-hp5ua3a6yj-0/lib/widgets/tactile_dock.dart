import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/motion.dart';

class _DockDestination {
  const _DockDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

const _destinations = [
  _DockDestination(
    label: 'الرئيسية',
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
  ),
  _DockDestination(
    label: 'محفوظات',
    icon: Icons.bookmarks_outlined,
    activeIcon: Icons.bookmarks_rounded,
  ),
  _DockDestination(
    label: 'ملفي',
    icon: Icons.person_outline_rounded,
    activeIcon: Icons.person_rounded,
  ),
];

class TactileDock extends StatelessWidget {
  const TactileDock({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onShare,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final duration = reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    final alignments = [1.0, 1 / 3, -1.0];
    final x = alignments[index.clamp(0, 2)];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: p.line),
        boxShadow: [
          BoxShadow(
            color: p.shadow.withValues(alpha: 0.16),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: 58,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slot = constraints.maxWidth / 4;
              return Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedAlign(
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    alignment: Alignment(x, 0),
                    child: SizedBox(
                      width: slot,
                      height: constraints.maxHeight,
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.primarySoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _DockButton(
                          destination: _destinations[0],
                          selected: index == 0,
                          onTap: () => _handleSelect(0),
                        ),
                      ),
                      Expanded(
                        child: _DockButton(
                          destination: _destinations[1],
                          selected: index == 1,
                          onTap: () => _handleSelect(1),
                        ),
                      ),
                      Expanded(child: _DockShareButton(onTap: onShare)),
                      Expanded(
                        child: _DockButton(
                          destination: _destinations[2],
                          selected: index == 2,
                          onTap: () => _handleSelect(2),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _handleSelect(int target) {
    if (index == target) {
      onSelect(target);
      return;
    }
    HapticFeedback.selectionClick();
    onSelect(target);
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _DockDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final foreground = selected ? p.primary : p.inkMuted;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 23,
                color: foreground,
              ),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: t.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 11.5,
                    height: 1.2,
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

class _DockShareButton extends StatelessWidget {
  const _DockShareButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(18);

    return Padding(
      padding: const EdgeInsets.all(3),
      child: Tooltip(
        message: 'شارك كوداً أو مشاركة جديدة',
        child: Semantics(
          button: true,
          label: 'شارك كوداً أو مشاركة جديدة',
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.accent,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: p.accent.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onTap();
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_rounded, size: 22, color: p.onAccent),
                    const SizedBox(height: 1),
                    Text(
                      'شارك',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: t.labelSmall?.copyWith(
                        color: p.onAccent,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
