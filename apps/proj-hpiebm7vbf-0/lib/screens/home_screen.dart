import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'receipt_screen.dart';
import 'transfer_screen.dart';
import 'withdraw_sheet.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  final User user;
  final ValueChanged<int> onOpenTab;

  const HomeScreen({
    super.key,
    required this.state,
    required this.user,
    required this.onOpenTab,
  });

  void _openTransfer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransferScreen(state: state),
      ),
    );
  }

  void _openReceipt(BuildContext context, WalletTransaction tx) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptScreen(state: state, tx: tx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<WalletTransaction> recent = state.transactions.take(4).toList();
    final int unread = state.unreadNotifications;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          floating: true,
          toolbarHeight: 64,
          titleSpacing: 16,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SodaLogo(size: 34),
              const SizedBox(width: 9),
              Text(
                'SODA BANK',
                style: context.texts.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.25,
                ),
              ),
            ],
          ),
          actions: [
            _NotificationBell(
              count: unread,
              onTap: () => showNotificationsSheet(context, state),
            ),
            const SizedBox(width: 12),
          ],
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'أهلاً، ${user.firstName}',
                                style: context.texts.headlineSmall?.copyWith(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                user.isVip
                                    ? 'عضو VIP • حسابك جاهز للعمليات'
                                    : 'مرحباً بك في محفظتك المصرفية',
                                style: context.texts.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          borderRadius: BorderRadius.circular(28),
                          onTap: () => onOpenTab(3),
                          child: SodaAvatar(
                            name: user.fullName,
                            size: 48,
                            gold: user.isVip,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _WalletCard(
                      user: user,
                      onCopyAccount: () => copyToClipboard(
                        context,
                        user.accountNumber,
                        message: 'تم نسخ رقم الحساب',
                      ),
                    ),
                    if (user.status != UserStatus.active) ...[
                      const SizedBox(height: 12),
                      InfoBanner(
                        tone: PillTone.warning,
                        icon: Icons.lock_clock_outlined,
                        title: user.status == UserStatus.frozen ? 'الحساب مجمد' : 'الحساب مقيّد',
                        message: user.status == UserStatus.frozen
                            ? 'لا يمكن إجراء عمليات مالية حالياً. يرجى التواصل مع خدمة العملاء.'
                            : 'يمكنك تصفح محفظتك وسجل عملياتك، لكن العمليات المالية متوقفة مؤقتاً حتى مراجعة الإدارة.',
                      ),
                    ],
                    const SizedBox(height: 16),
                    _QuickActions(
                      onTransfer: () => _openTransfer(context),
                      onDeposit: () => onOpenTab(2),
                      onWithdraw: () => showWithdrawRequestSheet(context, state),
                      onHistory: () => onOpenTab(1),
                    ),
                    const SizedBox(height: 14),
                    _MembershipBanner(isVip: user.isVip),
                    const SizedBox(height: 22),
                    SectionHeader(
                      title: 'آخر العمليات',
                      actionLabel: 'عرض الكل',
                      onAction: () => onOpenTab(1),
                    ),
                    const SizedBox(height: 10),
                    if (recent.isEmpty)
                      EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'لا توجد عمليات بعد',
                        message: 'ابدأ أول تحويل أو اطلب إيداعاً لتظهر عملياتك هنا.',
                        actionLabel: 'تحويل جديد',
                        onAction: () => _openTransfer(context),
                      )
                    else
                      SodaCard(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: Column(
                          children: [
                            for (int i = 0; i < recent.length; i++) ...[
                              TransactionTile(
                                tx: recent[i],
                                account: user.accountNumber,
                                onTap: () => _openReceipt(context, recent[i]),
                              ),
                              if (i < recent.length - 1)
                                Divider(
                                  height: 1,
                                  color: scheme.outlineVariant.withValues(alpha: 0.4),
                                ),
                            ],
                          ],
                        ),
                      ),
                    if (recent.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.touch_app_outlined, size: 15, color: scheme.onSurfaceVariant),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'اضغط على أي عملية لعرض الإيصال أو مشاركته',
                              style: context.texts.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationBell extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _NotificationBell({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'الإشعارات',
          onPressed: onTap,
          style: IconButton.styleFrom(
            backgroundColor: scheme.surfaceContainerHigh,
          ),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        if (count > 0)
          PositionedDirectional(
            top: 3,
            start: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 19, minHeight: 19),
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.error,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: scheme.surface, width: 1.5),
              ),
              child: Text(
                count > 9 ? '9+' : '$count',
                style: TextStyle(
                  color: scheme.onError,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _WalletCard extends StatelessWidget {
  final User user;
  final VoidCallback onCopyAccount;

  const _WalletCard({required this.user, required this.onCopyAccount});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF16457C), Color(0xFF0B274B), Color(0xFF07172E)],
          stops: [0.0, 0.55, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: SodaPalette.navy950.withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              top: -70,
              left: -50,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.055),
                ),
              ),
            ),
            Positioned(
              bottom: -90,
              right: -40,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: SodaPalette.goldLight.withValues(alpha: 0.10),
                ),
              ),
            ),
            Positioned(
              top: 46,
              left: 58,
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.07), width: 8),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: SodaPalette.goldLight.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: SodaPalette.goldLight.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Icon(
                          Icons.contactless_rounded,
                          size: 19,
                          color: SodaPalette.goldLight,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'SODA BANK',
                          style: context.texts.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (user.isVip)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF7D983), Color(0xFFD4A53A)],
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.workspace_premium_rounded,
                                size: 14,
                                color: SodaPalette.navy950,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'VIP',
                                style: context.texts.labelSmall?.copyWith(
                                  color: SodaPalette.navy950,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                          ),
                          child: Text(
                            'حساب موثّق',
                            style: context.texts.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'الرصيد المتاح',
                    style: context.texts.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.66),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatSdg(user.balance),
                          style: context.texts.displaySmall?.copyWith(
                            color: Colors.white,
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            height: 1.12,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Text(
                            'SDG',
                            style: context.texts.titleMedium?.copyWith(
                              color: SodaPalette.goldLight,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.white.withValues(alpha: 0.13)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'رقم الحساب',
                                style: context.texts.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.58),
                                  fontSize: 11.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.accountNumber,
                                style: context.texts.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.8,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'نسخ رقم الحساب',
                          onPressed: onCopyAccount,
                          style: IconButton.styleFrom(
                            minimumSize: const Size(44, 44),
                            backgroundColor: Colors.white.withValues(alpha: 0.10),
                            foregroundColor: SodaPalette.goldLight,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 19),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onTransfer;
  final VoidCallback onDeposit;
  final VoidCallback onWithdraw;
  final VoidCallback onHistory;

  const _QuickActions({
    required this.onTransfer,
    required this.onDeposit,
    required this.onWithdraw,
    required this.onHistory,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SodaCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _QuickAction(
              label: 'تحويل',
              icon: Icons.swap_horiz_rounded,
              background: scheme.primaryContainer,
              foreground: scheme.onPrimaryContainer,
              onTap: onTransfer,
            ),
          ),
          Expanded(
            child: _QuickAction(
              label: 'إيداع',
              icon: Icons.south_west_rounded,
              background: context.successContainer,
              foreground: context.onSuccessContainer,
              onTap: onDeposit,
            ),
          ),
          Expanded(
            child: _QuickAction(
              label: 'سحب',
              icon: Icons.north_east_rounded,
              background: context.goldContainer,
              foreground: context.onGoldContainer,
              onTap: onWithdraw,
            ),
          ),
          Expanded(
            child: _QuickAction(
              label: 'السجل',
              icon: Icons.receipt_long_outlined,
              background: scheme.surfaceContainerHighest,
              foreground: scheme.onSurfaceVariant,
              onTap: onHistory,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: foreground, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MembershipBanner extends StatelessWidget {
  final bool isVip;

  const _MembershipBanner({required this.isVip});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color bg = isVip ? context.goldContainer : scheme.surfaceContainerLow;
    final Color fg = isVip ? context.onGoldContainer : scheme.onSurface;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isVip
              ? context.goldColor.withValues(alpha: 0.35)
              : scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isVip
                  ? context.goldColor.withValues(alpha: 0.16)
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isVip ? Icons.workspace_premium_rounded : Icons.workspace_premium_outlined,
              color: isVip ? context.goldColor : scheme.onSurfaceVariant,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isVip ? 'عضوية VIP مفعّلة' : 'عضوية SODA العادية',
                  style: context.texts.titleSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isVip
                      ? 'أولوية في معالجة الطلبات وخدمة عملاء مخصصة.'
                      : 'تواصل مع خدمة العملاء للترقية والاستفادة من مزايا VIP.',
                  style: context.texts.bodySmall?.copyWith(
                    color: isVip
                        ? fg.withValues(alpha: 0.78)
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isVip) ...[
            const SizedBox(width: 8),
            const StatusPill(
              label: 'VIP',
              tone: PillTone.gold,
              icon: Icons.star_rounded,
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> showNotificationsSheet(BuildContext context, AppState state) async {
  final Set<String> unreadIds = state.notifications
      .where((notification) => !notification.read)
      .map((notification) => notification.id)
      .toSet();
  final Future<void> future = showSodaSheet<void>(
    context,
    heightFactor: 0.82,
    builder: (sheetContext) => _NotificationsSheet(
      state: state,
      unreadIds: unreadIds,
    ),
  );
  state.markNotificationsRead();
  await future;
}

class _NotificationsSheet extends StatelessWidget {
  final AppState state;
  final Set<String> unreadIds;

  const _NotificationsSheet({required this.state, required this.unreadIds});

  (IconData, Color, Color) _visual(BuildContext context, NotificationTone tone) {
    switch (tone) {
      case NotificationTone.success:
        return (
          Icons.check_circle_outline_rounded,
          context.successContainer,
          context.onSuccessContainer,
        );
      case NotificationTone.error:
        return (
          Icons.error_outline_rounded,
          context.colors.errorContainer,
          context.colors.onErrorContainer,
        );
      case NotificationTone.info:
        return (
          Icons.notifications_none_rounded,
          context.infoContainer,
          context.onInfoContainer,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<AppNotification> items = state.notifications;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 12, 10),
          child: Row(
            children: [
              Icon(Icons.notifications_active_outlined, color: scheme.primary, size: 23),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'الإشعارات',
                  style: context.texts.titleLarge?.copyWith(fontSize: 19),
                ),
              ),
              IconButton(
                tooltip: 'إغلاق',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: EmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'لا توجد إشعارات',
                    message: 'ستظهر هنا تحديثات طلبات الإيداع والسحب والتحويلات فور حدوثها.',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final AppNotification item = items[index];
                    final visual = _visual(context, item.tone);
                    final IconData icon = visual.$1;
                    final Color bg = visual.$2;
                    final Color fg = visual.$3;
                    final bool highlight = unreadIds.contains(item.id);
                    return Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: highlight ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: highlight
                              ? scheme.primary.withValues(alpha: 0.24)
                              : scheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                            child: Icon(icon, color: fg, size: 21),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title,
                                        style: context.texts.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    if (highlight) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 7,
                                        height: 7,
                                        margin: const EdgeInsets.only(top: 5),
                                        decoration: BoxDecoration(
                                          color: scheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.body,
                                  style: context.texts.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.55,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  formatDateTime(item.createdAt),
                                  style: context.texts.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
