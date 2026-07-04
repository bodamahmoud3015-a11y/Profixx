import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:profix/Customer/Request&Rating/Models/ServiceRequestModel%20&%20Rating.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';

class ApiResult<T> {
  final bool success;
  final T? data;
  final String? errorMessage;

  ApiResult.success(this.data) : success = true, errorMessage = null;

  ApiResult.failure(this.errorMessage) : success = false, data = null;
}

class ServiceRequestApi {
  static const String baseUrl = 'https://profixapi.runasp.net';

  static const String _myRequestsEndpoint =
      '$baseUrl/api/ServiceRequest/MyRequests';
  static const String _requestDetailEndpoint = '$baseUrl/api/ServiceRequest';
  static const String _ratingEndpoint = '$baseUrl/api/Rating';

  static Future<Map<String, String>> _authHeaders() async {
    final token = await TokenStorage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<ApiResult<List<ServiceRequestModel>>> getMyRequests() async {
    try {
      final headers = await _authHeaders();

      final response = await http
          .get(Uri.parse(_myRequestsEndpoint), headers: headers)
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));

        final List<dynamic> list = decoded is List
            ? decoded
            : (decoded['data'] ?? decoded['items'] ?? []) as List<dynamic>;

        final requests = list
            .map((e) => ServiceRequestModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return ApiResult.success(requests);
      }

      if (response.statusCode == 401) {
        return ApiResult.failure('End of session, please log in again');
      }

      return ApiResult.failure('Error  (${response.statusCode})');
    } catch (e) {
      return ApiResult.failure('  Failed to connect to server: $e');
    }
  }

  static Future<ApiResult<ServiceRequestModel>> getRequestDetail(
    String requestId,
  ) async {
    try {
      final headers = await _authHeaders();

      final response = await http
          .get(
            Uri.parse('$_requestDetailEndpoint/$requestId'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final decoded =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        return ApiResult.success(ServiceRequestModel.fromJson(decoded));
      }

      if (response.statusCode == 401) {
        return ApiResult.failure('End of session, please log in again');
      }

      if (response.statusCode == 404) {
        return ApiResult.failure('Request not found');
      }

      return ApiResult.failure(
        'Failed to fetch request details (${response.statusCode})',
      );
    } catch (e) {
      return ApiResult.failure('Failed to connect to server: $e');
    }
  }

  static Future<ApiResult<bool>> submitRating({
    required String serviceRequestId,
    required double ratingValue,
    required String comment,
  }) async {
    try {
      final headers = await _authHeaders();

      final body = RatingRequestModel(
        serviceRequestId: serviceRequestId,
        ratingValue: ratingValue,
        comment: comment,
      ).toJson();

      final response = await http
          .post(
            Uri.parse(_ratingEndpoint),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));

      // ✅ اطبع الاستجابة الحقيقية من السيرفر عشان تشوف سبب الـ 403 الفعلي
      print('STATUS: ${response.statusCode}');
      print('BODY: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResult.success(true);
      }

      if (response.statusCode == 401) {
        return ApiResult.failure('End of session, please log in again');
      }

      if (response.statusCode == 403) {
        // ✅ حاول تقرأ رسالة السيرفر لو فيه واحدة (بتبقى غالبًا JSON فيه "message" أو "title")
        String serverMsg = 'مسموحش ليك تعمل الأكشن ده';
        try {
          final decoded = jsonDecode(utf8.decode(response.bodyBytes));
          serverMsg = decoded['message'] ?? decoded['title'] ?? serverMsg;
        } catch (_) {}
        return ApiResult.failure('Forbidden: $serverMsg');
      }

      return ApiResult.failure(
        'Failed to submit rating (${response.statusCode})',
      );
    } catch (e) {
      return ApiResult.failure('Failed to connect to server: $e');
    }
  }
}
