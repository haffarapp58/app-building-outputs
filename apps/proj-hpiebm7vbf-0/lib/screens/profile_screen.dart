import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class ProfileScreen extends StatefulWidget {
  final AppState state;

  const ProfileScreen({super.key, required this.state});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey<FormState> _profileFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _passwordFormKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _phone;
  final TextEditingController _currentPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();

  bool _savingProfile = false;
  bool _savingPassword = false;
  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  String? _profileError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    final User? user = widget.state.user;
    _name = TextEditingController(text: user?.fullName ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!(_profileFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _savingProfile = true;
      _profileError = null;
    });
    HapticFeedback.lightImpact();
    try {
      await widget.state.updateProfile(fullName: _name.text, phone: _phone.text);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      showSodaSnack(context, 'تم حفظ البيانات الشخصية بنجاح');
    } on ApiException catch (error) {
      if (mounted) setState(() => _profileError = error.message);
    } catch (_) {
      if (mounted) setState(() => _profileError = 'تعذر حفظ البيانات. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  Future<void> _savePassword() async {
    FocusScope.of(context).unfocus();
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _savingPassword = true;
      _passwordError = null;
    });
    HapticFeedback.lightImpact();
    try {
      await widget.state.changePassword(
        currentPassword: _currentPassword.text,
        newPassword: _newPassword.text,
      );
      if (!mounted) return;
      _currentPassword.clear();
      _newPassword.clear();
      _confirmPassword.clear();
      _passwordFormKey.currentState?.reset();
      setState(() {
        _showCurrent = false;
        _showNew = false;
        _showConfirm = false;
      });
      HapticFeedback.mediumImpact();
      showSodaSnack(context, 'تم تحديث كلمة المرور بنجاح');
    } on ApiException catch (error) {
      if (mounted) setState(() => _passwordError = error.message);
    } catch (_) {
      if (mounted) setState(() => _passwordError = 'تعذر تحديث كلمة المرور. حاول مرة أخرى.');
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  void _confirmLogout() {
    showConfirmDialog(
      context,
      title: 'تسجيل الخروج',
      message: 'هل تريد تسجيل الخروج من حسابك؟ ستحتاج إلى إدخال كلمة المرور عند الدخول مجدداً.',
      confirmLabel: 'تسجيل الخروج',
      destructive: true,
      onConfirm: () async {
        widget.state.logout();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final User? user = widget.state.user;
    if (user == null) return const SizedBox.shrink();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          floating: true,
          title: const Text('الملف الشخصي'),
        ),
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileHero(user: user),
                    if (user.status != UserStatus.active) ...[
                      const SizedBox(height: 12),
                      InfoBanner(
                        tone: PillTone.warning,
                        icon: Icons.lock_clock_outlined,
                        title: user.status == UserStatus.frozen ? 'الحساب مجمد' : 'الحساب مقيّد',
                        message: user.status == UserStatus.frozen
                            ? 'لا يمكن إجراء عمليات مالية حتى إعادة تفعيل الحساب من الإدارة.'
                            : 'يمكنك تحديث بياناتك وتصفح المحفظة، لكن العمليات المالية متوقفة مؤقتاً.',
                      ),
                    ],
                    const SizedBox(height: 16),
                    SodaCard(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _profileFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _CardTitle(
                              icon: Icons.badge_outlined,
                              title: 'البيانات الشخصية',
                              subtitle: 'تظهر هذه البيانات في إيصالاتك وتحويلاتك.',
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _name,
                              enabled: !_savingProfile,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'الاسم الثلاثي',
                                prefixIcon: Icon(Icons.person_outline_rounded),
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
                              enabled: !_savingProfile,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
                                LengthLimitingTextInputFormatter(16),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'رقم الهاتف',
                                prefixIcon: Icon(Icons.phone_iphone_rounded),
                              ),
                              validator: (value) {
                                final String cleaned = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
                                if (!RegExp(r'^\+?\d{9,15}$').hasMatch(cleaned)) {
                                  return 'أدخل رقم هاتف صحيحاً (9 إلى 15 رقماً).';
                                }
                                return null;
                              },
                            ),
                            if (_profileError != null) ...[
                              const SizedBox(height: 12),
                              InfoBanner(
                                tone: PillTone.error,
                                icon: Icons.error_outline_rounded,
                                message: _profileError!,
                              ),
                            ],
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: 'حفظ التعديلات',
                              loadingLabel: 'جارٍ الحفظ...',
                              icon: Icons.save_outlined,
                              loading: _savingProfile,
                              onPressed: _saveProfile,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SodaCard(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _passwordFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _CardTitle(
                              icon: Icons.lock_outline_rounded,
                              title: 'تغيير كلمة المرور',
                              subtitle: 'استخدم 6 أحرف على الأقل ولا تشارك كلمة المرور مع أحد.',
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _currentPassword,
                              enabled: !_savingPassword,
                              obscureText: !_showCurrent,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.password],
                              decoration: InputDecoration(
                                labelText: 'كلمة المرور الحالية',
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _showCurrent ? 'إخفاء' : 'إظهار',
                                  onPressed: () => setState(() => _showCurrent = !_showCurrent),
                                  icon: Icon(
                                    _showCurrent ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if ((value ?? '').isEmpty) return 'أدخل كلمة المرور الحالية.';
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _newPassword,
                              enabled: !_savingPassword,
                              obscureText: !_showNew,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                              decoration: InputDecoration(
                                labelText: 'كلمة المرور الجديدة',
                                prefixIcon: const Icon(Icons.password_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _showNew ? 'إخفاء' : 'إظهار',
                                  onPressed: () => setState(() => _showNew = !_showNew),
                                  icon: Icon(
                                    _showNew ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if ((value ?? '').length < 6) {
                                  return 'كلمة المرور الجديدة يجب ألا تقل عن 6 أحرف.';
                                }
                                if (value == _currentPassword.text) {
                                  return 'كلمة المرور الجديدة يجب أن تختلف عن الحالية.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmPassword,
                              enabled: !_savingPassword,
                              obscureText: !_showConfirm,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.newPassword],
                              onFieldSubmitted: (_) => _savePassword(),
                              decoration: InputDecoration(
                                labelText: 'تأكيد كلمة المرور الجديدة',
                                prefixIcon: const Icon(Icons.verified_user_outlined),
                                suffixIcon: IconButton(
                                  tooltip: _showConfirm ? 'إخفاء' : 'إظهار',
                                  onPressed: () => setState(() => _showConfirm = !_showConfirm),
                                  icon: Icon(
                                    _showConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) {
                                if (value != _newPassword.text) {
                                  return 'كلمتا المرور غير متطابقتين.';
                                }
                                return null;
                              },
                            ),
                            if (_passwordError != null) ...[
                              const SizedBox(height: 12),
                              InfoBanner(
                                tone: PillTone.error,
                                icon: Icons.error_outline_rounded,
                                message: _passwordError!,
                              ),
                            ],
                            const SizedBox(height: 16),
                            SecondaryButton(
                              label: 'تحديث كلمة المرور',
                              icon: Icons.lock_reset_rounded,
                              loading: _savingPassword,
                              onPressed: _savePassword,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SodaCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _CardTitle(
                            icon: Icons.account_balance_outlined,
                            title: 'معلومات الحساب',
                            subtitle: 'بيانات حسابك المصرفي داخل SODA BANK.',
                          ),
                          const SizedBox(height: 10),
                          _AccountFactRow(
                            label: 'رقم الحساب',
                            value: user.accountNumber,
                            trailing: IconButton(
                              tooltip: 'نسخ رقم الحساب',
                              onPressed: () => copyToClipboard(
                                context,
                                user.accountNumber,
                                message: 'تم نسخ رقم الحساب',
                              ),
                              icon: const Icon(Icons.copy_rounded, size: 19),
                            ),
                          ),
                          const Divider(),
                          _AccountFactRow(label: 'تاريخ الانضمام', value: formatDate(user.createdAt)),
                          const Divider(),
                          _AccountFactRow(
                            label: 'نوع العضوية',
                            value: user.isVip ? 'عضوية VIP' : 'عضوية عادية',
                          ),
                          const Divider(),
                          _AccountFactRow(label: 'حالة الحساب', value: user.status.label),
                          const Divider(),
                          _AccountFactRow(
                            label: 'مكافأة الترحيب',
                            value: user.welcomeBonusGranted ? 'تمت إضافتها' : 'غير مستلمة',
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
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: scheme.errorContainer,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.logout_rounded, color: scheme.onErrorContainer, size: 20),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('إنهاء الجلسة', style: context.texts.titleMedium),
                                    const SizedBox(height: 2),
                                    Text(
                                      'اخرج بأمان من حسابك على هذا الجهاز.',
                                      style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: _savingPassword || _savingProfile ? null : _confirmLogout,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.error,
                              side: BorderSide(color: scheme.error.withValues(alpha: 0.45)),
                            ),
                            icon: const Icon(Icons.logout_rounded, size: 20),
                            label: const Text('تسجيل الخروج'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'SODA BANK • الإصدار 1.0.0',
                        style: context.texts.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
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

class _ProfileHero extends StatelessWidget {
  final User user;

  const _ProfileHero({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF16457C), Color(0xFF0B274B), Color(0xFF07172E)],
        ),
        boxShadow: [
          BoxShadow(
            color: SodaPalette.navy950.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -60,
            left: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -70,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SodaPalette.goldLight.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SodaAvatar(name: user.fullName, size: 64, gold: user.isVip),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: context.texts.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'رقم الحساب ${user.accountNumber}',
                            style: context.texts.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.68),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (user.isVip)
                                const StatusPill(
                                  label: 'عضو VIP',
                                  tone: PillTone.gold,
                                  icon: Icons.workspace_premium_rounded,
                                ),
                              StatusPill(
                                label: user.status.label,
                                tone: user.status == UserStatus.active
                                    ? PillTone.success
                                    : PillTone.warning,
                                icon: user.status == UserStatus.active
                                    ? Icons.verified_rounded
                                    : Icons.lock_clock_outlined,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.only(top: 13),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'عضو منذ',
                              style: context.texts.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.58),
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatDate(user.createdAt),
                              style: context.texts.titleSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الرصيد الحالي',
                              style: context.texts.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.58),
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                '${formatSdg(user.balance)} SDG',
                                style: context.texts.titleSmall?.copyWith(
                                  color: SodaPalette.goldLight,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14.5,
                                ),
                              ),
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
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _CardTitle({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: scheme.onPrimaryContainer, size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.texts.titleMedium),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: context.texts.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountFactRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;

  const _AccountFactRow({required this.label, required this.value, this.trailing});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Text(
              label,
              style: context.texts.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.texts.titleSmall?.copyWith(fontWeight: FontWeight.w800, fontSize: 13.5),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 4),
          trailing!,
        ],
      ],
    );
  }
}
