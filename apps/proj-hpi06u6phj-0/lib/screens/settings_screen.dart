import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../models.dart';
import '../theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _apiKey;
  late final TextEditingController _baseUrl;
  late final TextEditingController _model;
  late final TextEditingController _systemPrompt;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    final settings = widget.controller.settings;
    _apiKey = TextEditingController(text: settings.apiKey);
    _baseUrl = TextEditingController(text: settings.baseUrl);
    _model = TextEditingController(text: settings.model);
    _systemPrompt = TextEditingController(text: settings.systemPrompt);
  }

  @override
  void dispose() {
    _apiKey.dispose();
    _baseUrl.dispose();
    _model.dispose();
    _systemPrompt.dispose();
    super.dispose();
  }

  String _normalizeBaseUrl(String raw) {
    var value = raw.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  String? _validateApiKey(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    if (RegExp(r'\s').hasMatch(text)) {
      return 'المفتاح لا يجب أن يحتوي على مسافات.';
    }
    return null;
  }

  String? _validateBaseUrl(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'أدخل عنوان الخدمة.';
    final uri = Uri.tryParse(text);
    if (uri == null || !uri.hasScheme) {
      return 'أدخل عنواناً صحيحاً يبدأ بـ https://';
    }
    if (uri.scheme.toLowerCase() != 'https') {
      return 'لأمان بياناتك، يجب أن يبدأ العنوان بـ https://';
    }
    if (uri.host.isEmpty) {
      return 'أضف اسم النطاق بعد https://';
    }
    if (uri.userInfo.isNotEmpty) {
      return 'لا تضف اسم مستخدم أو كلمة مرور إلى العنوان.';
    }
    if (uri.hasQuery || uri.hasFragment) {
      return 'أزل الرموز التي تبدأ بـ ? أو # من العنوان.';
    }
    return null;
  }

  String? _validateModel(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'أدخل اسم الموديل.';
    if (RegExp(r'\s').hasMatch(text)) {
      return 'اسم الموديل لا يحتوي على مسافات.';
    }
    return null;
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final form = _formKey.currentState;
    if (form == null || !form.validate()) {
      HapticFeedback.selectionClick();
      return;
    }

    final updated = AppSettings(
      apiKey: _apiKey.text.trim(),
      baseUrl: _normalizeBaseUrl(_baseUrl.text),
      model: _model.text.trim(),
      systemPrompt: _systemPrompt.text.trim(),
    );
    widget.controller.updateSettings(updated);

    _apiKey.text = updated.apiKey;
    _baseUrl.text = updated.baseUrl;
    _model.text = updated.model;
    _systemPrompt.text = updated.systemPrompt;
    setState(() {});
    HapticFeedback.mediumImpact();

    final message = updated.hasKey
        ? 'تم حفظ الإعدادات بنجاح.'
        : 'تم حفظ الإعدادات. أضف مفتاح API لبدء المحادثة.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final hasKey = widget.controller.settings.hasKey;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _StatusCard(hasKey: hasKey),
              const SizedBox(height: 16),
              _SectionCard(
                icon: Icons.key_rounded,
                title: 'الاتصال بالخدمة',
                subtitle:
                    'استخدم خدمة متوافقة مع OpenAI. تُرسل الطلبات عبر HTTPS فقط.',
                children: [
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: TextFormField(
                      controller: _apiKey,
                      obscureText: _obscureKey,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      keyboardType: TextInputType.visiblePassword,
                      autocorrect: false,
                      enableSuggestions: false,
                      validator: _validateApiKey,
                      decoration: InputDecoration(
                        labelText: 'مفتاح API',
                        hintText: 'sk-...',
                        helperText:
                            'محفوظ على هذا الجهاز فقط. اتركه فارغاً لإزالته.',
                        helperMaxLines: 2,
                        errorMaxLines: 2,
                        suffixIcon: IconButton(
                          tooltip:
                              _obscureKey ? 'إظهار المفتاح' : 'إخفاء المفتاح',
                          onPressed: () =>
                              setState(() => _obscureKey = !_obscureKey),
                          icon: Icon(
                            _obscureKey
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: TextFormField(
                      controller: _baseUrl,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      enableSuggestions: false,
                      validator: _validateBaseUrl,
                      decoration: const InputDecoration(
                        labelText: 'عنوان الخدمة',
                        hintText: 'https://api.openai.com/v1',
                        helperText: 'مثال: https://api.openai.com/v1',
                        helperMaxLines: 2,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: TextFormField(
                      controller: _model,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      keyboardType: TextInputType.text,
                      autocorrect: false,
                      enableSuggestions: false,
                      validator: _validateModel,
                      decoration: const InputDecoration(
                        labelText: 'الموديل',
                        hintText: 'gpt-4o-mini',
                        helperText: 'مثال: gpt-4o-mini أو gpt-4o',
                        helperMaxLines: 2,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                icon: Icons.auto_awesome_rounded,
                title: 'شخصية المساعد',
                subtitle: 'تعليمات عامة تُرسل مع كل محادثة لتوجيه أسلوب الرد.',
                children: [
                  TextFormField(
                    controller: _systemPrompt,
                    minLines: 3,
                    maxLines: 6,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    decoration: const InputDecoration(
                      labelText: 'التعليمات المخصصة',
                      hintText: 'مثال: أجب بإيجاز وبأسلوب ودود.',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('حفظ الإعدادات'),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 17,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'تبقى محادثاتك وإعداداتك محفوظة على هذا الجهاز. لا يُرسل مفتاحك إلا إلى عنوان الخدمة الذي تحدده عبر اتصال مشفر.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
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

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.hasKey});

  final bool hasKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final background =
        hasKey ? semantic.successContainer : scheme.secondaryContainer;
    final foreground =
        hasKey ? semantic.onSuccessContainer : scheme.onSecondaryContainer;
    final iconColor = hasKey ? semantic.success : scheme.onSecondaryContainer;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasKey ? Icons.check_rounded : Icons.key_off_outlined,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasKey ? 'جاهز للمحادثة' : 'المفتاح غير مضاف',
                  style: textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasKey
                      ? 'مفتاحك محفوظ على هذا الجهاز.'
                      : 'أضف مفتاح API لتبدأ المحادثة مع رفيق.',
                  style: textTheme.bodySmall?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 21, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
