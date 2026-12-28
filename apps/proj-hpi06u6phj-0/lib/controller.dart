import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'formatters.dart';
import 'models.dart';

class AppController extends ChangeNotifier {
  AppController({http.Client? client}) : _client = client ?? http.Client();

  static const String _conversationsKey = 'rafiq_conversations_v1';
  static const String _settingsKey = 'rafiq_settings_v1';
  static const Duration _requestTimeout = Duration(seconds: 90);

  final http.Client _client;
  final List<Conversation> _conversations = [];
  final Set<String> _sendingIds = {};
  final Map<String, ChatError> _errors = {};

  SharedPreferences? _preferences;
  AppSettings _settings = AppSettings.defaults;
  String? _activeConversationId;
  bool _isLoading = true;
  bool _disposed = false;
  int _newChatEpoch = 0;
  int _idCounter = 0;

  bool get isLoading => _isLoading;
  AppSettings get settings => _settings;
  String? get activeConversationId => _activeConversationId;
  int get newChatEpoch => _newChatEpoch;
  bool get hasKey => _settings.hasKey;

  List<Conversation> get conversations {
    final sorted = List<Conversation>.of(_conversations);
    sorted.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted;
  }

  Conversation? get activeConversation {
    final id = _activeConversationId;
    if (id == null) return null;
    return _findConversation(id);
  }

  bool isSending(String conversationId) => _sendingIds.contains(conversationId);

  bool get isActiveSending {
    final id = _activeConversationId;
    return id != null && _sendingIds.contains(id);
  }

  ChatError? errorFor(String conversationId) => _errors[conversationId];

  ChatError? get activeError {
    final id = _activeConversationId;
    return id == null ? null : _errors[id];
  }

  Future<void> load() async {
    _isLoading = true;
    _notify();

    final loaded = <Conversation>[];
    var loadedSettings = AppSettings.defaults;

    try {
      final preferences = await SharedPreferences.getInstance();
      _preferences = preferences;

      final rawConversations = preferences.getString(_conversationsKey);
      if (rawConversations != null) {
        try {
          final decoded = jsonDecode(rawConversations);
          if (decoded is List) {
            for (final item in decoded) {
              try {
                if (item is Map<String, dynamic>) {
                  final conversation = Conversation.fromJson(item);
                  if (conversation.messages.isNotEmpty) {
                    loaded.add(conversation);
                  }
                }
              } catch (_) {
                // Ignore a malformed conversation and keep the rest.
              }
            }
          }
        } catch (_) {
          // Ignore unreadable saved conversations.
        }
      }

      final rawSettings = preferences.getString(_settingsKey);
      if (rawSettings != null) {
        try {
          final decoded = jsonDecode(rawSettings);
          if (decoded is Map<String, dynamic>) {
            loadedSettings = AppSettings.fromJson(decoded);
          }
        } catch (_) {
          // Ignore unreadable saved settings.
        }
      }
    } catch (_) {
      // Storage is unavailable. The app still works for this session.
    }

    _conversations
      ..clear()
      ..addAll(loaded);
    _settings = loadedSettings;
    _activeConversationId =
        _conversations.isEmpty ? null : conversations.first.id;
    _isLoading = false;
    _notify();
  }

  void selectConversation(String id) {
    if (_findConversation(id) == null) return;
    if (_activeConversationId == id) return;
    _activeConversationId = id;
    _notify();
  }

  void startNewChat() {
    _activeConversationId = null;
    _newChatEpoch++;
    _notify();
  }

  void updateSettings(AppSettings settings) {
    _settings = AppSettings(
      apiKey: settings.apiKey.trim(),
      baseUrl: _normalizeBaseUrl(settings.baseUrl),
      model: settings.model.trim().isEmpty
          ? AppSettings.defaultModel
          : settings.model.trim(),
      systemPrompt: settings.systemPrompt.trim(),
    );
    _notify();
    if (!_disposed) unawaited(_saveSettings());
  }

  void renameConversation(String id, String title) {
    final conversation = _findConversation(id);
    final clean = title.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (conversation == null || clean.isEmpty) return;
    conversation.title = clean.length > 60 ? clean.substring(0, 60) : clean;
    _notify();
    if (!_disposed) unawaited(_saveConversations());
  }

