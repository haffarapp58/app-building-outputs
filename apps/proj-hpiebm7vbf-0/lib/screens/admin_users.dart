import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'admin_widgets.dart';

enum _BalanceMode { credit, debit, reset }

extension on _BalanceMode {
  String get title {
    switch (this) {
      case _BalanceMode.credit:
        return 'شحن الرصيد';
      case _BalanceMode.debit:
        return 'سحب من الرصيد';
      case _BalanceMode.reset:
        return 'تصفير الرصيد';
    }
  }

  String get apiValue {
    switch (this) {
      case _BalanceMode.credit:
        return 'credit';
      case _BalanceMode.debit:
        return 'debit';
      case _BalanceMode.reset:
        return 'reset';
    }
  }

  String get buttonLabel {
    switch (this) {
      case _BalanceMode.credit:
        return 'تأكيد شحن الرصيد';
      case _BalanceMode.debit:
        return 'تأكيد سحب الرصيد';
      case _BalanceMode.reset:
        return 'تأكيد تصفير الرصيد';
    }
  }

  String successMessage(String name) {
    switch (this) {
      case _BalanceMode.credit:
        return 'تم شحن رصيد $name بنجاح';
      case _BalanceMode.debit:
        return 'تم سحب المبلغ من رصيد $name';
      case _BalanceMode.reset:
        return 'تم تصفير رصيد $name';
    }
  }
}

class AdminUsersPage extends StatefulWidget {
  final AppState state;

