import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'admin_widgets.dart';

class AdminActivityPage extends StatelessWidget {
  final AppState state;

  const AdminActivityPage({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final List<AdminActivity> activity = state.adminActivity;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminPageHeader(
              title: 'سجل النشاط',
              subtitle: 'تسلسل زمني لكل ما يحدث في النظام: الاعتمادات، الرفض، تعديل الأرصدة، وعضويات VIP.',
              trailing: activity.isEmpty
                  ? null
                  : StatusPill(
                      label: '${activity.length} إجراء',
                      tone: PillTone.neutral,
                      icon: Icons.history_rounded,
                    ),
            ),
            Expanded(
              child: activity.isEmpty
                  ? const Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(16),
                        child: EmptyState(
                          icon: Icons.history_rounded,
                          title: 'سجل النشاط فارغ',
                          message: 'ستظهر هنا كل إجراءات الإدارة: الاعتمادات، الرفض، تعديل الأرصدة، والعضويات.',
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                      itemCount: activity.length,
                      itemBuilder: (context, index) => AdminActivityTile(
                        activity: activity[index],
                        isLast: index == activity.length - 1,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminActivityTile extends StatelessWidget {
  final AdminActivity activity;
  final bool isLast;

  const AdminActivityTile({
    super.key,
    required this.activity,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final _ActivityStyle style = _styleFor(context, activity.action);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: style.colors.background,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: style.colors.foreground.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Icon(style.icon, size: 16, color: style.colors.foreground),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: SodaCard(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            activity.action,
                            style: context.texts.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            formatTime(activity.createdAt),
                            style: context.texts.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'المستهدف: ${activity.target}',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.details,
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.55,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Icon(Icons.admin_panel_settings_outlined, size: 14, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${activity.actor} • ${formatDate(activity.createdAt)}',
                            style: context.texts.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityStyle {
  final ToneColors colors;
  final IconData icon;

  const _ActivityStyle(this.colors, this.icon);
}

_ActivityStyle _styleFor(BuildContext context, String action) {
  if (action.contains('رفض')) {
    return _ActivityStyle(
      ToneColors(context.colors.errorContainer, context.colors.onErrorContainer),
      Icons.cancel_outlined,
    );
  }
  if (action.contains('اعتماد')) {
    return _ActivityStyle(
      ToneColors(context.successContainer, context.onSuccessContainer),
      Icons.verified_outlined,
    );
  }
  if (action.contains('VIP')) {
    return _ActivityStyle(
      ToneColors(context.goldContainer, context.onGoldContainer),
      Icons.workspace_premium_rounded,
    );
  }
  if (action.contains('تجميد') || action.contains('تقييد')) {
    return _ActivityStyle(
      ToneColors(context.warningContainer, context.onWarningContainer),
      Icons.lock_outline_rounded,
    );
  }
  if (action.contains('تفعيل حساب')) {
    return _ActivityStyle(
      ToneColors(context.successContainer, context.onSuccessContainer),
      Icons.lock_open_rounded,
    );
  }
  if (action.contains('رصيد')) {
    return _ActivityStyle(
      ToneColors(context.infoContainer, context.onInfoContainer),
      Icons.tune_rounded,
    );
  }
  if (action.contains('تهيئة')) {
    return _ActivityStyle(
      ToneColors(context.colors.surfaceContainerHighest, context.colors.onSurfaceVariant),
      Icons.settings_suggest_outlined,
    );
  }
  return _ActivityStyle(
    ToneColors(context.infoContainer, context.onInfoContainer),
    Icons.admin_panel_settings_outlined,
  );
}
