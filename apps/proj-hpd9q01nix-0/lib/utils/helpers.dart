import 'package:flutter/material.dart';

String normalizeArabic(String input) {
  String text = input.trim().toLowerCase();
  text = text.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
  text = text.replaceAll(RegExp('[أإآٱ]'), 'ا');
  text = text.replaceAll('ى', 'ي');
  text = text.replaceAll('ة', 'ه');
  text = text.replaceAll('ؤ', 'و');
  text = text.replaceAll('ئ', 'ي');
  return text;
}

bool arabicContains(String source, String query) {
  final String q = normalizeArabic(query);
  if (q.isEmpty) return true;
  return normalizeArabic(source).contains(q);
}

void showAppSnack(BuildContext context, String message, {IconData? icon}) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(milliseconds: 2200),
      content: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 20),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

Future<T?> showDetentSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext context, ScrollController controller)
      builder,
  double initialSize = 0.62,
  double minSize = 0.42,
  double maxSize = 0.92,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.58),
    builder: (BuildContext sheetContext) {
      final ThemeData theme = Theme.of(sheetContext);
      final double keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: initialSize,
          minChildSize: minSize,
          maxChildSize: maxSize,
          snap: true,
          snapSizes: <double>[initialSize, maxSize],
          builder: (BuildContext context, ScrollController scrollController) {
            return Material(
              color: theme.colorScheme.surfaceContainerHigh,
              elevation: 16,
              shadowColor: Colors.black,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 10),
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(child: builder(context, scrollController)),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleLarge),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
