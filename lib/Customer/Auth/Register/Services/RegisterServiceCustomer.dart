import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:profix/Customer/Auth/Register/Models/Register_Model.dart';

class RegisterServiceCustomer {
  static const String _baseUrl = 'https://profixapi.runasp.net/api';
  static const String _registerEndpoint = '/Customer/Register';

  static Future<RegisterResponse> register(RegisterRequest request) async {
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
          ' [RegisterService] ProfileImage attached → ${request.profileImage!.path}',
        );
      }

      print('');
      print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      print(' [RegisterService] ACTUAL MULTIPART FIELDS SENT:');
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
        final registerResponse = RegisterResponse.fromJson(jsonData);

        print(
          ' [RegisterService] Registration successful → ${registerResponse.message}',
        );
        return registerResponse;
      } else {
        _throwError(response.body, fallback: 'Registration failed');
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
    print(' [RegisterService] REGISTER REQUEST');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('URL      : $url');
    print('Method   : POST (multipart/form-data)');
    print('Fields   :');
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
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print(' Status : $statusCode');
    print(' Body   : $body');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  static Never _throwError(String body, {required String fallback}) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final msg = decoded['Message'] ?? decoded['message'];
      print('[RegisterService] Server message → $msg');
      print('[RegisterService] Full error body → $body');
      throw Exception(msg ?? fallback);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception(fallback);
    }
  }
}
