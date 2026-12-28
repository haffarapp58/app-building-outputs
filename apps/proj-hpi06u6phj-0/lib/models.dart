enum MessageRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final MessageRole role;
  final String content;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      role: MessageRole.values.firstWhere(
        (value) => value.name == json['role'],
        orElse: () => MessageRole.assistant,
      ),
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class Conversation {
  Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  final String id;
  String title;
  final DateTime createdAt;
  DateTime updatedAt;
  final List<ChatMessage> messages;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'messages': messages.map((message) => message.toJson()).toList(),
      };

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      messages: (json['messages'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList(),
    );
  }
}

class AppSettings {
  const AppSettings({
    required this.apiKey,
    required this.baseUrl,
    required this.model,
    required this.systemPrompt,
  });

  static const String defaultBaseUrl = 'https://api.openai.com/v1';
  static const String defaultModel = 'gpt-4o-mini';
  static const String defaultSystemPrompt =
      'أنت «رفيق»، مساعد ذكاء اصطناعي ودود وواضح ومختصر. أجب بلغة المستخدم، ونظّم الإجابة عند الحاجة، واعترف بعدم اليقين عندما لا تعرف الإجابة.';

  static const AppSettings defaults = AppSettings(
    apiKey: '',
    baseUrl: defaultBaseUrl,
    model: defaultModel,
    systemPrompt: defaultSystemPrompt,
  );

  final String apiKey;
  final String baseUrl;
  final String model;
  final String systemPrompt;

  bool get hasKey => apiKey.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
        'apiKey': apiKey,
        'baseUrl': baseUrl,
        'model': model,
        'systemPrompt': systemPrompt,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    String read(String key, String fallback) {
      final value = json[key];
      return value is String && value.trim().isNotEmpty ? value : fallback;
    }

    return AppSettings(
      apiKey: json['apiKey'] is String ? json['apiKey'] as String : '',
      baseUrl: read('baseUrl', defaultBaseUrl),
      model: read('model', defaultModel),
      systemPrompt: json['systemPrompt'] is String
          ? json['systemPrompt'] as String
          : defaultSystemPrompt,
    );
  }
}

class ChatError {
  const ChatError({required this.message, required this.needsSettings});

  final String message;
  final bool needsSettings;
}

class AiRequestException implements Exception {
  const AiRequestException({required this.message, this.needsSettings = false});

  final String message;
  final bool needsSettings;

  @override
  String toString() => message;
}
