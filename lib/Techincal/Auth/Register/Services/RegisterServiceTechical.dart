import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:profix/Techincal/Auth/Register/Model/RegisterRequestTechincal.dart';

class RegisterServiceTechical {
  static const String _baseUrl = 'https://profixapi.runasp.net/api';
  static const String _registerEndpoint = '/Technician/Register';
  static const String _typeEndpoint = '/TechnicanType';

  static Future<RegisterRequestTechincal> createTechnicianType(
    String name,
  ) async {
    final url = Uri.parse('$_baseUrl$_typeEndpoint');
    print('[RegisterService] Creating technician type → $url');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name}),
    );

    print('[RegisterService] Create type response → ${response.statusCode}');
    print('[RegisterService] Create type body → ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final parsed = RegisterResponseTechincal.fromJson(json);
      return parsed.data;
    } else {
      _throwError(
        response.body,
        statusCode: response.statusCode,
        fallback: 'Failed to create technician type',
      );
    }
  }

  static Future<RegisterResponseTechincal> register(
    RegisterRequestTechincal request,
  ) async {
    final url = Uri.parse('$_baseUrl$_registerEndpoint');

    _logRequest(url: url.toString(), fields: request.toFields());

    try {
      final multipartRequest = http.MultipartRequest('POST', url);
      multipartRequest.fields.addAll(request.toFields());

      if (request.profileImage != null) {
        final imageFile = await http.MultipartFile.fromPath(
          'ProfileImage',
          request.profileImage!.path,
        );
        multipartRequest.files.add(imageFile);
        print(
          '[RegisterService] ProfileImage attached → ${request.profileImage!.path}',
        );
      }

      print('');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print('[RegisterService] ACTUAL MULTIPART FIELDS SENT:');
      multipartRequest.fields.forEach((k, v) {
        final display = k == 'Password' ? '••••••••' : v;
        print('   [$k] = "$display"');
      });
      print('   Files count: ${multipartRequest.files.length}');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

      final streamedResponse = await multipartRequest.send();
      final response = await http.Response.fromStream(streamedResponse);

      _logResponse(statusCode: response.statusCode, body: response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        return RegisterResponseTechincal.fromJson(jsonData);
      } else {
        _throwError(
          response.body,
          statusCode: response.statusCode,
          fallback: 'Registration failed',
        );
      }
    } catch (e) {
      print('[RegisterService] Exception → $e');
      rethrow;
    }
  }

  static void _logRequest({
    required String url,
    required Map<String, String> fields,
  }) {
    print('');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('[RegisterService] REGISTER REQUEST');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('URL    : $url');
    print('Method : POST (multipart/form-data)');
    fields.forEach((k, v) {
      final display = k == 'Password' ? '••••••••' : v;
      print('   $k : $display');
    });
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  static void _logResponse({required int statusCode, required String body}) {
    print('');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('[RegisterService] REGISTER RESPONSE');
    print('Status : $statusCode');
    print('Body   : $body');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  static Never _throwError(
    String body, {
    required int statusCode,
    required String fallback,
  }) {
    if (statusCode == 401) {
      throw Exception(
        'Unauthorized (401): السيرفر رافض الطلب. تأكد إن الـ endpoint '
        'مش محتاج Authorization token، أو إن في مشكلة في الـ headers / الـ route.',
      );
    }

    if (body.trim().isEmpty) {
      throw Exception('$fallback (Status: $statusCode, empty response body)');
    }

    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final msg = decoded['Message'] ?? decoded['message'];
      throw Exception(msg ?? fallback);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(fallback);
    }
  }
}
