import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Model/TechnicianType.dart';

class TechnicianTypeService {
  static const String _baseUrl = 'https://profixapi.runasp.net/api';
  static const String _endpoint = '/TechnicanType';

  static Future<List<TechnicianType>> fetchAll() async {
    final url = Uri.parse('$_baseUrl$_endpoint');
    print('[TechnicianTypeService] GET → $url');

    final response = await http.get(url);

    print('[TechnicianTypeService] Status → ${response.statusCode}');
    print('[TechnicianTypeService] Body   → ${response.body}');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return TechnicianTypeListResponse.fromJson(json).data;
    } else {
      throw Exception('Failed to load technician types');
    }
  }
}
