class ChatMessageModel {
  final String? id;
  final String message;
  final String chatId;
  final bool isUser;
  final DateTime timestamp;

  ChatMessageModel({
    this.id,
    required this.message,
    required this.chatId,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory ChatMessageModel.fromJson(
    Map<String, dynamic> json, {
    bool isUser = false,
  }) {
    return ChatMessageModel(
      id: json['id']?.toString(),
      message: json['message'] ?? '',
      chatId: json['chatId'] ?? '',
      isUser: json['isUser'] ?? isUser,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'message': message,
    'chatId': chatId,
    'isUser': isUser,
    'timestamp': timestamp.toIso8601String(),
  };
}

class NewChatResponse {
  final bool success;
  final String chatId;

  NewChatResponse({required this.success, required this.chatId});

  factory NewChatResponse.fromJson(Map<String, dynamic> json) {
    return NewChatResponse(
      success: json['success'] ?? false,
      chatId: json['chatId'] ?? '',
    );
  }
}

class SendMessageResponse {
  final bool success;
  final String message;
  final String chatId;

  SendMessageResponse({
    required this.success,
    required this.message,
    required this.chatId,
  });

  factory SendMessageResponse.fromJson(Map<String, dynamic> json) {
    return SendMessageResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      chatId: json['chatId'] ?? '',
    );
  }
}

class ChatSummaryModel {
  final String chatId;
  final String? title;
  final String? lastMessage;
  final DateTime? lastUpdated;

  ChatSummaryModel({
    required this.chatId,
    this.title,
    this.lastMessage,
    this.lastUpdated,
  });

  factory ChatSummaryModel.fromJson(Map<String, dynamic> json) {
    return ChatSummaryModel(
      chatId: json['chatId'] ?? json['id'] ?? '',
      title: json['title'],
      lastMessage: json['lastMessage'] ?? json['message'],
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'].toString())
          : null,
    );
  }
}
