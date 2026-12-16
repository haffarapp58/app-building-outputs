import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MomentAction extends StatelessWidget {
  const MomentAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.toggled,
    this.activeIcon,
    this.activeColor,
    this.color,
    this.vertical = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final bool? toggled;
  final IconData? activeIcon;
  final Color? activeColor;
  final Color? color;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color idle = color ?? scheme.onSurfaceVariant;
    final Color foreground = active ? (activeColor ?? scheme.primary) : idle;
    final IconData glyph = active ? (activeIcon ?? icon) : icon;

    return Semantics(
      button: true,
      toggled: toggled,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: vertical
                ? Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(glyph, size: 24, color: foreground),
                        const SizedBox(height: 3),
                        Text(
                          label,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(glyph, size: 20, color: foreground),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
