import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'admin_widgets.dart';

class AdminRequestsPage extends StatefulWidget {
  final AppState state;

  const AdminRequestsPage({super.key, required this.state});

  @override
  State<AdminRequestsPage> createState() => _AdminRequestsPageState();
}

class _AdminRequestsPageState extends State<AdminRequestsPage> {
  int _tab = 0;

  List<MoneyRequest> _sortedFor(MoneyRequestType type) {
    final List<MoneyRequest> list = widget.state.adminRequests
        .where((request) => request.type == type)
        .toList();
    list.sort((a, b) {
      final int aRank = a.status == RequestStatus.pending ? 0 : 1;
      final int bRank = b.status == RequestStatus.pending ? 0 : 1;
      if (aRank != bRank) return aRank.compareTo(bRank);
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  Future<void> _approve(MoneyRequest request) async {
    final bool? done = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ApproveRequestDialog(state: widget.state, request: request),
    );
    if (done == true && mounted) {
      HapticFeedback.mediumImpact();
      showSodaSnack(context, 'تم اعتماد طلب ${request.type.label} وإشعار المستخدم');
    }
  }

  Future<void> _reject(MoneyRequest request) async {
    final bool? done = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _RejectRequestDialog(state: widget.state, request: request),
    );
    if (done == true && mounted) {
      HapticFeedback.mediumImpact();
      showSodaSnack(context, 'تم رفض طلب ${request.type.label} وإشعار المستخدم بالسبب');
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<MoneyRequest> deposits = _sortedFor(MoneyRequestType.deposit);
    final List<MoneyRequest> withdrawals = _sortedFor(MoneyRequestType.withdrawal);
    final List<MoneyRequest> visible = _tab == 0 ? deposits : withdrawals;
    final bool isDeposit = _tab == 0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AdminPageHeader(
              title: 'الطلبات',
              subtitle: 'راجع طلبات الإيداع والسحب، تحقق من الأموال وبيانات المستفيد، ثم اعتمد أو ارفض مع توثيق السبب.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _RequestTabChip(
                    label: 'الإيداعات (${deposits.length})',
                    icon: Icons.south_west_rounded,
                    selected: _tab == 0,
                    onSelected: () => setState(() => _tab = 0),
                  ),
                  _RequestTabChip(
                    label: 'السحوبات (${withdrawals.length})',
                    icon: Icons.north_east_rounded,
                    selected: _tab == 1,
                    onSelected: () => setState(() => _tab = 1),
                  ),
                ],
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: isDeposit ? 'لا توجد طلبات إيداع' : 'لا توجد طلبات سحب',
                          message: isDeposit
                              ? 'عندما يرسل مستخدم طلب إيداع جديد سيظهر هنا للمراجعة والاعتماد.'
                              : 'عندما يرسل مستخدم طلب سحب جديد سيظهر هنا للتحقق من بيانات المستفيد.',
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final MoneyRequest request = visible[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _AdminRequestCard(
                            request: request,
                            onApprove: request.status == RequestStatus.pending ? () => _approve(request) : null,
                            onReject: request.status == RequestStatus.pending ? () => _reject(request) : null,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestTabChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onSelected;

  const _RequestTabChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      selectedColor: scheme.primaryContainer,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide(
        color: selected
            ? scheme.primary.withValues(alpha: 0.4)
            : scheme.outlineVariant.withValues(alpha: 0.7),
      ),
      avatar: Icon(
        icon,
        size: 17,
        color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
      ),
      label: Text(
        label,
        style: context.texts.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    );
  }
}

class _AdminRequestCard extends StatelessWidget {
  final MoneyRequest request;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const _AdminRequestCard({
    required this.request,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool isDeposit = request.type == MoneyRequestType.deposit;
    final bool pending = request.status == RequestStatus.pending;
    final bool approved = request.status == RequestStatus.approved;
    final ToneColors typeColors = isDeposit
        ? ToneColors(context.infoContainer, context.onInfoContainer)
        : ToneColors(context.goldContainer, context.onGoldContainer);
    final PillTone statusTone = pending
        ? PillTone.warning
        : approved
            ? PillTone.success
            : PillTone.error;
    final IconData statusIcon = pending
        ? Icons.hourglass_top_rounded
        : approved
            ? Icons.verified_rounded
            : Icons.cancel_outlined;
    final String statusLabel = pending
        ? 'بانتظار المراجعة'
        : approved
            ? 'معتمد'
            : 'مرفوض';

    return SodaCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: typeColors.background,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  isDeposit ? Icons.south_west_rounded : Icons.north_east_rounded,
                  color: typeColors.foreground,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'طلب ${request.type.label} • ${request.reference}',
                      style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      request.userName,
                      style: context.texts.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      request.userAccount,
                      textDirection: TextDirection.ltr,
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    '${formatSdg(request.amount)} SDG',
                    style: context.texts.headlineSmall?.copyWith(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(label: statusLabel, tone: statusTone, icon: statusIcon),
            ],
          ),
          const Divider(height: 22),
          _DetailRow(label: 'الطريقة', value: request.method),
          _DetailRow(label: 'المرجع الخارجي', value: request.externalRef, ltr: true),
          _DetailRow(
            label: isDeposit ? 'إثبات الإيداع' : 'بيانات المستفيد',
            value: request.proof,
          ),
          _DetailRow(label: 'تاريخ الطلب', value: formatDateTime(request.createdAt)),
          if (pending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'رفض',
                    icon: Icons.close_rounded,
                    onPressed: onReject,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PrimaryButton(
                    label: 'اعتماد',
                    icon: Icons.check_rounded,
                    onPressed: onApprove,
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 12),
            _DecisionBox(request: request),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool ltr;

  const _DetailRow({required this.label, required this.value, this.ltr = false});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: context.texts.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? 'غير محدد' : value,
              textDirection: ltr ? TextDirection.ltr : null,
              textAlign: ltr ? TextAlign.right : null,
              style: context.texts.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DecisionBox extends StatelessWidget {
  final MoneyRequest request;

  const _DecisionBox({required this.request});

  @override
  Widget build(BuildContext context) {
    final bool approved = request.status == RequestStatus.approved;
    final ToneColors colors = approved
        ? ToneColors(context.successContainer, context.onSuccessContainer)
        : ToneColors(context.colors.errorContainer, context.colors.onErrorContainer);
    final DateTime when = request.decidedAt ?? request.createdAt;
    final String reason = (request.decisionReason ?? '').trim();
    final String headline;
    final String message;
    if (approved) {
      headline = 'قرار الاعتماد';
      final String verification = request.verifiedFunds
          ? 'تم اعتماد الطلب بعد التحقق من وصول الأموال'
          : 'تم اعتماد الطلب';
      message = reason.isEmpty ? '$verification.' : '$verification • $reason';
    } else {
      headline = 'قرار الرفض';
      message = reason.isEmpty
          ? 'تم رفض الطلب. لم يُضف أو يُخصم أي مبلغ.'
          : 'تم رفض الطلب. السبب: $reason';
    }

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: colors.background.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.foreground.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              approved ? Icons.verified_rounded : Icons.block_rounded,
              size: 19,
              color: colors.foreground,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: context.texts.labelMedium?.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: context.texts.bodySmall?.copyWith(
                    color: colors.foreground,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'بواسطة الإدارة • ${formatDateTime(when)}',
                  style: context.texts.labelSmall?.copyWith(
                    color: colors.foreground.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                    fontSize: 10.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestSummary extends StatelessWidget {
  final MoneyRequest request;

  const _RequestSummary({required this.request});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '${request.type.label} • ${request.reference}',
                  style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${formatSdg(request.amount)} SDG',
                style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${request.userName} • ${request.userAccount}',
            style: context.texts.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApproveRequestDialog extends StatefulWidget {
  final AppState state;
  final MoneyRequest request;

  const _ApproveRequestDialog({required this.state, required this.request});

  @override
  State<_ApproveRequestDialog> createState() => _ApproveRequestDialogState();
}

class _ApproveRequestDialogState extends State<_ApproveRequestDialog> {
  bool _verified = false;
  bool _busy = false;
  String? _error;

  Future<void> _confirm() async {
    if (!_verified || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final MoneyRequest request = widget.request;
    try {
      if (request.type == MoneyRequestType.deposit) {
        await widget.state.adminDecideDeposit(
          requestId: request.id,
          approve: true,
          verifiedFunds: true,
          note: 'تم التحقق من وصول الأموال',
        );
      } else {
        await widget.state.adminDecideWithdrawal(
          requestId: request.id,
          approve: true,
          verifiedFunds: true,
          note: 'تم التحقق من بيانات المستفيد',
        );
      }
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
        _error = 'تعذر اعتماد الطلب. حاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final MoneyRequest request = widget.request;
    final bool isDeposit = request.type == MoneyRequestType.deposit;
    final String proof = request.proof.trim();
    final String message = isDeposit
        ? 'افتح كشف الحساب وتأكد أن مبلغ ${formatSdg(request.amount)} SDG وصل فعلاً إلى حساب المنصة بالمرجع ${request.externalRef}. الاعتماد يضيف المبلغ لرصيد المستخدم ولا يمكن التراجع عنه.'
        : 'تأكد من صحة بيانات المستفيد${proof.isEmpty ? '' : ': $proof'}. الاعتماد يخصم ${formatSdg(request.amount)} SDG من رصيد المستخدم ولا يمكن التراجع عنه.';

    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text('اعتماد طلب ${request.type.label}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _RequestSummary(request: request),
              const SizedBox(height: 12),
              InfoBanner(
                tone: PillTone.warning,
                icon: isDeposit ? Icons.fact_check_outlined : Icons.verified_user_outlined,
                title: isDeposit ? 'تحقق من وصول الأموال' : 'تحقق من بيانات المستفيد',
                message: message,
              ),
              const SizedBox(height: 10),
              CheckboxListTile.adaptive(
                value: _verified,
                onChanged: _busy ? null : (value) => setState(() => _verified = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  isDeposit
                      ? 'تحققت من وصول الأموال إلى حساب المنصة'
                      : 'تحققت من بيانات المستفيد وأوافق على الخصم',
                  style: context.texts.labelLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.45),
                ),
                subtitle: Text(
                  'إلزامي قبل الاعتماد',
                  style: context.texts.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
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
            onPressed: _verified && !_busy ? _confirm : null,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Text('تأكيد الاعتماد'),
          ),
        ],
      ),
    );
  }
}

class _RejectRequestDialog extends StatefulWidget {
  final AppState state;
  final MoneyRequest request;

  const _RejectRequestDialog({required this.state, required this.request});

  @override
  State<_RejectRequestDialog> createState() => _RejectRequestDialogState();
}

class _RejectRequestDialogState extends State<_RejectRequestDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final String note = _reason.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    final MoneyRequest request = widget.request;
    try {
      if (request.type == MoneyRequestType.deposit) {
        await widget.state.adminDecideDeposit(
          requestId: request.id,
          approve: false,
          verifiedFunds: false,
          note: note,
        );
      } else {
        await widget.state.adminDecideWithdrawal(
          requestId: request.id,
          approve: false,
          verifiedFunds: false,
          note: note,
        );
      }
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
        _error = 'تعذر رفض الطلب. حاول مرة أخرى.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final MoneyRequest request = widget.request;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text('رفض طلب ${request.type.label}'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _RequestSummary(request: request),
                const SizedBox(height: 12),
                const InfoBanner(
                  tone: PillTone.error,
                  icon: Icons.block_rounded,
                  message: 'لن يُضاف أو يُخصم أي مبلغ. سيظهر سبب الرفض للمستخدم في الطلب والإشعار، ولا يمكن التراجع عن القرار.',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _reason,
                  enabled: !_busy,
                  autofocus: true,
                  minLines: 3,
                  maxLines: 4,
                  maxLength: 240,
                  textInputAction: TextInputAction.newline,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  validator: (value) {
                    final String text = (value ?? '').trim();
                    if (text.length < 3) {
                      return 'اكتب سبب الرفض بوضوح (3 أحرف على الأقل).';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'سبب الرفض',
                    hintText: 'مثال: لم يصل المبلغ إلى حساب المنصة',
                    helperText: 'سيظهر هذا السبب للمستخدم.',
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
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: _busy ? null : _confirm,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Text('تأكيد الرفض'),
          ),
        ],
      ),
    );
  }
}
