import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/lens_state.dart';

class FollowPill extends StatelessWidget {
  const FollowPill({
    super.key,
    required this.creatorId,
    this.onImage = false,
  });

  final String creatorId;
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final LensState state = LensScope.of(context);
    if (creatorId == state.currentUserIdValue) {
      return const SizedBox.shrink();
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool following = state.isFollowing(creatorId);

    final Color background = following
        ? (onImage
            ? Colors.black.withValues(alpha: 0.42)
            : scheme.surfaceContainerHighest)
        : scheme.primary;
    final Color foreground = following
        ? (onImage ? const Color(0xFFFFF8F2) : scheme.onSurface)
        : scheme.onPrimary;

    return Semantics(
      button: true,
      toggled: following,
      label: following
          ? 'إلغاء متابعة ${state.creatorById(creatorId).name}'
          : 'متابعة ${state.creatorById(creatorId).name}',
      child: TextButton.icon(
        onPressed: () {
          HapticFeedback.selectionClick();
          state.toggleFollow(creatorId);
        },
        icon: Icon(
          following ? Icons.check_rounded : Icons.add_rounded,
          size: 16,
        ),
        label: Text(following ? 'أتابعه' : 'متابعة'),
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          tapTargetSize: MaterialTapTargetSize.padded,
          backgroundColor: WidgetStatePropertyAll<Color>(background),
          foregroundColor: WidgetStatePropertyAll<Color>(foreground),
          overlayColor: WidgetStatePropertyAll<Color>(
            foreground.withValues(alpha: 0.08),
          ),
          shape: const WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder()),
          textStyle: const WidgetStatePropertyAll<TextStyle>(
            TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, height: 1.2),
          ),
          iconSize: const WidgetStatePropertyAll<double>(16),
        ),
      ),
    );
  }
}
