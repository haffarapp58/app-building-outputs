import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'formatters.dart';
import 'models.dart';
import 'theme.dart';

enum PillTone { neutral, info, success, warning, error, gold }

class ToneColors {
  final Color background;
  final Color foreground;

  const ToneColors(this.background, this.foreground);
}

ToneColors toneColors(BuildContext context, PillTone tone) {
  final ColorScheme scheme = context.colors;
  switch (tone) {
    case PillTone.neutral:
      return ToneColors(
          scheme.surfaceContainerHighest, scheme.onSurfaceVariant);
    case PillTone.info:
      return ToneColors(context.infoContainer, context.onInfoContainer);
    case PillTone.success:
      return ToneColors(context.successContainer, context.onSuccessContainer);
    case PillTone.warning:
      return ToneColors(context.warningContainer, context.onWarningContainer);
    case PillTone.error:
      return ToneColors(scheme.errorContainer, scheme.onErrorContainer);
    case PillTone.gold:
      return ToneColors(context.goldContainer, context.onGoldContainer);
  }
}

class SodaLogo extends StatelessWidget {
  final double size;

  const SodaLogo({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.29),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF16457C), Color(0xFF07172E)],
        ),
        border: Border.all(
            color: SodaPalette.goldLight, width: math.max(1.2, size * 0.035)),
        boxShadow: [
          BoxShadow(
            color: SodaPalette.navy950.withValues(alpha: 0.25),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.63,
            height: size * 0.63,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: SodaPalette.navy950.withValues(alpha: 0.34),
              border: Border.all(
                color: SodaPalette.goldLight,
                width: math.max(1.3, size * 0.055),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              'S',
              style: TextStyle(
                color: SodaPalette.goldLight,
                fontSize: size * 0.39,
                fontWeight: FontWeight.w900,
                height: 1.05,
              ),
            ),
          ),
          Positioned(
            top: size * 0.15,
            right: size * 0.16,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: size * 0.11,
                height: size * 0.11,
                decoration: BoxDecoration(
                  color: SodaPalette.goldLight,
                  borderRadius: BorderRadius.circular(size * 0.025),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BrandLockup extends StatelessWidget {
  final bool onDark;
  final double logoSize;
  final bool withTagline;

  const BrandLockup({
    super.key,
    this.onDark = false,
    this.logoSize = 44,
    this.withTagline = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color titleColor = onDark ? Colors.white : context.colors.onSurface;
    final Color subColor = onDark
        ? SodaPalette.goldLight
        : (context.isDark ? SodaPalette.goldLight : SodaPalette.goldDeep);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SodaLogo(size: logoSize),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'SODA BANK',
                  maxLines: 1,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: logoSize * 0.38,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.7,
                    height: 1.15,
                  ),
                ),
              ),
              if (withTagline) ...[
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'محفظة سودانية بتصميم مصرفي',
                    maxLines: 1,
                    style: TextStyle(
                      color: subColor,
                      fontSize: logoSize * 0.255,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SodaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Gradient? gradient;
  final BorderRadius borderRadius;
  final Border? border;
  final VoidCallback? onTap;
  final Clip clipBehavior;

  const SodaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.gradient,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.border,
    this.onTap,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Border effectiveBorder = border ??
        Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55));
    final Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? scheme.surfaceContainerLow) : null,
        gradient: gradient,
        borderRadius: borderRadius,
        border: effectiveBorder,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: clipBehavior,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: content,
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: context.texts.titleLarge?.copyWith(fontSize: 18)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: context.texts.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!),
                const SizedBox(width: 2),
                const Icon(Icons.arrow_back_rounded, size: 17),
              ],
            ),
          ),
      ],
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final PillTone tone;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = toneColors(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.foreground.withValues(alpha: 0.16)),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Widget text = Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.texts.labelSmall?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w800,
            ),
          );
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14.5, color: colors.foreground),
                const SizedBox(width: 5),
              ],
              if (constraints.hasBoundedWidth) Flexible(child: text) else text,
            ],
          );
        },
      ),
    );
  }
}

class InfoBanner extends StatelessWidget {
  final String message;
  final String? title;
  final IconData icon;
  final PillTone tone;

  const InfoBanner({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.info_outline_rounded,
    this.tone = PillTone.info,
  });

