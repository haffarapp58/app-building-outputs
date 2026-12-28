import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class AdminLoginScreen extends StatefulWidget {
  final AppState state;

  const AdminLoginScreen({super.key, required this.state});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController(text: 'admin');
  final TextEditingController _password = TextEditingController(text: 'soda2026');

  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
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
      await widget.state.adminLogin(
        username: _username.text.trim(),
        password: _password.text,
      );
      if (mounted) HapticFeedback.mediumImpact();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر تسجيل الدخول. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: SodaPalette.navy950,
      ),
      child: Scaffold(
        backgroundColor: SodaPalette.navy950,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF0E2D57), Color(0xFF07172E), Color(0xFF040D1B)],
              stops: [0.0, 0.52, 1.0],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Theme(
                    data: SodaTheme.dark(),
                    child: Builder(
                      builder: (context) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  tooltip: 'رجوع',
                                  onPressed: _busy ? null : widget.state.backToAuth,
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.arrow_back_rounded),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: SodaPalette.goldLight.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: SodaPalette.goldLight.withValues(alpha: 0.32),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.shield_outlined, size: 15, color: SodaPalette.goldLight),
                                      SizedBox(width: 6),
                                      Text(
                                        'وصول محصور',
                                        style: TextStyle(
                                          color: SodaPalette.goldLight,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            const BrandLockup(onDark: true, logoSize: 46, withTagline: false),
                            const SizedBox(height: 26),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D213D),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: SodaPalette.goldLight.withValues(alpha: 0.24),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.28),
                                    blurRadius: 30,
                                    offset: const Offset(0, 16),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            color: SodaPalette.goldLight.withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: SodaPalette.goldLight.withValues(alpha: 0.28),
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.admin_panel_settings_outlined,
                                            color: SodaPalette.goldLight,
                                            size: 27,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'بوابة الإدارة',
                                                style: context.texts.headlineSmall?.copyWith(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w900,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                'مخصصة لموظفي SODA BANK المعتمدين',
                                                style: context.texts.bodySmall?.copyWith(
                                                  color: Colors.white.withValues(alpha: 0.62),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      'راجع طلبات الإيداع والسحب، أدر الحسابات، وتابع العمليات. كل إجراء إداري يُسجّل في سجل النشاط.',
                                      style: context.texts.bodySmall?.copyWith(
                                        color: Colors.white.withValues(alpha: 0.64),
                                        height: 1.6,
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    TextFormField(
                                      controller: _username,
                                      enabled: !_busy,
                                      textInputAction: TextInputAction.next,
                                      decoration: const InputDecoration(
                                        labelText: 'اسم مستخدم الإدارة',
                                        prefixIcon: Icon(Icons.person_outline_rounded),
                                      ),
                                      validator: (value) {
                                        if ((value ?? '').trim().isEmpty) {
                                          return 'أدخل اسم مستخدم الإدارة.';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    TextFormField(
                                      controller: _password,
                                      enabled: !_busy,
                                      obscureText: !_showPassword,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _submit(),
                                      decoration: InputDecoration(
                                        labelText: 'كلمة مرور الإدارة',
                                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                                        suffixIcon: IconButton(
                                          tooltip: _showPassword ? 'إخفاء' : 'إظهار',
                                          onPressed: () => setState(() => _showPassword = !_showPassword),
                                          icon: Icon(
                                            _showPassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        if ((value ?? '').isEmpty) {
                                          return 'أدخل كلمة مرور الإدارة.';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    const InfoBanner(
                                      tone: PillTone.gold,
                                      icon: Icons.key_rounded,
                                      message: 'نسخة تجريبية: المستخدم admin وكلمة المرور soda2026 (معبأة مسبقاً).',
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
                                      label: 'دخول آمن إلى اللوحة',
                                      loadingLabel: 'جارٍ التحقق من الصلاحيات...',
                                      icon: Icons.shield_rounded,
                                      loading: _busy,
                                      onPressed: _submit,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: TextButton.icon(
                                onPressed: _busy ? null : widget.state.backToAuth,
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white.withValues(alpha: 0.8),
                                ),
                                icon: const Icon(Icons.person_outline_rounded, size: 19),
                                label: const Text('دخول المستخدمين'),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    size: 14,
                                    color: Colors.white.withValues(alpha: 0.45),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'صلاحيات الإدارة تتحقق على الخادم فقط',
                                      style: context.texts.bodySmall?.copyWith(
                                        color: Colors.white.withValues(alpha: 0.48),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
