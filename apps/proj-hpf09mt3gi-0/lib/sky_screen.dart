import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'fireworks_controller.dart';
import 'fireworks_stage.dart';

class SkyScreen extends StatelessWidget {
  const SkyScreen({
    super.key,
    required this.controller,
    required this.stageKey,
  });

  final FireworksController controller;
  final GlobalKey<FireworksStageState> stageKey;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Column(
      children: <Widget>[
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: FireworksStage(key: stageKey, controller: controller),
          ),
        ),
        ListenableBuilder(
          listenable: controller,
          builder: (BuildContext context, Widget? _) {
            return Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: <Widget>[
                      Text(
                        'لون المفرقعة',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(
                        controller.randomColors
                            ? 'ألوان عشوائية'
                            : controller.selectedColor.name,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: <Widget>[
                      for (int i = 0; i < kFireworkColors.length; i++)
                        _SwatchButton(
                          entry: kFireworkColors[i],
                          selected: !controller.randomColors &&
                              controller.selectedColorIndex == i,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            controller.selectColor(i);
                          },
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Center(
                          child: FilterChip(
                            selected: controller.randomColors,
                            onSelected: (bool value) {
                              HapticFeedback.selectionClick();
                              controller.setRandomColors(value);
                            },
                            avatar: Icon(
                              Icons.shuffle,
                              size: 18,
                              color: controller.randomColors
                                  ? scheme.onSecondaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                            label: const Text('عشوائي'),
                            showCheckmark: false,
                            selectedColor: scheme.secondaryContainer,
                            backgroundColor: scheme.surfaceContainerHigh,
                            side: BorderSide.none,
                            labelStyle: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: controller.randomColors
                                  ? scheme.onSecondaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: FilledButton.icon(
            onPressed: () {
              HapticFeedback.mediumImpact();
              stageKey.currentState?.launchShow();
            },
            icon: const Icon(Icons.celebration),
            label: const Text('أطلق عرضاً'),
          ),
        ),
      ],
    );
  }
}

class _SwatchButton extends StatelessWidget {
  const _SwatchButton({
    required this.entry,
    required this.selected,
    required this.onTap,
  });

  final FireworkColor entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDarkSwatch =
        ThemeData.estimateBrightnessForColor(entry.color) == Brightness.dark;
    final Color onSwatch = isDarkSwatch ? Colors.white : const Color(0xFF1A1030);
    return Semantics(
      button: true,
      selected: selected,
      label: 'لون ${entry.name}',
      child: Tooltip(
        message: entry.name,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: entry.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? scheme.onSurface
                        : scheme.outlineVariant.withValues(alpha: 0.5),
                    width: selected ? 3 : 1,
                  ),
                  boxShadow: selected
                      ? <BoxShadow>[
                          BoxShadow(
                            color: entry.color.withValues(alpha: 0.45),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: selected
                    ? Icon(Icons.check, size: 22, color: onSwatch)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
