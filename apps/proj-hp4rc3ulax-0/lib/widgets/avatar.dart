import 'package:flutter/material.dart';

import '../models/lens_models.dart';
import '../theme/lens_theme.dart';

class LensAvatar extends StatelessWidget {
  const LensAvatar({
    super.key,
    required this.creator,
    this.size = 44,
    this.showRing = false,
    this.ringColor,
    this.addBadge = false,
  });

  final Creator creator;
  final double size;
  final bool showRing;
  final Color? ringColor;
  final bool addBadge;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double innerSize = showRing ? size - 8 : size;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          if (showRing)
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: ringColor ?? scheme.primary,
                  width: 2.4,
                ),
              ),
            ),
          Container(
            width: innerSize,
            height: innerSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: creator.palette,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: ExcludeSemantics(
              child: Text(
                creator.emoji,
                style: TextStyle(fontSize: innerSize * 0.44, height: 1),
              ),
            ),
          ),
          if (addBadge)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: size * 0.4,
                height: size * 0.4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary,
                  border: Border.all(color: scheme.surface, width: 2.5),
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: size * 0.25,
                  color: scheme.onPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LensMark extends StatelessWidget {
  const LensMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final LensColors lens = context.lensColors;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'LensFlow',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.34),
          gradient: LinearGradient(
            colors: <Color>[scheme.primary, lens.lime],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: size * 0.62,
            height: size * 0.62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF120E0D).withValues(alpha: 0.9),
              border: Border.all(
                color: const Color(0xFFFFF8F2).withValues(alpha: 0.85),
                width: 1.8,
              ),
            ),
            child: Icon(
              Icons.camera_rounded,
              size: size * 0.34,
              color: const Color(0xFFFFF8F2),
            ),
          ),
        ),
      ),
    );
  }
}
