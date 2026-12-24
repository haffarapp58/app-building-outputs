import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/models.dart';
import '../state/library_state.dart';
import '../utils/helpers.dart';

Future<void> showSettingsSheet(BuildContext context, LibraryState state) {
  return showDetentSheet<void>(
    context: context,
    initialSize: 0.82,
    minSize: 0.55,
    maxSize: 0.95,
    builder: (BuildContext sheetContext, ScrollController controller) {
      return ListenableBuilder(
        listenable: state,
        builder: (BuildContext context, _) {
          final ThemeData theme = Theme.of(context);
          final ReaderSettings reader = state.reader;
          return ListView(
            controller: controller,
            padding: const EdgeInsets.only(bottom: 32),
            children: <Widget>[
              const SheetHeader(
                title: 'الإعدادات والمظهر',
                subtitle: 'المظهر العام وإعدادات القراءة المريحة',
                icon: Icons.tune_rounded,
              ),
              _SettingsSection(
                title: 'مظهر التطبيق',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const <ButtonSegment<ThemeMode>>[
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            label: Text('داكن'),
                            icon: Icon(Icons.dark_mode_rounded),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            label: Text('فاتح'),
                            icon: Icon(Icons.light_mode_rounded),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            label: Text('حسب النظام'),
                            icon: Icon(Icons.brightness_auto_rounded),
                          ),
                        ],
                        selected: <ThemeMode>{state.themeMode.value},
                        onSelectionChanged: (Set<ThemeMode> selection) {
                          state.setThemeMode(selection.first);
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'الوضع الداكن هو الهوية الأساسية للمكتبة، ويمكنك التبديل إلى الوضع الفاتح أو اتباع إعداد الجهاز.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _SettingsSection(
                title: 'القراءة',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _ReaderPreview(settings: reader),
                    const SizedBox(height: 18),
                    Text('وضع الصفحة', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ReaderTheme>(
                        showSelectedIcon: false,
                        segments: const <ButtonSegment<ReaderTheme>>[
                          ButtonSegment<ReaderTheme>(
                            value: ReaderTheme.night,
                            label: Text('ليلي مريح'),
                            icon: Icon(Icons.nights_stay_rounded),
                          ),
                          ButtonSegment<ReaderTheme>(
                            value: ReaderTheme.sepia,
                            label: Text('ورقي دافئ'),
                            icon: Icon(Icons.wb_sunny_outlined),
                          ),
                        ],
                        selected: <ReaderTheme>{reader.theme},
                        onSelectionChanged: (Set<ReaderTheme> selection) {
                          state.updateReader(
                            reader.copyWith(theme: selection.first),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        Text('حجم الخط', style: theme.textTheme.titleSmall),
                        const Spacer(),
                        Text(
                          '${reader.fontSize.round()}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.text_fields_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        Expanded(
                          child: Slider(
                            value: reader.fontSize,
                            min: 16,
                            max: 30,
                            divisions: 14,
                            label: '${reader.fontSize.round()}',
                            onChanged: (double value) {
                              state.updateReader(
                                reader.copyWith(fontSize: value.roundToDouble()),
                              );
                            },
                          ),
                        ),
                        Icon(
                          Icons.text_fields_rounded,
                          size: 28,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('نوع الخط', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ReaderFont>(
                        showSelectedIcon: false,
                        segments: <ButtonSegment<ReaderFont>>[
                          for (final ReaderFont font in ReaderFont.values)
                            ButtonSegment<ReaderFont>(
                              value: font,
                              label: Text(
                                font.label,
                                style: TextStyle(
                                  fontFamily: font.family,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                        selected: <ReaderFont>{reader.font},
                        onSelectionChanged: (Set<ReaderFont> selection) {
                          state.updateReader(
                            reader.copyWith(font: selection.first),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('تباعد الأسطر', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<double>(
                        showSelectedIcon: false,
                        segments: const <ButtonSegment<double>>[
                          ButtonSegment<double>(value: 1.6, label: Text('قريب')),
                          ButtonSegment<double>(value: 1.9, label: Text('متوازن')),
                          ButtonSegment<double>(value: 2.2, label: Text('واسع')),
                        ],
                        selected: <double>{reader.lineHeight},
                        onSelectionChanged: (Set<double> selection) {
                          state.updateReader(
                            reader.copyWith(lineHeight: selection.first),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: reader.justify,
                      onChanged: (bool value) {
                        state.updateReader(reader.copyWith(justify: value));
                      },
                      title: const Text('محاذاة النص من الجانبين'),
                      subtitle: const Text('تنسيق أنيق لفقرات الكتاب'),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: state.resetReaderSettings,
                        icon: const Icon(Icons.restart_alt_rounded, size: 20),
                        label: const Text('إعادة ضبط إعدادات القراءة'),
                      ),
                    ),
                  ],
                ),
              ),
              _SettingsSection(
                title: 'عن المكتبة',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.offline_pin_rounded,
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'مكتبة تعمل دون إنترنت',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${kBooks.length} عملًا كاملًا محفوظًا داخل التطبيق، من كلاسيكيات الأدب العربي إلى الروايات التاريخية والفلسفة وعلم النفس. النصوص كاملة وفق إصدارات مؤسسة هنداوي المتاحة مجانًا.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.65,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'الإصدار 1.0.0',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ReaderPreview extends StatelessWidget {
  const _ReaderPreview({required this.settings});

  final ReaderSettings settings;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: settings.theme.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: settings.theme.trackColor.withValues(alpha: 0.8),
        ),
      ),
      child: Text(
        'الكتابُ خيرُ جليس، وفيه تُقرأ الحياةُ على مهل. هكذا سيبدو النص داخل القارئ.',
        textDirection: TextDirection.rtl,
        textAlign: settings.justify ? TextAlign.justify : TextAlign.start,
        style: TextStyle(
          color: settings.theme.textColor,
          fontSize: settings.fontSize,
          height: settings.lineHeight,
          fontFamily: settings.font.family,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
