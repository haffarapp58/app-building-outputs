import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_state.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class OnboardingScreen extends StatelessWidget {
  final AppState state;

  const OnboardingScreen({super.key, required this.state});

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
          child: Stack(
            children: [
              Positioned(
                top: -110,
                left: -80,
                child: _GlowCircle(size: 280, color: SodaPalette.gold.withValues(alpha: 0.10)),
              ),
              Positioned(
                bottom: -120,
                right: -90,
                child: _GlowCircle(size: 320, color: const Color(0xFF2A6BC0).withValues(alpha: 0.18)),
              ),
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 500),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const BrandLockup(onDark: true, logoSize: 46),
                              const SizedBox(height: 30),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: SodaPalette.goldLight.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: SodaPalette.goldLight.withValues(alpha: 0.34),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified_user_rounded,
                                      size: 16,
                                      color: SodaPalette.goldLight,
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        'محفظة إلكترونية سودانية • SDG',
                                        style: context.texts.labelMedium?.copyWith(
                                          color: SodaPalette.goldLight,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(text: 'مصرفك الآمن\n'),
                                    TextSpan(
                                      text: 'في جيبك',
                                      style: TextStyle(color: SodaPalette.goldLight),
                                    ),
                                  ],
                                ),
                                style: context.texts.displaySmall?.copyWith(
                                  color: Colors.white,
                                  fontSize: 37,
                                  fontWeight: FontWeight.w900,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'حوّل الأموال فوراً، تابع طلبات الإيداع، واحتفظ بإيصالات معتمدة، كل ذلك بواجهة عربية أنيقة ومصممة لراحتك.',
                                style: context.texts.bodyLarge?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.74),
                                  height: 1.65,
                                ),
                              ),
                              const SizedBox(height: 24),
                              const _WelcomeCardPreview(),
                              const SizedBox(height: 24),
                              const _FeatureRow(
                                icon: Icons.swap_horiz_rounded,
                                title: 'تحويلات فورية وآمنة',
                                subtitle: 'تنفيذ ذري يضمن وصول المبلغ للطرفين دون تكرار.',
                              ),
                              const SizedBox(height: 14),
                              const _FeatureRow(
                                icon: Icons.fact_check_outlined,
                                title: 'إيداع بموافقة بشرية موثقة',
                                subtitle: 'لا يُضاف أي مبلغ قبل تحقق الإدارة من وصول الأموال.',
                              ),
                              const SizedBox(height: 14),
                              const _FeatureRow(
                                icon: Icons.receipt_long_rounded,
                                title: 'إيصالات معتمدة',
                                subtitle: 'احفظ أو شارك إيصال عمليتك بصيغة PDF أو صورة.',
                              ),
                              const SizedBox(height: 28),
                              PrimaryButton(
                                label: 'فتح حساب جديد',
                                icon: Icons.person_add_alt_1_rounded,
                                backgroundColor: SodaPalette.goldLight,
                                foregroundColor: SodaPalette.navy950,
                                onPressed: () => state.openAuth(register: true),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () => state.openAuth(register: false),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(54),
                                  foregroundColor: Colors.white,
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.38)),
                                  backgroundColor: Colors.white.withValues(alpha: 0.04),
                                ),
                                icon: const Icon(Icons.login_rounded, size: 20),
                                label: const Text('لدي حساب • تسجيل الدخول'),
                              ),
                              const SizedBox(height: 18),
                              Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.lock_outline_rounded,
                                      size: 15,
                                      color: Colors.white.withValues(alpha: 0.5),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'حماية مصرفية لأرصدتك وبياناتك',
                                        style: context.texts.bodySmall?.copyWith(
                                          color: Colors.white.withValues(alpha: 0.55),
                                        ),
                                      ),
                                    ),
                                  ],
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
            ],
          ),
        ),
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _WelcomeCardPreview extends StatelessWidget {
  const _WelcomeCardPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF16457C), Color(0xFF0A2142), Color(0xFF07172E)],
        ),
        border: Border.all(color: SodaPalette.goldLight.withValues(alpha: 0.42), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.32),
            blurRadius: 28,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BrandLockup(onDark: true, logoSize: 32, withTagline: false),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: SodaPalette.goldLight.withValues(alpha: 0.55)),
                  color: SodaPalette.goldLight.withValues(alpha: 0.12),
                ),
                child: Text(
                  'SDG',
                  style: context.texts.labelSmall?.copyWith(
                    color: SodaPalette.goldLight,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'مكافأة الترحيب',
            style: context.texts.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.68),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '50,000',
                  style: context.texts.displaySmall?.copyWith(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    'SDG',
                    style: context.texts.titleMedium?.copyWith(
                      color: SodaPalette.goldLight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.card_giftcard_rounded, size: 17, color: SodaPalette.goldLight),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'تُضاف تلقائياً مرة واحدة عند فتح الحساب',
                  style: context.texts.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _FeatureRow({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: SodaPalette.goldLight.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: SodaPalette.goldLight.withValues(alpha: 0.22)),
          ),
          child: Icon(icon, color: SodaPalette.goldLight, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: context.texts.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: context.texts.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.62),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