  @override
  Widget build(BuildContext context) {
    final ToneColors colors = toneColors(context, tone);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.foreground.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, color: colors.foreground, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: context.texts.titleSmall?.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message,
                  style: context.texts.bodySmall?.copyWith(
                    color: colors.foreground,
                    height: 1.55,
                    fontWeight: FontWeight.w500,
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

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.texts.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.texts.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.55,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool loading;
  final VoidCallback? onPressed;
  final bool expand;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String? loadingLabel;

  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.loading = false,
    this.onPressed,
    this.expand = true,
    this.backgroundColor,
    this.foregroundColor,
    this.loadingLabel,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color bg = backgroundColor ?? scheme.primary;
    final Color fg = foregroundColor ?? scheme.onPrimary;
    final ButtonStyle style = FilledButton.styleFrom(
      minimumSize: const Size(64, 54),
      backgroundColor: loading ? bg.withValues(alpha: 0.78) : bg,
      foregroundColor: fg,
      disabledBackgroundColor: loading ? bg.withValues(alpha: 0.78) : null,
      disabledForegroundColor: loading ? fg : null,
      textStyle: const TextStyle(
          fontSize: 15.5, fontWeight: FontWeight.w800, height: 1.3),
    );
    final Widget button = FilledButton(
      onPressed: loading ? null : onPressed,
      style: style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
            )
          else if (icon != null)
            Icon(icon, size: 20),
          if (loading || icon != null) const SizedBox(width: 8),
          Flexible(
            child: Text(
              loading ? (loadingLabel ?? label) : label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool loading;
  final VoidCallback? onPressed;
  final bool expand;

  const SecondaryButton({
    super.key,
    required this.label,
    this.icon,
    this.loading = false,
    this.onPressed,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget button = OutlinedButton(
      onPressed: loading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 54),
        foregroundColor: loading ? scheme.primary : null,
        disabledForegroundColor: loading ? scheme.primary : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                  strokeWidth: 2.2, color: scheme.primary),
            )
          else if (icon != null)
            Icon(icon, size: 20),
          if (loading || icon != null) const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class SodaAvatar extends StatelessWidget {
  final String name;
  final double size;
  final bool gold;

  const SodaAvatar({
    super.key,
    required this.name,
    this.size = 46,
    this.gold = false,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color bg = gold ? context.goldContainer : scheme.primaryContainer;
    final Color fg = gold ? context.onGoldContainer : scheme.onPrimaryContainer;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: fg.withValues(alpha: 0.18)),
      ),
      child: Text(
        initialsOf(name),
        style: TextStyle(
          color: fg,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}

IconData txIcon(WalletTransaction tx, {required bool incoming}) {
  switch (tx.type) {
    case TxType.welcomeBonus:
      return Icons.card_giftcard_rounded;
    case TxType.deposit:
      return Icons.south_west_rounded;
    case TxType.transfer:
      return incoming ? Icons.south_west_rounded : Icons.north_east_rounded;
    case TxType.withdrawal:
      return Icons.account_balance_wallet_outlined;
    case TxType.adjustmentCredit:
      return Icons.add_circle_outline_rounded;
    case TxType.adjustmentDebit:
      return Icons.remove_circle_outline_rounded;
    case TxType.adjustmentReset:
      return Icons.restart_alt_rounded;
  }
}

class TransactionTile extends StatelessWidget {
  final WalletTransaction tx;
  final String account;
  final VoidCallback? onTap;
  final bool showReference;

  const TransactionTile({
    super.key,
    required this.tx,
    required this.account,
    this.onTap,
    this.showReference = true,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool incoming = tx.isIncomingFor(account);
    final int signed = tx.signedAmountFor(account);
    final Color amountColor =
        incoming ? context.successColor : scheme.onSurface;
    final Color iconBg =
        incoming ? context.successContainer : scheme.surfaceContainerHighest;
    final Color iconFg =
        incoming ? context.onSuccessContainer : scheme.onSurfaceVariant;
    final String subtitle = showReference
        ? '${tx.reference} • ${formatDate(tx.createdAt)}'
        : '${txSubtitleFor(tx, account)} • ${formatDate(tx.createdAt)}';

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: tx.type == TxType.welcomeBonus
                      ? context.goldContainer
                      : iconBg,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  txIcon(tx, incoming: incoming),
                  size: 22,
                  color: tx.type == TxType.welcomeBonus
                      ? context.onGoldContainer
                      : iconFg,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      txTitleFor(tx, account),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.titleSmall?.copyWith(fontSize: 14.5),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 128),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatSdgSigned(signed),
                        style: context.texts.titleSmall?.copyWith(
                          color: amountColor,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'SDG',
                    style: context.texts.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void showSodaSnack(BuildContext context, String message, {bool error = false}) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final Color fg = context.isDark ? SodaPalette.navy900 : Colors.white;
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      duration: Duration(seconds: error ? 4 : 3),
      content: Row(
        children: [
          Icon(
            error
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: fg,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

Future<T?> showSodaSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double heightFactor = 0.86,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final MediaQueryData media = MediaQuery.of(sheetContext);
      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: media.size.height * heightFactor),
          child: builder(sheetContext),
        ),
      );
    },
  );
}

Future<void> copyToClipboard(
  BuildContext context,
  String value, {
  String message = 'تم النسخ',
}) async {
  await Clipboard.setData(ClipboardData(text: value));
  await HapticFeedback.selectionClick();
  if (context.mounted) showSodaSnack(context, message);
}

void showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'إلغاء',
  bool destructive = false,
  required Future<void> Function() onConfirm,
}) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final ColorScheme scheme = dialogContext.colors;
      return AlertDialog(
        icon: Icon(
          destructive
              ? Icons.warning_amber_rounded
              : Icons.help_outline_rounded,
          color: destructive ? scheme.error : scheme.primary,
          size: 30,
        ),
        title: Text(title, textAlign: TextAlign.center),
        content: Text(message, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await onConfirm();
            },
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
}
