import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'receipt_screen.dart';
import 'withdraw_sheet.dart';

class DepositScreen extends StatefulWidget {
  final AppState state;

  const DepositScreen({super.key, required this.state});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  static const List<String> _methods = ['بنكك', 'فوري', 'تحويل بنكي'];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _reference = TextEditingController();
  final TextEditingController _proof = TextEditingController();

  String _method = _methods.first;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _proof.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    HapticFeedback.lightImpact();
    try {
      final MoneyRequest request = await widget.state.requestDeposit(
        amount: parseSdgInput(_amount.text)!,
        method: _method,
        externalRef: _reference.text.trim(),
        proof: _proof.text.trim(),
      );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _amount.clear();
      _reference.clear();
      _proof.clear();
      _formKey.currentState?.reset();
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DepositStatusScreen(
            state: widget.state,
            requestId: request.id,
            justSubmitted: true,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر إرسال طلب الإيداع. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openStatus(MoneyRequest request) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DepositStatusScreen(state: widget.state, requestId: request.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final User? user = widget.state.user;
    if (user == null) return const SizedBox.shrink();
    final List<MoneyRequest> deposits = widget.state.depositRequests;
    final List<MoneyRequest> withdrawals = widget.state.withdrawalRequests;
    MoneyRequest? pendingDeposit;
    for (final MoneyRequest request in deposits) {
      if (request.status == RequestStatus.pending) {
        pendingDeposit = request;
        break;
      }
    }
    final bool blocked = user.status != UserStatus.active;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          floating: true,
          title: const Text('الإيداع والسحب'),
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (pendingDeposit != null) ...[
                      _PendingTracker(
                        request: pendingDeposit,
                        onTap: () => _openStatus(pendingDeposit!),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (blocked) ...[
                      InfoBanner(
                        tone: PillTone.warning,
                        icon: Icons.lock_outline_rounded,
                        title: 'طلبات الإيداع متوقفة مؤقتاً',
                        message: user.status == UserStatus.frozen
                            ? 'حسابك مجمد حالياً. تواصل مع خدمة العملاء.'
                            : 'حسابك مقيّد حالياً. لا يمكن إرسال طلبات إيداع أو سحب حتى مراجعة الإدارة.',
                      ),
                      const SizedBox(height: 14),
                    ],
                    SodaCard(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: context.successContainer,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(
                                    Icons.south_west_rounded,
                                    color: context.onSuccessContainer,
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('طلب إيداع جديد', style: context.texts.titleLarge?.copyWith(fontSize: 18)),
                                      const SizedBox(height: 2),
                                      Text(
                                        'أرسل تفاصيل التحويل وسنتحقق من وصول الأموال.',
                                        style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _amount,
                              enabled: !blocked && !_busy,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(9),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'مبلغ الإيداع',
                                hintText: '0',
                                prefixIcon: Icon(Icons.payments_outlined),
                                suffixText: 'SDG',
                              ),
                              onChanged: (_) {
                                if (_error != null) setState(() => _error = null);
                              },
                              validator: (value) {
                                if (parseSdgInput(value ?? '') == null) {
                                  return 'أدخل مبلغاً صحيحاً أكبر من صفر.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Text('طريقة الإيداع', style: context.texts.titleSmall),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final String method in _methods)
                                  ChoiceChip(
                                    label: Text(method),
                                    selected: _method == method,
                                    onSelected: blocked || _busy
                                        ? null
                                        : (_) => setState(() => _method = method),
                                    labelStyle: TextStyle(
                                      color: _method == method
                                          ? scheme.onSecondaryContainer
                                          : scheme.onSurface,
                                      fontWeight: _method == method ? FontWeight.w800 : FontWeight.w600,
                                      fontSize: 13.5,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _reference,
                              enabled: !blocked && !_busy,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [LengthLimitingTextInputFormatter(30)],
                              decoration: const InputDecoration(
                                labelText: 'رقم المرجع',
                                hintText: 'مثال: BK-884210',
                                prefixIcon: Icon(Icons.tag_rounded),
                              ),
                              validator: (value) {
                                if ((value ?? '').trim().length < 4) {
                                  return 'أدخل رقم مرجع صحيحاً (4 أحرف على الأقل).';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _proof,
                              enabled: !blocked && !_busy,
                              minLines: 2,
                              maxLines: 3,
                              maxLength: 160,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'إثبات التحويل',
                                hintText: 'رقم العملية البنكية أو رقم إيصال الدفع',
                                prefixIcon: Icon(Icons.receipt_outlined),
                                alignLabelWithHint: true,
                                counterText: '',
                              ),
                              validator: (value) {
                                if ((value ?? '').trim().length < 4) {
                                  return 'أدخل إثبات التحويل (رقم العملية أو الإيصال).';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            const InfoBanner(
                              tone: PillTone.warning,
                              icon: Icons.hourglass_top_rounded,
                              title: 'لا يُضاف المبلغ عند إرسال الطلب',
                              message: 'يبقى رصيدك كما هو حتى تتحقق الإدارة فعلياً من وصول الأموال إلى الحساب البنكي. الموافقة وحدها تضيف المبلغ إلى رصيدك، وستصلك النتيجة بإشعار.',
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              InfoBanner(
                                tone: PillTone.error,
                                icon: Icons.error_outline_rounded,
                                message: _error!,
                              ),
                            ],
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: 'إرسال طلب الإيداع',
                              loadingLabel: 'جارٍ إرسال الطلب...',
                              icon: Icons.send_rounded,
                              loading: _busy,
                              onPressed: blocked ? null : _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'طلبات الإيداع',
                      subtitle: 'تابع حالة كل طلب وتحقق من سبب أي قرار.',
                    ),
                    const SizedBox(height: 10),
                    if (deposits.isEmpty)
                      const EmptyState(
                        icon: Icons.add_card_outlined,
                        title: 'لا توجد طلبات إيداع بعد',
                        message: 'عند إرسال أول طلب إيداع ستظهر حالته هنا: قيد المراجعة، مقبول، أو مرفوض مع السبب.',
                      )
                    else
                      for (final MoneyRequest request in deposits) ...[
                        _RequestCard(
                          request: request,
                          onTap: () => _openStatus(request),
                        ),
                        const SizedBox(height: 8),
                      ],
                    const SizedBox(height: 14),
                    SectionHeader(
                      title: 'طلبات السحب',
                      subtitle: 'لا يُخصم المبلغ إلا بعد موافقة الإدارة.',
                      actionLabel: 'طلب سحب',
                      onAction: blocked ? null : () => showWithdrawRequestSheet(context, widget.state),
                    ),
                    const SizedBox(height: 10),
                    if (withdrawals.isEmpty)
                      const EmptyState(
                        icon: Icons.account_balance_outlined,
                        title: 'لا توجد طلبات سحب',
                        message: 'يمكنك طلب سحب المبلغ إلى حسابك البنكي أو محفظة بنكك، ويُخصم فقط بعد الموافقة.',
                      )
                    else
                      for (final MoneyRequest request in withdrawals) ...[
                        _RequestCard(request: request),
                        const SizedBox(height: 8),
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

class _PendingTracker extends StatelessWidget {
  final MoneyRequest request;
  final VoidCallback onTap;

  const _PendingTracker({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SodaCard(
      padding: const EdgeInsets.all(13),
      color: context.warningContainer,
      border: Border.all(color: context.onWarningContainer.withValues(alpha: 0.16)),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: context.onWarningContainer.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(Icons.hourglass_top_rounded, color: context.onWarningContainer, size: 21),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'طلب إيداع قيد المراجعة',
                  style: context.texts.titleSmall?.copyWith(
                    color: context.onWarningContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${request.reference} • ${formatSdg(request.amount)} SDG • ${formatDate(request.createdAt)}',
                  style: context.texts.bodySmall?.copyWith(
                    color: context.onWarningContainer.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'تتبع',
                style: context.texts.labelMedium?.copyWith(
                  color: context.onWarningContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.arrow_forward_rounded, size: 17, color: context.onWarningContainer),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final MoneyRequest request;
  final VoidCallback? onTap;

  const _RequestCard({required this.request, this.onTap});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool isDeposit = request.type == MoneyRequestType.deposit;
    final Color iconBg;
    final Color iconFg;
    final IconData icon;
    if (request.status == RequestStatus.rejected) {
      iconBg = scheme.errorContainer;
      iconFg = scheme.onErrorContainer;
      icon = Icons.close_rounded;
    } else if (request.status == RequestStatus.approved) {
      iconBg = context.successContainer;
      iconFg = context.onSuccessContainer;
      icon = Icons.check_rounded;
    } else {
      iconBg = context.warningContainer;
      iconFg = context.onWarningContainer;
      icon = Icons.hourglass_top_rounded;
    }
    final StatusPill pill = switch (request.status) {
      RequestStatus.pending => const StatusPill(
          label: 'قيد المراجعة',
          tone: PillTone.warning,
          icon: Icons.hourglass_top_rounded,
        ),
      RequestStatus.approved => const StatusPill(
          label: 'مقبول',
          tone: PillTone.success,
          icon: Icons.check_circle_outline_rounded,
        ),
      RequestStatus.rejected => const StatusPill(
          label: 'مرفوض',
          tone: PillTone.error,
          icon: Icons.cancel_outlined,
        ),
    };

    return SodaCard(
      padding: const EdgeInsets.all(14),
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
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconFg, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${isDeposit ? 'إيداع' : 'سحب'} • ${request.reference}',
                      style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${request.method} • ${formatDateTime(request.createdAt)}',
                      style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatSdg(request.amount)} SDG',
                  style: context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 8),
              pill,
            ],
          ),
          if (request.status == RequestStatus.rejected) ...[
            const SizedBox(height: 10),
            InfoBanner(
              tone: PillTone.error,
              icon: Icons.info_outline_rounded,
              title: 'سبب الرفض',
              message: request.decisionReason ?? 'لم يُذكر سبب الرفض.',
            ),
          ],
          if (onTap != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'عرض حالة الطلب',
                  style: context.texts.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 3),
                Icon(Icons.arrow_forward_rounded, size: 17, color: scheme.primary),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class DepositStatusScreen extends StatefulWidget {
  final AppState state;
  final String requestId;
  final bool justSubmitted;

  const DepositStatusScreen({
    super.key,
    required this.state,
    required this.requestId,
    this.justSubmitted = false,
  });

  @override
  State<DepositStatusScreen> createState() => _DepositStatusScreenState();
}

class _DepositStatusScreenState extends State<DepositStatusScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 380));
    widget.state.refresh();
    if (!mounted) return;
    setState(() => _refreshing = false);
    HapticFeedback.lightImpact();
  }

  void _openReceipt(WalletTransaction tx) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptScreen(state: widget.state, tx: tx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حالة طلب الإيداع')),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: widget.state,
          builder: (context, _) {
            MoneyRequest? request;
            for (final MoneyRequest item in widget.state.depositRequests) {
              if (item.id == widget.requestId) {
                request = item;
                break;
              }
            }
            if (request == null) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'الطلب غير موجود',
                  message: 'لم نتمكن من العثور على هذا الطلب. قد يكون الرابط قديماً أو غير صالح.',
                  actionLabel: 'العودة',
                  onAction: () => Navigator.of(context).maybePop(),
                ),
              );
            }
            return _buildContent(context, request);
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, MoneyRequest request) {
    final ColorScheme scheme = context.colors;
    final RequestStatus status = request.status;
    final Color heroBg;
    final Color heroFg;
    final IconData heroIcon;
    final String headline;
    final String subline;
    if (status == RequestStatus.approved) {
      heroBg = context.successContainer;
      heroFg = context.onSuccessContainer;
      heroIcon = Icons.verified_rounded;
      headline = 'تم قبول طلبك';
      subline = 'أُضيف المبلغ إلى رصيدك بعد تحقق الإدارة من وصول الأموال.';
    } else if (status == RequestStatus.rejected) {
      heroBg = scheme.errorContainer;
      heroFg = scheme.onErrorContainer;
      heroIcon = Icons.cancel_rounded;
      headline = 'تم رفض طلبك';
      subline = 'لم يُضف أي مبلغ إلى رصيدك. يمكنك مراجعة السبب أدناه.';
    } else {
      heroBg = context.warningContainer;
      heroFg = context.onWarningContainer;
      heroIcon = Icons.hourglass_top_rounded;
      headline = 'طلبك قيد المراجعة';
      subline = 'تتحقق الإدارة من وصول الأموال. لا يُضاف المبلغ قبل الموافقة.';
    }
    final StatusPill statusPill = switch (status) {
      RequestStatus.pending => const StatusPill(label: 'قيد المراجعة', tone: PillTone.warning, icon: Icons.hourglass_top_rounded),
      RequestStatus.approved => const StatusPill(label: 'مقبول', tone: PillTone.success, icon: Icons.check_circle_outline_rounded),
      RequestStatus.rejected => const StatusPill(label: 'مرفوض', tone: PillTone.error, icon: Icons.cancel_outlined),
    };
    final WalletTransaction? receiptTx =
        status == RequestStatus.approved ? widget.state.transactionForRequest(request.id) : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.justSubmitted && status == RequestStatus.pending) ...[
                const InfoBanner(
                  tone: PillTone.info,
                  icon: Icons.mark_email_read_outlined,
                  title: 'تم استلام طلبك',
                  message: 'احتفظ برقم الطلب. سنرسل لك إشعاراً فور صدور قرار الإدارة، ويمكنك تحديث الحالة من هنا في أي وقت.',
                ),
                const SizedBox(height: 14),
              ],
              SodaCard(
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(color: heroBg, shape: BoxShape.circle),
                      child: Icon(heroIcon, color: heroFg, size: 31),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      headline,
                      textAlign: TextAlign.center,
                      style: context.texts.titleLarge?.copyWith(fontSize: 21, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subline,
                      textAlign: TextAlign.center,
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatSdg(request.amount),
                            style: context.texts.displaySmall?.copyWith(fontSize: 34, fontWeight: FontWeight.w900, height: 1.1),
                          ),
                          const SizedBox(width: 7),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              'SDG',
                              style: context.texts.titleMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    statusPill,
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SodaCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('مراحل الطلب', style: context.texts.titleMedium),
                    const SizedBox(height: 14),
                    _TimelineStep(
                      title: 'تم إرسال الطلب',
                      subtitle: formatDateTime(request.createdAt),
                      state: _StepState.done,
                    ),
                    _TimelineStep(
                      title: status == RequestStatus.approved
                          ? 'تم التحقق من وصول الأموال'
                          : 'التحقق من وصول الأموال',
                      subtitle: switch (status) {
                        RequestStatus.pending => 'يراجع فريق الإدارة المرجع وإثبات التحويل.',
                        RequestStatus.approved => 'أكدت الإدارة وصول المبلغ إلى الحساب البنكي.',
                        RequestStatus.rejected => 'تمت مراجعة الطلب ولم يُعتمد الإيداع.',
                      },
                      state: switch (status) {
                        RequestStatus.pending => _StepState.active,
                        RequestStatus.approved => _StepState.done,
                        RequestStatus.rejected => _StepState.error,
                      },
                    ),
                    _TimelineStep(
                      title: status == RequestStatus.rejected
                          ? 'لم تتم إضافة أي مبلغ'
                          : 'إضافة المبلغ إلى الرصيد',
                      subtitle: switch (status) {
                        RequestStatus.pending => 'تُنفذ فقط بعد موافقة الإدارة، ولا تتكرر بأي حال.',
                        RequestStatus.approved => 'أُضيف ${formatSdg(request.amount)} SDG إلى رصيدك.',
                        RequestStatus.rejected => 'بقي رصيدك دون تغيير.',
                      },
                      state: switch (status) {
                        RequestStatus.pending => _StepState.upcoming,
                        RequestStatus.approved => _StepState.done,
                        RequestStatus.rejected => _StepState.error,
                      },
                      isLast: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SodaCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('تفاصيل الطلب', style: context.texts.titleMedium),
                    const SizedBox(height: 10),
                    _DetailRow(label: 'رقم الطلب', value: request.reference),
                    _DetailRow(label: 'المبلغ', value: '${formatSdg(request.amount)} SDG'),
                    _DetailRow(label: 'طريقة الإيداع', value: request.method),
                    _DetailRow(label: 'رقم المرجع', value: request.externalRef),
                    _DetailRow(label: 'إثبات التحويل', value: request.proof),
                    _DetailRow(label: 'تاريخ الطلب', value: formatDateTime(request.createdAt)),
                    if (request.decidedAt != null)
                      _DetailRow(label: 'تاريخ القرار', value: formatDateTime(request.decidedAt!)),
                  ],
                ),
              ),
              if (status == RequestStatus.rejected) ...[
                const SizedBox(height: 14),
                InfoBanner(
                  tone: PillTone.error,
                  icon: Icons.report_problem_outlined,
                  title: 'سبب الرفض',
                  message: request.decisionReason ?? 'لم يُذكر سبب الرفض. تواصل مع خدمة العملاء لمزيد من التوضيح.',
                ),
              ],
              if (status == RequestStatus.approved) ...[
                const SizedBox(height: 14),
                const InfoBanner(
                  tone: PillTone.success,
                  icon: Icons.check_circle_outline_rounded,
                  title: 'تمت إضافة المبلغ',
                  message: 'أُضيف مبلغ الإيداع إلى رصيدك بعد التحقق من وصول الأموال. يمكنك عرض الإيصال أو متابعة استخدام المحفظة.',
                ),
              ],
              if (status == RequestStatus.pending) ...[
                const SizedBox(height: 14),
                const InfoBanner(
                  tone: PillTone.info,
                  icon: Icons.support_agent_rounded,
                  title: 'ماذا يحدث الآن؟',
                  message: 'تتحقق الإدارة فعلياً من وصول الأموال إلى الحساب البنكي. لا يُضاف أي مبلغ قبل الموافقة، وسيصلك إشعار فور صدور القرار.',
                ),
              ],
              const SizedBox(height: 18),
              if (status == RequestStatus.pending)
                PrimaryButton(
                  label: 'تحديث الحالة',
                  loadingLabel: 'جارٍ التحقق من الحالة...',
                  icon: Icons.refresh_rounded,
                  loading: _refreshing,
                  onPressed: _refresh,
                ),
              if (status == RequestStatus.approved && receiptTx != null) ...[
                PrimaryButton(
                  label: 'عرض الإيصال',
                  icon: Icons.receipt_long_rounded,
                  onPressed: () => _openReceipt(receiptTx),
                ),
                const SizedBox(height: 10),
              ],
              SecondaryButton(
                label: status == RequestStatus.rejected ? 'العودة إلى الإيداع' : 'العودة',
                icon: Icons.arrow_back_rounded,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _StepState { done, active, upcoming, error }

class _TimelineStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final _StepState state;
  final bool isLast;

  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.state,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color circleBg;
    final Color circleFg;
    final IconData? icon;
    switch (state) {
      case _StepState.done:
        circleBg = context.successContainer;
        circleFg = context.onSuccessContainer;
        icon = Icons.check_rounded;
      case _StepState.active:
        circleBg = context.warningContainer;
        circleFg = context.onWarningContainer;
        icon = Icons.hourglass_top_rounded;
      case _StepState.upcoming:
        circleBg = scheme.surfaceContainerHighest;
        circleFg = scheme.onSurfaceVariant;
        icon = null;
      case _StepState.error:
        circleBg = scheme.errorContainer;
        circleFg = scheme.onErrorContainer;
        icon = Icons.close_rounded;
    }
    final Color lineColor = switch (state) {
      _StepState.done => context.successColor.withValues(alpha: 0.45),
      _StepState.error => scheme.error.withValues(alpha: 0.35),
      _ => scheme.outlineVariant,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(color: circleBg, shape: BoxShape.circle),
                  child: icon == null
                      ? Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(color: circleFg, shape: BoxShape.circle),
                          ),
                        )
                      : Icon(icon, size: 16, color: circleFg),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: lineColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.texts.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: state == _StepState.upcoming
                          ? scheme.onSurfaceVariant
                          : scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: context.texts.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: context.texts.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: context.texts.bodySmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
