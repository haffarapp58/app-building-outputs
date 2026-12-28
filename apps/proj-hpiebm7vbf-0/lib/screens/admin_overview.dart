import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'admin_activity.dart';
import 'admin_widgets.dart';

class AdminOverviewPage extends StatelessWidget {
  final AppState state;
  final ValueChanged<int> onOpenSection;

  const AdminOverviewPage({
    super.key,
    required this.state,
    required this.onOpenSection,
  });

  @override
  Widget build(BuildContext context) {
    final AdminStats? stats = state.adminStats;
    if (stats == null) return const SizedBox.shrink();
    final List<MoneyRequest> pending = state.adminRequests
        .where((request) => request.status == RequestStatus.pending)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final List<AdminActivity> activity = state.adminActivity;
    final int pendingTotal = stats.pendingTotal;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminPageHeader(
                title: 'نظرة عامة',
                subtitle: 'ملخص أداء المحفظة، الطلبات التي تحتاج إلى إجراء، وحالة التكامل والنسخ الاحتياطي.',
                trailing: StatusPill(
                  label: 'بيانات مباشرة',
                  tone: PillTone.success,
                  icon: Icons.sensors_rounded,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _StatsGrid(stats: stats),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AdminSectionTitle(
                  title: 'بانتظار الإجراء',
                  subtitle: pendingTotal == 0
                      ? 'لا توجد طلبات معلقة حالياً.'
                      : '$pendingTotal طلب معلق بإجمالي ${formatSdg(stats.pendingDepositAmount + stats.pendingWithdrawalAmount)} SDG.',
                  actionLabel: 'كل الطلبات',
                  onAction: () => onOpenSection(2),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: pending.isEmpty
                    ? const InfoBanner(
                        tone: PillTone.success,
                        icon: Icons.task_alt_rounded,
                        title: 'كل الطلبات تمت معالجتها',
                        message: 'لا توجد طلبات إيداع أو سحب بانتظار المراجعة الآن. ستظهر الطلبات الجديدة هنا فور وصولها.',
                      )
                    : Column(
                        children: [
                          for (final MoneyRequest request in pending.take(4)) ...[
                            _PendingRequestCard(
                              request: request,
                              onTap: () => onOpenSection(2),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: AdminSectionTitle(
                  title: 'التكامل والنسخ الاحتياطي',
                  subtitle: 'إعدادات الربط مع الخادم وبوابة الدفع، وتصدير نسخة من البيانات.',
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _IntegrationCard(state: state),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AdminSectionTitle(
                  title: 'آخر نشاط إداري',
                  actionLabel: 'سجل النشاط',
                  onAction: () => onOpenSection(4),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: activity.isEmpty
                    ? const EmptyState(
                        icon: Icons.history_rounded,
                        title: 'سجل النشاط فارغ',
                        message: 'ستظهر هنا كل إجراءات الإدارة: الاعتمادات، الرفض، تعديل الأرصدة، والعضويات.',
                      )
                    : Column(
                        children: [
                          for (int i = 0; i < activity.take(5).length; i++)
                            AdminActivityTile(
                              activity: activity[i],
                              isLast: i == activity.take(5).length - 1,
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final AdminStats stats;

  const _StatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final int blocked = stats.frozenUsers + stats.restrictedUsers;
    final List<Widget> cards = [
      _StatCard(
        label: 'إجمالي المستخدمين',
        value: '${stats.totalUsers}',
        caption: '${stats.activeUsers} نشط • ${stats.frozenUsers} مجمد • ${stats.restrictedUsers} مقيّد',
        icon: Icons.group_outlined,
        tone: PillTone.info,
      ),
      _StatCard(
        label: 'إجمالي الأرصدة',
        value: formatSdg(stats.totalBalance),
        caption: 'SDG لدى جميع المستخدمين',
        icon: Icons.account_balance_wallet_outlined,
        tone: PillTone.gold,
      ),
      _StatCard(
        label: 'طلبات معلقة',
        value: '${stats.pendingTotal}',
        caption: '${stats.pendingDeposits} إيداع • ${stats.pendingWithdrawals} سحب',
        icon: Icons.pending_actions_rounded,
        tone: stats.pendingTotal > 0 ? PillTone.warning : PillTone.neutral,
      ),
      _StatCard(
        label: 'حجم التحويلات',
        value: formatSdg(stats.transferVolume),
        caption: '${stats.transferCount} تحويل • SDG',
        icon: Icons.swap_horiz_rounded,
        tone: PillTone.success,
      ),
      _StatCard(
        label: 'أعضاء VIP',
        value: '${stats.vipUsers}',
        caption: 'من أصل ${stats.totalUsers} مستخدم',
        icon: Icons.workspace_premium_rounded,
        tone: PillTone.gold,
      ),
      _StatCard(
        label: 'إيداعات معتمدة',
        value: '${stats.approvedDeposits}',
        caption: '${formatSdg(stats.approvedDepositVolume)} SDG',
        icon: Icons.verified_outlined,
        tone: PillTone.success,
      ),
      _StatCard(
        label: 'عمليات اليوم',
        value: '${stats.todayTransactions}',
        caption: 'عملية مسجلة اليوم',
        icon: Icons.today_outlined,
        tone: PillTone.info,
      ),
      _StatCard(
        label: 'حسابات مجمدة أو مقيدة',
        value: '$blocked',
        caption: '${stats.frozenUsers} مجمد • ${stats.restrictedUsers} مقيّد',
        icon: Icons.lock_outline_rounded,
        tone: blocked > 0 ? PillTone.error : PillTone.neutral,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int columns = width >= 980 ? 4 : (width >= 680 ? 3 : 2);
        const double gap = 10;
        final double cardWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final Widget card in cards)
              SizedBox(width: cardWidth, child: card),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final PillTone tone;

  const _StatCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = toneColors(context, tone);
    final ColorScheme scheme = context.colors;
    return SodaCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colors.foreground, size: 20),
              ),
              const Spacer(),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: colors.foreground.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: context.texts.headlineSmall?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                height: 1.15,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.texts.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.texts.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingRequestCard extends StatelessWidget {
  final MoneyRequest request;
  final VoidCallback onTap;

  const _PendingRequestCard({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool isDeposit = request.type == MoneyRequestType.deposit;
    final Color bg = isDeposit ? context.infoContainer : context.goldContainer;
    final Color fg = isDeposit ? context.onInfoContainer : context.onGoldContainer;
    return SodaCard(
      padding: const EdgeInsets.all(13),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)),
                child: Icon(
                  isDeposit ? Icons.south_west_rounded : Icons.north_east_rounded,
                  color: fg,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'طلب ${isDeposit ? 'إيداع' : 'سحب'} • ${request.reference}',
                      style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${request.userName} • ${request.userAccount}',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${request.method} • ${formatDateTime(request.createdAt)}',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, color: scheme.onSurfaceVariant, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    '${formatSdg(request.amount)} SDG',
                    style: context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const StatusPill(
                label: 'بانتظار المراجعة',
                tone: PillTone.warning,
                icon: Icons.hourglass_top_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IntegrationCard extends StatefulWidget {
  final AppState state;

  const _IntegrationCard({required this.state});

  @override
  State<_IntegrationCard> createState() => _IntegrationCardState();
}

class _IntegrationCardState extends State<_IntegrationCard> {
  bool _backupBusy = false;

  Future<void> _copyBackup() async {
    if (_backupBusy) return;
    setState(() => _backupBusy = true);
    HapticFeedback.lightImpact();
    try {
      final String json = await widget.state.adminBackup();
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      final double kb = json.length / 1024;
      showSodaSnack(
        context,
        'تم نسخ النسخة الاحتياطية (${kb.toStringAsFixed(1)} كيلوبايت) إلى الحافظة',
      );
    } catch (_) {
      if (mounted) showSodaSnack(context, 'تعذر إنشاء النسخة الاحتياطية. حاول مرة أخرى.', error: true);
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _editApi() async {
    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ApiSettingsDialog(state: widget.state),
    );
    if (saved == true && mounted) {
      showSodaSnack(context, 'تم تحديث إعدادات التكامل بنجاح');
    }
  }

  void _toggleWebhook(bool value) {
    try {
      widget.state.updateApiSettings(baseUrl: widget.state.apiBaseUrl, webhook: value);
      HapticFeedback.selectionClick();
    } on ApiException catch (error) {
      if (mounted) showSodaSnack(context, error.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final AppState state = widget.state;
    final String webhookUrl = '${state.apiBaseUrl}/webhooks/payments';

    return SodaCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.link_rounded, color: scheme.onPrimaryContainer, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('رابط API الأساسي', style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        state.apiBaseUrl,
                        textDirection: TextDirection.ltr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'نسخ الرابط',
                onPressed: () => copyToClipboard(context, state.apiBaseUrl, message: 'تم نسخ رابط API'),
                icon: const Icon(Icons.copy_rounded, size: 19),
              ),
              IconButton(
                tooltip: 'تغيير الرابط',
                onPressed: _editApi,
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
            ],
          ),
          const Divider(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: state.webhookEnabled ? context.successContainer : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.webhook_rounded,
                  color: state.webhookEnabled ? context.onSuccessContainer : scheme.onSurfaceVariant,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Webhook بوابة الدفع', style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(
                      state.webhookEnabled
                          ? 'جاهز لاستقبال إشعارات الدفع على: $webhookUrl'
                          : 'معطّل حالياً. فعّله لتجهيز استقبال إشعارات بوابة الدفع.',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: state.webhookEnabled,
                onChanged: _toggleWebhook,
              ),
            ],
          ),
          const Divider(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.successContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.lock_outline_rounded, color: context.onSuccessContainer, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('اتصال HTTPS إلزامي', style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      'يُرفض حفظ أي رابط لا يبدأ بـ https أو لا يحتوي نطاقاً صحيحاً.',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const StatusPill(label: 'مفعّل', tone: PillTone.success, icon: Icons.verified_user_rounded),
            ],
          ),
          const Divider(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.goldContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.backup_outlined, color: context.onGoldContainer, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('نسخة احتياطية', style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(
                      'تصدير المستخدمين والمعاملات والطلبات والإشعارات وسجل النشاط بصيغة JSON.',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SecondaryButton(
            label: 'تصدير نسخة احتياطية (JSON)',
            icon: Icons.backup_outlined,
            loading: _backupBusy,
            onPressed: _copyBackup,
          ),
        ],
      ),
    );
  }
}

class _ApiSettingsDialog extends StatefulWidget {
  final AppState state;

  const _ApiSettingsDialog({required this.state});

  @override
  State<_ApiSettingsDialog> createState() => _ApiSettingsDialogState();
}

class _ApiSettingsDialogState extends State<_ApiSettingsDialog> {
  late final TextEditingController _url;
  late bool _webhook;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _url = TextEditingController(text: widget.state.apiBaseUrl);
    _webhook = widget.state.webhookEnabled;
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  void _save() {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      widget.state.updateApiSettings(baseUrl: _url.text, webhook: _webhook);
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      setState(() {
        _busy = false;
        _error = error.message;
      });
    } catch (_) {
      setState(() {
        _busy = false;
        _error = 'تعذر حفظ الإعدادات. تحقق من الرابط وحاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return AlertDialog(
      title: const Text('إعدادات التكامل'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'حدّد عنوان الخادم الذي يتصل به التطبيق، وجهّز استقبال إشعارات بوابة الدفع. الرابط يجب أن يكون آمناً (HTTPS).',
              style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.55),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _url,
              enabled: !_busy,
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'رابط API الأساسي',
                hintText: 'https://api.example.com/v1',
                prefixIcon: Icon(Icons.link_rounded),
                helperText: 'يبدأ بـ https فقط',
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _webhook,
              onChanged: _busy ? null : (value) => setState(() => _webhook = value),
              title: Text('Webhook بوابة الدفع', style: context.texts.titleSmall),
              subtitle: Text(
                'تجهيز نقطة استقبال إشعارات الدفع.',
                style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              InfoBanner(
                tone: PillTone.error,
                icon: Icons.error_outline_rounded,
                message: _error!,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: Text(_busy ? 'جارٍ الحفظ...' : 'حفظ الإعدادات'),
        ),
      ],
    );
  }
}
