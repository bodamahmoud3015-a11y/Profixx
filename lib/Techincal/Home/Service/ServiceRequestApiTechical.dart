import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';
import 'package:profix/Techincal/Home/models/ServiceRequestModelTechical.dart'
    show ServiceRequestModel;

class ServiceRequestApi {
  static const String baseUrl =
      'https://profixapi.runasp.net/api/ServiceRequest';

  static const String fileBaseUrl = 'https://profixapi.runasp.net';

  static String? imageUrl(String path) {
    if (path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return '$fileBaseUrl$path';
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await TokenStorage.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<List<ServiceRequestModel>> getAll() async {
    final response = await http.get(
      Uri.parse(baseUrl),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => ServiceRequestModel.fromJson(e)).toList();
    } else {
      throw Exception(
        'Failed to load service requests: ${response.statusCode}',
      );
    }
  }

  static Future<ServiceRequestModel> getById(String id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$id'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return ServiceRequestModel.fromJson(data);
    } else {
      throw Exception('Failed to load service request: ${response.statusCode}');
    }
  }

  static Future<bool> delete(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      throw Exception(
        'Failed to delete service request: ${response.statusCode}',
      );
    }
  }

  static Future<bool> updateStatus(String id, String status) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: await _authHeaders(),
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      throw Exception('Failed to update status: ${response.statusCode}');
    }
  }

  static Future<bool> complete(String id) async {
    final response = await http.put(
      Uri.parse('$baseUrl/Complete/$id'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      return true;
    } else {
      throw Exception(
        'Failed to complete request: ${response.statusCode} ${response.body}',
      );
    }
  }
}
