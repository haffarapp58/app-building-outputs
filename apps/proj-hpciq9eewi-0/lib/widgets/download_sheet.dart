import 'package:flutter/material.dart';

import '../models.dart';
import '../state.dart';
import '../utils.dart';
import 'common.dart';

Future<void> showDownloadSheet(BuildContext context, Book book) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _DownloadSheet(book: book),
  );
}

class _DownloadSheet extends StatelessWidget {
  const _DownloadSheet({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: book.hasAudio ? 0.6 : 0.46,
      minChildSize: 0.36,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text('تحميل الكتاب', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 5),
            Text(
              'احفظ نسخة من «${book.title}» واستمتع بها دون إنترنت.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            _DownloadOption(
              icon: Icons.menu_book_rounded,
              title: 'النسخة النصية',
              subtitle: '${(book.pages * 0.004).toStringAsFixed(1)} م.ب  •  قراءة كاملة داخل التطبيق',
              downloaded: state.isDownloaded(book.title, audio: false),
              downloading: state.isDownloading(book.title, audio: false),
              onTap: () => _toggle(context, state, audio: false),
            ),
            if (book.hasAudio) ...[
              const SizedBox(height: 10),
              _DownloadOption(
                icon: Icons.headphones_rounded,
                title: 'النسخة الصوتية',
                subtitle: '${(book.audioMinutes * 0.72).round()} م.ب  •  ${formatMinutes(book.audioMinutes)} استماع',
                downloaded: state.isDownloaded(book.title, audio: true),
                downloading: state.isDownloading(book.title, audio: true),
                onTap: () => _toggle(context, state, audio: true),
              ),
            ],
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: scheme.secondary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: scheme.secondary.withValues(alpha: 0.22)),
              ),
              child: Row(
                children: [
                  Icon(Icons.offline_bolt_rounded, size: 21, color: scheme.secondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'التنزيلات تبقى متاحة داخل التطبيق، وتظهر في تبويب «المحمّلة» ضمن رفوفي.',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _toggle(BuildContext context, AppState state, {required bool audio}) async {
    final wasDownloaded = state.isDownloaded(book.title, audio: audio);
    final future = state.toggleDownload(book, audio: audio);
    if (!wasDownloaded) {
      showAppSnack(context, 'جارٍ تجهيز النسخة ${audio ? 'الصوتية' : 'النصية'} للاستخدام دون إنترنت...', icon: Icons.downloading_rounded);
    }
    await future;
    if (!context.mounted) return;
    showAppSnack(
      context,
      wasDownloaded
          ? 'تمت إزالة النسخة ${audio ? 'الصوتية' : 'النصية'} من التنزيلات'
          : 'تم الحفظ. النسخة ${audio ? 'الصوتية' : 'النصية'} متاحة الآن دون إنترنت',
      icon: wasDownloaded ? Icons.delete_outline_rounded : Icons.offline_pin_rounded,
    );
  }
}

class _DownloadOption extends StatelessWidget {
  const _DownloadOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.downloaded,
    required this.downloading,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool downloaded;
  final bool downloading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: downloaded ? scheme.secondary.withValues(alpha: 0.1) : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: downloading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: downloaded ? scheme.secondary.withValues(alpha: 0.45) : scheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: (downloaded ? scheme.secondary : scheme.primary).withValues(alpha: 0.15),
                ),
                child: Icon(icon, color: downloaded ? scheme.secondary : scheme.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium?.copyWith(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      downloaded ? 'متاح دون إنترنت  •  $subtitle' : subtitle,
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant, fontSize: 11.5, height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (downloading)
                const SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.6))
              else
                Icon(
                  downloaded ? Icons.check_circle_rounded : Icons.download_rounded,
                  color: downloaded ? scheme.secondary : scheme.primary,
                  size: 27,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
