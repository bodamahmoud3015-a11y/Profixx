import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:profix/Customer/Home/Models/ServiceRequestModel.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';

class ServiceRequestApi {
  static const String _baseUrl = 'https://profixapi.runasp.net/api';

  static Future<List<TechnicianTypeModel>> getTechnicianTypes() async {
    final uri = Uri.parse('$_baseUrl/TechnicanType');
    try {
      final token = await TokenStorage.getToken();
      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );
      print('[Api] GET TechnicanType → ${response.statusCode}');
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> list = body['data'] ?? [];
        return list
            .map((e) => TechnicianTypeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception('فشل جلب أنواع الفنيين (${response.statusCode})');
    } catch (e) {
      print('[Api] getTechnicianTypes error: $e');
      rethrow;
    }
  }

  static Future<ServiceRequestResponseModel> createServiceRequestWithImage(
    ServiceRequestModel request,
  ) async {
    final hasImage =
        request.imagePath != null &&
        request.imagePath!.isNotEmpty &&
        await File(request.imagePath!).exists();

    if (hasImage) {
      final res = await _postMultipart(request, withImage: true);

      if (res.status == 500) {
        print('[Api] Image caused 500 → retrying without image');
        return _postMultipart(request, withImage: false);
      }

      return res;
    }

    return _postMultipart(request, withImage: false);
  }

  static Future<ServiceRequestResponseModel> _postMultipart(
    ServiceRequestModel request, {
    required bool withImage,
  }) async {
    final uri = Uri.parse('$_baseUrl/ServiceRequest');
    final token = await TokenStorage.getToken();
    if (token == null) throw Exception('لا يوجد توكن');

    final multipartRequest = http.MultipartRequest('POST', uri);
    multipartRequest.headers['Authorization'] = 'Bearer $token';

    multipartRequest.fields.addAll(request.toFormFields());

    if (withImage && request.imagePath != null) {
      final extension = request.imagePath!.split('.').last.toLowerCase();
      final mimeSubtype = switch (extension) {
        'png' => 'png',
        'jpg' || 'jpeg' => 'jpeg',
        'webp' => 'webp',
        _ => 'jpeg',
      };
      multipartRequest.files.add(
        await http.MultipartFile.fromPath(
          'Image',
          request.imagePath!,
          contentType: MediaType('image', mimeSubtype),
        ),
      );
    }

    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('[Api] Multipart POST (image: $withImage)');
    multipartRequest.fields.forEach((k, v) => print('  $k = "$v"'));
    if (withImage) print('  Image = ${request.imagePath}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    final streamed = await multipartRequest.send();
    final response = await http.Response.fromStream(streamed);

    print('[Api] → ${response.statusCode} | ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = jsonDecode(response.body);

      return ServiceRequestResponseModel.fromHttp(
        response.statusCode,
        decoded is Map<String, dynamic> ? decoded : {},
      );
    }

    if (!withImage) {
      throw Exception('فشل (${response.statusCode}) - ${response.body}');
    }

    return ServiceRequestResponseModel(status: 500, message: response.body);
  }

  static Future<ServiceRequestResponseModel> createServiceRequest(
    ServiceRequestModel request,
  ) => _postMultipart(request, withImage: false);
}
