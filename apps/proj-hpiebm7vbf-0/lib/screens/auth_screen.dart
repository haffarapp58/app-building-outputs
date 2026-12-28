import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class AuthScreen extends StatefulWidget {
  final AppState state;

  const AuthScreen({super.key, required this.state});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _identifier = TextEditingController(text: '1230000');
  final TextEditingController _loginPassword = TextEditingController(text: '123456');
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _regPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  late bool _register;
  bool _busy = false;
  bool _showLoginPassword = false;
  bool _showRegPassword = false;
  bool _showConfirmPassword = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _register = widget.state.authStartWithRegister;
  }

  @override
  void dispose() {
    _identifier.dispose();
    _loginPassword.dispose();
    _name.dispose();
    _phone.dispose();
    _regPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _switchMode(bool register) {
    if (_register == register || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _register = register;
      _error = null;
    });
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
      if (_register) {
        await widget.state.register(
          fullName: _name.text,
          phone: _phone.text,
          password: _regPassword.text,
        );
      } else {
        await widget.state.login(
          identifier: _identifier.text,
          password: _loginPassword.text,
        );
      }
      if (mounted) HapticFeedback.mediumImpact();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'تعذر إتمام العملية. تحقق من بياناتك وحاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 470),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'رجوع',
                            onPressed: _busy ? null : widget.state.backToOnboarding,
                            style: IconButton.styleFrom(
                              backgroundColor: scheme.surfaceContainerHigh,
                            ),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                            decoration: BoxDecoration(
                              color: context.successContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.lock_rounded, size: 14, color: context.onSuccessContainer),
                                const SizedBox(width: 5),
                                Text(
                                  'اتصال آمن',
                                  style: context.texts.labelSmall?.copyWith(
                                    color: context.onSuccessContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const BrandLockup(logoSize: 48),
                      const SizedBox(height: 24),
                      Text(
                        _register ? 'افتح حسابك المصرفي' : 'مرحباً بعودتك',
                        style: context.texts.displaySmall?.copyWith(fontSize: 29, height: 1.3),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _register
                            ? 'خطوات بسيطة تفصلك عن محفظتك، مع مكافأة ترحيبية 50,000 SDG.'
                            : 'سجّل الدخول لمتابعة رصيدك وإجراء تحويلاتك بأمان.',
                        style: context.texts.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('تسجيل الدخول'),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('حساب جديد'),
                            ),
                          ],
                          selected: <bool>{_register},
                          onSelectionChanged: _busy ? null : (selection) => _switchMode(selection.first),
                          showSelectedIcon: false,
                          expandedInsets: EdgeInsets.zero,
                          style: ButtonStyle(
                            visualDensity: VisualDensity.compact,
                            textStyle: WidgetStatePropertyAll(
                              TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, height: 1.3),
                            ),
                            minimumSize: const WidgetStatePropertyAll(Size(0, 46)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SodaCard(
                        padding: const EdgeInsets.all(18),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_register) ...[
                                const InfoBanner(
                                  icon: Icons.card_giftcard_rounded,
                                  tone: PillTone.gold,
                                  message: 'هدية ترحيبية 50,000 SDG تُضاف تلقائياً مرة واحدة بعد فتح الحساب، مع رقم حساب مصرفي خاص بك.',
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _name,
                                  enabled: !_busy,
                                  textInputAction: TextInputAction.next,
                                  textCapitalization: TextCapitalization.words,
                                  autofillHints: const [AutofillHints.name],
                                  decoration: const InputDecoration(
                                    labelText: 'الاسم الثلاثي',
                                    hintText: 'مثال: محمد أحمد عثمان',
                                    prefixIcon: Icon(Icons.badge_outlined),
                                  ),
                                  validator: (value) {
                                    if ((value ?? '').trim().length < 3) {
                                      return 'أدخل الاسم الثلاثي كما في الهوية.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _phone,
                                  enabled: !_busy,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.telephoneNumber],
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
                                    LengthLimitingTextInputFormatter(16),
                                  ],
                                  decoration: const InputDecoration(
                                    labelText: 'رقم الهاتف',
                                    hintText: '09xxxxxxxx',
                                    prefixIcon: Icon(Icons.phone_iphone_rounded),
                                  ),
                                  validator: (value) {
                                    final cleaned = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
                                    if (!RegExp(r'^\+?\d{9,15}$').hasMatch(cleaned)) {
                                      return 'أدخل رقم هاتف صحيحاً (9 إلى 15 رقماً).';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _regPassword,
                                  enabled: !_busy,
                                  obscureText: !_showRegPassword,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.newPassword],
                                  decoration: InputDecoration(
                                    labelText: 'كلمة المرور',
                                    hintText: '6 أحرف على الأقل',
                                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                                    suffixIcon: IconButton(
                                      tooltip: _showRegPassword ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور',
                                      onPressed: () => setState(() => _showRegPassword = !_showRegPassword),
                                      icon: Icon(
                                        _showRegPassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if ((value ?? '').length < 6) {
                                      return 'كلمة المرور يجب ألا تقل عن 6 أحرف.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _confirmPassword,
                                  enabled: !_busy,
                                  obscureText: !_showConfirmPassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  autofillHints: const [AutofillHints.newPassword],
                                  decoration: InputDecoration(
                                    labelText: 'تأكيد كلمة المرور',
                                    prefixIcon: const Icon(Icons.verified_user_outlined),
                                    suffixIcon: IconButton(
                                      tooltip: _showConfirmPassword ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور',
                                      onPressed: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
                                      icon: Icon(
                                        _showConfirmPassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value != _regPassword.text) {
                                      return 'كلمتا المرور غير متطابقتين.';
                                    }
                                    return null;
                                  },
                                ),
                              ] else ...[
                                TextFormField(
                                  controller: _identifier,
                                  enabled: !_busy,
                                  keyboardType: TextInputType.text,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.username],
                                  decoration: const InputDecoration(
                                    labelText: 'رقم الحساب أو الهاتف',
                                    hintText: '1230000',
                                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                                  ),
                                  validator: (value) {
                                    if ((value ?? '').trim().isEmpty) {
                                      return 'أدخل رقم الحساب أو رقم الهاتف.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _loginPassword,
                                  enabled: !_busy,
                                  obscureText: !_showLoginPassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  autofillHints: const [AutofillHints.password],
                                  decoration: InputDecoration(
                                    labelText: 'كلمة المرور',
                                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                                    suffixIcon: IconButton(
                                      tooltip: _showLoginPassword ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور',
                                      onPressed: () => setState(() => _showLoginPassword = !_showLoginPassword),
                                      icon: Icon(
                                        _showLoginPassword
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if ((value ?? '').isEmpty) {
                                      return 'أدخل كلمة المرور.';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: scheme.surfaceContainerHigh.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.lightbulb_outline_rounded, size: 18, color: scheme.onSurfaceVariant),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'حساب تجريبي معبّأ: الحساب 1230000 وكلمة المرور 123456',
                                          style: context.texts.bodySmall?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (_error != null) ...[
                                const SizedBox(height: 14),
                                InfoBanner(
                                  tone: PillTone.error,
                                  icon: Icons.error_outline_rounded,
                                  message: _error!,
                                ),
                              ],
                              const SizedBox(height: 18),
                              PrimaryButton(
                                label: _register ? 'فتح الحساب واستلام المكافأة' : 'دخول آمن',
                                loadingLabel: _register ? 'جارٍ فتح الحساب...' : 'جارٍ التحقق...',
                                icon: _register ? Icons.person_add_alt_1_rounded : Icons.login_rounded,
                                loading: _busy,
                                onPressed: _submit,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: TextButton.icon(
                          onPressed: _busy ? null : widget.state.openAdminLogin,
                          icon: const Icon(Icons.admin_panel_settings_outlined, size: 19),
                          label: const Text('دخول لوحة الإدارة'),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          'SODA BANK • محفظة إلكترونية سودانية',
                          style: context.texts.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
