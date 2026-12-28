import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'receipt_screen.dart';

class TransferScreen extends StatefulWidget {
  final AppState state;

  const TransferScreen({super.key, required this.state});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _account = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();

  int _step = 1;
  int _amountValue = 0;
  Recipient? _recipient;
  bool _lookingUp = false;
  bool _submitting = false;
  String? _lookupError;
  String? _confirmError;

  @override
  void dispose() {
    _account.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _handleAccountChanged(String value) {
    if (_recipient != null || _lookupError != null) {
      setState(() {
        _recipient = null;
        _lookupError = null;
      });
    }
  }

  Future<void> _lookup() async {
    FocusScope.of(context).unfocus();
    final User? user = widget.state.user;
    if (user == null) return;
    final String account = normalizeDigits(_account.text).trim();
    if (!RegExp(r'^\d{7,8}$').hasMatch(account)) {
      setState(() {
        _recipient = null;
        _lookupError = 'رقم الحساب يجب أن يتكون من 7 أو 8 أرقام.';
      });
      return;
    }
    if (account == user.accountNumber) {
      setState(() {
        _recipient = null;
        _lookupError = 'لا يمكنك التحويل إلى حسابك الشخصي.';
      });
      return;
    }
    setState(() {
      _lookingUp = true;
      _recipient = null;
      _lookupError = null;
    });
    HapticFeedback.selectionClick();
    try {
      final Recipient recipient = await widget.state.lookupRecipient(account);
      if (!mounted) return;
      setState(() {
        _recipient = recipient;
        _account.text = recipient.accountNumber;
      });
      HapticFeedback.lightImpact();
    } on ApiException catch (error) {
      if (mounted) setState(() => _lookupError = error.message);
    } catch (_) {
      if (mounted) setState(() => _lookupError = 'تعذر التحقق من الحساب. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  void _continueToConfirm() {
    FocusScope.of(context).unfocus();
    if (_recipient == null) {
      setState(() => _lookupError = 'تحقق من رقم الحساب أولاً لعرض اسم المستلم.');
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final int? amount = parseSdgInput(_amount.text);
    if (amount == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _amountValue = amount;
      _confirmError = null;
      _step = 2;
    });
  }

  Future<void> _confirm() async {
    final Recipient? recipient = _recipient;
    if (recipient == null || _submitting) return;
    setState(() {
      _submitting = true;
      _confirmError = null;
    });
    HapticFeedback.mediumImpact();
    try {
      final WalletTransaction tx = await widget.state.transfer(
        toAccount: recipient.accountNumber,
        amount: _amountValue,
        note: _note.text.trim(),
      );
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ReceiptScreen(state: widget.state, tx: tx, justCompleted: true),
        ),
      );
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _confirmError = error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _confirmError = 'تعذر تنفيذ التحويل. حاول مرة أخرى.';
        });
      }
    }
  }

  void _handleBack() {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    if (_step == 2) {
      setState(() {
        _step = 1;
        _confirmError = null;
      });
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = widget.state.user;
    if (user == null) return const SizedBox.shrink();
    final bool blocked = user.status != UserStatus.active;
    final bool zeroBalance = user.balance <= 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'رجوع',
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('تحويل الأموال'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TransferSteps(step: _step),
                  const SizedBox(height: 18),
                  if (blocked) ...[
                    InfoBanner(
                      tone: PillTone.warning,
                      icon: Icons.lock_outline_rounded,
                      title: 'التحويلات متوقفة مؤقتاً',
                      message: user.status == UserStatus.frozen
                          ? 'حسابك مجمد حالياً. تواصل مع خدمة العملاء لتفعيل العمليات المالية.'
                          : 'حسابك مقيّد حالياً. لا يمكن إجراء تحويلات حتى مراجعة الإدارة.',
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_step == 1)
                    _buildStepOne(context, user, blocked: blocked, zeroBalance: zeroBalance)
                  else
                    _buildStepTwo(context, user, _recipient!),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepOne(
    BuildContext context,
    User user, {
    required bool blocked,
    required bool zeroBalance,
  }) {
    final ColorScheme scheme = context.colors;
    final bool enabled = !blocked;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
            ),
            child: Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined, size: 20, color: scheme.onSurfaceVariant),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الرصيد المتاح للتحويل',
                        style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${formatSdg(user.balance)} SDG',
                        style: context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    user.accountNumber,
                    style: context.texts.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (zeroBalance && !blocked) ...[
            const SizedBox(height: 12),
            const InfoBanner(
              tone: PillTone.warning,
              icon: Icons.info_outline_rounded,
              message: 'رصيدك الحالي غير كافٍ لتنفيذ تحويل. يمكنك طلب إيداع أولاً أو استلام تحويل وارد.',
            ),
          ],
          const SizedBox(height: 14),
          SodaCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('بيانات المستلم', style: context.texts.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'أدخل رقم الحساب ثم اضغط تحقق لعرض اسم المستلم قبل إدخال المبلغ.',
                  style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _account,
                  enabled: enabled && !_lookingUp,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  onChanged: _handleAccountChanged,
                  onFieldSubmitted: (_) {
                    if (!_lookingUp && enabled) _lookup();
                  },
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(8),
                  ],
                  decoration: InputDecoration(
                    labelText: 'رقم حساب المستلم',
                    hintText: '7 أو 8 أرقام',
                    prefixIcon: const Icon(Icons.person_search_outlined),
                    suffixIcon: _recipient != null
                        ? Icon(Icons.check_circle_rounded, color: context.successColor)
                        : null,
                  ),
                  validator: (value) {
                    final String account = normalizeDigits(value ?? '').trim();
                    if (!RegExp(r'^\d{7,8}$').hasMatch(account)) {
                      return 'رقم الحساب يجب أن يتكون من 7 أو 8 أرقام.';
                    }
                    if (account == user.accountNumber) {
                      return 'لا يمكنك التحويل إلى حسابك الشخصي.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: _recipient == null ? 'التحقق من الحساب' : 'إعادة التحقق',
                  icon: Icons.verified_user_outlined,
                  loading: _lookingUp,
                  onPressed: enabled && !_lookingUp ? _lookup : null,
                ),
                if (_lookupError != null) ...[
                  const SizedBox(height: 12),
                  InfoBanner(
                    tone: PillTone.error,
                    icon: Icons.error_outline_rounded,
                    message: _lookupError!,
                  ),
                ],
                if (_recipient != null) ...[
                  const SizedBox(height: 14),
                  _RecipientPreview(recipient: _recipient!),
                ],
              ],
            ),
          ),
          if (_recipient != null) ...[
            const SizedBox(height: 14),
            SodaCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('تفاصيل التحويل', style: context.texts.titleMedium),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _amount,
                    enabled: enabled,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(9),
                    ],
                    decoration: InputDecoration(
                      labelText: 'المبلغ',
                      hintText: '0',
                      prefixIcon: const Icon(Icons.payments_outlined),
                      suffixText: 'SDG',
                      helperText: 'المتاح: ${formatSdg(user.balance)} SDG',
                    ),
                    validator: (value) {
                      final int? amount = parseSdgInput(value ?? '');
                      if (amount == null) return 'أدخل مبلغاً صحيحاً أكبر من صفر.';
                      if (amount > user.balance) return 'الرصيد غير كافٍ لهذا المبلغ.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final int preset in [1000, 5000, 10000, 25000])
                        if (preset <= user.balance)
                          ActionChip(
                            label: Text(formatSdg(preset)),
                            onPressed: enabled ? () => setState(() => _amount.text = '$preset') : null,
                          ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _note,
                    enabled: enabled,
                    textInputAction: TextInputAction.done,
                    maxLength: 60,
                    onFieldSubmitted: (_) => _continueToConfirm(),
                    decoration: const InputDecoration(
                      labelText: 'ملاحظة (اختياري)',
                      hintText: 'مثال: سداد قيمة الطلب',
                      prefixIcon: Icon(Icons.notes_rounded),
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          const InfoBanner(
            tone: PillTone.info,
            icon: Icons.bolt_rounded,
            title: 'تحويل فوري وبدون رسوم',
            message: 'يُخصم المبلغ ويُضاف إلى حساب المستلم في عملية واحدة. راجع رقم الحساب واسم المستلم بعناية.',
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'متابعة للمراجعة',
            icon: Icons.arrow_forward_rounded,
            onPressed: enabled && _recipient != null ? _continueToConfirm : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStepTwo(BuildContext context, User user, Recipient recipient) {
    final ColorScheme scheme = context.colors;
    final String note = _note.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SodaCard(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: context.infoContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.swap_horiz_rounded, color: context.onInfoContainer, size: 27),
              ),
              const SizedBox(height: 12),
              Text(
                'أنت على وشك تحويل',
                style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatSdg(_amountValue),
                      style: context.texts.displaySmall?.copyWith(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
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
              const SizedBox(height: 10),
              const StatusPill(
                label: 'تحويل فوري',
                tone: PillTone.info,
                icon: Icons.bolt_rounded,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SodaCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _SummaryRow(
                label: 'من حساب',
                value: user.fullName,
                secondary: user.accountNumber,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 11),
                child: Divider(),
              ),
              _SummaryRow(
                label: 'إلى حساب',
                value: recipient.fullName,
                secondary: recipient.accountNumber,
                trailing: recipient.isVip
                    ? const StatusPill(label: 'VIP', tone: PillTone.gold, icon: Icons.workspace_premium_rounded)
                    : null,
              ),
              if (note.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 11),
                  child: Divider(),
                ),
                _SummaryRow(label: 'ملاحظة', value: note),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 11),
                child: Divider(),
              ),
              _SummaryRow(label: 'الرسوم', value: 'بدون رسوم'),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 11),
                child: Divider(),
              ),
              _SummaryRow(
                label: 'الإجمالي المخصوم',
                value: '${formatSdg(_amountValue)} SDG',
                emphasize: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const InfoBanner(
          tone: PillTone.warning,
          icon: Icons.warning_amber_rounded,
          title: 'راجع البيانات قبل التأكيد',
          message: 'بمجرد تأكيد التحويل سيُخصم المبلغ فوراً ويصل إلى المستلم. التحويلات المنفذة نهائية ولا تُعكس تلقائياً.',
        ),
        if (_confirmError != null) ...[
          const SizedBox(height: 12),
          InfoBanner(
            tone: PillTone.error,
            icon: Icons.error_outline_rounded,
            message: _confirmError!,
          ),
        ],
        const SizedBox(height: 18),
        PrimaryButton(
          label: 'تأكيد التحويل',
          loadingLabel: 'جارٍ تنفيذ التحويل...',
          icon: Icons.lock_rounded,
          loading: _submitting,
          onPressed: _confirm,
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: 'تعديل البيانات',
          icon: Icons.edit_outlined,
          onPressed: _submitting ? null : _handleBack,
        ),
      ],
    );
  }
}