  void deleteConversation(String id) {
    _conversations.removeWhere((conversation) => conversation.id == id);
    _errors.remove(id);
    if (_activeConversationId == id) {
      _activeConversationId =
          _conversations.isEmpty ? null : conversations.first.id;
    }
    _notify();
    if (!_disposed) unawaited(_saveConversations());
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final current = activeConversation;
    if (current != null && _sendingIds.contains(current.id)) return;

    final now = DateTime.now();
    final conversation = current ?? _createConversation(text, now);
    _activeConversationId = conversation.id;
    _errors.remove(conversation.id);

    conversation.messages.add(
      ChatMessage(
        id: _newId('msg'),
        role: MessageRole.user,
        content: text,
        createdAt: now,
      ),
    );
    conversation.updatedAt = now;
    if (conversation.messages.length == 1) {
      conversation.title = conversationTitleFrom(text);
    }

    if (!_settings.hasKey) {
      _errors[conversation.id] = const ChatError(
        message: 'أضف مفتاح API من الإعدادات لتتمكن من بدء المحادثة.',
        needsSettings: true,
      );
      _notify();
      if (!_disposed) unawaited(_saveConversations());
      return;
    }

    _notify();
    if (!_disposed) unawaited(_saveConversations());
    await _requestAssistantReply(conversation, _settings);
  }

  Future<void> retryLast() async {
    final conversation = activeConversation;
    if (conversation == null || conversation.messages.isEmpty) return;
    if (_sendingIds.contains(conversation.id)) return;
    if (conversation.messages.last.role != MessageRole.user) return;

    if (!_settings.hasKey) {
      _errors[conversation.id] = const ChatError(
        message: 'أضف مفتاح API من الإعدادات لتتمكن من إعادة المحاولة.',
        needsSettings: true,
      );
      _notify();
      return;
    }
    await _requestAssistantReply(conversation, _settings);
  }

  Conversation _createConversation(String firstMessage, DateTime now) {
    final conversation = Conversation(
      id: _newId('conv'),
      title: conversationTitleFrom(firstMessage),
      createdAt: now,
      updatedAt: now,
      messages: [],
    );
    _conversations.add(conversation);
    return conversation;
  }

