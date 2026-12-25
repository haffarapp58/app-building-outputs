import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'fireworks_controller.dart';
import 'ui_parts.dart';

class ColorsScreen extends StatelessWidget {
  const ColorsScreen({
    super.key,
    required this.controller,
    required this.onLaunchColor,
  });

  final FireworksController controller;
  final ValueChanged<int> onLaunchColor;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final FireworkColor selected = controller.selectedColor;
        return Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: <Widget>[
                  Text(
                    'اختر لون المفرقعة',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'اختر اللون الذي يناسب مزاجك، ثم شاهد كيف يضيء السماء.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SelectedColorCard(entry: selected),
                  const SizedBox(height: 24),
                  Text(
                    'كل الألوان',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: kFireworkColors.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 86,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final FireworkColor entry = kFireworkColors[index];
                      final bool isSelected = !controller.randomColors &&
                          controller.selectedColorIndex == index;
                      return _ColorTile(
                        entry: entry,
                        selected: isSelected,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          controller.selectColor(index);
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.4),
                      ),
                    ),
                    child: SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      secondary: Icon(
                        Icons.shuffle,
                        color: controller.randomColors
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                      title: Text(
                        'ألوان عشوائية',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text('لون مختلف لكل مفرقعة'),
                      value: controller.randomColors,
                      onChanged: (bool value) {
                        HapticFeedback.selectionClick();
                        controller.setRandomColors(value);
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  onLaunchColor(controller.selectedColorIndex);
                },
                icon: const Icon(Icons.auto_awesome),
                label: const Text('أطلق بهذا اللون'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SelectedColorCard extends StatelessWidget {
  const _SelectedColorCard({required this.entry});

  final FireworkColor entry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: Color(0xFF0A0E24),
              shape: BoxShape.circle,
            ),
            child: CustomPaint(painter: _BurstGlyphPainter(color: entry.color)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'اللون المختار',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.name,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: ColorDot(color: entry.color, size: 14),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'اضغط على أي لون لتجربته في السماء',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({
    required this.entry,
    required this.selected,
    required this.onTap,
  });

  final FireworkColor entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'لون ${entry.name}',
      child: Material(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected
                ? scheme.primary
                : scheme.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 36,
                  height: 36,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: entry.color,
                          shape: BoxShape.circle,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: entry.color.withValues(alpha: 0.35),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        Positioned(
                          left: -4,
                          bottom: -4,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: scheme.primaryContainer,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              Icons.check,
                              size: 13,
                              color: scheme.onPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BurstGlyphPainter extends CustomPainter {
  const _BurstGlyphPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double maxR = math.min(size.width, size.height) / 2;
    final Color light = Color.lerp(color, Colors.white, 0.55) ?? Colors.white;

    canvas.drawCircle(
      center,
      maxR * 0.9,
      Paint()
        ..color = color.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );

    final Paint rayPaint = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final double angle = i * math.pi / 6 + 0.26;
      final Offset dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * (maxR * 0.22),
        center + dir * (maxR * 0.6),
        rayPaint,
      );
      final Offset dot = center + dir * (maxR * 0.8);
      if (i.isEven) {
        canvas.drawCircle(
          dot,
          7.5,
          Paint()
            ..color = color.withValues(alpha: 0.22)
            ..blendMode = BlendMode.plus,
        );
      }
      canvas.drawCircle(
        dot,
        i.isEven ? 3.2 : 2.3,
        Paint()..color = i.isEven ? light : color,
      );
    }

    for (int i = 0; i < 6; i++) {
      final double angle = i * math.pi / 3 - 0.1;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * (maxR * 0.38),
        2.2,
        Paint()..color = light.withValues(alpha: 0.95),
      );
    }

    canvas.drawCircle(
      center,
      maxR * 0.16,
      Paint()..color = color.withValues(alpha: 0.9),
    );
    canvas.drawCircle(center, maxR * 0.075, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _BurstGlyphPainter oldDelegate) =>
      oldDelegate.color != color;
}