class _TransferSteps extends StatelessWidget {
  final int step;

  const _TransferSteps({required this.step});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StepPill(
            number: '1',
            label: 'المستلم والمبلغ',
            active: step == 1,
            done: step > 1,
          ),
        ),
        Container(
          width: 20,
          height: 2,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          color: context.colors.outlineVariant,
        ),
        Expanded(
          child: _StepPill(
            number: '2',
            label: 'التأكيد',
            active: step == 2,
            done: false,
          ),
        ),
      ],
    );
  }
}

class _StepPill extends StatelessWidget {
  final String number;
  final String label;
  final bool active;
  final bool done;

  const _StepPill({
    required this.number,
    required this.label,
    required this.active,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool highlighted = active || done;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: active ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted
              ? scheme.primary.withValues(alpha: 0.35)
              : scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: highlighted ? scheme.primary : scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: done
                ? Icon(Icons.check_rounded, size: 15, color: scheme.onPrimary)
                : Text(
                    number,
                    style: context.texts.labelSmall?.copyWith(
                      color: highlighted ? scheme.onPrimary : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelMedium?.copyWith(
                color: active
                    ? scheme.onPrimaryContainer
                    : (done ? scheme.onSurface : scheme.onSurfaceVariant),
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipientPreview extends StatelessWidget {
  final Recipient recipient;

  const _RecipientPreview({required this.recipient});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.successColor.withValues(alpha: 0.32)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SodaAvatar(name: recipient.fullName, gold: recipient.isVip, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipient.fullName,
                  style: context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 3),
                Text(
                  'رقم الحساب: ${recipient.accountNumber}',
                  style: context.texts.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatusPill(
                      label: 'تم التحقق من المستلم',
                      tone: PillTone.success,
                      icon: Icons.verified_rounded,
                    ),
                    if (recipient.isVip)
                      const StatusPill(
                        label: 'VIP',
                        tone: PillTone.gold,
                        icon: Icons.workspace_premium_rounded,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final String? secondary;
  final Widget? trailing;
  final bool emphasize;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.secondary,
    this.trailing,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 98,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: emphasize
                    ? context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w900)
                    : context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (secondary != null) ...[
                const SizedBox(height: 2),
                Text(
                  secondary!,
                  style: context.texts.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}
