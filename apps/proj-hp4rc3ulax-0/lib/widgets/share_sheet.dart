import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lens_models.dart';
import '../state/lens_state.dart';
import '../theme/lens_theme.dart';
import 'avatar.dart';

Future<void> showShareSheet(BuildContext context, String momentTitle) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    builder: (BuildContext sheetContext) {
      final LensState state = LensScope.read(sheetContext);
      final ColorScheme scheme = Theme.of(sheetContext).colorScheme;
      final TextTheme text = Theme.of(sheetContext).textTheme;
      final List<Creator> contacts = state.creators
          .where((Creator creator) => creator.id != state.currentUserIdValue)
          .take(4)
          .toList();

      return Material(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(LensTokens.r28),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('شارك اللحظة', style: text.headlineSmall),
                          const SizedBox(height: 3),
                          Text(
                            'أرسل «$momentTitle» إلى صديق داخل LensFlow',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: const Text('إلغاء'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 14,
                  children: contacts.map((Creator creator) {
                    return Semantics(
                      button: true,
                      label: 'أرسل اللحظة إلى ${creator.name}',
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () {
                            final ScaffoldMessengerState messenger =
                                ScaffoldMessenger.of(sheetContext);
                            final NavigatorState navigator =
                                Navigator.of(sheetContext);
                            HapticFeedback.lightImpact();
                            navigator.pop();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  'تمت المشاركة مع ${creator.name.split(' ').first}',
                                ),
                              ),
                            );
                          },
                          child: SizedBox(
                            width: 74,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  LensAvatar(
                                    creator: creator,
                                    size: 58,
                                    showRing: true,
                                    ringColor: scheme.outlineVariant,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    creator.name.split(' ').first,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.labelMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'إرسال',
                                    style: text.labelSmall?.copyWith(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  'تبقى المشاركة داخل مساحة LensFlow، دون روابط خارجية.',
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
