import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:profix/Customer/Profile/Models/ProfileModelCustomer.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';

class ProfileApiService {
  static const String _baseUrl = 'https://profixapi.runasp.net/api/Customer';

  static Future<Map<String, String>> _authHeaders() async {
    final token = await TokenStorage.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<ProfileModelCustomer> getProfile() async {
    final headers = await _authHeaders();

    final response = await http.get(
      Uri.parse('$_baseUrl/profile'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = json.decode(response.body);
      return ProfileModelCustomer.fromJson(body['data']);
    } else {
      throw Exception('فشل تحميل البروفايل: ${response.statusCode}');
    }
  }

  static Future<void> updateProfile({
    required String userId,
    required Map<String, dynamic> fields,
  }) async {
    final token = await TokenStorage.getToken();

    final response = await http.put(
      Uri.parse('$_baseUrl/Update/$userId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(fields),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('فشل تحديث البروفايل: ${response.statusCode}');
    }
  }

  static Future<void> updateProfileWithImage({
    required String userId,
    required Map<String, String> fields,
    required File imageFile,
  }) async {
    final token = await TokenStorage.getToken();

    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('$_baseUrl/Update/$userId'),
    );

    request.headers['Authorization'] = 'Bearer $token';

    fields.forEach((key, value) => request.fields[key] = value);

    final extension = imageFile.path.split('.').last.toLowerCase();
    final mediaType = extension == 'png'
        ? MediaType('image', 'png')
        : MediaType('image', 'jpeg');

    request.files.add(
      await http.MultipartFile.fromPath(
        'profileImage',
        imageFile.path,
        contentType: mediaType,
      ),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('فشل تحديث الصورة: ${response.statusCode}');
    }
  }

  static Future<void> deleteProfile(String userId) async {
    final headers = await _authHeaders();

    final response = await http.delete(
      Uri.parse('$_baseUrl/Delete/$userId'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('فشل حذف الحساب: ${response.statusCode}');
    }
  }
}
