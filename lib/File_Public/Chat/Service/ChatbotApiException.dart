class ChatbotApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? body;

  ChatbotApiException(this.message, {this.statusCode, this.body});

  @override
  String toString() =>
      'ChatbotApiException: $message (status: $statusCode) body: $body';
}
