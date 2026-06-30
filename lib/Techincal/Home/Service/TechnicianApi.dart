import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';
import 'package:profix/Techincal/Profile/model/ProfileModel.dart';

class TechnicianApi {
  static const String _baseUrl = 'https://profixapi.runasp.net/api/Technician';
  static Future<TechnicianProfileModel> getProfile() async {
    final token = await TokenStorage.getToken();

    final response = await http.get(
      Uri.parse('$_baseUrl/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return TechnicianProfileModel.fromJson(data);
    } else {
      throw Exception(
        'Failed to load technician profile: ${response.statusCode}',
      );
    }
  }
}