  const AdminUsersPage({super.key, required this.state});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
  }

  void _clearSearch() {
    _search.clear();
    HapticFeedback.selectionClick();
    setState(() => _query = '');
  }

  bool _matches(User user, String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (user.fullName.toLowerCase().contains(q)) return true;
    if (user.accountNumber.toLowerCase().contains(q)) return true;
    if (normalizeDigits(user.phone).toLowerCase().contains(q)) return true;
    final String digits = normalizeDigits(q).replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isNotEmpty) {
      if (normalizeDigits(user.accountNumber).contains(digits)) return true;
      final String phoneDigits =
          normalizeDigits(user.phone).replaceAll(RegExp(r'[^0-9]'), '');
      if (phoneDigits.contains(digits)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<User> allUsers = widget.state.adminUsers;
    final List<User> users =
        allUsers.where((user) => _matches(user, _query)).toList();
    final bool searching = _query.trim().isNotEmpty;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AdminPageHeader(
              title: 'المستخدمون',
              subtitle:
                  'ابحث بالاسم أو رقم الحساب أو الهاتف، ثم أدر الرصيد أو عضوية VIP أو حالة الحساب. كل إجراء يُسجّل ويُشعر المستخدم.',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _search,
                onChanged: _onQueryChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'ابحث بالاسم أو رقم الحساب أو الهاتف',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'مسح البحث',
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.group_outlined,
                      size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      searching
                          ? 'نتائج البحث: ${users.length} من ${allUsers.length} مستخدم'
                          : 'إجمالي المستخدمين: ${allUsers.length}',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: users.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: searching
                            ? EmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'لا توجد نتائج مطابقة',
                                message:
                                    'لم نجد مستخدماً يطابق "$_query". جرّب الاسم أو رقم الحساب أو رقم الهاتف، أو امسح البحث لعرض الكل.',
                                actionLabel: 'مسح البحث',
                                onAction: _clearSearch,
                              )
                            : const EmptyState(
                                icon: Icons.group_off_outlined,
                                title: 'لا يوجد مستخدمون',
                                message:
                                    'عندما يسجّل مستخدم جديد في SODA BANK سيظهر حسابه هنا.',
                              ),
                      ),
                    )
                  : ListView.builder(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      itemCount: users.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AdminUserCard(
                            user: users[index], state: widget.state),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminUserCard extends StatelessWidget {
  final User user;
  final AppState state;

  const _AdminUserCard({required this.user, required this.state});

  Future<void> _openBalanceSheet(
      BuildContext context, _BalanceMode mode) async {
    final bool? done = await showSodaSheet<bool>(
      context,
      builder: (_) => _BalanceSheet(state: state, user: user, mode: mode),
    );
    if (done == true && context.mounted) {
      HapticFeedback.mediumImpact();
      showSodaSnack(context, mode.successMessage(user.fullName));
    }
  }

  Future<void> _runConfirmed(
    BuildContext context,
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();
      if (!context.mounted) return;
      HapticFeedback.mediumImpact();
      showSodaSnack(context, successMessage);
    } on ApiException catch (error) {
      if (context.mounted) showSodaSnack(context, error.message, error: true);
    } catch (_) {
      if (context.mounted) {
        showSodaSnack(context, 'تعذر تنفيذ الإجراء. حاول مرة أخرى.',
            error: true);
      }
    }
  }

  void _toggleVip(BuildContext context) {
    final bool next = !user.isVip;
    showConfirmDialog(
      context,
      title: next ? 'تفعيل عضوية VIP' : 'إلغاء عضوية VIP',
      message: next
          ? 'ستحصل ${user.fullName} (${user.accountNumber}) على عضوية VIP وشعارها المميز وأولوية المعالجة. يمكن إلغاء العضوية لاحقاً.'
          : 'ستُلغى عضوية VIP عن ${user.fullName} (${user.accountNumber}) ويختفي الشعار المميز وأولوية المعالجة.',
      confirmLabel: next ? 'تفعيل VIP' : 'إلغاء VIP',
      destructive: !next,
      onConfirm: () => _runConfirmed(
        context,
        () => state.adminSetVip(accountNumber: user.accountNumber, isVip: next),
        next
            ? 'تم تفعيل عضوية VIP لـ ${user.fullName}'
            : 'تم إلغاء عضوية VIP عن ${user.fullName}',
      ),
    );
  }

  void _confirmStatus(BuildContext context, UserStatus next) {
    final bool activating = next == UserStatus.active;
    final String title = next == UserStatus.active
        ? 'تفعيل الحساب'
        : next == UserStatus.frozen
            ? 'تجميد الحساب'
            : 'تقييد الحساب';
    final String message;
    if (activating) {
      message =
          'سيُستعاد وصول ${user.fullName} (${user.accountNumber}) الكامل إلى تسجيل الدخول والعمليات المالية واستقبال التحويلات.';
    } else if (next == UserStatus.frozen) {
      message =
          'لن يتمكن ${user.fullName} (${user.accountNumber}) من تسجيل الدخول أو إجراء أو استقبال أي عملية مالية حتى إعادة تفعيل الحساب. الطلبات المعلقة تبقى محفوظة.';
    } else {
      message =
          'لن يتمكن ${user.fullName} (${user.accountNumber}) من إجراء أو استقبال أي عملية مالية حتى إعادة تفعيل الحساب، مع بقاء إمكانية تسجيل الدخول وتصفح المحفظة.';
    }
    final String confirmLabel = next == UserStatus.active
        ? 'تفعيل الحساب'
        : next == UserStatus.frozen
            ? 'تأكيد التجميد'
            : 'تأكيد التقييد';
    final String success = next == UserStatus.active
        ? 'تم تفعيل حساب ${user.fullName}'
        : next == UserStatus.frozen
            ? 'تم تجميد حساب ${user.fullName}'
            : 'تم تقييد حساب ${user.fullName}';
    showConfirmDialog(
      context,
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      destructive: !activating,
      onConfirm: () => _runConfirmed(
        context,
        () => state.adminSetStatus(
            accountNumber: user.accountNumber, status: next),
        success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final PillTone statusTone = user.status == UserStatus.active
        ? PillTone.success
        : user.status == UserStatus.frozen
            ? PillTone.error
            : PillTone.warning;
    final IconData statusIcon = user.status == UserStatus.active
        ? Icons.verified_user_outlined
        : user.status == UserStatus.frozen
            ? Icons.ac_unit_rounded
            : Icons.shield_outlined;

    return SodaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SodaAvatar(name: user.fullName, size: 46, gold: user.isVip),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: context.texts.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w800, height: 1.4),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.accountNumber,
                      textDirection: TextDirection.ltr,
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      user.phone,
                      textDirection: TextDirection.ltr,
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(
                  label: user.status.label, tone: statusTone, icon: statusIcon),
              if (user.isVip)
                const StatusPill(
                    label: 'عضو VIP',
                    tone: PillTone.gold,
                    icon: Icons.workspace_premium_rounded),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  'عضو منذ ${formatDate(user.createdAt)}',
                  style: context.texts.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.55)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: context.goldContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.account_balance_wallet_outlined,
                      size: 20, color: context.onGoldContainer),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الرصيد المتاح',
                        style: context.texts.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          '${formatSdg(user.balance)} SDG',
                          style: context.texts.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AdminActionButton(
                label: 'شحن الرصيد',
                icon: Icons.add_circle_outline_rounded,
                onPressed: () =>
                    _openBalanceSheet(context, _BalanceMode.credit),
              ),
              AdminActionButton(
                label: 'سحب من الرصيد',
                icon: Icons.remove_circle_outline_rounded,
                onPressed: () => _openBalanceSheet(context, _BalanceMode.debit),
              ),
              AdminActionButton(
                label: 'تصفير الرصيد',
                icon: Icons.restart_alt_rounded,
                destructive: true,
                onPressed: () => _openBalanceSheet(context, _BalanceMode.reset),
              ),
              AdminActionButton(
                label: user.isVip ? 'إلغاء VIP' : 'تفعيل VIP',
                icon: Icons.workspace_premium_outlined,
                onPressed: () => _toggleVip(context),
              ),
              _StatusMenuButton(
                status: user.status,
                onSelected: (next) => _confirmStatus(context, next),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusMenuButton extends StatelessWidget {
  final UserStatus status;
  final ValueChanged<UserStatus> onSelected;

  const _StatusMenuButton({required this.status, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final ToneColors colors = toneColors(context, _statusTone(status));
    return PopupMenuButton<UserStatus>(
      tooltip: 'تغيير حالة الحساب',
      position: PopupMenuPosition.under,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final UserStatus option in UserStatus.values)
          if (option != status)
            PopupMenuItem<UserStatus>(
              value: option,
              child: Row(
                children: [
                  Icon(_statusIcon(option),
                      size: 19,
                      color:
                          toneColors(context, _statusTone(option)).foreground),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _statusActionLabel(option),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 42),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: colors.background.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.foreground.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline_rounded,
                size: 17, color: colors.foreground),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'الحالة: ${status.label}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.texts.labelMedium?.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.expand_more_rounded, size: 19, color: colors.foreground),
          ],
        ),
      ),
    );
  }
}

