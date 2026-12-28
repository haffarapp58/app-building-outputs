import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_state.dart';
import '../core/formatters.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class ReceiptScreen extends StatefulWidget {
  final AppState state;
  final WalletTransaction tx;
  final bool justCompleted;

  const ReceiptScreen({
    super.key,
    required this.state,
    required this.tx,
    this.justCompleted = false,
  });

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final GlobalKey _receiptKey = GlobalKey();
  bool _sharingPdf = false;
  bool _sharingImage = false;

  bool get _busy => _sharingPdf || _sharingImage;

  Future<Uint8List?> _capturePng() async {
    await WidgetsBinding.instance.endOfFrame;
    final BuildContext? boundaryContext = _receiptKey.currentContext;
    if (boundaryContext == null) return null;
    final RenderObject? renderObject = boundaryContext.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;
    final ui.Image image = await renderObject.toImage(pixelRatio: 3);
    final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  }

  Rect? _shareOrigin() {
    final RenderObject? renderObject = context.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      return renderObject.localToGlobal(Offset.zero) & renderObject.size;
    }
    return null;
  }

  Future<void> _sharePdf() async {
    if (_busy) return;
    setState(() => _sharingPdf = true);
    HapticFeedback.lightImpact();
    try {
      final Uint8List? png = await _capturePng();
      if (png == null) throw StateError('Receipt is not ready');
      final pw.Document document = pw.Document(
        title: 'SODA BANK Receipt ${widget.tx.reference}',
        author: 'SODA BANK',
      );
      final pw.MemoryImage image = pw.MemoryImage(png);
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(24),
          build: (pw.Context pdfContext) => pw.Center(
            child: pw.Image(image, fit: pw.BoxFit.contain),
          ),
        ),
      );
      final Uint8List pdfBytes = await document.save();
      if (!mounted) return;
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'SODA-BANK-${widget.tx.reference}.pdf',
        subject: 'إيصال SODA BANK',
        body: 'إيصال العملية ${widget.tx.reference}',
        bounds: _shareOrigin(),
      );
      if (mounted) {
        HapticFeedback.lightImpact();
        showSodaSnack(context, 'تم تجهيز الإيصال بصيغة PDF للحفظ أو المشاركة');
      }
    } catch (_) {
      if (mounted) {
        showSodaSnack(context, 'تعذر تجهيز ملف PDF. حاول مرة أخرى.', error: true);
      }
    } finally {
      if (mounted) setState(() => _sharingPdf = false);
    }
  }

  Future<void> _shareImage() async {
    if (_busy) return;
    setState(() => _sharingImage = true);
    HapticFeedback.lightImpact();
    try {
      final Uint8List? png = await _capturePng();
      if (png == null) throw StateError('Receipt is not ready');
      final String filename = 'SODA-BANK-${widget.tx.reference}.png';
      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[
            XFile.fromData(png, mimeType: 'image/png', name: filename),
          ],
          fileNameOverrides: <String>[filename],
          text: 'إيصال SODA BANK • ${widget.tx.reference}',
          subject: 'إيصال SODA BANK',
          sharePositionOrigin: _shareOrigin(),
        ),
      );
      if (mounted) {
        HapticFeedback.lightImpact();
        showSodaSnack(context, 'تم تجهيز صورة الإيصال للحفظ أو المشاركة');
      }
    } catch (_) {
      if (mounted) {
        showSodaSnack(context, 'تعذر مشاركة الصورة. حاول مرة أخرى.', error: true);
      }
    } finally {
      if (mounted) setState(() => _sharingImage = false);
    }
  }

  _ReceiptHeadline _headlineFor(String account) {
    final WalletTransaction tx = widget.tx;
    switch (tx.type) {
      case TxType.welcomeBonus:
        return const _ReceiptHeadline(
          title: 'مكافأة الترحيب',
          subtitle: 'أُضيفت المكافأة الترحيبية إلى محفظتك مرة واحدة.',
        );
      case TxType.deposit:
        return const _ReceiptHeadline(
          title: 'تم اعتماد الإيداع',
          subtitle: 'أُضيف المبلغ إلى رصيدك بعد التحقق من وصول الأموال.',
        );
      case TxType.transfer:
        if (tx.isIncomingFor(account)) {
          return _ReceiptHeadline(
            title: 'تم استلام التحويل',
            subtitle: 'أُضيف المبلغ إلى محفظتك من ${tx.fromName ?? 'المُحوِّل'}.',
          );
        }
        return _ReceiptHeadline(
          title: widget.justCompleted ? 'تم التحويل بنجاح' : 'إيصال تحويل صادر',
          subtitle: 'أُضيف المبلغ إلى محفظة ${tx.toName ?? 'المستلم'}.',
        );
      case TxType.withdrawal:
        return const _ReceiptHeadline(
          title: 'تم تنفيذ السحب',
          subtitle: 'خُصم المبلغ من محفظتك بعد موافقة الإدارة.',
        );
      case TxType.adjustmentCredit:
        return const _ReceiptHeadline(
          title: 'إيداع إداري',
          subtitle: 'أُضيف المبلغ إلى محفظتك بتسوية إدارية موثقة.',
        );
      case TxType.adjustmentDebit:
        return const _ReceiptHeadline(
          title: 'خصم إداري',
          subtitle: 'خُصم المبلغ من محفظتك بتسوية إدارية موثقة.',
        );
      case TxType.adjustmentReset:
        return const _ReceiptHeadline(
          title: 'تصفير الرصيد',
          subtitle: 'طُبّق إجراء تصفير الرصيد بقرار إداري موثق.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = widget.state.user;
    final String account = user?.accountNumber ?? widget.tx.toAccount ?? widget.tx.fromAccount ?? '';
    final WalletTransaction tx = widget.tx;
    final int signed = tx.signedAmountFor(account);
    final _ReceiptHeadline headline = _headlineFor(account);
    final String? counterpartyLabel;
    if (tx.type == TxType.transfer) {
      counterpartyLabel = tx.isIncomingFor(account) ? 'من' : 'إلى';
    } else {
      counterpartyLabel = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإيصال'),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 470),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.justCompleted) ...[
                    const InfoBanner(
                      tone: PillTone.success,
                      icon: Icons.check_circle_outline_rounded,
                      title: 'تمت العملية بنجاح',
                      message: 'يمكنك حفظ الإيصال أو مشاركته الآن. الإيصال موثق برقم العملية.',
                    ),
                    const SizedBox(height: 14),
                  ],
                  RepaintBoundary(
                    key: _receiptKey,
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: SodaPalette.cream,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: SodaPalette.creamLine),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: context.isDark ? 0.34 : 0.10),
                            blurRadius: 28,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ReceiptHeader(reference: tx.reference),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: Container(
                                    width: 58,
                                    height: 58,
                                    decoration: BoxDecoration(
                                      color: signed >= 0
                                          ? const Color(0xFFE2F2E8)
                                          : const Color(0xFFE8EDF5),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: signed >= 0
                                            ? const Color(0xFF157A4A).withValues(alpha: 0.26)
                                            : SodaPalette.receiptInk.withValues(alpha: 0.16),
                                      ),
                                    ),
                                    child: Icon(
                                      signed >= 0
                                          ? Icons.check_rounded
                                          : Icons.north_east_rounded,
                                      size: 29,
                                      color: signed >= 0
                                          ? const Color(0xFF157A4A)
                                          : SodaPalette.receiptInk,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  headline.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: SodaPalette.receiptInk,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w900,
                                    height: 1.35,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  headline.subtitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: SodaPalette.receiptMuted,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    height: 1.55,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        formatSdgSigned(signed),
                                        style: TextStyle(
                                          color: signed >= 0
                                              ? const Color(0xFF126B41)
                                              : SodaPalette.receiptInk,
                                          fontSize: 34,
                                          fontWeight: FontWeight.w900,
                                          height: 1.1,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      const Padding(
                                        padding: EdgeInsets.only(bottom: 5),
                                        child: Text(
                                          'SDG',
                                          style: TextStyle(
                                            color: SodaPalette.goldDeep,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const _DashedDivider(),
                                const SizedBox(height: 16),
                                _ReceiptRow(label: 'رقم العملية', value: tx.reference),
                                _ReceiptRow(label: 'التاريخ', value: formatDateTime(tx.createdAt)),
                                _ReceiptRow(label: 'نوع العملية', value: txTypeLabel(tx.type)),
                                if (counterpartyLabel != null && tx.fromAccount != null && tx.toAccount != null)
                                  _ReceiptRow(
                                    label: counterpartyLabel,
                                    value: tx.isIncomingFor(account)
                                        ? (tx.fromName ?? '')
                                        : (tx.toName ?? ''),
                                    secondary: tx.isIncomingFor(account)
                                        ? tx.fromAccount
                                        : tx.toAccount,
                                  ),
                                if (tx.type != TxType.transfer && tx.fromAccount != null)
                                  _ReceiptRow(
                                    label: 'من حساب',
                                    value: tx.fromName ?? '',
                                    secondary: tx.fromAccount,
                                  ),
                                if (tx.type != TxType.transfer && tx.toAccount != null)
                                  _ReceiptRow(
                                    label: 'إلى حساب',
                                    value: tx.toName ?? '',
                                    secondary: tx.toAccount,
                                  ),
                                if ((tx.note ?? '').trim().isNotEmpty)
                                  _ReceiptRow(label: 'ملاحظة', value: tx.note!.trim()),
                                _ReceiptRow(label: 'الحالة', value: 'مكتملة'),
                                const SizedBox(height: 8),
                                const _DashedDivider(),
                                const SizedBox(height: 16),
                                Center(child: _BarcodePlaceholder(code: tx.reference)),
                                const SizedBox(height: 8),
                                Center(
                                  child: Text(
                                    tx.reference,
                                    style: const TextStyle(
                                      color: SodaPalette.receiptMuted,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'شكراً لاستخدامك SODA BANK',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: SodaPalette.receiptInk,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'إيصال إلكتروني معتمد صادر عن نظام المحفظة.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: SodaPalette.receiptMuted,
                                    fontSize: 11.5,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 5,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  SodaPalette.goldDeep,
                                  SodaPalette.goldLight,
                                  SodaPalette.goldDeep,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryButton(
                    label: 'حفظ / مشاركة PDF',
                    loadingLabel: 'جارٍ تجهيز PDF...',
                    icon: Icons.picture_as_pdf_rounded,
                    loading: _sharingPdf,
                    onPressed: _sharePdf,
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: 'مشاركة الصورة',
                    icon: Icons.image_outlined,
                    loading: _sharingImage,
                    onPressed: _shareImage,
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: _busy
                        ? null
                        : () => Navigator.of(context).popUntil((route) => route.isFirst),
                    icon: const Icon(Icons.home_outlined, size: 19),
                    label: const Text('العودة للرئيسية'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.share_outlined, size: 14, color: context.colors.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'احفظ الإيصال أو شاركه عبر التطبيقات المتاحة على جهازك.',
                          textAlign: TextAlign.center,
                          style: context.texts.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptHeadline {
  final String title;
  final String subtitle;

  const _ReceiptHeadline({required this.title, required this.subtitle});
}

class _ReceiptHeader extends StatelessWidget {
  final String reference;

  const _ReceiptHeader({required this.reference});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: SodaPalette.receiptInk,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Row(
            children: [
              const SodaLogo(size: 42),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SODA BANK',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'إيصال معاملة معتمد',
                      style: TextStyle(
                        color: SodaPalette.goldLight.withValues(alpha: 0.95),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: SodaPalette.goldLight.withValues(alpha: 0.34)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.verified_rounded, color: SodaPalette.goldLight, size: 15),
                    SizedBox(width: 4),
                    Text(
                      'موثق',
                      style: TextStyle(
                        color: SodaPalette.goldLight,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          height: 3,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFB8892B),
                SodaPalette.goldLight,
                Color(0xFFB8892B),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final String? secondary;

  const _ReceiptRow({required this.label, required this.value, this.secondary});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 102,
            child: Text(
              label,
              style: const TextStyle(
                color: SodaPalette.receiptMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.5,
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
                  style: const TextStyle(
                    color: SodaPalette.receiptInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.5,
                  ),
                ),
                if (secondary != null)
                  Text(
                    secondary!,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: SodaPalette.receiptMuted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      letterSpacing: 0.4,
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

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double dashWidth = 5;
        const double dashSpace = 4;
        final int count = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List<Widget>.generate(
            count,
            (_) => Container(
              width: dashWidth,
              height: 1.2,
              color: SodaPalette.creamLine,
            ),
          ),
        );
      },
    );
  }
}

class _BarcodePlaceholder extends StatelessWidget {
  final String code;

  const _BarcodePlaceholder({required this.code});

  @override
  Widget build(BuildContext context) {
    final List<int> units = code.codeUnits.isEmpty ? <int>[83, 66] : code.codeUnits;
    final List<Widget> bars = <Widget>[];
    for (int i = 0; i < 34; i++) {
      final int unit = units[i % units.length];
      final int height = 22 + ((unit * (i + 3)) % 17);
      final double width = ((unit + i) % 3 == 0) ? 3.0 : 1.7;
      bars.add(
        Container(
          width: width,
          height: height.toDouble(),
          decoration: BoxDecoration(
            color: SodaPalette.receiptInk.withValues(alpha: 0.86),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      );
    }
    return SizedBox(
      height: 42,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < bars.length; i++) ...[
            bars[i],
            if (i < bars.length - 1) SizedBox(width: (i % 5 == 0) ? 3.6 : 2.2),
          ],
        ],
      ),
    );
  }
}