  Future<void> _requestAssistantReply(
    Conversation conversation,
    AppSettings settings,
  ) async {
    _sendingIds.add(conversation.id);
    _errors.remove(conversation.id);
    _notify();

    try {
      final endpoint = _chatEndpoint(settings.baseUrl);
      final systemPrompt = settings.systemPrompt.trim().isEmpty
          ? AppSettings.defaultSystemPrompt
          : settings.systemPrompt.trim();
      final history = conversation.messages
          .map(
            (message) => {
              'role': message.role.name,
              'content': message.content,
            },
          )
          .toList();

      final response = await _client
          .post(
            endpoint,
            headers: {
              'Authorization': 'Bearer ${settings.apiKey.trim()}',
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'model': settings.model.trim(),
              'messages': [
                {'role': 'system', 'content': systemPrompt},
                ...history,
              ],
            }),
          )
          .timeout(_requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _errorForStatus(response.statusCode);
      }

      final content = _extractReply(response);
      conversation.messages.add(
        ChatMessage(
          id: _newId('msg'),
          role: MessageRole.assistant,
          content: content,
          createdAt: DateTime.now(),
        ),
      );
      conversation.updatedAt = DateTime.now();
    } on AiRequestException catch (error) {
      _errors[conversation.id] = ChatError(
        message: error.message,
        needsSettings: error.needsSettings,
      );
    } on TimeoutException {
      _errors[conversation.id] = const ChatError(
        message: 'استغرق الرد وقتاً طويلاً. أعد المحاولة بعد قليل.',
        needsSettings: false,
      );
    } on http.ClientException {
      _errors[conversation.id] = const ChatError(
        message:
            'تعذر الاتصال بالخدمة. تحقق من اتصالك بالإنترنت ثم أعد المحاولة.',
        needsSettings: false,
      );
    } catch (_) {
      _errors[conversation.id] = const ChatError(
        message:
            'تعذر إكمال الطلب حالياً. أعد المحاولة أو راجع إعدادات الخدمة.',
        needsSettings: false,
      );
    } finally {
      _sendingIds.remove(conversation.id);
      _notify();
      if (!_disposed) unawaited(_saveConversations());
    }
  }

  Uri _chatEndpoint(String rawBaseUrl) {
    final base = Uri.tryParse(rawBaseUrl.trim());
    if (base == null ||
        base.scheme.toLowerCase() != 'https' ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment) {
      throw const AiRequestException(
        message:
            'عنوان الخدمة غير صالح. استخدم عنواناً آمناً يبدأ بـ https:// من الإعدادات.',
        needsSettings: true,
      );
    }

    var path = base.path.replaceFirst(RegExp(r'/+$'), '');
    if (!path.endsWith('/chat/completions')) {
      path = '$path/chat/completions';
    }
    return base.replace(path: path);
  }

  String _extractReply(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw const AiRequestException(
        message:
            'وصل رد غير متوقع من الخدمة. أعد المحاولة أو راجع إعدادات الموديل.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const AiRequestException(
        message:
            'وصل رد غير متوقع من الخدمة. أعد المحاولة أو راجع إعدادات الموديل.',
      );
    }

    final choices = decoded['choices'];
    if (choices is! List || choices.isEmpty) {
      throw const AiRequestException(
        message: 'لم يصل رد من الموديل. تحقق من اسم الموديل ثم أعد المحاولة.',
      );
    }

    final first = choices.first;
    final message = first is Map ? first['message'] : null;
    final content = message is Map ? message['content'] : null;

    String text = '';
    if (content is String) {
      text = content;
    } else if (content is List) {
      text = content.map((part) {
        if (part is Map && part['text'] is String) {
          return part['text'] as String;
        }
        return '';
      }).join();
    }

    if (text.trim().isEmpty) {
      throw const AiRequestException(
        message: 'وصل رد فارغ من الخدمة. أعد المحاولة.',
      );
    }
    return text.trim();
  }

  AiRequestException _errorForStatus(int statusCode) {
    if (statusCode == 400 || statusCode == 422) {
      return const AiRequestException(
        message:
            'رفضت الخدمة الطلب. تحقق من اسم الموديل وإعداداتك ثم أعد المحاولة.',
        needsSettings: true,
      );
    }
    if (statusCode == 401) {
      return const AiRequestException(
        message: 'مفتاح API غير صالح أو منتهي الصلاحية. حدّثه من الإعدادات.',
        needsSettings: true,
      );
    }
    if (statusCode == 403) {
      return const AiRequestException(
        message: 'لا يملك هذا المفتاح صلاحية لاستخدام الموديل المحدد.',
        needsSettings: true,
      );
    }
    if (statusCode == 404) {
      return const AiRequestException(
        message:
            'تعذر العثور على الخدمة أو الموديل. راجع العنوان واسم الموديل في الإعدادات.',
        needsSettings: true,
      );
    }
    if (statusCode == 413) {
      return const AiRequestException(
        message: 'المحادثة طويلة جداً على الموديل. ابدأ محادثة جديدة.',
      );
    }
    if (statusCode == 429) {
      return const AiRequestException(
        message: 'تم بلوغ حد الاستخدام حالياً. انتظر قليلاً ثم أعد المحاولة.',
      );
    }
    if (statusCode >= 500) {
      return const AiRequestException(
        message: 'الخدمة تواجه مشكلة مؤقتة. أعد المحاولة بعد قليل.',
      );
    }
    return const AiRequestException(
      message: 'تعذر إكمال الطلب حالياً. أعد المحاولة بعد قليل.',
    );
  }

  Conversation? _findConversation(String id) {
    for (final conversation in _conversations) {
      if (conversation.id == id) return conversation;
    }
    return null;
  }

  String _normalizeBaseUrl(String raw) {
    var value = raw.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }

  String _newId(String prefix) {
    _idCounter++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  Future<void> _saveConversations() async {
    if (_disposed) return;
    try {
      final preferences = _preferences ?? await SharedPreferences.getInstance();
      _preferences = preferences;
      final payload = jsonEncode(
        conversations.map((conversation) => conversation.toJson()).toList(),
      );
      await preferences.setString(_conversationsKey, payload);
    } catch (_) {
      // Keep working in memory when local storage is unavailable.
    }
  }

  Future<void> _saveSettings() async {
    if (_disposed) return;
    try {
      final preferences = _preferences ?? await SharedPreferences.getInstance();
      _preferences = preferences;
      await preferences.setString(_settingsKey, jsonEncode(_settings.toJson()));
    } catch (_) {
      // Keep working in memory when local storage is unavailable.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _client.close();
    super.dispose();
  }
}
