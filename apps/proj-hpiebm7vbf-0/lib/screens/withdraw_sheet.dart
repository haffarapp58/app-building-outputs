import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

Future<bool?> showWithdrawRequestSheet(BuildContext context, AppState state) async {
  final bool? result = await showSodaSheet<bool>(
    context,
    heightFactor: 0.92,
    builder: (_) => _WithdrawRequestSheet(state: state),
  );
  if (result == true && context.mounted) {
    showSodaSnack(context, 'تم إرسال طلب السحب وهو الآن قيد المراجعة');
  }
  return result;
}

class _WithdrawRequestSheet extends StatefulWidget {
  final AppState state;

  const _WithdrawRequestSheet({required this.state});

  @override
  State<_WithdrawRequestSheet> createState() => _WithdrawRequestSheetState();
}

class _WithdrawRequestSheetState extends State<_WithdrawRequestSheet> {
  static const List<String> _methods = ['بنكك', 'تحويل بنكي'];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _destination = TextEditingController();

  String _method = _methods.first;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _destination.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final int amount = parseSdgInput(_amount.text)!;
    final User? user = widget.state.user;
    if (user == null || amount > user.balance) {
      setState(() => _error = 'المبلغ المطلوب أكبر من رصيدك المتاح.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    HapticFeedback.lightImpact();
    try {
      await widget.state.requestWithdrawal(
        amount: amount,
        method: _method,
        destination: _destination.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر إرسال الطلب. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final User? user = widget.state.user;
    final int balance = user?.balance ?? 0;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.goldContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.north_east_rounded, color: context.onGoldContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('طلب سحب', style: context.texts.titleLarge),
                      const SizedBox(height: 2),
                      Text(
                        'اسحب من محفظتك إلى حسابك البنكي أو محفظتك في بنكك.',
                        style: context.texts.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.account_balance_wallet_outlined, size: 19, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'الرصيد المتاح للسحب',
                      style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  Text(
                    '${formatSdg(balance)} SDG',
                    style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(9),
              ],
              decoration: const InputDecoration(
                labelText: 'مبلغ السحب',
                hintText: '0',
                prefixIcon: Icon(Icons.payments_outlined),
                suffixText: 'SDG',
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              validator: (value) {
                final int? amount = parseSdgInput(value ?? '');
                if (amount == null) return 'أدخل مبلغاً صحيحاً أكبر من صفر.';
                if (amount > balance) return 'المبلغ أكبر من رصيدك المتاح.';
                return null;
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final int preset in [5000, 10000, 25000])
                  if (preset <= balance)
                    ActionChip(
                      label: Text(formatSdg(preset)),
                      onPressed: _busy ? null : () => setState(() => _amount.text = '$preset'),
                    ),
                if (balance > 0)
                  ActionChip(
                    avatar: const Icon(Icons.all_inclusive_rounded, size: 16),
                    label: const Text('كامل الرصيد'),
                    onPressed: _busy ? null : () => setState(() => _amount.text = '$balance'),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text('طريقة السحب', style: context.texts.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final String method in _methods)
                  ChoiceChip(
                    label: Text(method),
                    selected: _method == method,
                    onSelected: _busy ? null : (_) => setState(() => _method = method),
                    labelStyle: TextStyle(
                      color: _method == method ? scheme.onSecondaryContainer : scheme.onSurface,
                      fontWeight: _method == method ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _destination,
              enabled: !_busy,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'حساب أو محفظة المستفيد',
                hintText: 'مثال: 0912345678 أو رقم الحساب البنكي',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
              validator: (value) {
                if ((value ?? '').trim().length < 4) {
                  return 'أدخل حساب أو محفظة المستفيد.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            const InfoBanner(
              tone: PillTone.info,
              icon: Icons.shield_outlined,
              title: 'لن يُخصم المبلغ الآن',
              message: 'يبقى رصيدك كما هو حتى تتحقق الإدارة من بيانات المستفيد وتوافق على الطلب، وعندها فقط يُخصم المبلغ.',
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              InfoBanner(
                tone: PillTone.error,
                icon: Icons.error_outline_rounded,
                message: _error!,
              ),
            ],
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'إرسال طلب السحب',
              loadingLabel: 'جارٍ إرسال الطلب...',
              icon: Icons.send_rounded,
              loading: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
