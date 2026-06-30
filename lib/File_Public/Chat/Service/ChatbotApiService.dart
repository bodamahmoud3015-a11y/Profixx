import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:profix/File_Public/Chat/Models/ChatMessageModel.dart';
import 'package:profix/File_Public/Chat/Service/ChatbotApiException.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';

class ChatbotApiService {
  static const String _baseUrl = 'https://profixapi.runasp.net';

  static Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<NewChatResponse> createNewChat() async {
    final url = Uri.parse('$_baseUrl/api/Chatbot/NewChat');
    final headers = await _headers();

    final response = await http.post(url, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return NewChatResponse.fromJson(data);
    } else {
      throw ChatbotApiException(
        'فشل إنشاء شات جديد',
        statusCode: response.statusCode,
        body: response.body,
      );
    }
  }

  static Future<SendMessageResponse> sendMessage({
    required String message,
    required String chatId,
  }) async {
    final url = Uri.parse('$_baseUrl/api/Chatbot/SendMessage');
    final headers = await _headers();

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({'message': message, 'chatId': chatId}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return SendMessageResponse.fromJson(data);
    } else {
      throw ChatbotApiException(
        'فشل إرسال الرسالة',
        statusCode: response.statusCode,
        body: response.body,
      );
    }
  }

  static Future<List<ChatMessageModel>> getChatMessages(String chatId) async {
    final url = Uri.parse('$_baseUrl/ChatMessages/$chatId');
    final headers = await _headers();

    final response = await http.get(url, headers: headers);

    // ignore: avoid_print
    print('[ChatbotApiService] GET $url → ${response.statusCode}');
    // ignore: avoid_print
    print('[ChatbotApiService] body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      final List<dynamic> rawList = data is List
          ? data
          : (data['messages'] ?? data['data'] ?? data['chatMessages'] ?? []);

      print('[ChatbotApiService] parsed ${rawList.length} messages');

      return rawList
          .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw ChatbotApiException(
        'فشل تحميل رسائل الشات',
        statusCode: response.statusCode,
        body: response.body,
      );
    }
  }

  static Future<List<ChatSummaryModel>> getChats({String query = 'all'}) async {
    final url = Uri.parse('$_baseUrl/api/Chatbot/GetChats?ChatSearch=$query');
    final headers = await _headers();

    final response = await http.get(url, headers: headers);

    // ignore: avoid_print
    print('[ChatbotApiService] GET $url → ${response.statusCode}');
    // ignore: avoid_print
    print('[ChatbotApiService] body: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> rawList = data is List
          ? data
          : (data['chats'] ?? data['data'] ?? []);

      // ignore: avoid_print
      print('[ChatbotApiService] getChats parsed ${rawList.length} chats');

      return rawList
          .map((e) => ChatSummaryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw ChatbotApiException(
        'فشل تحميل قائمة الشاتات',
        statusCode: response.statusCode,
        body: response.body,
      );
    }
  }

  static Future<List<ChatMessageModel>> searchInChat(String chatId) async {
    final url = Uri.parse('$_baseUrl/api/Chatbot?Chatid=$chatId');
    final headers = await _headers();

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> rawList = data is List
          ? data
          : (data['messages'] ?? data['data'] ?? []);

      return rawList
          .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw ChatbotApiException(
        'فشل البحث في الشات',
        statusCode: response.statusCode,
        body: response.body,
      );
    }
  }

  static Future<bool> deleteChat(String chatId) async {
    final url = Uri.parse('$_baseUrl/api/Chatbot/$chatId');
    final headers = await _headers();

    final response = await http.delete(url, headers: headers);

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      throw ChatbotApiException(
        'فشل حذف الشات',
        statusCode: response.statusCode,
        body: response.body,
      );
    }
  }
}