PillTone _statusTone(UserStatus status) {
  switch (status) {
    case UserStatus.active:
      return PillTone.success;
    case UserStatus.frozen:
      return PillTone.error;
    case UserStatus.restricted:
      return PillTone.warning;
  }
}

IconData _statusIcon(UserStatus status) {
  switch (status) {
    case UserStatus.active:
      return Icons.check_circle_outline_rounded;
    case UserStatus.frozen:
      return Icons.ac_unit_rounded;
    case UserStatus.restricted:
      return Icons.shield_outlined;
  }
}

String _statusActionLabel(UserStatus status) {
  switch (status) {
    case UserStatus.active:
      return 'تفعيل الحساب';
    case UserStatus.frozen:
      return 'تجميد الحساب';
    case UserStatus.restricted:
      return 'تقييد الحساب';
  }
}

class _BalanceSheet extends StatefulWidget {
  final AppState state;
  final User user;
  final _BalanceMode mode;

  const _BalanceSheet({
    required this.state,
    required this.user,
    required this.mode,
  });

  @override
  State<_BalanceSheet> createState() => _BalanceSheetState();
}

class _BalanceSheetState extends State<_BalanceSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final _BalanceMode mode = widget.mode;
    int? amount;
    if (mode != _BalanceMode.reset) {
      amount = parseSdgInput(_amount.text);
      if (amount == null) return;
    }
    final String reason = _reason.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    HapticFeedback.selectionClick();
    try {
      await widget.state.adminAdjustBalance(
        accountNumber: widget.user.accountNumber,
        mode: mode.apiValue,
        amount: amount,
        reason: reason,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'تعذر تنفيذ العملية. حاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final _BalanceMode mode = widget.mode;
    final User user = widget.user;
    final bool destructive = mode == _BalanceMode.reset;
    final PillTone tone = mode == _BalanceMode.credit
        ? PillTone.success
        : mode == _BalanceMode.debit
            ? PillTone.warning
            : PillTone.error;
    final IconData icon = mode == _BalanceMode.credit
        ? Icons.add_circle_outline_rounded
        : mode == _BalanceMode.debit
            ? Icons.remove_circle_outline_rounded
            : Icons.restart_alt_rounded;
    final String message;
    if (mode == _BalanceMode.credit) {
      message =
          'سيُضاف المبلغ فوراً إلى رصيد ${user.fullName} وتُنشأ عملية "شحن رصيد" في السجل مع إشعار للمستخدم.';
    } else if (mode == _BalanceMode.debit) {
      message =
          'سيُخصم المبلغ من رصيد ${user.fullName} إن كان كافياً، وتُنشأ عملية "سحب من الرصيد" في السجل مع إشعار للمستخدم. الرصيد المتاح ${formatSdg(user.balance)} SDG.';
    } else {
      message =
          'سيصبح رصيد ${user.fullName} صفراً بدلاً من ${formatSdg(user.balance)} SDG، وتُنشأ عملية "تصفير الرصيد" في السجل. لا يمكن التراجع عن هذا الإجراء.';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: toneColors(context, tone).background,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon,
                    color: toneColors(context, tone).foreground, size: 22),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode.title,
                      style: context.texts.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user.fullName} • ${user.accountNumber}',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InfoBanner(tone: tone, icon: icon, message: message),
                    const SizedBox(height: 12),
                    if (mode == _BalanceMode.reset) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: scheme.outlineVariant
                                  .withValues(alpha: 0.55)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.account_balance_wallet_outlined,
                                size: 20, color: scheme.onSurfaceVariant),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'الرصيد الحالي',
                                style: context.texts.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${formatSdg(user.balance)} SDG',
                              style: context.texts.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      TextFormField(
                        controller: _amount,
                        enabled: !_busy,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9),
                        ],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                        validator: (raw) {
                          final int? value = parseSdgInput(raw ?? '');
                          if (value == null) {
                            return 'أدخل مبلغاً صحيحاً أكبر من صفر.';
                          }
                          if (mode == _BalanceMode.debit &&
                              value > user.balance) {
                            return 'المبلغ أكبر من الرصيد المتاح (${formatSdg(user.balance)} SDG).';
                          }
                          return null;
                        },
                        decoration: const InputDecoration(
                          labelText: 'المبلغ',
                          hintText: '0',
                          prefixIcon: Icon(Icons.payments_outlined),
                          suffixText: 'SDG',
                          helperText:
                              'أرقام صحيحة فقط، بحد أقصى 999,999,999 SDG.',
                          errorMaxLines: 2,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _reason,
                      enabled: !_busy,
                      autofocus: mode == _BalanceMode.reset,
                      minLines: 2,
                      maxLines: 3,
                      maxLength: 160,
                      textInputAction: TextInputAction.newline,
                      onChanged: (_) {
                        if (_error != null) setState(() => _error = null);
                      },
                      validator: (value) {
                        if ((value ?? '').trim().length < 3) {
                          return 'اكتب سبباً واضحاً للإجراء (3 أحرف على الأقل).';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: 'سبب الإجراء',
                        hintText: mode == _BalanceMode.credit
                            ? 'مثال: إيداع نقدي في الفرع'
                            : mode == _BalanceMode.debit
                                ? 'مثال: تصحيح خصم مكرر'
                                : 'مثال: إعادة تهيئة الحساب التجريبي',
                        helperText:
                            'يُسجّل السبب في سجل النشاط ويظهر للمستخدم.',
                        helperMaxLines: 2,
                        errorMaxLines: 2,
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 4),
                      InfoBanner(
                        tone: PillTone.error,
                        icon: Icons.error_outline_rounded,
                        message: _error!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: mode.buttonLabel,
            loadingLabel: 'جارٍ تنفيذ العملية...',
            icon: icon,
            loading: _busy,
            backgroundColor: destructive ? scheme.error : null,
            foregroundColor: destructive ? scheme.onError : null,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
