import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:profix/Customer/Auth/Login/Models/Login_model.dart';
import 'package:profix/File_Public/Save_Tokens/TokenStorage.dart';

class AuthServiceTechincal {
  static const String _baseUrl = 'https://profixapi.runasp.net/api';
  static const String _loginEndpoint = '/Auth/Login';
  static const String _refreshEndpoint = '/Auth/RefreshTokens';

  static Future<LoginResponse> login({
    required String userName,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl$_loginEndpoint');
    final requestBody = LoginRequest(
      userName: userName,
      password: password,
    ).toJson();

    _logRequest(tag: 'LOGIN', url: url.toString(), body: requestBody);

    try {
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode(requestBody),
      );

      _logResponse(
        tag: 'LOGIN',
        statusCode: response.statusCode,
        body: response.body,
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        final loginResponse = LoginResponse.fromJson(jsonData);

        await TokenStorage.saveTokens(
          token: loginResponse.data.token,
          refreshToken: loginResponse.data.refreshToken,
        );

        print('[AuthService] Login successful → ${loginResponse.message}');
        return loginResponse;
      } else {
        _throwError(response.body, fallback: 'Login failed');
      }
    } catch (e) {
      print('[AuthService] LOGIN Exception → $e');
      rethrow;
    }
  }

  static Future<RefreshTokenResponse> refreshToken() async {
    final url = Uri.parse('$_baseUrl$_refreshEndpoint');

    final currentToken = await TokenStorage.getToken();
    final currentRefreshToken = await TokenStorage.getRefreshToken();

    if (currentToken == null || currentRefreshToken == null) {
      print('[AuthService] No tokens found → cannot refresh');
      throw Exception('No tokens available to refresh');
    }

    final requestBody = RefreshTokenRequest(
      token: currentToken,
      refreshToken: currentRefreshToken,
    ).toJson();

    _logRequest(
      tag: 'REFRESH TOKEN',
      url: url.toString(),
      body: {
        'token': '${currentToken.substring(0, 20)}...',
        'refreshToken': '${currentRefreshToken.substring(0, 20)}...',
      },
    );

    try {
      final response = await http.post(
        url,
        headers: _headers(),
        body: jsonEncode(requestBody),
      );

      _logResponse(
        tag: 'REFRESH TOKEN',
        statusCode: response.statusCode,
        body: response.body,
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body) as Map<String, dynamic>;
        final refreshResponse = RefreshTokenResponse.fromJson(jsonData);

        await TokenStorage.saveTokens(
          token: refreshResponse.data.token,
          refreshToken: refreshResponse.data.refreshToken,
        );

        print('[AuthService] Token refreshed successfully!');
        return refreshResponse;
      } else {
        print('[AuthService] Refresh failed → clearing tokens');
        await TokenStorage.clearTokens();
        _throwError(response.body, fallback: 'Token refresh failed');
      }
    } catch (e) {
      print('[AuthService] REFRESH Exception → $e');
      rethrow;
    }
  }

  static Future<String> getValidToken() async {
    print('');
    print(' [AuthService] getValidToken → checking expiry...');

    final isExpired = await TokenStorage.isTokenExpired();

    if (isExpired) {
      print(' [AuthService] Token expired → refreshing automatically...');
      await refreshToken();
    } else {
      print(' [AuthService] Token still valid → no refresh needed');
    }

    final token = await TokenStorage.getToken();
    if (token == null) throw Exception('No valid token available');
    return token;
  }

  static Map<String, String> _headers({String? token}) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  static void _logRequest({
    required String tag,
    required String url,
    required Map<String, dynamic> body,
  }) {
    print('');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('[AuthService] $tag REQUEST');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print(' URL    : $url');
    print('Method : POST');
    print(' Body   : ${jsonEncode(body)}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  static void _logResponse({
    required String tag,
    required int statusCode,
    required String body,
  }) {
    print('');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('[AuthService] $tag RESPONSE');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print(' Status : $statusCode');
    print('Body   : $body');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  static Never _throwError(String body, {required String fallback}) {
    try {
      final errorBody = jsonDecode(body);
      throw Exception(errorBody['message'] ?? fallback);
    } catch (_) {
      throw Exception(fallback);
    }
  }
}
